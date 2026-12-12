## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL counts the records inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's penguins data, R 4.5 or later)
## Your CSV: one row per record (one animal, patient, sample ...). A value is missing when
## its cell is empty or NA. Records are excluded in up to three steps, in this order, and
## each excluded record is counted once, at the first step it fails:
##   step 1: missing any of MEASURE_COLS; step 2: missing EXTRA_COL; step 3: missing GROUP_COL.
## The records left are analysed and counted per group. The values below describe the demo data.
MEASURE_COLS <- c("bill_len", "bill_dep", "flipper_len", "body_mass")  # the measurements analysed
                           # (numeric columns; text such as "n/a" stops the script)
EXTRA_COL    <- "sex"      # one more field the analysis needs (any type); NULL = no step 2
GROUP_COL    <- "species"  # the group of each record (text or whole numbers): one box per group
GROUP_ORDER  <- NULL       # order of the group boxes, left to right, e.g. c("Low", "High"); NULL = sorted
## Wording in the boxes and the legend (NULL = the demo wording, or the column names for your CSV)
FIELD_LABELS <- NULL       # names for the columns, e.g. c(Pulse = "pulse rate", Smoke = "smoking habit")
MEASURE_NOUN <- NULL       # the step-1 fields together, with an article, e.g. "a body measurement";
                           # NULL = the field name (one column) or "a measurement"
DATA_NOTE    <- NULL       # where your data come from, for the legend; NULL = the file name


## =========================================================================
##  5. The figure: CONSORT-style flow of records into an analysis
##     Message: of the records read, those missing a value the analysis needs
##     were excluded step by step, and the records analysed split into groups.
##     Every count is computed from the data; box sizes come from their text.
##     Final size: 89 x 52 mm with the demo data (height computed from the
##     boxes; 183 mm wide if the boxes need it).
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
meas  <- as.character(MEASURE_COLS)
extra <- if (length(EXTRA_COL)) as.character(EXTRA_COL)[1]
grp   <- as.character(GROUP_COL)[1]
if (!length(meas) || !length(grp) || is.na(grp))
  stop("D2F-E2001: ", "Set MEASURE_COLS (at least one column) and GROUP_COL in the settings at the top.")
FIELDS <- c(meas, extra, grp)                                     # every field the figure uses
if (anyDuplicated(FIELDS)) stop("D2F-E1001: ", "MEASURE_COLS, EXTRA_COL and GROUP_COL must name different columns.")
STEP_COLS <- Filter(length, list(meas, extra, grp))              # the exclusion steps, in order
if (demo) {
  if (!exists("penguins", where = asNamespace("datasets")))
    stop("D2F-E6002: ", "datasets::penguins needs R 4.5 or later; set DATA_FILE to a CSV instead.")
  input <- as.data.frame(datasets::penguins)
  fac <- vapply(input, is.factor, logical(1)); input[fac] <- lapply(input[fac], as.character)
  message("Using the built-in demo data: datasets::penguins")
} else {
  if (!file.exists(DATA_FILE)) stop("D2F-E1001: ", "DATA_FILE not found: ", DATA_FILE)
  message("Reading data from ", normalizePath(DATA_FILE))
}
# wording: the column names, or the demo wording, or FIELD_LABELS
FIELD_LAB <- setNames(FIELDS, FIELDS)
if (demo) {
  demo_lab <- c(bill_len = "bill length", bill_dep = "bill depth", flipper_len = "flipper length",
                body_mass = "body mass", sex = "sex", species = "species", island = "island")
  hit <- FIELDS[FIELDS %in% names(demo_lab)]; FIELD_LAB[hit] <- demo_lab[hit]
}
if (length(FIELD_LABELS)) {
  hit <- intersect(names(FIELD_LABELS), FIELDS); FIELD_LAB[hit] <- FIELD_LABELS[hit]
}
lab  <- function(f) unname(FIELD_LAB[f])
cap1 <- function(x) paste0(toupper(substr(x, 1, 1)), substring(x, 2))
if (is.null(MEASURE_NOUN))
  MEASURE_NOUN <- if (demo) "a body measurement" else if (length(meas) == 1) lab(meas) else "a measurement"
