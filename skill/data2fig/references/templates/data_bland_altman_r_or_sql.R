## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Agreement between two measurement methods (Bland-Altman): a, one method against the
##  other with the line of equality; b, the difference against the mean of the two, with
##  the mean difference (bias), the 95% limits of agreement and their confidence intervals.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = built-in demo: peak expiratory flow of 17 adults
                     # measured with a Wright and a mini Wright meter (Bland and Altman, Lancet 1986; ISwR::wright)
## Your CSV: one row per subject, one column per method (each subject measured once by each)
METHOD_A_COL  <- "std.wright"    # the reference or first method
METHOD_B_COL  <- "mini.wright"   # the second method; the difference is B minus A
METHOD_A_NAME <- NULL            # names for the axes and legend, e.g. "Wright meter"; NULL = column names
METHOD_B_NAME <- NULL
UNIT          <- NULL            # unit of the measurement, e.g. "l/min"
PERCENT       <- FALSE           # TRUE: show the difference as a percentage of the mean (when it grows with the size)

## =========================================================================
##  5. The figure: method comparison. Reading and cleaning is the only part that
##     differs by MODE; then, the same in both modes: bias, 95% limits of agreement
##     (bias +/- 1.96 SD) with 95% confidence intervals (Bland and Altman 1999: SE of a
##     limit about SD x sqrt(3/n)), and a test for proportional bias (difference on mean).
##     Demo message: the mini meter agrees with the standard one within about 80 l/min.
##                                                              (183 x 75 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  if (!requireNamespace("ISwR", quietly = TRUE)) install.packages("ISwR", repos = cran_repos())
  input <- as.data.frame(get(utils::data("wright", package = "ISwR", envir = environment())))
  message("Using the built-in demo data: ISwR::wright")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(METHOD_A_NAME)) METHOD_A_NAME <- if (demo) "Wright peak flow meter" else METHOD_A_COL
if (is.null(METHOD_B_NAME)) METHOD_B_NAME <- if (demo) "Mini Wright meter" else METHOD_B_COL
if (is.null(UNIT)) UNIT <- if (demo) "l/min" else ""
need_cols <- function(have) { miss <- setdiff(c(METHOD_A_COL, METHOD_B_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ", paste(have, collapse = ", "),
                         "; set METHOD_A_COL and METHOD_B_COL at the top; nothing was saved.") }

## ---- 5a. Read and clean (the only part that differs by MODE) -------------------------------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT TRY_CAST(%s AS DOUBLE) AS a, TRY_CAST(%s AS DOUBLE) AS b FROM raw_data", qi(METHOD_A_COL), qi(METHOD_B_COL)))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  pts <- DBI::dbGetQuery(con, "SELECT a, b FROM obs WHERE isfinite(a) AND isfinite(b) ORDER BY a, b")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE)
  need_cols(names(raw)); n_in <- nrow(raw)
  pts <- data.frame(a = suppressWarnings(as.numeric(raw[[METHOD_A_COL]])), b = suppressWarnings(as.numeric(raw[[METHOD_B_COL]])))
  pts <- pts[is.finite(pts$a) & is.finite(pts$b), ]; pts <- pts[order(pts$a, pts$b, method = "radix"), ]
}
rownames(pts) <- NULL; n <- nrow(pts)
message(sprintf("[%s mode] rows read: %d; %d complete pairs", toupper(MODE), n_in, n))
if (n < 10) stop("D2F-E3001: ", "Fewer than 10 complete pairs; limits of agreement need more; nothing was saved.")

## ---- 5b. Agreement statistics (same in both modes) ---------------------------------------------------
pts$mean <- (pts$a + pts$b) / 2
if (PERCENT && any(pts$mean <= 0)) stop("D2F-E1001: ", "PERCENT needs positive measurements; nothing was saved.")
pts$diff <- if (PERCENT) 100 * (pts$b - pts$a) / pts$mean else pts$b - pts$a
bias <- mean(pts$diff); s <- stats::sd(pts$diff)
if (!is.finite(s) || s <= 1e-9 * max(1, abs(pts$mean))) stop("D2F-E2005: ", "The two methods differ by the same amount on every row (SD of the differences is 0): limits of agreement are undefined; nothing was saved.")
tq <- stats::qt(0.975, n - 1)
loa <- bias + c(-1, 1) * 1.96 * s
ci_bias <- bias + c(-1, 1) * tq * s / sqrt(n); se_loa <- s * sqrt(3 / n)
ci_lo <- loa[1] + c(-1, 1) * tq * se_loa; ci_hi <- loa[2] + c(-1, 1) * tq * se_loa
pb <- summary(stats::lm(diff ~ mean, data = pts))$coefficients; slope <- pb[2, 1]; p_slope <- pb[2, 4]
out_n <- sum(pts$diff < loa[1] | pts$diff > loa[2])

