## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (did package's mpdta: 500 US counties, 2003-2007)
## Your CSV: a panel, one row per unit and period, with four number columns (names set below):
##   unit id, period (whole numbers, e.g. years), outcome (in the unit of OUTCOME_NAME), and
##   the first period in which the unit is treated (0 = never treated; the never-treated units
##   are the control group, so the data need some). Treatment, once started, stays on.
##   The pre-trend test needs at least two periods before a group's first treatment; with
##   only one it is skipped and the legend says so. Rows missing any of the four fields are
##   excluded and counted per field; text in a number column stops the script.
ID_COL    <- "countyreal"    # column: unit id
TIME_COL  <- "year"          # column: period
Y_COL     <- "lemp"          # column: outcome
GROUP_COL <- "first.treat"   # column: first treated period, 0 = never treated
## Wording (NULL = the demo's wording for the demo data; generic wording for your CSV)
OUTCOME_NAME   <- NULL   # the outcome in words, e.g. "log mean speed"; NULL = the column name
TREATMENT_NAME <- NULL   # the treatment as a noun phrase, e.g. "the warning sign"; NULL = "treatment"
UNITS_NOUN     <- NULL   # the units, plural, e.g. "road sites"; NULL = "units"
PERIODS_NOUN   <- NULL   # the periods, plural, e.g. "years"; NULL = "periods"
LOG_OUTCOME    <- NULL   # TRUE if the outcome is a natural log (the legend then gives the effect in %); NULL = TRUE for the demo, FALSE otherwise


## =========================================================================
##  5. The figure: event study (dynamic difference-in-differences) around a
##     staggered treatment (demo: county teen employment around state
##     minimum-wage increases)
##     Message: how the outcome changes after treatment (demo: teen employment
##     is lower after the increase); the headline is the overall ATT weighted
##     by group size, drawn as a labelled line, with its 95 % CI in the legend.
##     Before and after estimates share one base period, so readers can judge
##     the pre-trend.                                             (89 x 60 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("did", quietly = TRUE))
  install.packages("did", repos = cran_repos())
demo <- is.null(DATA_FILE)
FIELDS <- c(ID_COL, TIME_COL, Y_COL, GROUP_COL)
if (anyDuplicated(FIELDS)) stop("D2F-E1001: ", "ID_COL, TIME_COL, Y_COL and GROUP_COL must name four different columns.")
cap <- function(s) paste0(toupper(substr(s, 1, 1)), substring(s, 2))
## Wording: the demo's own, or the settings (generic when NULL)
outcome  <- if (!is.null(OUTCOME_NAME)) OUTCOME_NAME else if (demo) "log teen employment" else Y_COL
treat    <- if (!is.null(TREATMENT_NAME)) TREATMENT_NAME else if (demo) "the minimum-wage increase" else "treatment"
units_n  <- if (!is.null(UNITS_NOUN)) UNITS_NOUN else if (demo) "counties" else "units"
periods  <- if (!is.null(PERIODS_NOUN)) PERIODS_NOUN else if (demo) "years" else "periods"
period1  <- sub("s$", "", periods)
log_y    <- if (!is.null(LOG_OUTCOME)) isTRUE(LOG_OUTCOME) else demo
if (demo) {
  input <- as.data.frame(did::mpdta)[, c("countyreal", "year", "lemp", "first.treat")]
  names(input) <- FIELDS
  message("Using the built-in demo data: did::mpdta")
} else message("Reading data from ", normalizePath(DATA_FILE))
col_check <- function(have) {
  gone <- setdiff(FIELDS, have)
  if (length(gone)) stop("D2F-E2001: ", "Missing column(s): ", paste(gone, collapse = ", "),
                         ". Set ID_COL, TIME_COL, Y_COL and GROUP_COL in the settings to match your CSV.")
}

