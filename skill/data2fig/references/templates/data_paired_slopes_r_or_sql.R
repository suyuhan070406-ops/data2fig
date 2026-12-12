## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's sleep data)
## Your CSV: long format, one row per subject and condition (every subject measured under
## both conditions; a subject seen under one condition only is left out and counted)
ID_COL     <- "ID"     # subject identifier: text or whole numbers
COND_COL   <- "group"  # condition of the row: exactly two different values (e.g. 1/2, pre/post)
VALUE_COL  <- "extra"  # the measured value: numbers, in the unit named in VALUE_LABEL
COND_ORDER <- NULL     # the two conditions left to right, as coded, e.g. c("pre", "post");
                       # NULL = order of first appearance in the CSV
## Wording on the axes and in the legend (NULL = the demo wording, or names from your CSV)
COND_LABELS  <- NULL   # names under the two columns, e.g. c("Before", "After"); NULL = the codes
COND_TITLE   <- NULL   # x-axis title, e.g. "Year"; NULL = none
VALUE_LABEL  <- NULL   # y-axis title with its unit, e.g. "Systolic pressure (mmHg)"
SUBJECT_NOUN <- NULL   # what one ID is, plural, e.g. "patients"
REF_LINE     <- NULL   # y value of a grey reference line (e.g. 0 = no change); NULL = none


## =========================================================================
##  5. The figure: one value per subject under each of two conditions, joined
##     by a line per subject; mean and 95 % CI beside each column; paired
##     t-test in the legend. Demo message: drug 2 adds more sleep than drug 1
##     in nine of ten patients (one tie).                        (89 x 60 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("beeswarm", quietly = TRUE))
  install.packages("beeswarm", repos = cran_repos())
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(ID = as.character(datasets::sleep$ID), group = as.character(datasets::sleep$group),
                      extra = datasets::sleep$extra)
  ID_COL <- "ID"; COND_COL <- "group"; VALUE_COL <- "extra"
  message("Using the built-in demo data: datasets::sleep")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(VALUE_LABEL))  VALUE_LABEL  <- if (demo) "Extra sleep (h)" else cap1(VALUE_COL)