## ---- 5c. Draw --------------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; H <- if (doc) 150 else 75; num <- function(v, d = 3) sub("^-", "\u2212", formatC(signif(v, d), digits = d, format = "fg", flag = "#"))
u <- if (nzchar(UNIT)) paste0(" (", UNIT, ")") else ""
ax <- nice_axis(c(pts$a, pts$b), n = 5)
ax$limits[1] <- ax$limits[1] - 0.04 * diff(ax$limits)            # a gap at the corner keeps the two first labels apart
p_a <- ggplot(pts, aes(a, b)) +
  geom_abline(intercept = 0, slope = 1, colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5), linetype = "22") +
  geom_point(shape = 21, size = 1.4, fill = tint(nature_pal[["blue"]], 0.4), colour = nature_pal[["blue"]], stroke = pt_stroke(0.4)) +
  scale_x_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0), labels = label_minus()) +
  scale_y_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0), labels = label_minus()) +
  coord_equal() + labs(x = paste0(METHOD_A_NAME, u), y = paste0(METHOD_B_NAME, u)) + theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
ax_m <- nice_axis(pts$mean); ax_d <- nice_axis(c(pts$diff, ci_lo, ci_hi, 0))
bands <- data.frame(ymin = c(ci_lo[1], ci_bias[1], ci_hi[1]), ymax = c(ci_lo[2], ci_bias[2], ci_hi[2]))
p_b <- ggplot(pts, aes(mean, diff)) +
  annotate("rect", xmin = ax_m$limits[1], xmax = ax_m$limits[2], ymin = bands$ymin, ymax = bands$ymax, fill = nature_pal[["grey_pale"]], colour = NA) +
  geom_hline(yintercept = 0, colour = nature_pal[["grey_light"]], linewidth = pt_line(0.5)) +
  geom_hline(yintercept = bias, colour = nature_pal[["ink"]], linewidth = pt_line(0.75)) +
  geom_hline(yintercept = loa, colour = nature_pal[["ink"]], linewidth = pt_line(0.5), linetype = "22") +
  geom_point(shape = 21, size = 1.4, fill = tint(nature_pal[["blue"]], 0.4), colour = nature_pal[["blue"]], stroke = pt_stroke(0.4)) +
  scale_x_continuous(breaks = ax_m$breaks, limits = ax_m$limits, expand = c(0, 0), labels = label_minus()) +
  scale_y_continuous(breaks = ax_d$breaks, limits = ax_d$limits, expand = c(0, 0), labels = label_minus()) +
  labs(x = paste0("Mean of the two methods", u), y = if (PERCENT) "Difference, B \u2212 A (% of mean)" else paste0("Difference, B \u2212 A", u)) +
  theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
fig <- (if (doc) p_a / p_b + plot_layout(heights = c(1, 1)) else p_a + p_b + plot_layout(widths = c(1, 1.5))) + plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

fmt_p <- function(p) if (p >= 0.001) as.character(signif(p, 2)) else { e <- floor(log10(p)); paste0(signif(p / 10^e, 2), " \u00d7 10^\u2212", -e) }
## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_bland_altman_", MODE)
nature_check(list(p_a, p_b), W, H)
save_nature(fig, name, W, H)
write_source(transform(pts, diff = signif(diff, 10), mean = signif(mean, 10)), file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(data.frame(quantity = c("bias", "lower limit", "upper limit"), estimate = c(bias, loa), ci_low = c(ci_bias[1], ci_lo[1], ci_hi[1]), ci_high = c(ci_bias[2], ci_lo[2], ci_hi[2])),
             file.path("nature_figures", paste0(name, "_source_data_limits.csv")))
uu <- if (PERCENT) "%" else if (nzchar(UNIT)) paste0(" ", UNIT) else ""
legend_txt <- paste0("Fig. | Agreement between ", METHOD_A_NAME, " (A) and ", METHOD_B_NAME, " (B) in ", n, " subjects, each measured once by both. ",
  "a, B against A; dashed, the line of equality. b, Difference (B \u2212 A", if (PERCENT) ", as a percentage of the mean" else "", ") against the mean of the two (Bland\u2013Altman plot). ",
  "Solid line, mean difference (bias) ", num(bias), uu, " (95% CI ", num(ci_bias[1]), " to ", num(ci_bias[2]), "); dashed lines, 95% limits of agreement ",
  num(loa[1]), " to ", num(loa[2]), uu, " (bias \u00b1 1.96 SD of the differences); grey bands, their 95% confidence intervals (Bland and Altman, 1999). ",
  out_n, " of ", n, if (out_n == 1) " differences lies" else " differences lie", " outside the limits. ",
  if (p_slope < 0.05) paste0("The difference changes with the size of the measurement (slope ", num(slope), ", P = ", fmt_p(p_slope), "): consider PERCENT or a log scale. ")
  else paste0("No clear change of the difference with size (slope ", num(slope), ", P = ", fmt_p(p_slope), "). "),
  "Whether limits this wide are acceptable is a clinical judgement, not a statistical one. ",
  if (n_in > n) paste0(n_in - n, " of ", n_in, if (n_in - n == 1) " rows was" else " rows were", " excluded for a missing value. ") else "",
  if (demo) "Data: Bland and Altman (Lancet 1986), from R's ISwR package." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