## ---- 5a. Read and prepare the panel (the only part that differs by MODE) --
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  col_check(DBI::dbListFields(con, "raw_data"))
  q <- sprintf('"%s"', gsub('"', '""', FIELDS))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM raw_data")$n
  miss <- setNames(unlist(DBI::dbGetQuery(con, paste0("SELECT ",
    paste(sprintf("CAST(COUNT(*) - COUNT(%s) AS INTEGER) AS m%d", q, 1:4), collapse = ", "), " FROM raw_data"))), FIELDS)
  bad <- setNames(unlist(DBI::dbGetQuery(con, paste0("SELECT ",
    paste(sprintf("CAST(COUNT(%s) - COUNT(TRY_CAST(%s AS DOUBLE)) AS INTEGER) AS b%d", q, q, 1:4), collapse = ", "),
    " FROM raw_data"))), FIELDS)
  if (any(bad > 0)) stop("D2F-E2002: ", "Text in number column(s): ", paste(sprintf("%s (%d values)", FIELDS, bad)[bad > 0], collapse = ", "), ".")
  panel <- DBI::dbGetQuery(con, sprintf('
    SELECT CAST(%s AS INTEGER) AS unit, CAST(%s AS INTEGER) AS period,
           CAST(%s AS DOUBLE) AS y, CAST(%s AS INTEGER) AS first_treat
    FROM raw_data
    WHERE %s IS NOT NULL AND %s IS NOT NULL AND %s IS NOT NULL AND %s IS NOT NULL
    ORDER BY unit, period', q[1], q[2], q[3], q[4], q[1], q[2], q[3], q[4]))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  col_check(names(raw))
  n_in <- nrow(raw)
  miss <- setNames(vapply(FIELDS, function(f) sum(is.na(raw[[f]])), integer(1)), FIELDS)
  numv <- lapply(FIELDS, function(f) { v <- raw[[f]]          # numbers kept exact; text converted
    if (is.numeric(v)) as.numeric(v) else suppressWarnings(as.numeric(as.character(v))) })
  bad <- setNames(vapply(seq_along(FIELDS), function(i) sum(!is.na(raw[[FIELDS[i]]]) & is.na(numv[[i]])), integer(1)), FIELDS)
  if (any(bad > 0)) stop("D2F-E2002: ", "Text in number column(s): ", paste(sprintf("%s (%d values)", FIELDS, bad)[bad > 0], collapse = ", "), ".")
  keep <- stats::complete.cases(as.data.frame(numv))
  panel <- data.frame(unit = as.integer(round(numv[[1]][keep])), period = as.integer(round(numv[[2]][keep])),
                      y = numv[[3]][keep], first_treat = as.integer(round(numv[[4]][keep])))
  panel <- panel[order(panel$unit, panel$period), ]
}
rownames(panel) <- NULL
n_out <- n_in - nrow(panel)
message(sprintf("[%s mode] rows read: %d, used: %d, excluded for missing values: %d (missing %s)",
                toupper(MODE), n_in, nrow(panel), n_out,
                paste(sprintf("%s %d", FIELDS, as.integer(miss)), collapse = ", ")))
if (!any(panel$first_treat == 0)) stop("D2F-E1001: ", "No never-treated units (", GROUP_COL, " = 0): this estimator needs them as controls.")
if (!any(panel$first_treat > 0)) stop("D2F-E1001: ", "No treated units (", GROUP_COL, " > 0).")

## ---- 5b. Group-time ATTs and their aggregations (identical in both modes) ----
## Callaway-Sant'Anna estimator, never-treated controls, analytic standard errors
## (bstrap = FALSE, cband = FALSE: pointwise intervals, no random draws).
## Universal base period: every estimate, before and after treatment, is compared with
## the period before it (event time -1, 0 by construction).
no_pre <- FALSE
att <- withCallingHandlers(
  did::att_gt(yname = "y", tname = "period", idname = "unit", gname = "first_treat",
              data = panel, control_group = "nevertreated", base_period = "universal",
              bstrap = FALSE, cband = FALSE),
  warning = function(w) if (grepl("pre-treatment periods", conditionMessage(w))) {
    no_pre <<- TRUE; invokeRestart("muffleWarning") })
es  <- did::aggte(att, type = "dynamic", bstrap = FALSE, cband = FALSE)
smp <- did::aggte(att, type = "simple",  bstrap = FALSE, cband = FALSE)
z <- qnorm(0.975)
units <- unique(panel[, c("unit", "first_treat")])
g_size <- table(units$first_treat[units$first_treat > 0])
gt <- data.frame(group = as.integer(att$group), period = as.integer(att$t),
                 event_time = as.integer(att$t - att$group), att = att$att, se = att$se)
gt$ci_lo <- gt$att - z * gt$se; gt$ci_hi <- gt$att + z * gt$se
est <- data.frame(event_time = as.integer(es$egt), att = es$att.egt, se = es$se.egt)
est$ci_lo <- est$att - z * est$se; est$ci_hi <- est$att + z * est$se
est$period <- ifelse(est$event_time == -1, "reference", ifelse(est$event_time < 0, "pre", "post"))
est$treated_units <- vapply(est$event_time, function(e)
  as.integer(sum(g_size[as.character(gt$group[gt$event_time == e])])), integer(1))
post <- est[est$period == "post", ]
## Headline: every post-treatment ATT(g,t) weighted by group size (each treated unit-period
## counts equally). Secondary: the equal-weight mean of ATT(e), e >= 0.
ov <- data.frame(
  estimate = c("overall ATT (headline)",
               sprintf("mean of event-time effects %d to %d (secondary)",
                       min(post$event_time), max(post$event_time))),
  weighting = c("post-treatment ATT(g,t) weighted by group size (aggte type simple)",
                "event times >= 0 weighted equally (aggte type dynamic)"),
  att = c(smp$overall.att, es$overall.att), se = c(smp$overall.se, es$overall.se))
ov$ci_lo <- ov$att - z * ov$se; ov$ci_hi <- ov$att + z * ov$se
hd <- ov[1, ]; sec <- ov[2, ]
pre_k <- sum(gt$event_time < -1)          # pre-treatment cells other than the base period
has_pre <- pre_k > 0 && length(att$W) == 1 && !is.na(att$W)
if (!has_pre) message("No pre-treatment estimate besides the base period (need two periods before the first ",
                      "treatment): the pre-trend test is skipped.")
pre_test <- data.frame(estimate = "joint Wald pre-test, all pre-treatment ATT(g,t) = 0",
                       statistic = if (has_pre) att$W else NA_real_, df = pre_k,
                       p = if (has_pre) att$Wpval else NA_real_)
minus <- intToUtf8(0x2212)
y_all <- c(est$ci_lo, est$ci_hi, est$att, 0)
dg <- max(1, min(4, 2 - floor(log10(max(abs(y_all), na.rm = TRUE)))))    # decimals for the legend
num <- function(x, d = dg) gsub("-", minus, sprintf(paste0("%.", d, "f"), x), fixed = TRUE)
message(sprintf("Overall ATT (group-size weighted) %.4f (s.e. %.4f; 95%% CI %.4f to %.4f); equal-weight dynamic mean %.4f",
                hd$att, hd$se, hd$ci_lo, hd$ci_hi, sec$att))

## ---- 5c. Draw ---------------------------------------------------------------
e <- est$event_time
cols <- c(pre = nature_pal[["grey_mid"]], reference = "white", post = nature_pal[["blue"]])
for (mo in c(0.1, 0.15, 0.2, 0.25)) {     # widen the allowance until both ends are labelled ticks
  ax_y <- nice_axis(y_all, max_over = mo)
  if (min(ax_y$breaks) <= min(y_all, na.rm = TRUE) && max(ax_y$breaks) >= max(y_all, na.rm = TRUE)) break
}
x_lim <- c(min(e) - 0.5, max(e) + 0.5)
y_top <- ax_y$breaks[length(ax_y$breaks)]
ov_word <- "Overall"                       # direct label at the end of the overall-effect line
txt <- function(x, y, label, hjust, vjust)
  annotate("text", x = x, y = y, label = label, hjust = hjust, vjust = vjust, lineheight = 0.95,
           size = pt_text(NATURE$small_pt), family = FONT, colour = nature_pal[["ink"]])
fig <- ggplot(est, aes(event_time, att)) +
  geom_hline(yintercept = 0, linewidth = pt_line(0.5), colour = nature_pal[["grey_mid"]]) +
  geom_vline(xintercept = -0.5, linetype = "42", linewidth = pt_line(0.5),
             colour = nature_pal[["grey_mid"]]) +
  annotate("segment", x = -0.5, xend = x_lim[2], y = hd$att, yend = hd$att,
           linewidth = pt_line(0.5), colour = nature_pal[["blue"]]) +
  geom_errorbar(data = est[!is.na(est$se), ], aes(ymin = ci_lo, ymax = ci_hi, colour = period),
                width = 0, linewidth = pt_line(0.5)) +
  geom_point(aes(fill = period), shape = 21, size = 1.4, colour = nature_pal[["ink"]],
             stroke = pt_stroke(0.25)) +
  txt(-0.6, y_top, "Before", 1, 1) + txt(-0.4, y_top, "After", 0, 1) +
  txt(x_lim[2], hd$att, ov_word, -0.12, 0.5) +            # in the right margin, beside the line's end
  scale_colour_manual(values = cols, guide = "none") +
  scale_fill_manual(values = cols, guide = "none") +
  scale_x_continuous(breaks = e, labels = gsub("-", minus, e, fixed = TRUE), limits = x_lim,
                     expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0),
                     labels = scales::label_number(style_negative = "minus")) +
  coord_cartesian(clip = "off") +
  labs(x = if (demo && is.null(TREATMENT_NAME)) "Years relative to the minimum-wage increase"
           else paste0(cap(periods), " relative to ", treat),
       y = paste0("Effect on ", outcome)) +
  theme_nature() +
  theme(plot.margin = margin(1, 1.5 + 1.15 * text_width_mm(ov_word, NATURE$small_pt), 1, 1, "mm"))

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_event_study_", MODE)
nature_check(fig, 89, 60)
save_nature(fig, name, 89, 60)
write_source(panel, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(est, file.path("nature_figures", paste0(name, "_source_data_event_time.csv")))
write_source(gt, file.path("nature_figures", paste0(name, "_source_data_group_time.csv")))
write_source(ov, file.path("nature_figures", paste0(name, "_source_data_overall.csv")))
write_source(pre_test, file.path("nature_figures", paste0(name, "_source_data_pretest.csv")))
n_unit <- length(unique(panel$unit)); yrs <- range(panel$period)
direction <- if (hd$ci_hi < 0) "fell" else if (hd$ci_lo > 0) "rose" else "did not change detectably"
pre <- est[est$period == "pre", ]
pre_out <- sum(pre$ci_lo > 0 | pre$ci_hi < 0)
nonref <- est[est$period != "reference", ]
and_list <- function(x) if (length(x) < 2) paste(x) else
  paste0(paste(x[-length(x)], collapse = ", "), " and ", x[length(x)])
level <- sub("^(natural )?log ", "", outcome)
pct <- function(a) paste0("; about ", sprintf("%.1f", 100 * abs(exp(a) - 1)), "% ", if (a < 0) "lower" else "higher",
                          " ", level)
treat_s <- if (demo && is.null(TREATMENT_NAME)) "the increase" else treat
legend_txt <- paste0("Fig. | ",
  if (demo && is.null(OUTCOME_NAME)) paste0("Teen employment ", direction, " after state minimum-wage increases. ")
  else paste0(cap(outcome), " ", direction, " after ", treat, ". "),
  "Event-study (dynamic difference-in-differences) estimates of the effect of ",
  if (demo && is.null(TREATMENT_NAME)) "a state minimum-wage increase" else treat, " on ", outcome, ", by ", periods,
  " relative to ", treat_s, "; ", n_unit, " ", units_n, " observed ", yrs[1], "\u2013", yrs[2], " (", sum(g_size),
  " treated: ", paste0(as.integer(g_size), c(" first treated", rep("", length(g_size) - 1)), " in ", names(g_size),
                        collapse = ", "), "; ",
  n_unit - sum(g_size), " never treated, the control group). Points, group-time average treatment effects ",
  "(Callaway and Sant'Anna; doubly robust, no covariates) averaged by event time with weights proportional to ",
  "group size; bars, pointwise 95% confidence intervals (analytic standard errors). All estimates are relative to ",
  "the ", period1, " before ", treat_s, " (event time ", num(-1, 0), ", open point, 0 by construction); grey, before; ",
  "blue, from the ", period1, " of ", treat_s, " on; dashed line, onset. Treated ", units_n, " at event times ",
  and_list(num(nonref$event_time, 0)), ": ", and_list(nonref$treated_units), ". ",
  "Blue line labelled Overall: overall effect ", num(hd$att), " (s.e. ", num(hd$se), "; 95% CI ", num(hd$ci_lo), " to ",
  num(hd$ci_hi), if (log_y) pct(hd$att) else "", "): all post-treatment group-time effects weighted by group size, ",
  "so each treated ", sub("s$", "", sub("ies$", "y", units_n)), "-", period1, " counts equally (equal-weight mean of ",
  "event times ", min(post$event_time), "\u2013", max(post$event_time), ": ", num(sec$att), "). ",
  if (nrow(pre) && has_pre) paste0("Before ", treat_s, ", estimates range from ", num(min(pre$att)), " to ",
    num(max(pre$att)), " and ",
    if (pre_out == 0) paste0("none of the ", nrow(pre), " intervals excludes")
    else paste0(pre_out, " of ", nrow(pre), " intervals ", if (pre_out == 1) "excludes" else "exclude"),
    " zero; joint Wald pre-test of parallel trends (", pre_k, " pre-treatment group-time effects = 0): ",
    "\u03c7\u00b2 = ", sprintf("%.2f", pre_test$statistic), ", ", pre_k, " d.f., P = ", fmt_p(pre_test$p), ". ")
  else paste0("No estimate before ", treat_s, " other than the reference ", period1,
              ", so parallel pre-trends cannot be checked. "),
  if (n_out > 0) paste0(n_out, " of ", n_in, " rows were excluded for missing values. ") else "",
  if (demo) "Data: did package dataset mpdta (Callaway and Sant'Anna, J. Econometrics 225, 200\u2013230; 2021)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend (", length(strsplit(legend_txt, "\\s+")[[1]]), " words): ", legend_txt)
if (interactive()) print(fig)
