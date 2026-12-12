## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Calibration of a clinical prediction model: a, observed event rate against predicted
##  risk in groups of patients, with a smoothed curve and the line of perfect calibration;
##  b, how the predicted risks are spread in patients with and without the event.
##  The legend gives the calibration intercept and slope, the C statistic and the Brier score.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo: a diabetes risk model fitted to the
                     # Pima women in MASS::Pima.tr (200) and checked on the other 332 (MASS::Pima.te)
## Your CSV: one row per patient, with these columns
PRED_COL    <- "predicted"  # the model's predicted probability of the event, 0 to 1
OUTCOME_COL <- "outcome"    # what happened: 1 = event, 0 = no event
GROUPS      <- 10           # number of risk groups (equal-sized by predicted risk), 5 to 20
EVENT_NAME  <- NULL         # the event, for axis titles and the legend, e.g. "30-day mortality"; NULL = "event"
MODEL_NAME  <- NULL         # the model and where it is checked, e.g. "the XYZ score in an external cohort"

## =========================================================================
##  5. The figure: calibration of predicted risks. Patients are ranked by predicted
##     risk and split into GROUPS equal-sized groups (ties kept together); this is the
##     only part that differs by MODE. Then, the same in both modes: observed event
##     rate per group with 95% Wilson intervals, a lowess smooth, logistic recalibration
##     (intercept and slope), C statistic and Brier score.
##     Demo message: the diabetes model is well calibrated in new patients.  (89 x 95 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  for (p in "MASS") if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
  fit0 <- stats::glm(type ~ npreg + glu + bp + skin + bmi + ped + age, family = binomial, data = MASS::Pima.tr)
  input <- data.frame(predicted = signif(unname(stats::predict(fit0, MASS::Pima.te, type = "response")), 10),
                      outcome = as.integer(MASS::Pima.te$type == "Yes"))
  PRED_COL <- "predicted"; OUTCOME_COL <- "outcome"
  message("Using the built-in demo data: a model fitted to MASS::Pima.tr, predictions for MASS::Pima.te")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(EVENT_NAME)) EVENT_NAME <- if (demo) "diabetes" else "event"
if (is.null(MODEL_NAME)) MODEL_NAME <- if (demo) "a logistic regression model (seven predictors) fitted to 200 Pima women and checked on 332 others" else "the prediction model"
if (!is.numeric(GROUPS) || length(GROUPS) != 1 || GROUPS < 5 || GROUPS > 20 || GROUPS != round(GROUPS)) stop("D2F-E1001: ", "GROUPS must be a whole number from 5 to 20; nothing was saved.")
need_cols <- function(have) { miss <- setdiff(c(PRED_COL, OUTCOME_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), "; set PRED_COL and OUTCOME_COL at the top; nothing was saved.") }

