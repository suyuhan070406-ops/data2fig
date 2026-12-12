## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Treatment response per patient: a, waterfall plot of the best change in tumour size
##  (one bar per patient, sorted, RECIST lines at +20% and -30%); b, swimmer plot of the
##  time on treatment (one bar per patient, arrow = still on treatment), coloured alike.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = a SIMULATED demo trial of 30 patients (not data)
## Your CSV: one row per patient
PATIENT_COL  <- "patient"        # patient identifier
CHANGE_COL   <- "best_change"    # best change in the sum of target lesions from baseline, in % (-100 to ...)
TIME_COL     <- "months"         # time on treatment
ONGOING_COL  <- "ongoing"        # 1 = still on treatment at data cut-off (arrow), 0 = stopped; NULL = none
RESPONSE_COL <- NULL             # best overall response (CR, PR, SD, PD); NULL = from CHANGE_COL by RECIST size rules
TIME_UNIT    <- "months"
TRIAL_NAME   <- NULL             # what the patients received, for the legend, e.g. "drug X in a phase 2 trial"

## =========================================================================
##  5. The figure: waterfall and swimmer plots. Reading and cleaning is the only part
##     that differs by MODE. Response from size alone (RECIST 1.1 target lesions): -100%
##     complete response, -30% or less partial, +20% or more progressive disease, else stable;
##     an explicit RESPONSE_COL is used as given. Demo: simulated, not data.  (183 x 95 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  set.seed(20261207); n0 <- 30
  ch <- round(pmin(60, pmax(-100, stats::rnorm(n0, -15, 35))), 1); ch[c(4, 17)] <- -100
  mo <- round(pmin(36, pmax(0.5, stats::rexp(n0, 1 / 8) * ifelse(ch <= -30, 2.2, ifelse(ch >= 20, 0.5, 1)))), 1)
  input <- data.frame(patient = sprintf("P%02d", seq_len(n0)), best_change = ch, months = mo, ongoing = as.integer(ch <= -30 & stats::runif(n0) < 0.6))
  message("Using a SIMULATED demo trial (not data)")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(TRIAL_NAME)) TRIAL_NAME <- if (demo) "a simulated trial (not data)" else "the trial"
cols <- c(PATIENT_COL, CHANGE_COL, TIME_COL, ONGOING_COL, RESPONSE_COL)
need_cols <- function(have) { miss <- setdiff(cols, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ", paste(have, collapse = ", "), "; set the column names at the top; nothing was saved.") }

## ---- 5a. Read and clean (the only part that differs by MODE) -------------------------------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT CAST(%s AS VARCHAR) AS patient, TRY_CAST(%s AS DOUBLE) AS change, TRY_CAST(%s AS DOUBLE) AS time, %s AS ongoing, %s AS response FROM raw_data",
    qi(PATIENT_COL), qi(CHANGE_COL), qi(TIME_COL), if (is.null(ONGOING_COL)) "'0'" else sprintf("lower(trim(CAST(%s AS VARCHAR)))", qi(ONGOING_COL)),
    if (is.null(RESPONSE_COL)) "CAST(NULL AS VARCHAR)" else sprintf("UPPER(TRIM(CAST(%s AS VARCHAR)))", qi(RESPONSE_COL))))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  pts <- DBI::dbGetQuery(con, "SELECT patient, change, time, ongoing, response FROM obs WHERE patient IS NOT NULL AND isfinite(change) AND isfinite(time) ORDER BY patient")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE, colClasses = setNames("character", PATIENT_COL))
  need_cols(names(raw)); n_in <- nrow(raw)
  og <- if (is.null(ONGOING_COL)) rep("0", nrow(raw)) else tolower(trimws(as.character(raw[[ONGOING_COL]])))
  pts <- data.frame(patient = as.character(raw[[PATIENT_COL]]), change = suppressWarnings(as.numeric(raw[[CHANGE_COL]])), time = suppressWarnings(as.numeric(raw[[TIME_COL]])),
                    ongoing = og, response = if (is.null(RESPONSE_COL)) NA_character_ else toupper(trimws(as.character(raw[[RESPONSE_COL]]))))
  pts <- pts[!is.na(pts$patient) & is.finite(pts$change) & is.finite(pts$time), ]; pts <- pts[order(pts$patient, method = "radix"), ]
}
rownames(pts) <- NULL; n <- nrow(pts)
og_txt <- ifelse(is.na(pts$ongoing), "", as.character(pts$ongoing))
yes <- og_txt %in% c("1", "1.0", "yes", "y", "true"); no <- og_txt %in% c("0", "0.0", "no", "n", "false", "")
if (any(!yes & !no)) stop("D2F-E1001: ", "ONGOING_COL must hold 1/0 (or yes/no, true/false); found: ", paste(unique(og_txt[!yes & !no]), collapse = ", "), "; nothing was saved.")
n_og_na <- sum(og_txt == ""); pts$ongoing <- as.integer(yes)
message(sprintf("[%s mode] rows read: %d; %d complete patients", toupper(MODE), n_in, n))
if (n < 3) stop("D2F-E3001: ", "Fewer than 3 complete patients; nothing was saved.")
if (anyDuplicated(pts$patient)) stop("D2F-E2005: ", "Patient ", pts$patient[duplicated(pts$patient)][1], " has more than one row; give one row per patient (the best change); nothing was saved.")
if (any(pts$change < -100)) stop("D2F-E1001: ", "A change below -100% is impossible for tumour size; check CHANGE_COL; nothing was saved.")
if (any(pts$time < 0)) stop("D2F-E1001: ", "Negative time on treatment; check TIME_COL; nothing was saved.")
if (n > 80) stop("D2F-E2005: ", "More than 80 patients cannot be shown one bar each at this size; nothing was saved.")

