## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's ChickWeight data)
## Your CSV: one row per individual per time point (long format), with at least these four
## columns. Rows missing any of the four are excluded and counted per column.
ID_COL    <- "Chick"    # individual measured repeatedly: text or whole numbers
GROUP_COL <- "Diet"     # group of each individual: text or whole numbers; 1 to 9 groups
TIME_COL  <- "Time"     # time of the measurement: numbers, in the unit named in TIME_NOUN
Y_COL     <- "weight"   # measured value: numbers, in the unit named in Y_LABEL
REF_GROUP <- NULL       # group drawn as a grey reference line in every other panel;
                        # NULL = the first group in sorted order, "" = no reference line
## Wording on the axes and in the legend (NULL = the demo wording, or your column names)
X_LABEL     <- NULL   # x-axis title, unit in parentheses, e.g. "Age (days)" or "Year"
Y_LABEL     <- NULL   # y-axis title, unit in parentheses, e.g. "Body weight (g)"
GROUP_LABEL <- NULL   # panel title before each group name, e.g. "Diet" gives "Diet 1"; "" = name only
GROUPS_NOUN <- NULL   # the groups, plural, for the legend, e.g. "diets"
IDS_NOUN    <- NULL   # the individuals, plural, e.g. "chicks"
TIME_NOUN   <- NULL   # one time unit, singular, e.g. "day" (the legend writes "day 21", "days 0, 2")
Y_FROM_ZERO <- NULL   # TRUE: y axis starts at 0 (amounts such as weights); FALSE: fitted to the
                      # data (log values, indices); NULL: TRUE when the data lie close to 0