check_cols <- function(d) {                                       # stop on data that do not match
  gone <- setdiff(FIELDS, names(d))
  if (length(gone)) stop("D2F-E2001: ", "Column(s) not found in the data: ", paste(gone, collapse = ", "),
                         ". The data have: ", paste(names(d), collapse = ", "),
                         ". Set MEASURE_COLS, EXTRA_COL and GROUP_COL at the top of the script.")
  txt <- meas[!vapply(d[meas], is.numeric, logical(1))]
  if (length(txt)) stop("D2F-E2002: ", "MEASURE_COLS must be numeric columns; not numeric: ", paste(txt, collapse = ", "),
                        ". Mark a missing value with an empty cell or NA, not with text.")
}
grp_chr <- function(v) if (is.numeric(v))                         # same group names in both modes
  vapply(v, function(z) format(z, scientific = FALSE, trim = TRUE, digits = 15), "") else as.character(v)

## ---- 5a. Count (the only part that differs by MODE) -------------------------
# Missing values are counted field by field (miss; n_both = records missing a measurement
# and EXTRA_COL). Exclusions are applied in order, so every excluded record is counted
# once: step 1 = any of MEASURE_COLS missing; step 2 = EXTRA_COL missing (of the rest);
# step 3 = GROUP_COL missing (of the rest; shown in the figure only when it happens).
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  q <- function(sql) DBI::dbGetQuery(con, sql)
  qi <- function(x) paste0('"', gsub('"', '""', x), '"')          # quoted column name
  check_cols(q("SELECT * FROM raw_data LIMIT 0"))
  miss_sql <- vapply(STEP_COLS, function(f) paste0("(", paste(qi(f), "IS NULL", collapse = " OR "), ")"), "")
  n_read <- q("SELECT COUNT(*) AS n FROM raw_data")$n
  miss_q <- q(paste("SELECT", paste0("COUNT(*) - COUNT(", qi(FIELDS), ") AS m", seq_along(FIELDS),
                                     collapse = ", "), "FROM raw_data"))
  miss   <- setNames(vapply(seq_along(FIELDS), function(i) as.integer(miss_q[[i]]), integer(1)), FIELDS)
  n_step <- vapply(seq_along(STEP_COLS), function(i) as.integer(q(paste(
    "SELECT COUNT(*) AS n FROM raw_data WHERE",
    paste(c(miss_sql[i], if (i > 1) paste("NOT", miss_sql[seq_len(i - 1)])), collapse = " AND ")))$n),
    integer(1))
  n_both <- if (length(extra))
    q(paste("SELECT COUNT(*) AS n FROM raw_data WHERE", miss_sql[1], "AND", miss_sql[2]))$n else 0
  by_g   <- q(paste("SELECT", qi(grp), "AS g, COUNT(*) AS n FROM raw_data WHERE",
                    paste("NOT", miss_sql, collapse = " AND "), "GROUP BY 1"))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(raw)
  n_read <- nrow(raw)
  miss <- vapply(FIELDS, function(f) sum(is.na(raw[[f]])), integer(1))
  m <- lapply(STEP_COLS, function(f) !complete.cases(raw[, f, drop = FALSE]))
  upto <- Reduce(`|`, m, accumulate = TRUE)                       # missing at this step or before
  n_step <- vapply(seq_along(m), function(i) sum(m[[i]] & !(if (i > 1) upto[[i - 1]] else FALSE)), integer(1))
  n_both <- if (length(extra)) sum(m[[1]] & m[[2]]) else 0
  g <- raw[[grp]][!upto[[length(upto)]]]
  u <- g[!duplicated(g)]
  by_g <- data.frame(g = u, n = vapply(seq_along(u), function(i) sum(g == u[i]), integer(1)))
}
n_read <- as.integer(n_read); n_step <- as.integer(n_step); n_both <- as.integer(n_both)
by_g <- data.frame(g = grp_chr(by_g$g), n = as.integer(by_g$n))
if (!nrow(by_g)) stop("D2F-E2004: ", "No records are left after the exclusions: check MEASURE_COLS, EXTRA_COL and GROUP_COL.")
if (length(GROUP_ORDER)) {
  unl <- setdiff(by_g$g, as.character(GROUP_ORDER))
  if (length(unl)) stop("D2F-E1001: ", "GROUP_ORDER leaves out these values of ", grp, ": ", paste(unl, collapse = ", "))
  by_g <- by_g[order(match(by_g$g, as.character(GROUP_ORDER))), ]
} else {
  num <- suppressWarnings(as.numeric(by_g$g))
  by_g <- by_g[if (!anyNA(num)) order(num) else order(by_g$g, method = "radix"), ]
}
rownames(by_g) <- NULL
and_list <- function(x) if (length(x) < 2) x else
  paste(paste(x[-length(x)], collapse = ", "), "and", x[length(x)])