## ---- 5b. Response categories (same in both modes) -----------------------------------------------------
lv <- c("CR", "PR", "SD", "PD"); full <- c(CR = "Complete response", PR = "Partial response", SD = "Stable disease", PD = "Progressive disease")
if (is.null(RESPONSE_COL)) pts$response <- ifelse(pts$change <= -100, "CR", ifelse(pts$change <= -30, "PR", ifelse(pts$change >= 20, "PD", "SD")))
if (any(!pts$response %in% lv)) stop("D2F-E1001: ", "RESPONSE_COL must hold CR, PR, SD or PD; found: ", paste(unique(setdiff(pts$response, lv)), collapse = ", "), "; nothing was saved.")
pts$resp <- factor(full[pts$response], levels = full)
odd <- sum(pts$response %in% c("CR", "PR") & pts$change > -30)   # responders with little shrinkage
ord_w <- pts$patient[order(-pts$change, pts$patient, method = "radix")]; ord_s <- pts$patient[order(pts$time, pts$patient, method = "radix")]
cols_r <- setNames(c(nature_pal[["blue"]], nature_pal[["sky"]], nature_pal[["grey_mid"]], nature_pal[["vermillion"]]), full)
cnt <- table(factor(pts$response, levels = lv)); orr <- (cnt[["CR"]] + cnt[["PR"]]) / n
ci <- stats::binom.test(cnt[["CR"]] + cnt[["PR"]], n)$conf.int

## ---- 5c. Draw --------------------------------------------------------------------------------------
W <- 183; H <- 95; num <- function(v, d = 3) sub("^-", "\u2212", as.character(signif(v, d)))
pw <- transform(pts, x = match(patient, ord_w))
ax_c <- nice_axis(c(pts$change, 20, -100))
p_a <- ggplot(pw, aes(x, change, fill = resp)) + geom_col(width = 0.8) +
  geom_hline(yintercept = c(20, -30), colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5), linetype = "22") +
  geom_hline(yintercept = 0, colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
  scale_fill_manual(values = cols_r, drop = TRUE, name = NULL) +
  scale_x_continuous(breaks = NULL, expand = c(0.01, 0)) + scale_y_continuous(breaks = ax_c$breaks, limits = ax_c$limits, expand = c(0, 0), labels = label_minus()) +
  labs(x = "Patients, ordered by best change", y = "Best change in tumour size (%)") + theme_nature() +
  theme(legend.position = "top", legend.key.size = grid::unit(2.2, "mm"), plot.margin = margin(1, 3, 1, 1, "mm"))
ps <- transform(pts, y = match(patient, ord_s))
ax_t <- nice_axis(c(0, pts$time * 1.06), include_zero = TRUE)
arr <- ps[ps$ongoing == 1, ]
p_b <- ggplot(ps) + geom_rect(aes(xmin = 0, xmax = time, ymin = y - 0.32, ymax = y + 0.32, fill = resp)) +
  (if (nrow(arr)) geom_segment(data = arr, aes(x = time, xend = time + 0.05 * diff(ax_t$limits), y = y, yend = y), colour = nature_pal[["ink"]],
                               linewidth = pt_line(0.5), arrow = grid::arrow(length = grid::unit(0.9, "mm"), type = "closed", angle = 25))) +
  scale_fill_manual(values = cols_r, drop = TRUE, guide = "none") +
  scale_x_continuous(breaks = ax_t$breaks, limits = ax_t$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = if (n <= 40) seq_len(n) else NULL, labels = if (n <= 40) ord_s else NULL, expand = c(0, 0.6)) +
  labs(x = paste0("Time on treatment (", TIME_UNIT, ")"), y = if (n > 40) "Patients, ordered by time on treatment" else NULL) + theme_nature() +
  theme(plot.margin = margin(1, 3, 1, 1, "mm"))
fig <- p_a + p_b + plot_layout(widths = c(1.4, 1)) + plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_waterfall_swimmer_", MODE)
nature_check(list(p_a, p_b), W, H)
save_nature(fig, name, W, H)
write_source(pts[, c("patient", "change", "time", "ongoing", "response")], file.path("nature_figures", paste0(name, "_source_data.csv")))
legend_txt <- paste0("Fig. | Response of ", n, " patients in ", TRIAL_NAME, ". ",
  "a, Best change in the sum of target lesions from baseline, one bar per patient; dashed lines at +20% and \u221230%. ",
  "b, Time on treatment per patient", if (n > 40) " (patient labels left out: too many to read)" else "", if (nrow(arr)) "; arrows, still on treatment at data cut-off" else "",
  if (n_og_na) paste0(" (", n_og_na, " without an entry counted as stopped)") else "", ". ",
  "Colours give the best overall response", if (is.null(RESPONSE_COL)) " classified from size alone by RECIST 1.1 thresholds (new lesions and non-target disease are not considered)" else "", ": ",
  paste0(tolower(full), " ", cnt[lv], collapse = ", "), ". ", if (odd) paste0(odd, if (odd == 1) " patient is" else " patients are", " given a complete or partial response with less than 30% shrinkage: check RESPONSE_COL. ") else "", "Objective response rate ", num(100 * orr), "% (95% CI ", num(100 * ci[1]), " to ", num(100 * ci[2]), "%, exact binomial). ",
  if (n_in > n) paste0(n_in - n, " of ", n_in, if (n_in - n == 1) " rows was" else " rows were", " excluded for a missing value. ") else "",
  if (demo) "The demo values are simulated by the script to show the layout; they are not data." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
