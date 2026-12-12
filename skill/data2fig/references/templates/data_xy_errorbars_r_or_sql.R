## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Both modes produce the same source data and the same figure.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's penguins data, R 4.5 or later)
## Your CSV: one row per individual, with these four columns. Rows missing any of them are
## excluded and counted per column.
GROUP_COL <- "species"   # group (colour): text or whole numbers, 1 to 7 groups
PAIR_COL  <- "sex"       # the two levels compared within each group (open vs filled symbols)
PAIR_LEVELS <- c("female", "male")  # its two values (any letter case): first = open symbols,
                         # second = filled; differences are second minus first
X_COL     <- "bill_len"  # x variable: numbers, in the unit named in X_LABEL
Y_COL     <- "bill_dep"  # y variable: numbers, in the unit named in Y_LABEL
GROUP_ORDER <- NULL      # order of the groups in the key and colours, e.g. c("None", "Some", "Freq");
                         # NULL = sorted
## Wording on the axes and in the legend (NULL = the demo wording, or neutral words for your CSV)
X_LABEL    <- NULL   # x-axis title, unit in parentheses, e.g. "Height (cm)"; NULL = column name
Y_LABEL    <- NULL   # y-axis title, unit in parentheses, e.g. "Hand span (cm)"; NULL = column name
GROUP_NOUN <- NULL   # what one group is, singular, e.g. "exercise level"; NULL = "group"
ROW_NOUN   <- NULL   # what one row is, plural, e.g. "students"; NULL = "individuals"
UNIT_COL   <- NULL   # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent
## =========================================================================
##  5. The figure: y against x, mean +/- s.d. on both axes for every group
##     (colour) and each of two levels (open and filled symbols), with the
##     individuals behind.                                        (89 x 72 mm)
##     Demo message: the penguin species differ in bill shape, and within
##     every species males have longer, deeper bills than females.
## =========================================================================
stopifnot(MODE %in% c("sql", "r"), length(PAIR_LEVELS) == 2)
demo <- is.null(DATA_FILE)
if (demo) {
  if (!exists("penguins", where = asNamespace("datasets")))
    stop("D2F-E6002: ", "datasets::penguins needs R 4.5 or later; set DATA_FILE to a CSV instead.")
  input <- as.data.frame(datasets::penguins)[, c("species", "sex", "bill_len", "bill_dep")]
  input$species <- as.character(input$species); input$sex <- as.character(input$sex)
  GROUP_COL <- "species"; PAIR_COL <- "sex"; X_COL <- "bill_len"; Y_COL <- "bill_dep"
  PAIR_LEVELS <- c("female", "male")
  message("Using the built-in demo data: datasets::penguins")
} else message("Reading data from ", normalizePath(DATA_FILE))
DATA_FILE <- unit_guard(c(GROUP_COL, PAIR_COL), c(X_COL, Y_COL))   # several rows per unit: n = units
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
low1 <- function(s) ifelse(grepl("^[A-Z][a-z]", s), paste0(tolower(substring(s, 1, 1)), substring(s, 2)), s)
unit_of <- function(s) if (grepl("\\(([^()]*)\\)\\s*$", s)) sub("^.*\\(([^()]*)\\)\\s*$", "\\1", s) else ""
name_of <- function(s) sub("\\s*\\([^()]*\\)\\s*$", "", s)
if (is.null(X_LABEL))    X_LABEL    <- if (demo) "Bill length (mm)" else cap1(X_COL)
if (is.null(Y_LABEL))    Y_LABEL    <- if (demo) "Bill depth (mm)" else cap1(Y_COL)
if (is.null(GROUP_NOUN)) GROUP_NOUN <- if (demo) "species" else "group"
if (is.null(ROW_NOUN))   ROW_NOUN   <- if (demo) "birds" else "individuals"
LEV <- tolower(PAIR_LEVELS); LEV_SHOW <- cap1(PAIR_LEVELS)       # open, then filled symbols
FIELDS <- c(grp = GROUP_COL, pair = PAIR_COL, x = X_COL, y = Y_COL)
check_cols <- function(have) {
  miss <- setdiff(FIELDS, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set GROUP_COL, PAIR_COL, X_COL and Y_COL at the top.")
}
check_num <- function(ok) if (!all(ok))
  stop("D2F-E2002: ", "X_COL (", X_COL, ") and Y_COL (", Y_COL, ") must hold numbers only; text was found in ",
       paste(c(X_COL, Y_COL)[!ok], collapse = " and "), ".")

## ---- 5a. Read, clean and summarise (the only part that differs by MODE) ----
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT %s AS grp, %s AS pair, %s AS x, %s AS y FROM raw_data",
                              qi(GROUP_COL), qi(PAIR_COL), qi(X_COL), qi(Y_COL)))
  typ <- DBI::dbGetQuery(con, "SELECT x, y FROM obs LIMIT 0")
  check_num(c(is.numeric(typ$x), is.numeric(typ$y)))
  cnt <- unlist(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n, COUNT(*) - COUNT(grp) AS grp,
    COUNT(*) - COUNT(pair) AS pair, COUNT(*) - COUNT(x) AS x, COUNT(*) - COUNT(y) AS y FROM obs"))
  n_in <- cnt[["n"]]; miss <- cnt[names(FIELDS)]
  DBI::dbExecute(con, "CREATE VIEW clean AS
    SELECT CAST(grp AS VARCHAR) AS grp, LOWER(CAST(pair AS VARCHAR)) AS pair,
           CAST(x AS DOUBLE) AS x, CAST(y AS DOUBLE) AS y
    FROM obs WHERE grp IS NOT NULL AND pair IS NOT NULL AND x IS NOT NULL AND y IS NOT NULL")
  pts <- DBI::dbGetQuery(con, "SELECT * FROM clean ORDER BY grp, pair, x, y")
  summ <- DBI::dbGetQuery(con, "SELECT grp, pair, COUNT(*) AS n,
    AVG(x) AS x_mean, STDDEV_SAMP(x) AS x_sd, AVG(y) AS y_mean, STDDEV_SAMP(y) AS y_sd
    FROM clean GROUP BY grp, pair ORDER BY grp, pair")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  obs <- data.frame(grp = raw[[GROUP_COL]], pair = raw[[PAIR_COL]], x = raw[[X_COL]], y = raw[[Y_COL]])
  check_num(c(is.numeric(obs$x), is.numeric(obs$y)))
  n_in <- nrow(obs)
  miss <- vapply(names(FIELDS), function(f) sum(is.na(obs[[f]])), numeric(1))
  k <- complete.cases(obs)
  pts <- data.frame(grp = as.character(obs$grp[k]), pair = tolower(as.character(obs$pair[k])),
                    x = as.numeric(obs$x[k]), y = as.numeric(obs$y[k]))
  pts <- pts[order(pts$grp, pts$pair, pts$x, pts$y, method = "radix"), ]
  g <- split(pts, list(pts$grp, pts$pair), drop = TRUE)
  summ <- do.call(rbind, lapply(g, function(v) data.frame(
    grp = v$grp[1], pair = v$pair[1], n = nrow(v),
    x_mean = mean(v$x), x_sd = sd(v$x), y_mean = mean(v$y), y_sd = sd(v$y))))
  summ <- summ[order(summ$grp, summ$pair, method = "radix"), ]
}
rownames(pts) <- NULL; rownames(summ) <- NULL; summ$n <- as.integer(summ$n)
# DuckDB and R add up in different orders, so means and s.d. can differ in the 16th digit;
# 10 significant digits make the two modes agree to the byte (far below any drawn size).
STAT <- c("x_mean", "x_sd", "y_mean", "y_sd")
summ[STAT] <- lapply(summ[STAT], signif, digits = 10)
n_out <- n_in - nrow(pts)
miss_txt <- paste(sprintf("%s %s %d", FIELDS[miss > 0], ifelse(seq_len(sum(miss > 0)) == 1, "missing in", "in"),
                          as.integer(miss[miss > 0])), collapse = ", ")
message(sprintf("[%s mode] rows read: %d, used: %d, excluded for missing values: %d%s",
                toupper(MODE), n_in, nrow(pts), n_out, if (n_out > 0) paste0(" (", miss_txt, ")") else ""))
if (!all(pts$pair %in% LEV))
  stop("D2F-E2001: ", "Column ", PAIR_COL, " must hold ", PAIR_LEVELS[1], " or ", PAIR_LEVELS[2], " (any letter case; set ",
       "PAIR_LEVELS at the top); found: ", paste(head(setdiff(unique(pts$pair), LEV), 5), collapse = ", "))

## ---- 5b. Differences between the two levels (identical in both modes) ------
sp <- sort(unique(pts$grp), method = "radix")
if (!is.null(GROUP_ORDER)) {
  if (!all(sp %in% GROUP_ORDER))
    stop("D2F-E1001: ", "GROUP_ORDER must list every group; missing: ", paste(setdiff(sp, GROUP_ORDER), collapse = ", "))
  sp <- as.character(GROUP_ORDER)[as.character(GROUP_ORDER) %in% sp]
}
if (length(sp) > 7) stop("D2F-E4003: ", "At most 7 groups can be told apart by colour; found ", length(sp), " in ", GROUP_COL, ".")
cell_n <- vapply(sp, function(s) vapply(LEV, function(l) sum(pts$grp == s & pts$pair == l), numeric(1)),
                 numeric(2))
if (any(cell_n < 2))
  stop("D2F-E3001: ", "Every group needs at least 2 complete rows of each level to show a mean and s.d.; too few in: ",
       paste(sprintf("%s %s (%d)", rep(sp, each = 2), LEV, as.integer(cell_n))[cell_n < 2], collapse = ", "))
TRAIT <- c(x = low1(name_of(X_LABEL)), y = low1(name_of(Y_LABEL)))
UNIT <- c(x = unit_of(X_LABEL), y = unit_of(Y_LABEL))
tests <- do.call(rbind, lapply(sp, function(s) do.call(rbind, lapply(c("x", "y"), function(v) {
  a <- pts[[v]][pts$grp == s & pts$pair == LEV[1]]; b <- pts[[v]][pts$grp == s & pts$pair == LEV[2]]
  tt <- stats::t.test(b, a)                                # Welch, two-sided: second minus first level
  data.frame(group = s, variable = v, diff = mean(b) - mean(a), ci_lo = tt$conf.int[1], ci_hi = tt$conf.int[2],
             t = unname(tt$statistic), df = unname(tt$parameter), p = tt$p.value)
}))))
tests$p_holm <- p_family(tests$p, "holm", "Welch t tests (one per group and variable)")   # kit section 12
for (v in c("x", "y")) check_assumptions(resid = pts[[v]] - stats::ave(pts[[v]], pts$grp, pts$pair), welch = TRUE,
                                         what = paste0(TRAIT[[v]], " within each group and level"))

## ---- 5c. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]
show <- setNames(sp, sp); if (demo) show[show == "Adelie"] <- "Ad\u00e9lie"
cols <- setNames(nature_series[seq_along(sp)], sp)
# light colours (orange, sky, yellow, purple) get a darker shade of themselves for outlines and bars
shade <- function(col, amount = 0.3) grDevices::rgb(t(grDevices::col2rgb(col) / 255 * (1 - amount)))
lum <- function(col) colSums(grDevices::col2rgb(col) / 255 * c(0.2126, 0.7152, 0.0722))
edge <- setNames(ifelse(lum(cols) > 0.55, shade(cols), cols), sp)
SIZE_PT <- 0.9; SIZE_MEAN <- 1.8; OUT_PT <- 0.3; OUT_MEAN <- 0.5   # sizes (mm) and outlines (pt)
# individuals: open circles (first level) or filled at 50 % opacity (second level), thin outline
pts$col <- edge[pts$grp]; pts$shape <- ifelse(pts$pair == LEV[2], 21, 1)
pts$fill <- ifelse(pts$pair == LEV[2], grDevices::adjustcolor(cols[pts$grp], alpha.f = 0.5), NA)
summ$col <- edge[summ$grp]
lo <- summ[summ$pair == LEV[1], ]; hi <- summ[summ$pair == LEV[2], ]
ax_x <- nice_axis(c(pts$x, summ$x_mean - summ$x_sd, summ$x_mean + summ$x_sd))
ax_y <- nice_axis(c(pts$y, summ$y_mean - summ$y_sd, summ$y_mean + summ$y_sd))
base <- ggplot() +
  scale_x_continuous(breaks = ax_x$breaks, limits = ax_x$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
  scale_colour_identity() + scale_fill_identity() + scale_shape_identity() +
  labs(x = X_LABEL, y = Y_LABEL) +
  theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
W <- 89; H <- 72
ps <- panel_size_mm(base, W, H)
ux <- diff(ax_x$limits) / ps$width_mm; uy <- diff(ax_y$limits) / ps$height_mm   # data units per mm
cap <- 1.0                                                                   # error-bar cap, mm

## Key: a title row, a header row, then one row per group and one column per level, with
## n beside each symbol. Its size is measured in mm; it goes into the panel corner with the
## fewest marks under it.
kp <- NATURE$small_pt; rh <- 2.8; sym <- 1.2; gap <- 0.8; pad <- 1.5; cgap <- c(1.5, 2.5)
name_w <- max(text_width_mm(unname(show), kp))
n_w <- max(text_width_mm(as.character(summ$n), kp))
hdr_w <- text_width_mm(LEV_SHOW, kp)
cont_w <- 2 * sym + gap + n_w                                    # symbol, gap, count
off <- name_w + cgap[1] + max(hdr_w[1], cont_w) / 2              # column centres from the key's left (mm)
off <- c(off, off + max(sum(hdr_w) / 2, cont_w) + cgap[2])
key_w <- max(off[2] + max(hdr_w[2], cont_w) / 2, text_width_mm("n per group", kp) + 1)
key_h <- rh * (length(sp) + 2)
corners <- list(c(0, 0), c(0, 1), c(1, 1), c(1, 0))                         # (right?, top?)
hits <- vapply(corners, function(cn) {
  x0 <- if (cn[1] == 0) ax_x$limits[1] + pad * ux else ax_x$limits[2] - (pad + key_w) * ux
  y0 <- if (cn[2] == 0) ax_y$limits[1] + pad * uy else ax_y$limits[2] - (pad + key_h) * uy
  x1 <- x0 + key_w * ux; y1 <- y0 + key_h * uy; mx <- ux; my <- uy        # 1 mm clearance
  inb <- function(x, y) x >= x0 - mx & x <= x1 + mx & y >= y0 - my & y <= y1 + my
  hb <- summ$y_mean >= y0 - my & summ$y_mean <= y1 + my &
    summ$x_mean + summ$x_sd >= x0 - mx & summ$x_mean - summ$x_sd <= x1 + mx
  vb <- summ$x_mean >= x0 - mx & summ$x_mean <= x1 + mx &
    summ$y_mean + summ$y_sd >= y0 - my & summ$y_mean - summ$y_sd <= y1 + my
  sum(inb(pts$x, pts$y)) + sum(hb) + sum(vb)
}, numeric(1))
cn <- corners[[which.min(hits)]]
kx0 <- if (cn[1] == 0) ax_x$limits[1] + pad * ux else ax_x$limits[2] - (pad + key_w) * ux
ky1 <- if (cn[2] == 0) ax_y$limits[1] + (pad + key_h) * uy else ax_y$limits[2] - pad * uy
row_y <- ky1 - (seq_len(length(sp) + 2) - 0.5) * rh * uy             # title, header, then groups
col_x <- kx0 + off * ux                                                     # centre of each level column
sym_x <- col_x + (sym - cont_w / 2) * ux; n_x <- sym_x + (sym + gap) * ux
key <- list(
  annotate("text", x = kx0, y = row_y[1], label = 'italic(n)*" per group"', parse = TRUE, hjust = 0,
           size = pt_text(kp), family = FONT, colour = ink),
  annotate("text", x = col_x, y = row_y[2], label = LEV_SHOW, size = pt_text(kp),
           family = FONT, colour = ink),
  annotate("text", x = kx0, y = row_y[-(1:2)], label = unname(show[sp]), hjust = 0, size = pt_text(kp),
           family = FONT, colour = ink),
  annotate("point", x = sym_x[1], y = row_y[-(1:2)], shape = 21, size = SIZE_MEAN, fill = "white",
           colour = edge[sp], stroke = pt_stroke(OUT_MEAN)),
  annotate("point", x = sym_x[2], y = row_y[-(1:2)], shape = 21, size = SIZE_MEAN, fill = cols[sp],
           colour = ink, stroke = pt_stroke(OUT_MEAN)),
  annotate("text", x = rep(n_x, each = length(sp)), y = rep(row_y[-(1:2)], 2), hjust = 0, size = pt_text(kp),
           family = FONT, colour = ink,
           label = c(lo$n[match(sp, lo$grp)], hi$n[match(sp, hi$grp)])))

fig <- base +
  geom_point(data = pts, aes(x, y, colour = col, fill = fill, shape = shape), size = SIZE_PT,
             stroke = pt_stroke(OUT_PT)) +
  geom_errorbar(data = summ, aes(x = x_mean, ymin = y_mean - y_sd, ymax = y_mean + y_sd,
                                 colour = col), width = cap * ux, linewidth = pt_line(0.5)) +
  geom_errorbar(data = summ, aes(y = y_mean, xmin = x_mean - x_sd, xmax = x_mean + x_sd,
                                 colour = col), width = cap * uy, orientation = "y", linewidth = pt_line(0.5)) +
  geom_point(data = lo, aes(x_mean, y_mean, colour = col), shape = 21, fill = "white",
             size = SIZE_MEAN, stroke = pt_stroke(OUT_MEAN)) +
  geom_point(data = hi, aes(x_mean, y_mean), fill = cols[hi$grp], shape = 21, colour = ink,
             size = SIZE_MEAN, stroke = pt_stroke(OUT_MEAN)) +
  key

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_xy_errorbars_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
src <- function(part) file.path("nature_figures", paste0(name, "_source_data", part, ".csv"))
out <- setNames(pts[, c("grp", "pair", "x", "y")], FIELDS)              # every individual drawn
write_source(out, src(""))
out <- summ[, c("grp", "pair", "n", STAT)]
names(out) <- c(GROUP_COL, PAIR_COL, "n", paste0(rep(c(X_COL, Y_COL), each = 2), c("_mean", "_sd")))
write_source(out, src("_summary"))                                       # means and s.d. drawn
out <- tests; out$variable <- FIELDS[out$variable]; names(out)[1] <- GROUP_COL
write_source(out, src("_tests"))
pm <- "\u00b1"; minus <- "\u2212"; en <- "\u2013"
dec <- max(0, min(4, 2 - floor(log10(stats::median(c(summ$x_sd, summ$y_sd))))))   # decimals for differences
num <- function(x) sub("-", minus, formatC(x, format = "f", digits = dec), fixed = TRUE)
signed <- function(x) paste0(ifelse(x >= 0, "+", ""), num(x))
u_sp <- function(u) if (nzchar(u)) paste0(" ", u) else ""
n_txt <- paste(sprintf("%s %d and %d", unname(show[sp]), lo$n[match(sp, lo$grp)], hi$n[match(sp, hi$grp)]),
               collapse = "; ")
test_txt <- paste(vapply(sp, function(s) {
  r <- tests[tests$group == s, ]
  paste0(show[[s]], " ", paste(sprintf("%s %s%s (95%% CI %s%s%s, P = %s)", TRAIT[r$variable], signed(r$diff),
                                       vapply(UNIT[r$variable], u_sp, ""), num(r$ci_lo), en, num(r$ci_hi),
                                       fmt_p(r$p_holm)), collapse = ", "))
}, character(1)), collapse = "; ")
all_sig <- all(tests$p_holm < 0.05)
up <- all_sig && all(tests$diff > 0); down <- all_sig && all(tests$diff < 0)
title <- if (demo) {
  if (up) "Within every penguin species, males have longer and deeper bills than females." else
    "Bill length and depth of penguins by species and sex."
} else if (up || down) {
  sprintf("In every %s, mean %s and %s are %s for %s than for %s %s.", GROUP_NOUN, TRAIT[["x"]], TRAIT[["y"]],
          if (up) "higher" else "lower", LEV[2], LEV[1], ROW_NOUN)
} else sprintf("%s against %s, by %s and %s.", cap1(TRAIT[["y"]]), TRAIT[["x"]], GROUP_NOUN, low1(PAIR_COL))
n_dup <- sum(duplicated(pts[, c("grp", "pair", "x", "y")]))
excl_txt <- if (n_out == 0) "No rows were excluded. " else
  paste0(n_out, " of ", n_in, " rows were excluded for missing values (", miss_txt,
         if (sum(miss) > n_out) "; some rows miss more than one" else "", "). ")
legend_txt <- paste0("Fig. | ", title, " ",
  cap1(TRAIT[["y"]]), " against ", TRAIT[["x"]], ". Large symbols, means of each ", GROUP_NOUN, " (colour) and ",
  low1(PAIR_COL), " (open, ", LEV[1], "; filled, ", LEV[2], "); bars, ", pm, "1 s.d. along each axis; small symbols, ",
  "individual ", ROW_NOUN, " (same colours; open, ", LEV[1], "; filled at 50% opacity, ", LEV[2], ")",
  if (n_dup > 0) sprintf(", of which %d coincide exactly with another of the same %s and %s", n_dup, GROUP_NOUN,
                         low1(PAIR_COL)), ". ",
  "n per group (", LEV[1], " and ", LEV[2], "): ", n_txt, " (", nrow(pts), " ", ROW_NOUN, "; also shown in the key). ",
  cap1(LEV[2]), " minus ", LEV[1], " difference in means with its 95% confidence interval, two-sided Welch ",
  "t-tests, Holm-adjusted over ", nrow(tests), " tests: ", test_txt, ". ", excl_txt,
  if (demo) "Data: R dataset penguins (Gorman, Williams and Fraser, PLoS ONE 9, e90081; 2014)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