## =========================================================================
##  5. The figure: a time course in small panels, one per group: the group mean
##     with its 95 % confidence band, and the reference group's mean as a grey
##     line in every other panel; a one-way ANOVA at one time point in the legend.
##     Demo message: body weight on day 21 differs between diets (one-way
##     ANOVA in the legend).                      (89 mm wide; height from the rows)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
if (demo) {
  input <- as.data.frame(datasets::ChickWeight)[, c("weight", "Time", "Chick", "Diet")]
  input$Chick <- as.character(input$Chick); input$Diet <- as.character(input$Diet)
  ID_COL <- "Chick"; GROUP_COL <- "Diet"; TIME_COL <- "Time"; Y_COL <- "weight"
  message("Using the built-in demo data: datasets::ChickWeight")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
low1 <- function(s) if (grepl("^[A-Z][a-z]", s)) paste0(tolower(substring(s, 1, 1)), substring(s, 2)) else s
name_of <- function(s) sub("\\s*\\([^()]*\\)\\s*$", "", s)
if (is.null(X_LABEL))     X_LABEL     <- if (demo) "Age (days)" else cap1(TIME_COL)
if (is.null(Y_LABEL))     Y_LABEL     <- if (demo) "Body weight (g)" else cap1(Y_COL)
if (is.null(GROUP_LABEL)) GROUP_LABEL <- if (demo) "Diet" else cap1(GROUP_COL)
if (is.null(GROUPS_NOUN)) GROUPS_NOUN <- if (demo) "diets" else "groups"
if (is.null(IDS_NOUN))    IDS_NOUN    <- if (demo) "chicks" else "individuals"
if (is.null(TIME_NOUN))   TIME_NOUN   <- if (demo) "day" else
  if (grepl("^[A-Za-z]+$", X_LABEL)) tolower(X_LABEL) else "time"   # "Year" gives "year 2007"
check_cols <- function(have) {
  miss <- setdiff(c(ID_COL, GROUP_COL, TIME_COL, Y_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set ID_COL, GROUP_COL, TIME_COL and Y_COL at the top of the script.")
}

## ---- 5a. Read, count missing values, summarise (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT %s AS id, %s AS grp, %s AS t, %s AS y FROM raw_data",
                              qi(ID_COL), qi(GROUP_COL), qi(TIME_COL), qi(Y_COL)))
  typ <- DBI::dbGetQuery(con, "SELECT t, y FROM obs LIMIT 0")
  num_ok <- c(is.numeric(typ$t), is.numeric(typ$y))
  cnt <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(y) AS na_y, COUNT(*) - COUNT(t) AS na_t,
           COUNT(*) - COUNT(grp) AS na_grp, COUNT(*) - COUNT(id) AS na_id FROM obs")
  if (all(num_ok)) {
    DBI::dbExecute(con, "
      CREATE VIEW clean AS
      SELECT CAST(id AS VARCHAR) AS id, CAST(grp AS VARCHAR) AS grp,
             CAST(t AS DOUBLE) AS t, CAST(y AS DOUBLE) AS y
      FROM obs WHERE id IS NOT NULL AND grp IS NOT NULL AND t IS NOT NULL AND y IS NOT NULL")
    pts  <- DBI::dbGetQuery(con, "SELECT id, grp, t, y FROM clean")
    summ <- DBI::dbGetQuery(con, "
      SELECT grp, t, COUNT(*) AS n, COUNT(DISTINCT id) AS n_ids, AVG(y) AS mean, STDDEV_SAMP(y) AS sd
      FROM clean GROUP BY grp, t")
  }
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  isnum <- function(v) is.numeric(v) || all(is.na(v))
  num_ok <- c(isnum(raw[[TIME_COL]]), isnum(raw[[Y_COL]]))
  cnt <- data.frame(n_in = nrow(raw), na_y = sum(is.na(raw[[Y_COL]])), na_t = sum(is.na(raw[[TIME_COL]])),
                    na_grp = sum(is.na(raw[[GROUP_COL]])), na_id = sum(is.na(raw[[ID_COL]])))
  if (all(num_ok)) {
    keep <- !is.na(raw[[ID_COL]]) & !is.na(raw[[GROUP_COL]]) & !is.na(raw[[TIME_COL]]) & !is.na(raw[[Y_COL]])
    pts <- data.frame(id = as.character(raw[[ID_COL]][keep]), grp = as.character(raw[[GROUP_COL]][keep]),
                      t = as.numeric(raw[[TIME_COL]][keep]), y = as.numeric(raw[[Y_COL]][keep]))
    idx <- split(seq_len(nrow(pts)), list(pts$grp, pts$t), drop = TRUE)
    summ <- data.frame(grp = vapply(idx, function(i) pts$grp[i[1]], ""), t = vapply(idx, function(i) pts$t[i[1]], 0),
                       n = lengths(idx), n_ids = vapply(idx, function(i) length(unique(pts$id[i])), 0),
                       mean = vapply(idx, function(i) mean(pts$y[i]), 0), sd = vapply(idx, function(i) sd(pts$y[i]), 0))
  }
}

## ---- 5b. Check the data, confidence intervals, test (identical in both modes)
if (!all(num_ok))
  stop("D2F-E2002: ", "Column(s) ", paste(c(TIME_COL, Y_COL)[!num_ok], collapse = " and "),
       " must hold numbers (set TIME_COL and Y_COL at the top of the script); found text.")
n_in <- cnt$n_in; n_out <- n_in - nrow(pts)
message(sprintf("[%s mode] rows read: %d; missing %s in %d, %s in %d, %s in %d, %s in %d; %d rows excluded (some may miss more than one); %d used",
                toupper(MODE), n_in, Y_COL, cnt$na_y, TIME_COL, cnt$na_t, GROUP_COL, cnt$na_grp, ID_COL, cnt$na_id,
                n_out, nrow(pts)))
if (!nrow(pts)) stop("D2F-E2004: ", "No complete rows: every row misses ", Y_COL, ", ", TIME_COL, ", ", GROUP_COL, " or ", ID_COL, ".")
pts <- pts[order(pts$grp, pts$id, pts$t, method = "radix"), ]      # C-locale order: the same in both modes
summ <- summ[order(summ$grp, summ$t, method = "radix"), ]
rownames(pts) <- NULL; rownames(summ) <- NULL
summ$n <- as.integer(summ$n); summ$n_ids <- as.integer(summ$n_ids)
summ$mean <- signif(summ$mean, 12); summ$sd <- signif(summ$sd, 12)  # SQL and R sum in different orders
if (any(summ$n != summ$n_ids))
  stop("D2F-E3001: ", "Some ", ID_COL, " values have more than one row at the same ", TIME_COL, " (e.g. ", GROUP_COL, " ",
       summ$grp[summ$n != summ$n_ids][1], ", ", TIME_COL, " ", summ$t[summ$n != summ$n_ids][1],
       "). Average replicates first, or give each replicate its own ", ID_COL, ".")
if (length(unique(pts$t)) < 2) stop("D2F-E3001: ", "Only one value of ", TIME_COL, ": a time course needs at least two time points.")
groups <- sort(unique(pts$grp), method = "radix")
if (length(groups) > 9) stop("D2F-E4003: ", length(groups), " groups in column '", GROUP_COL, "': at most 9 panels fit. ",
                             "Combine groups or draw one figure per subset.")
ref <- if (is.null(REF_GROUP)) groups[1] else as.character(REF_GROUP)
if (nzchar(ref) && !ref %in% groups)
  stop("D2F-E1001: ", "REF_GROUP \"", ref, "\" is not a group in column '", GROUP_COL, "'. Groups: ", paste(groups, collapse = ", "), ".")
if (length(groups) == 1) ref <- ""
groups <- c(if (nzchar(ref)) ref, setdiff(groups, ref)); k <- length(groups)   # reference panel first
lab <- setNames(if (nzchar(GROUP_LABEL)) paste(GROUP_LABEL, groups) else groups, groups)
summ$half <- ifelse(summ$n > 1, qt(0.975, pmax(summ$n - 1, 1)) * summ$sd / sqrt(summ$n), NA)
summ$lwr <- summ$mean - summ$half; summ$upr <- summ$mean + summ$half
summ$panel <- factor(lab[summ$grp], levels = unname(lab))
band <- summ[!is.na(summ$half), ]
ref_df <- if (nzchar(ref)) do.call(rbind, lapply(groups[-1], function(g)
  data.frame(t = summ$t[summ$grp == ref], mean = summ$mean[summ$grp == ref], panel = lab[[g]]))) else NULL
if (!is.null(ref_df)) ref_df$panel <- factor(ref_df$panel, levels = unname(lab))

# One-way ANOVA of the measured value across groups at one time point: the time at which the
# most groups have two or more individuals (the latest such time), among those still measured
ut_all <- sort(unique(pts$t))
n_ok <- vapply(ut_all, function(tt) sum(summ$n[summ$t == tt] >= 2), 0)
test <- NULL
if (max(n_ok) >= 2) {
  t_test <- max(ut_all[n_ok == max(n_ok)])
  g_ok <- summ$grp[summ$t == t_test & summ$n >= 2]
  d <- pts[pts$t == t_test & pts$grp %in% g_ok, ]
  a <- stats::anova(stats::lm(y ~ factor(grp), data = d))
  check_assumptions(stats::lm(y ~ factor(grp), data = d), groups = d$grp, values = d$y,
                    what = sprintf("the one-way ANOVA at the last time point (%g)", t_test))   # kit section 12
  if (is.finite(a[1, "Pr(>F)"]))
    test <- data.frame(test = "one-way ANOVA", time = t_test, groups = length(g_ok), n = nrow(d),
                       F = a[1, "F value"], df1 = a[1, "Df"], df2 = a[2, "Df"], P = a[1, "Pr(>F)"])
}

## ---- 5c. Axes and layout, all computed from the data -----------------------
# Time axis: when a step fits both the first and the last time point, the axis starts and
# ends on them (0-21 gives 0, 7, 14, 21; never a tick of 22). Otherwise it starts at a
# labelled tick at most 10 % before the data and ends at the last tick inside the data
# plus 2 % padding (0-23 gives 0, 5, ..., 20), unless that leaves over 15 % unlabelled.
time_axis <- function(x, max_int = 6) {
  r <- range(x); span <- diff(r); mag <- 10^floor(log10(span)); eps <- 1e-9 * span
  whole <- function(v) abs(v - round(v)) < 1e-9 * max(1, abs(v))
  for (b in c(1, 2, 5, 3, 4, 6, 7, 2.5)) for (s in b * mag * c(0.1, 1)) {
    n_int <- span / s
    if (whole(n_int) && whole(r[1] / s) && round(n_int) >= min(3, max_int) && round(n_int) <= max_int)
      return(list(breaks = r[1] + s * (0:round(n_int)), limits = r + c(-0.02, 0.02) * span))
  }
  b <- pretty(r, n = max(2, max_int - 1))
  lo <- max(b[b <= r[1] + eps]); if ((r[1] - lo) / span > 0.1) lo <- min(b[b >= r[1] - eps])
  hi <- max(b[b <= r[2] + eps]); if ((r[2] - hi) / span > 0.15) hi <- min(b[b >= r[2] - eps])
  list(breaks = b[b >= lo - eps & b <= hi + eps],
       limits = c(min(lo, r[1] - 0.02 * span), max(hi, r[2] + 0.02 * span)))
}
yv <- c(summ$mean, band$lwr, band$upr)
from_zero <- if (is.null(Y_FROM_ZERO)) min(yv) >= 0 && min(yv) <= 0.5 * max(yv) else isTRUE(Y_FROM_ZERO)
ax_y <- nice_axis(yv, include_zero = from_zero)
if (max(ax_y$breaks) < max(yv) || min(ax_y$breaks) > min(yv))       # axis must end at a labelled tick
  ax_y <- nice_axis(yv, include_zero = from_zero, max_over = 0.2)
ncol <- if (k <= 3) k else if (k == 4) 2 else 3
nrow <- ceiling(k / ncol)
W <- 89; H <- 20 + 25 * nrow
blue <- nature_pal[["blue"]]

## ---- 5d. Draw (fewer time ticks until their labels fit the panel width) ------
make_fig <- function(ax_x) {
  xlab_txt <- format(ax_x$breaks, trim = TRUE)
  lab_w <- text_width_mm(xlab_txt, NATURE$small_pt)
  gap_x <- max(3, lab_w[1] / 2 + lab_w[length(lab_w)] / 2 + 1)      # neighbouring panels' labels stay apart
  ggplot() +
    geom_ribbon(data = band, aes(t, ymin = lwr, ymax = upr), fill = tint(blue, 0.8), colour = NA) +
    (if (!is.null(ref_df)) geom_line(data = ref_df, aes(t, mean), colour = nature_pal[["grey_mid"]],
                                     linewidth = pt_line(0.5))) +
    geom_line(data = summ, aes(t, mean), colour = blue, linewidth = pt_line(0.75)) +
    (if ("axes" %in% names(formals(facet_wrap)))           # ggplot2 >= 3.5: axis lines on every panel
       facet_wrap(~ panel, ncol = ncol, drop = FALSE, axes = "all", axis.labels = "margins")
     else facet_wrap(~ panel, ncol = ncol, drop = FALSE)) +
    scale_x_continuous(breaks = ax_x$breaks, labels = xlab_txt, limits = ax_x$limits, expand = c(0, 0)) +
    scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
    labs(x = X_LABEL, y = Y_LABEL) +
    theme_nature() +
    theme(panel.spacing.x = unit(gap_x, "mm"), panel.spacing.y = unit(3, "mm"),
          plot.margin = margin(1, max(1.5, lab_w[length(lab_w)] / 2 + 1), 1, 1, "mm")) +
    (if (k == 1) theme(strip.text = element_blank()))       # one group: the legend names it
}
for (max_int in 6:2) {
  ax_x <- time_axis(pts$t, max_int)
  fig <- make_fig(ax_x)
  pw <- panel_size_mm(fig, W, H)$width_mm[1]
  at <- (ax_x$breaks - ax_x$limits[1]) / diff(ax_x$limits) * pw  # tick positions in mm
  hw <- text_width_mm(format(ax_x$breaks, trim = TRUE), NATURE$small_pt) / 2
  if (length(at) < 2 || all(diff(at) >= hw[-1] + hw[-length(hw)] + 1)) break
}

## ---- 5e. Check, save, source data, legend ---------------------------------
name <- paste0("fig_time_course_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
src <- summ[, c("grp", "t", "n", "mean", "sd", "lwr", "upr")]
names(src) <- c(GROUP_COL, TIME_COL, "n", "mean", "sd", "ci95_lower", "ci95_upper")
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
ind <- pts; names(ind) <- c(ID_COL, GROUP_COL, TIME_COL, Y_COL)
write_source(ind, file.path("nature_figures", paste0(name, "_source_data_individuals.csv")))
if (!is.null(test)) write_source(test, file.path("nature_figures", paste0(name, "_source_data_test.csv")))

pm <- "\u00b1"; yn <- name_of(Y_LABEL)
num <- function(v) as.character(signif(v, 6))
ut <- sort(unique(pts$t))
times_txt <- if (length(ut) <= 12)
  paste0(TIME_NOUN, "s ", paste(num(ut[-length(ut)]), collapse = ", "), " and ", num(ut[length(ut)])) else
  paste0(length(ut), " time points from ", TIME_NOUN, " ", num(ut[1]), " to ", num(ut[length(ut)]))
n_txt <- paste(vapply(groups, function(g) {
  s <- summ[summ$grp == g, ]; n1 <- s$n[1]; n2 <- s$n[nrow(s)]
  if (all(s$n == n1)) paste0(lab[[g]], ", ", n1) else
  if (n1 == max(s$n) && n2 == min(s$n))                      # losses over time: first and last count
    paste0(lab[[g]], ", ", n1, " at ", TIME_NOUN, " ", num(s$t[1]), " and ", n2, " at ", TIME_NOUN, " ", num(s$t[nrow(s)]))
  else paste0(lab[[g]], ", ", min(s$n), "\u2013", max(s$n), " per time point")
}, ""), collapse = "; ")
drop_out <- any(tapply(summ$n, summ$grp, function(v) length(unique(v)) > 1))
all_in <- !is.null(test) && test$groups == k                # the test covers every group
title <- if (all_in && test$P < 0.05)
  paste0(cap1(yn), " at ", TIME_NOUN, " ", num(test$time), " differs between ", GROUPS_NOUN) else
  paste0(cap1(yn), " over time", if (k > 1) paste0(" in ", k, " ", GROUPS_NOUN) else "")
na_n <- c(cnt$na_y, cnt$na_t, cnt$na_grp, cnt$na_id)
miss_txt <- if (n_out == 0) "No values were missing." else
  paste0(n_out, " of ", n_in, " rows were excluded for missing values (", Y_COL, " missing in ", na_n[1], ", ",
         TIME_COL, " in ", na_n[2], ", ", GROUP_COL, " in ", na_n[3], ", ", ID_COL, " in ", na_n[4],
         if (sum(na_n) > n_out) "; some rows miss more than one" else "", ").")
legend_txt <- paste0("Fig. | ", title, ". ",
  "Mean ", low1(yn), " of the ", IDS_NOUN, " (blue line) ", pm, " 95% confidence interval (band; t-based, from the ",
  "s.d. and n at each time) in ", if (k > 1) paste0(k, " ", GROUPS_NOUN, ", one panel each") else "one group",
  if (nzchar(ref)) paste0("; the grey line repeats the mean of ", lab[[ref]], " in every other panel for comparison") else "",
  ". Time points: ", times_txt, ". Number of ", IDS_NOUN, ": ", n_txt, ".",
  if (drop_out) paste0(" Means at later ", TIME_NOUN, "s are over the ", IDS_NOUN, " still measured then.") else "",
  if (any(summ$n == 1)) " No band is drawn where only one was measured." else "",
  if (!is.null(test)) paste0(" One-way ANOVA of ", low1(yn), " at ", TIME_NOUN, " ", num(test$time), " across ",
    if (all_in) paste0("the ", k) else paste0(test$groups, " of the ", k), " ", GROUPS_NOUN,
    if (!all_in) " (those with two or more measured then; n = " else " (n = ", test$n, "): F(", test$df1, ", ", test$df2, ") = ",
    formatC(test$F, digits = 2, format = "f"), ", P = ", fmt_p(test$P), ".") else "",
  " ", miss_txt, " ",
  if (demo) "Data: R dataset ChickWeight (Crowder and Hand, Analysis of Repeated Measures; 1990)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