## ---- 5a. Read, clean, risk groups (the only part that differs by MODE) -------------------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  if (!demo) DBI::dbExecute(con, sprintf("CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], types = {'%s': 'VARCHAR'})",
                                         gsub("'", "''", normalizePath(DATA_FILE)), gsub("'", "''", OUTCOME_COL)))   # outcome as text: yes/no read the same in both modes
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT CASE WHEN isnan(TRY_CAST(%1$s AS DOUBLE)) THEN NULL ELSE TRY_CAST(%1$s AS DOUBLE) END AS p,
    CASE WHEN lower(trim(CAST(%2$s AS VARCHAR))) IN ('yes', 'true') THEN 1.0 WHEN lower(trim(CAST(%2$s AS VARCHAR))) IN ('no', 'false') THEN 0.0
         ELSE TRY_CAST(CAST(%2$s AS VARCHAR) AS DOUBLE) END AS y FROM raw_data", qi(PRED_COL), qi(OUTCOME_COL)))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  pts <- DBI::dbGetQuery(con, "SELECT p, y FROM obs WHERE p IS NOT NULL AND y IS NOT NULL ORDER BY p, y")
  grp <- DBI::dbGetQuery(con, sprintf("
    WITH o AS (SELECT p, y FROM obs WHERE p IS NOT NULL AND y IS NOT NULL),
         r AS (SELECT p, y, RANK() OVER (ORDER BY p) AS rk, COUNT(*) OVER () AS n FROM o)
    SELECT CAST(FLOOR(CAST((rk - 1) * %d AS DOUBLE) / n) AS INTEGER) + 1 AS grp, COUNT(*) AS n, SUM(y) AS events, AVG(p) AS mean_pred
    FROM r GROUP BY grp ORDER BY grp", as.integer(GROUPS)))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE, colClasses = setNames("character", OUTCOME_COL))
  need_cols(names(raw)); n_in <- nrow(raw)
  yv <- tolower(trimws(as.character(raw[[OUTCOME_COL]])))
  pts <- data.frame(p = suppressWarnings(as.numeric(raw[[PRED_COL]])),
                    y = ifelse(yv %in% c("yes", "true"), 1, ifelse(yv %in% c("no", "false"), 0, suppressWarnings(as.numeric(yv)))))
  pts <- pts[complete.cases(pts), ]; pts <- pts[order(pts$p, pts$y, method = "radix"), ]
  g <- floor((rank(pts$p, ties.method = "min") - 1) * GROUPS / nrow(pts)) + 1
  grp <- data.frame(grp = sort(unique(g)), n = as.vector(table(g)), events = as.vector(tapply(pts$y, g, sum)), mean_pred = as.vector(tapply(pts$p, g, mean)))
}
rownames(pts) <- NULL; grp$grp <- as.integer(grp$grp); grp$n <- as.integer(grp$n); grp$events <- as.numeric(grp$events)
grp$mean_pred <- signif(grp$mean_pred, 10)
message(sprintf("[%s mode] rows read: %d; %d complete rows", toupper(MODE), n_in, nrow(pts)))
if (any(pts$p < 0 | pts$p > 1)) stop("D2F-E2005: ", "Predicted risks must lie between 0 and 1 (", PRED_COL, "); give probabilities, not percentages; nothing was saved.")
if (any(!pts$y %in% c(0, 1))) stop("D2F-E1001: ", "The outcome (", OUTCOME_COL, ") must be 0 or 1 on every row; nothing was saved.")
n <- nrow(pts); n1 <- sum(pts$y); n0 <- n - n1
if (n < 5 * GROUPS || n1 < 2 || n0 < 2) stop("D2F-E3001: ", "Too few patients or events for a calibration plot (need at least ", 5 * GROUPS, " patients and 2 with and 2 without the event); nothing was saved.")

## ---- 5b. Calibration statistics (same in both modes) ------------------------------------------------
z <- stats::qnorm(0.975)
grp$observed <- grp$events / grp$n
grp$lo <- (grp$events + z^2 / 2) / (grp$n + z^2) - z * sqrt(grp$events * (grp$n - grp$events) / grp$n + z^2 / 4) / (grp$n + z^2)
grp$hi <- (grp$events + z^2 / 2) / (grp$n + z^2) + z * sqrt(grp$events * (grp$n - grp$events) / grp$n + z^2 / 4) / (grp$n + z^2)
inner <- pts$p > 0 & pts$p < 1; n_edge <- sum(!inner)              # a risk of exactly 0 or 1 has infinite log-odds
if (sum(pts$y[inner]) < 2 || sum(1 - pts$y[inner]) < 2) stop("D2F-E3001: ", "Too few patients with a predicted risk strictly between 0 and 1 to estimate the calibration slope; nothing was saved.")
lp <- stats::qlogis(pts$p[inner]); yi <- pts$y[inner]
f_slope <- stats::glm(yi ~ lp, family = binomial); f_int <- stats::glm(yi ~ 1 + offset(lp), family = binomial)
slope <- unname(stats::coef(f_slope)[2]); slope_ci <- slope + c(-1, 1) * z * sqrt(diag(stats::vcov(f_slope)))[2]
icpt <- unname(stats::coef(f_int)[1]); icpt_ci <- icpt + c(-1, 1) * z * sqrt(stats::vcov(f_int)[1, 1])
rk <- rank(pts$p); c_stat <- (sum(rk[pts$y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
brier <- mean((pts$p - pts$y)^2); oe <- n1 / sum(pts$p)
sm <- stats::lowess(pts$p, pts$y, iter = 0); smooth <- data.frame(p = sm$x, y = pmin(pmax(sm$y, 0), 1))
smooth <- smooth[!duplicated(smooth$p), ]
qs <- stats::quantile(pts$p, c(0.02, 0.98), names = FALSE); smooth <- smooth[smooth$p >= qs[1] & smooth$p <= qs[2], ]   # no smooth through the sparse tails

## ---- 5c. Draw ----------------------------------------------------------------------------------------
W <- 89; HA <- 66; HB <- 30
top <- nice_axis(100 * c(0, max(pts$p, grp$hi, smooth$y)), include_zero = TRUE)
L <- max(top$breaks); if (max(top$limits) > L) { L <- L + diff(top$breaks)[1]; top$breaks <- c(top$breaks, L) }
L <- min(L, 100); br <- top$breaks[top$breaks <= L]
ev <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
p_a <- ggplot() +
  geom_abline(intercept = 0, slope = 1, colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5), linetype = "22") +
  geom_line(data = smooth, aes(100 * p, 100 * y), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
  geom_errorbar(data = grp, aes(x = 100 * mean_pred, ymin = 100 * lo, ymax = 100 * hi), width = 0, colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
  geom_point(data = grp, aes(100 * mean_pred, 100 * observed), shape = 21, size = 1.4, fill = "white", colour = nature_pal[["ink"]], stroke = pt_stroke(0.75)) +
  scale_x_continuous(breaks = br, limits = c(0, L), expand = c(0, 0)) + scale_y_continuous(breaks = br, limits = c(0, L), expand = c(0, 0)) +
  coord_cartesian(clip = "off") + labs(x = paste0("Predicted risk of ", EVENT_NAME, " (%)"), y = paste0("Observed ", EVENT_NAME, " (%)")) +
  theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
bw <- L / 40; edges <- seq(0, L, by = bw)
cnt <- function(v) as.vector(table(cut(100 * v, edges, include.lowest = TRUE)))
hist_df <- rbind(data.frame(mid = head(edges, -1) + bw / 2, count = 100 * cnt(pts$p[pts$y == 1]) / n1, who = paste0("With ", EVENT_NAME)),
                 data.frame(mid = head(edges, -1) + bw / 2, count = -100 * cnt(pts$p[pts$y == 0]) / n0, who = paste0("Without ", EVENT_NAME)))
hist_df$who <- factor(hist_df$who, levels = paste0(c("With ", "Without "), EVENT_NAME))
hb <- pretty(c(hist_df$count, 0), n = 3); ax_h <- list(breaks = hb, limits = range(hb))   # few labels: the panel is short
p_b <- ggplot(hist_df[hist_df$count != 0, ], aes(mid, count, fill = who)) +
  geom_col(width = bw * 0.9) + geom_hline(yintercept = 0, colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
  scale_fill_manual(values = setNames(c(nature_pal[["vermillion"]], nature_pal[["grey_mid"]]), levels(hist_df$who)), name = NULL) +
  scale_x_continuous(breaks = br, limits = c(0, L), expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_h$breaks, limits = ax_h$limits, expand = c(0, 0), labels = function(v) format(abs(v), trim = TRUE)) +
  labs(x = paste0("Predicted risk of ", EVENT_NAME, " (%)"), y = "Share of group (%)") + theme_nature() +
  theme(legend.position = "top", legend.margin = margin(0, 0, 0, 0), legend.key.size = grid::unit(2.2, "mm"), plot.margin = margin(1, 3, 1, 1, "mm"))
fig <- p_a / p_b + plot_layout(heights = c(HA, HB)) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
H <- HA + HB

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_calibration_", MODE)
nature_check(list(p_a, p_b), W, H)
save_nature(fig, name, W, H)
write_source(grp, file.path("nature_figures", paste0(name, "_source_data_groups.csv")))
write_source(pts, file.path("nature_figures", paste0(name, "_source_data_patients.csv")))
num <- function(v, d = 3) sub("^-", "\u2212", as.character(signif(v, d)))
ci <- function(v, c) paste0(num(v), " (95% CI ", num(c[1]), " to ", num(c[2]), ")")
judge <- c(if (slope_ci[2] < 1) "the slope below 1 means the predictions are too extreme (typical of an overfitted model)",
           if (slope_ci[1] > 1) "the slope above 1 means the predictions are too modest",
           if (icpt_ci[1] > 0) paste0("the positive intercept means ", EVENT_NAME, " is more common than predicted"),
           if (icpt_ci[2] < 0) paste0("the negative intercept means ", EVENT_NAME, " is less common than predicted"))
legend_txt <- paste0("Fig. | Calibration of ", MODEL_NAME, " for ", EVENT_NAME, " in ", n, " patients (", n1, " with ", EVENT_NAME, ", ",
  num(100 * n1 / n), "%). a, Observed proportion with ", EVENT_NAME, " against mean predicted risk in ", nrow(grp),
  if (max(grp$n) > 1.25 * min(grp$n)) paste0(" groups of ", min(grp$n), " to ", max(grp$n), " patients (tied risks kept together)") else paste0(" groups of about ", round(n / nrow(grp)), " patients"), " ranked by predicted risk (circles; bars, 95% Wilson intervals); blue, lowess smooth of the outcome on the predicted risk (drawn between the 2nd and 98th percentiles of predicted risk); ",
  "dashed, perfect calibration. Calibration intercept ", ci(icpt, icpt_ci), " and slope ", ci(slope, slope_ci),
  " from logistic recalibration (ideal 0 and 1", if (n_edge) paste0("; ", n_edge, if (n_edge == 1) " patient" else " patients", " with a predicted risk of exactly 0 or 1 left out, as their log-odds are infinite") else "", "); observed/expected events ", num(oe), "; C statistic (area under the ROC curve) ", num(c_stat),
  "; Brier score ", num(brier), ". ", if (length(judge)) paste0(ev(paste(judge, collapse = "; ")), ". ") else if (diff(slope_ci) > 0.8) "Neither differs clearly from its ideal value, but the intervals are wide, so these data say little about calibration. " else "Neither differs clearly from its ideal value. ",
  "b, Predicted risks of patients with ", EVENT_NAME, " (above the line) and without (below), each as a percentage of its own group, in bins of ", num(bw), " percentage points. ",
  if (n_in > n) paste0(n_in - n, " of ", n_in, if (n_in - n == 1) " rows was" else " rows were", " excluded for a missing or non-numeric value. ") else "",
  if (demo) "Data: Pima Indian women tested for diabetes (Smith et al., 1988), as split into training and test sets in R's MASS package (Venables and Ripley)." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