if (is.null(SUBJECT_NOUN)) SUBJECT_NOUN <- if (demo) "patients" else "subjects"
if (is.null(REF_LINE) && demo) REF_LINE <- 0          # demo: extra sleep relative to control
UNIT <- if (grepl("\\([^()]*\\)\\s*$", VALUE_LABEL)) sub("^.*\\(([^()]*)\\)\\s*$", "\\1", VALUE_LABEL) else ""
VALUE_NAME <- sub("\\s*\\([^()]*\\)\\s*$", "", VALUE_LABEL)      # the label without its unit
check_cols <- function(have) {
  miss <- setdiff(c(ID_COL, COND_COL, VALUE_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set ID_COL, COND_COL and VALUE_COL at the top.")
}
need_numeric <- function(ok) if (!ok)
  stop("D2F-E2002: ", "Column '", VALUE_COL, "' must hold numbers (VALUE_COL); it holds text.")
pick_conds <- function(first) {                       # the two conditions, left to right
  if (!is.null(COND_ORDER)) {
    co <- as.character(COND_ORDER)
    if (length(co) != 2 || co[1] == co[2]) stop("D2F-E1001: ", "COND_ORDER must name two different conditions.")
    if (length(setdiff(co, first))) stop("D2F-E1001: ", "COND_ORDER names condition(s) not found in column '", COND_COL, "': ",
      paste(setdiff(co, first), collapse = ", "), ". The column holds: ", paste(head(first, 10), collapse = ", "))
    return(co)
  }
  if (length(first) != 2) stop("D2F-E2001: ", "Column '", COND_COL, "' must hold exactly two conditions; it holds ",
    length(first), ": ", paste(head(first, 10), collapse = ", "),
    if (length(first) > 2) ". Set COND_ORDER to the two to compare." else ".")
  first
}

## ---- 5a. Read, count missing values and pair (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  qs <- function(s) as.character(DBI::dbQuoteString(con, s))
  DBI::dbExecute(con, sprintf("CREATE TABLE obs AS SELECT CAST(%s AS VARCHAR) AS id, CAST(%s AS VARCHAR) AS cond,
    %s AS val FROM raw_data", qi(ID_COL), qi(COND_COL), qi(VALUE_COL)))   # a table keeps the CSV row order
  need_numeric(is.numeric(DBI::dbGetQuery(con, "SELECT val FROM obs LIMIT 0")$val))
  cnt <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(id) AS na_id,
    COUNT(*) - COUNT(cond) AS na_cond, COUNT(*) - COUNT(val) AS na_val FROM obs")
  conds <- pick_conds(DBI::dbGetQuery(con,
    "SELECT cond FROM obs WHERE cond IS NOT NULL GROUP BY cond ORDER BY MIN(rowid)")$cond)
  DBI::dbExecute(con, sprintf("CREATE VIEW used AS SELECT id, cond, CAST(val AS DOUBLE) AS val FROM obs
    WHERE id IS NOT NULL AND val IS NOT NULL AND cond IN (%s, %s)", qs(conds[1]), qs(conds[2])))
  dup <- DBI::dbGetQuery(con, "SELECT id, cond FROM used GROUP BY id, cond HAVING COUNT(*) > 1 ORDER BY id, cond")
  n_ids <- DBI::dbGetQuery(con, "SELECT COUNT(DISTINCT id) AS n FROM used")$n
  w <- DBI::dbGetQuery(con, sprintf("
    SELECT a.id, a.val AS v1, b.val AS v2 FROM used a JOIN used b ON a.id = b.id
    WHERE a.cond = %s AND b.cond = %s
    ORDER BY TRY_CAST(a.id AS DOUBLE) NULLS LAST, a.id", qs(conds[1]), qs(conds[2])))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  need_numeric(is.numeric(raw[[VALUE_COL]]) || all(is.na(raw[[VALUE_COL]])))
  obs <- data.frame(id = as.character(raw[[ID_COL]]), cond = as.character(raw[[COND_COL]]),
                    val = as.numeric(raw[[VALUE_COL]]), stringsAsFactors = FALSE)
  cnt <- data.frame(n_in = nrow(obs), na_id = sum(is.na(obs$id)), na_cond = sum(is.na(obs$cond)),
                    na_val = sum(is.na(obs$val)))
  conds <- pick_conds(unique(obs$cond[!is.na(obs$cond)]))
  used <- obs[!is.na(obs$id) & !is.na(obs$val) & obs$cond %in% conds, ]
  dup <- unique(used[duplicated(used[, c("id", "cond")]), c("id", "cond")])
  n_ids <- length(unique(used$id))
  a <- used[used$cond == conds[1], c("id", "val")]; b <- used[used$cond == conds[2], c("id", "val")]
  w <- merge(a, b, by = "id"); names(w) <- c("id", "v1", "v2")
  w <- w[order(suppressWarnings(as.numeric(w$id)), w$id, method = "radix"), ]   # numbers first, then text (C order)
}
rownames(w) <- NULL

## ---- 5b. Check the pairs, summarise and test (identical in both modes) ------
if (nrow(dup)) stop("D2F-E1001: ", "Some ", SUBJECT_NOUN, " have more than one row for a condition (e.g. ID ", dup$id[1],
  ", condition ", dup$cond[1], "). Give one value per subject and condition, e.g. the mean of repeats.")
n <- nrow(w)
message(sprintf(paste0("[%s mode] rows read: %d; missing %s in %d, %s in %d, %s in %d; %d %s seen under ",
                       "one condition only; %d rows excluded in all; complete pairs: %d"),
                toupper(MODE), cnt$n_in, ID_COL, cnt$na_id, COND_COL, cnt$na_cond, VALUE_COL, cnt$na_val,
                n_ids - n, SUBJECT_NOUN, cnt$n_in - 2 * n, n))
if (n < 3) stop("D2F-E3001: ", "At least three complete pairs are needed for the paired t-test; found ", n, ".")
if (is.null(COND_LABELS)) COND_LABELS <- if (demo) c("Drug 1", "Drug 2") else conds
if (length(COND_LABELS) != 2) stop("D2F-E1001: ", "COND_LABELS must give two names, one per condition.")
tt <- t.test(w$v2, w$v1, paired = TRUE)
check_assumptions(resid = (w$v2 - w$v1) - mean(w$v2 - w$v1), what = "the paired differences")   # kit section 12
dif <- w$v2 - w$v1
summ <- data.frame(condition = conds, label = COND_LABELS, n = n, mean = c(mean(w$v1), mean(w$v2)),
                   sd = c(sd(w$v1), sd(w$v2)))
half <- qt(0.975, n - 1) * summ$sd / sqrt(n)
summ$ci_low <- summ$mean - half; summ$ci_high <- summ$mean + half

## ---- 5c. Draw: points swarmed toward the centre, mean and CI outside --------
long <- data.frame(id = rep(w$id, 2), condition = rep(conds, each = n), side = rep(1:2, each = n),
                   value = c(w$v1, w$v2))
yr <- c(long$value, summ$ci_low, summ$ci_high, REF_LINE)
zero <- min(yr) >= 0 && min(yr) <= 0.15 * max(yr)             # values near 0 start the axis at 0
ay <- nice_axis(yr, include_zero = zero)
if (max(ay$breaks) < max(yr) || min(ay$breaks) > min(yr))    # the axis must end at a labelled tick
  ay <- nice_axis(yr, include_zero = zero, max_over = 0.2)
XL <- c(0.72, 2.28)                                           # x range: columns at 1 and 2
out <- grDevices::rgb(t(grDevices::col2rgb(nature_pal[["blue"]]) * 0.6) / 255)   # darker blue outline
draw <- function(p = NULL, size = 1.2, mx = c(0.9, 2.1)) {
  s <- transform(summ, x = mx)
  ggplot() +
    (if (!is.null(REF_LINE)) geom_hline(yintercept = REF_LINE, linewidth = pt_line(0.25),
                                        colour = nature_pal[["grey_mid"]])) +
    (if (!is.null(p)) geom_line(data = p, aes(x, value, group = id), colour = nature_pal[["grey_mid"]],
                                linewidth = pt_line(0.5))) +
    (if (!is.null(p)) geom_point(data = p, aes(x, value), shape = 21, size = size,
                                 fill = nature_pal[["grey_light"]], colour = nature_pal[["grey_dark"]],
                                 stroke = pt_stroke(0.25))) +
    geom_linerange(data = s, aes(x = x, ymin = ci_low, ymax = ci_high), colour = nature_pal[["blue"]],
                   linewidth = pt_line(0.75)) +
    geom_point(data = s, aes(x, mean), shape = 21, size = 1.5, fill = nature_pal[["blue"]], colour = out,
               stroke = pt_stroke(0.25)) +
    scale_x_continuous(breaks = 1:2, labels = COND_LABELS, limits = XL, expand = c(0, 0)) +
    scale_y_continuous(breaks = ay$breaks, limits = ay$limits, expand = c(0, 0),
                       labels = scales::label_number(style_negative = "minus")) +
    coord_cartesian(clip = "off") +                           # points at a limit are drawn whole
    labs(x = COND_TITLE, y = VALUE_LABEL) +
    theme_nature() + theme(plot.margin = margin(1.5, 1.5, 1, 1, "mm"))
}
ps <- panel_size_mm(draw(), 89, 60)
ux <- diff(XL) / ps$width_mm; uy <- diff(ay$limits) / ps$height_mm   # data units per mm
mx <- c(1 - 3.5 * ux, 2 + 3.5 * ux)                           # mean and CI 3.5 mm outside each column
fits <- FALSE
for (size in c(1.2, 1.0, 0.85)) {                             # point size (mm), centres 0.1 mm more apart
  long$x <- NA_real_
  for (i in 1:2) {
    j <- which(long$side == i)
    long$x[j] <- beeswarm::swarmx(rep(i, length(j)), long$value[j], xsize = (size + 0.1) * ux,
                                  ysize = (size + 0.1) * uy, log = "", cex = 1,
                                  side = if (i == 1) 1L else -1L, compact = TRUE)$x
  }
  if (fits <- max(abs(long$x - long$side)) <= 0.35) break     # swarm stays in the inner third
}
if (!fits) stop("D2F-E4003: ", "Too many equal values to show every point side by side at 89 mm; use a 183 mm figure.")
fig <- draw(long, size, mx)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_paired_slopes_", MODE)
nature_check(fig, 89, 60)
save_nature(fig, name, 89, 60)
src <- data.frame(id = long$id, condition = long$condition, value = long$value, x_drawn = long$x)
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(transform(summ, x_drawn = mx), file.path("nature_figures", paste0(name, "_source_data_summary.csv")))
write_source(data.frame(test = "paired t-test, two-sided", comparison = paste(conds[2], "minus", conds[1]),
                        n_pairs = n, mean_difference = unname(tt$estimate), ci_low = tt$conf.int[1],
                        ci_high = tt$conf.int[2], t = unname(tt$statistic), df = unname(tt$parameter),
                        p = tt$p.value, n_higher = sum(dif > 0), n_lower = sum(dif < 0), n_equal = sum(dif == 0)),
             file.path("nature_figures", paste0(name, "_source_data_test.csv")))
en <- "\u2013"
u <- if (nzchar(UNIT)) paste0(" ", UNIT) else ""
dp <- max(0, 2 - floor(log10(max(abs(c(tt$estimate, tt$conf.int)), 1e-12))))   # same decimals for estimate and CI
num <- function(v, d = dp) sub("^-", "\u2212", formatC(v, digits = d, format = "f"))
up <- tt$estimate > 0
title <- if (tt$p.value >= 0.05) sprintf("%s for %s and %s in the same %s.", VALUE_NAME, COND_LABELS[1],
                                         COND_LABELS[2], SUBJECT_NOUN) else
  if (demo) sprintf("Drug %d adds more sleep than drug %d in the same patients.", if (up) 2 else 1, if (up) 1 else 2) else
  sprintf("%s is %s for %s than for %s in the same %s.", VALUE_NAME, if (up) "higher" else "lower",
          COND_LABELS[2], COND_LABELS[1], SUBJECT_NOUN)
legend_txt <- paste0("Fig. | ", title, " ",
  sprintf("%s of %d %s under %s and %s. ", VALUE_NAME, n, SUBJECT_NOUN, COND_LABELS[1], COND_LABELS[2]),
  "Grey points, individual ", SUBJECT_NOUN, ", with a line joining each one's two values; points with nearly ",
  "equal values are spread sideways towards the centre, so their horizontal position carries no meaning. ",
  "Blue points and bars outside each column, mean and 95% confidence interval (t distribution, n = ", n, "). ",
  if (!is.null(REF_LINE)) (if (demo) "Grey horizontal line, no extra sleep relative to control. "
                           else sprintf("Grey horizontal line, %s = %s%s. ", tolower(VALUE_NAME), REF_LINE, u)),
  sprintf("%s minus %s: mean difference %s%s (95%% CI %s to %s); higher in %d of %d %s, lower in %d, equal in %d; ",
          cap1(COND_LABELS[2]), COND_LABELS[1], num(tt$estimate), u, num(tt$conf.int[1]), num(tt$conf.int[2]),
          sum(dif > 0), n, SUBJECT_NOUN, sum(dif < 0), sum(dif == 0)),
  sprintf("two-sided paired t-test, t = %s, d.f. = %d, P = %s.", num(tt$statistic, 2), as.integer(tt$parameter),
          fmt_p(tt$p.value)),
  if (cnt$n_in > 2 * n) sprintf(" %d rows were left out (missing values, other conditions or %s seen under one condition only).",
                                cnt$n_in - 2 * n, SUBJECT_NOUN) else "",
  if (demo) paste0(" Data: R dataset sleep (Cushny and Peebles, J. Physiol. 32, 501", en,
                   "510; 1905; analysed by Student, Biometrika 6, 1", en, "25; 1908).")
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