pl <- function(k, one, many = paste0(one, "s")) paste(k, if (k == 1) one else many)
# the exclusion steps (labels shared by the grey box, the source data and the legend)
steps <- data.frame(box    = paste0("excluded_missing_", c("measurement", extra, grp)),
                    label  = c(paste("Missing", MEASURE_NOUN),
                               if (length(extra)) paste(cap1(lab(extra)), "not recorded"),
                               paste(cap1(lab(grp)), "not recorded")),
                    lacked = c(if (length(meas) > 1) paste("at least one of", and_list(lab(meas))) else lab(meas),
                               if (length(extra)) lab(extra), lab(grp)),
                    n      = n_step)
steps$left <- n_read - c(0L, cumsum(n_step))[seq_along(n_step)]   # records left before each step
n_excl <- sum(steps$n)
n_an <- n_read - n_excl
if (sum(by_g$n) != n_an) stop("D2F-E9002: ", "Group counts do not add up to the records analysed.")
steps <- steps[c(rep(TRUE, nrow(steps) - 1), steps$n[nrow(steps)] > 0), ]   # group step only if used
miss_pos <- miss[miss > 0]
message(sprintf("[%s mode] rows read: %d; missing values per field: %s%s", toupper(MODE), n_read,
                if (length(miss_pos)) paste(names(miss_pos), miss_pos, collapse = ", ") else "none",
                if (length(extra)) sprintf(" (%d rows miss both a measurement and %s)", n_both, extra) else ""))
message(sprintf("[%s mode] excluded: %d (%s); analysed: %d (%s)", toupper(MODE), n_excl,
                paste(steps$n, "missing", c(paste(meas, collapse = "/"), extra, grp)[seq_len(nrow(steps))],
                      collapse = ", then "),
                n_an, paste(by_g$g, by_g$n, sep = " ", collapse = ", ")))

## ---- 5b. Boxes sized to their text (mm) --------------------------------------
ink <- nature_pal[["ink"]]
sig <- tint(nature_pal[["blue"]], 0.78)          # the analysed sample
show_g <- by_g$g
if (demo) show_g[show_g == "Adelie"] <- "Ad\u00e9lie"   # restores the accent the demo data drops
nn <- function(k) paste0("*n* = ", format(k, big.mark = ","))
PAD_H <- 1.8; PAD_V <- 1.2; LEAD <- 1.32
pitch <- function(pt) pt * 25.4 / 72 * LEAD
make_box <- function(lines, pt = NATURE$text_pt, fill = "white", hjust = 0.5) {
  pt <- rep_len(pt, length(lines))
  list(lines = lines, pt = pt, fill = fill, hjust = hjust,
       w = max(text_width_mm(gsub("\\*", "", lines), pt)) + 2 * PAD_H,
       h = sum(pitch(pt)) + 2 * PAD_V)
}
b_read <- make_box(c("Records read", nn(n_read)))
b_excl <- make_box(c(paste0("Excluded (", nn(n_excl), ")"),
                     paste0(steps$label, " (", nn(steps$n), ")")),
                   pt = c(NATURE$text_pt, rep(NATURE$small_pt, nrow(steps))),
                   fill = nature_pal[["grey_pale"]], hjust = 0)
b_an   <- make_box(c("Analysed", nn(n_an)), fill = sig)
b_read$w <- b_an$w <- max(b_read$w, b_an$w)                 # one width for the main column
b_sp   <- lapply(seq_len(nrow(by_g)), function(i) make_box(c(show_g[i], nn(by_g$n[i])), fill = sig))
w_sp   <- max(vapply(b_sp, `[[`, numeric(1), "w"))          # one width for the species row
for (i in seq_along(b_sp)) b_sp[[i]]$w <- w_sp

## ---- 5c. Layout from the canvas width (centred composition) ------------------
W <- NATURE$width_mm[["single"]]; M <- 1.2   # width, outer margin
SIDE <- 5                             # trunk to the exclusion box
CLR  <- 2.4                           # exclusion box to the boxes above and below
DROP <- 2.6; ARR <- 3.4; SP_GAP <- 3  # branch: drop to the bar, bar to the boxes
k <- length(b_sp)
row_w <- k * w_sp + (k - 1) * SP_GAP
ext_l <- max(row_w / 2, b_read$w / 2, b_an$w / 2)
ext_r <- max(row_w / 2, b_read$w / 2, b_an$w / 2, SIDE + b_excl$w)
if (ext_l + ext_r > W - 2 * M) W <- NATURE$width_mm[["double"]]   # many groups: double column
if (ext_l + ext_r > W - 2 * M) stop("D2F-E4003: ", "The flow chart is wider than ", W, " mm: shorten the labels.")
x0 <- W / 2 + (ext_l - ext_r) / 2     # trunk: equal margins left and right
# vertical positions measured down from the top, then flipped
t_read <- 0
t_an   <- t_read + b_read$h + b_excl$h + 2 * CLR
t_bar  <- t_an + b_an$h + DROP
t_sp   <- t_bar + ARR
total  <- t_sp + max(vapply(b_sp, `[[`, numeric(1), "h"))
H <- ceiling(total + 2 * M)
top <- (H + total) / 2                # equal margins top and bottom
yc <- function(t, h) top - t - h / 2  # centre y of a box whose top is t below `top`
b_read$x <- x0;                      b_read$y <- yc(t_read, b_read$h)
b_an$x   <- x0;                      b_an$y   <- yc(t_an, b_an$h)
b_excl$x <- x0 + SIDE + b_excl$w / 2; b_excl$y <- (b_read$y - b_read$h / 2 + b_an$y + b_an$h / 2) / 2
xs <- x0 + (seq_len(k) - (k + 1) / 2) * (w_sp + SP_GAP)
for (i in seq_len(k)) { b_sp[[i]]$x <- xs[i]; b_sp[[i]]$y <- yc(t_sp, b_sp[[i]]$h) }
y_bar <- top - t_bar

## ---- 5d. Draw: lines, then boxes, then text -----------------------------------
LW <- pt_line(0.5); HEAD <- 1.3
seg <- function(x, y, xend, yend, lineend = "butt")
  annotate("segment", x = x, y = y, xend = xend, yend = yend, colour = ink, linewidth = LW,
           lineend = lineend)
arrow_to <- function(x, y, xend, yend) {         # straight arrow, tip exactly at (xend, yend)
  ang <- atan2(yend - y, xend - x); hd <- arrow_head(xend, yend, ang * 180 / pi, len = HEAD)
  list(seg(x, y, xend - HEAD * cos(ang), yend - HEAD * sin(ang)),
       annotate("polygon", x = hd$x, y = hd$y, fill = ink, colour = NA))
}
draw_box <- function(b) {
  p <- round_boxes(b$x, b$y, b$w, b$h)
  tops <- b$y + b$h / 2 - PAD_V - cumsum(pitch(b$pt)) + pitch(b$pt) / 2
  tx <- if (b$hjust == 0) b$x - b$w / 2 + PAD_H else b$x
  c(list(annotate("polygon", x = p$x, y = p$y, fill = b$fill, colour = ink, linewidth = LW)),
    lapply(seq_along(b$lines), function(j)
      mm_rich(tx, tops[j], b$lines[j], pt = b$pt[j], hjust = b$hjust)))
}
bottom <- function(b) b$y - b$h / 2
fig <- nature_canvas(W, H) +
  arrow_to(x0, bottom(b_read), x0, b_an$y + b_an$h / 2) +          # trunk
  arrow_to(x0, b_excl$y, b_excl$x - b_excl$w / 2, b_excl$y) +       # to the exclusions
  seg(x0, bottom(b_an), x0, y_bar) +                                # branch to species
  seg(min(xs), y_bar, max(xs), y_bar, lineend = "square") +      # square ends fill the corners
  lapply(seq_len(k), function(i) arrow_to(xs[i], y_bar, xs[i], b_sp[[i]]$y + b_sp[[i]]$h / 2)) +
  lapply(c(list(b_read, b_excl, b_an), b_sp), draw_box)

## ---- 5e. Check, save, source data, legend -----------------------------------
name <- paste0("fig_exclusion_flowchart_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
# boxes and the flow between them (parent = the box an arrow comes from)
src <- data.frame(
  box    = c("records_read", "excluded", steps$box, "analysed", paste0(grp, "_", by_g$g)),
  parent = c(NA, "records_read", rep("excluded", nrow(steps)), "records_read",
             rep("analysed", nrow(by_g))),
  label  = c("Records read", "Excluded", steps$label, "Analysed", show_g),
  n      = c(n_read, n_excl, steps$n, n_an, by_g$n))
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
# missing values field by field, the overlap, and the records missing any field
src_miss <- data.frame(
  field     = c(FIELDS, if (length(extra)) paste0("measurement_and_", extra), "any_field"),
  missing   = c(lab(FIELDS), if (length(extra)) paste(MEASURE_NOUN, "and", lab(extra)),
                "any of these fields (records excluded)"),
  n_missing = c(unname(miss), if (length(extra)) n_both, n_excl),
  n_records = n_read)
write_source(src_miss, file.path("nature_figures", paste0(name, "_source_data_missing.csv")))
pct_n <- round(100 * by_g$n / n_an)
pct <- sprintf("%.0f%%", pct_n)
if (length(pct) > 1) pct[1] <- paste(pct[1], "of those analysed")
step_txt <- paste0(steps$n, ifelse(seq_len(nrow(steps)) == 1, "",
                                   paste0(" of the remaining ", steps$left)), " lacked ", steps$lacked)
legend_txt <- paste0("Fig. | Flow of records into the analysis. Of ", pl(n_read, "record"), " read, ",
  n_excl, if (n_excl == 1) " was" else " were",
  " excluded for missing values, in the order listed so that each is counted once: ",
  paste(step_txt, collapse = "; then "),
  ". Missing values per field: ", paste(lab(FIELDS), miss, collapse = ", "),
  if (length(extra) && n_both > 0) paste0(" (", pl(n_both, "record"), " lacked both ", MEASURE_NOUN,
                                          " and ", lab(extra), ")"), ". ",
  pl(n_an, "record"), " (", sprintf("%.1f%%", 100 * n_an / n_read), " of those read) ",
  if (n_an == 1) "was" else "were", " analysed, by ", lab(grp), ": ",
  if (nrow(by_g) > 1) paste(sprintf("%s %d (%s)", show_g, by_g$n, pct), collapse = ", ") else
    paste(show_g, by_g$n),
  if (nrow(by_g) > 1 && sum(pct_n) != 100) " (percentages do not sum to 100 because of rounding)", ". ",
  "Blue boxes, the records analysed; grey box, the records excluded; n, number of records. ",
  if (demo) "Data: R dataset penguins (Gorman, Williams and Fraser, PLoS ONE 9, e90081; 2014)."
  else paste0("Data: ", if (length(DATA_NOTE)) DATA_NOTE else basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
