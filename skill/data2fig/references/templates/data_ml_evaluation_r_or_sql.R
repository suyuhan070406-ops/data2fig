## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (MASS::Pima.tr and Pima.te)
## Your CSV: one row per case, with an outcome column holding exactly two values (read as
## text, e.g. Yes/No or 0/1), numeric predictor columns (any units) and a split column saying
## "train" or "test" in every row. Rows missing any of these fields are excluded and counted
## per field; the script stops with a message if a column is missing or not of this kind.
OUTCOME   <- "type"                          # outcome column (two values)
POSITIVE  <- "Yes"                           # value of OUTCOME that is the positive class
FEATURES  <- c("glu", "bmi", "ped", "age")   # numeric predictor columns of the logistic regression
SPLIT     <- "set"                           # column with "train" or "test"
THRESHOLD <- NULL    # a case is called positive when its predicted probability is at least this; NULL = the value that maximises Youden's J on the training set
## Wording (NULL = the demo's wording for the demo, neutral wording built from your columns)
CLASS_NAMES   <- NULL   # c(negative, positive) as shown in the figure, e.g. c("No diabetes", "Diabetes")
FEATURE_NAMES <- NULL   # one legend name per FEATURES column, e.g. c("plasma glucose", "body-mass index", ...)
CASES         <- NULL   # what one row is, plural, e.g. "patients"
OUTCOME_NAME  <- NULL   # what the classifier predicts, for the legend title, e.g. "diabetes"
PROB_LABEL    <- NULL   # x-axis title of panel c, e.g. "Predicted probability of diabetes"


## =========================================================================
##  5. The figure: evaluating a binary classifier on held-out cases
##     Message: how well a logistic regression fitted to the training rows
##     separates the two classes in the test rows (AUC in the legend).
##     a, ROC curve; b, confusion matrix at the threshold; c, predicted
##     probabilities by true class (histograms).                (183 x 62 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("patchwork", quietly = TRUE))
  install.packages("patchwork", repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  input <- rbind(data.frame(MASS::Pima.tr, set = "train"), data.frame(MASS::Pima.te, set = "test"))
  input$type <- as.character(input$type)
  message("Using the built-in demo data: MASS::Pima.tr (training) and MASS::Pima.te (test)")
} else message("Reading data from ", normalizePath(DATA_FILE))
fields <- c(OUTCOME, FEATURES, SPLIT)
if (anyDuplicated(fields)) stop("D2F-E1001: ", "OUTCOME, FEATURES and SPLIT must name different columns.")
need_cols <- function(have) {
  miss <- setdiff(fields, have)
  if (length(miss)) stop("D2F-E2001: ", sprintf("Column(s) %s not found in the data (it has: %s). Set OUTCOME, FEATURES and SPLIT in the header.",
                                 paste(miss, collapse = ", "), paste(have, collapse = ", ")))
}
xs <- paste0("x", seq_along(FEATURES))          # internal predictor names (any column name works)

## ---- 5a. Read, check and split (the only part that differs by MODE) -------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(x) paste0('"', gsub('"', '""', x), '"')
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  if (!demo)   # outcome and split read as text, as in R mode (DuckDB would turn Yes/No into true/false)
    DBI::dbExecute(con, sprintf(
      "CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], types = {%s})",
      gsub("'", "''", normalizePath(DATA_FILE)),
      paste(sprintf("'%s': 'VARCHAR'", gsub("'", "''", c(OUTCOME, SPLIT))), collapse = ", ")))
  q1 <- function(sql) unlist(DBI::dbGetQuery(con, sql))
  n_in <- q1("SELECT COUNT(*) FROM raw_data")
  na_n <- q1(paste0("SELECT ", paste(sprintf("COUNT(*) - COUNT(%s)", qi(fields)), collapse = ", "), " FROM raw_data"))
  bad_num <- q1(paste0("SELECT ", paste(sprintf("COUNT(%1$s) - COUNT(TRY_CAST(%1$s AS DOUBLE))", qi(FEATURES)),
                                        collapse = ", "), " FROM raw_data"))
  yvals <- DBI::dbGetQuery(con, sprintf("SELECT DISTINCT CAST(%1$s AS VARCHAR) AS v FROM raw_data WHERE %1$s IS NOT NULL",
                                        qi(OUTCOME)))$v
  sp <- sprintf("lower(trim(CAST(%s AS VARCHAR)))", qi(SPLIT))
  bad_split <- q1(sprintf("SELECT COUNT(*) FROM raw_data WHERE %s NOT IN ('train', 'test')", sp))
  d <- DBI::dbGetQuery(con, sprintf("
    SELECT CAST(CAST(%s AS VARCHAR) = '%s' AS INTEGER) AS y, %s, %s AS split
    FROM raw_data WHERE %s IS NOT NULL AND %s AND %s IN ('train', 'test')
    ORDER BY split, y, %s",
    qi(OUTCOME), gsub("'", "''", POSITIVE),
    paste(sprintf("TRY_CAST(%s AS DOUBLE) AS %s", qi(FEATURES), xs), collapse = ", "), sp, qi(OUTCOME),
    paste(sprintf("TRY_CAST(%s AS DOUBLE) IS NOT NULL", qi(FEATURES)), collapse = " AND "), sp,
    paste(xs, collapse = ", ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  if (demo) raw <- read_input(input) else {
    need_cols(names(read.csv(DATA_FILE, nrows = 1, check.names = FALSE)))
    raw <- read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE,   # outcome and split as text
                    colClasses = setNames(c("character", "character"), c(OUTCOME, SPLIT)))
  }
  need_cols(names(raw))
  n_in <- nrow(raw)
  na_n <- vapply(fields, function(f) sum(is.na(raw[[f]])), numeric(1))
  num <- lapply(FEATURES, function(f) suppressWarnings(as.numeric(raw[[f]])))
  bad_num <- mapply(function(v, f) sum(!is.na(raw[[f]]) & is.na(v)), num, FEATURES)
  yv <- as.character(raw[[OUTCOME]]); sv <- tolower(trimws(as.character(raw[[SPLIT]])))
  yvals <- unique(yv[!is.na(yv)])
  bad_split <- sum(!is.na(sv) & !sv %in% c("train", "test"))
  k <- !is.na(yv) & sv %in% c("train", "test") & Reduce(`&`, lapply(num, function(v) !is.na(v)))
  d <- data.frame(y = as.integer(yv[k] == POSITIVE), setNames(lapply(num, function(v) v[k]), xs), split = sv[k])
  d <- d[do.call(order, c(list(d$split, d$y), unname(as.list(d[xs])))), ]
}
rownames(d) <- NULL
names(na_n) <- fields; names(bad_num) <- FEATURES
if (any(bad_num > 0))
  stop("D2F-E2002: ", sprintf("Predictor column(s) with values that are not numbers: %s. FEATURES must be numeric columns.",
               paste(sprintf("%s (%d rows)", FEATURES[bad_num > 0], as.integer(bad_num[bad_num > 0])), collapse = ", ")))
if (length(yvals) != 2 || !POSITIVE %in% yvals)
  stop("D2F-E2001: ", sprintf("Column %s must hold exactly two values, one of them POSITIVE = \"%s\"; it has: %s.",
               OUTCOME, POSITIVE, paste(sort(yvals), collapse = ", ")))
neg_value <- setdiff(yvals, POSITIVE)
message(sprintf("[%s mode] rows read: %d; missing values: %s; split value other than train/test: %d; ",
                toupper(MODE), as.integer(n_in), paste(sprintf("%s %d", fields, as.integer(na_n)), collapse = ", "),
                as.integer(bad_split)),
        sprintf("rows excluded: %d (a row can miss several fields); used: %d (train %d, test %d)",
                as.integer(n_in - nrow(d)), nrow(d), sum(d$split == "train"), sum(d$split == "test")))
tab <- table(factor(d$split, c("train", "test")), factor(d$y, 0:1))
if (any(tab < 2))
  stop("D2F-E3001: ", "The training rows and the test rows each need at least two cases of each class (counts: ",
       paste(sprintf("%s/%s %d", rep(rownames(tab), 2), rep(c(neg_value, POSITIVE), each = 2), tab), collapse = ", "), ").")

## Wording: the header settings, or the demo's terms, or neutral terms from your columns
if (is.null(CLASS_NAMES)) CLASS_NAMES <- if (demo) c("No diabetes", "Diabetes") else paste(OUTCOME, "=", c(neg_value, POSITIVE))
if (is.null(FEATURE_NAMES)) FEATURE_NAMES <- if (demo) c("plasma glucose", "body-mass index",
                                                       "diabetes pedigree function", "age") else FEATURES
if (is.null(CASES)) CASES <- if (demo) "women" else "cases"
if (is.null(OUTCOME_NAME)) OUTCOME_NAME <- if (demo) "diabetes" else OUTCOME
if (is.null(PROB_LABEL)) PROB_LABEL <- paste("Predicted probability of", if (demo) "diabetes" else CLASS_NAMES[2])
if (length(CLASS_NAMES) != 2 || anyDuplicated(CLASS_NAMES)) stop("D2F-E1001: ", "CLASS_NAMES needs two different names: c(negative, positive).")
if (length(FEATURE_NAMES) != length(FEATURES)) stop("D2F-E1001: ", "FEATURE_NAMES needs one name per FEATURES column.")

## ---- 5b. Model, threshold, ROC, AUC with bootstrap CI, confusion matrix -----
train <- d[d$split == "train", ]; test <- d[d$split == "test", ]
m <- glm(reformulate(xs, "y"), family = binomial, data = train)
p_train <- predict(m, train, type = "response"); p <- unname(predict(m, test, type = "response"))
roc <- function(y, s) {
  o <- order(-s); y <- y[o]; s <- s[o]
  tp <- cumsum(y); fp <- cumsum(1 - y); last <- c(diff(s) != 0, TRUE)
  data.frame(fpr = c(0, fp[last] / sum(1 - y)), tpr = c(0, tp[last] / sum(y)), threshold = c(Inf, s[last]))
}
if (is.null(THRESHOLD)) {                             # Youden's J = sensitivity + specificity - 1
  rt <- roc(train$y, p_train)[-1, ]
  thr <- rt$threshold[which.max(rt$tpr - rt$fpr)]
  thr_how <- " (the value that maximises Youden's J, sensitivity + specificity \u2212 1, on the training set)"
} else { thr <- THRESHOLD; thr_how <- "" }
auc <- function(y, s) {                              # Mann-Whitney form of the AUC
  r <- rank(s); n1 <- sum(y == 1); n0 <- sum(y == 0)
  (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}
rc <- roc(test$y, p); a <- auc(test$y, p)
set.seed(2026)
boot <- replicate(2000, { i <- sample(nrow(test), replace = TRUE); auc(test$y[i], p[i]) })
a_ci <- quantile(boot, c(0.025, 0.975), na.rm = TRUE)   # a resample with one class gives no AUC
pred <- as.integer(p >= thr)
cm <- as.data.frame(table(true_class = factor(test$y, 0:1, CLASS_NAMES),
                          predicted_class = factor(pred, 0:1, CLASS_NAMES)), responseName = "n")
acc <- mean(pred == test$y); sens <- mean(pred[test$y == 1] == 1); spec <- mean(pred[test$y == 0] == 0)
bw <- if (nrow(test) >= 200) 0.05 else 0.1; nb <- round(1 / bw)
bin <- pmin(floor(p / bw), nb - 1)
hist_df <- do.call(rbind, lapply(0:1, function(g) {
  cnt <- tabulate(bin[test$y == g] + 1, nb)
  data.frame(true_class = CLASS_NAMES[g + 1], bin_from = (seq_len(nb) - 1) * bw, bin_to = seq_len(nb) * bw,
             n = cnt, proportion = cnt / sum(test$y == g))
}))
hist_df$true_class <- factor(hist_df$true_class, CLASS_NAMES)

## ---- 5c. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]; br <- seq(0, 1, 0.25); lab01 <- c("0", "0.25", "0.50", "0.75", "1.00")
p_roc <- ggplot(rc, aes(fpr, tpr)) +
  geom_abline(slope = 1, intercept = 0, linetype = "22", linewidth = pt_line(0.5), colour = nature_pal[["grey_mid"]]) +
  geom_step(colour = nature_pal[["blue"]], linewidth = pt_line(0.75), direction = "vh") +
  scale_x_continuous(breaks = br, limits = c(0, 1), expand = c(0, 0), labels = lab01) +
  scale_y_continuous(breaks = br, limits = c(0, 1), expand = c(0, 0), labels = lab01) +
  coord_cartesian(clip = "off") +                    # the curve along the frame is drawn at full width
  labs(x = "False-positive rate", y = "True-positive rate") +
  theme_nature() + theme(plot.margin = margin(1, 4, 1, 1, "mm"))
p_cm <- ggplot(cm, aes(predicted_class, true_class)) +
  geom_tile(aes(fill = n), colour = "white", linewidth = pt_line(0.5)) +
  geom_text(aes(label = n), size = pt_text(NATURE$text_pt), family = FONT, colour = ink) +
  scale_fill_gradient(low = nature_pal[["grey_pale"]], high = tint(nature_pal[["grey_dark"]], 0.45),
                      limits = c(0, max(cm$n)), guide = "none") +   # shading = count (said in the legend)
  scale_y_discrete(limits = rev) +
  labs(x = "Predicted class", y = "True class") +
  theme_nature() + theme(axis.line = element_blank(), axis.ticks = element_blank())
cls <- setNames(c(tint(nature_pal[["grey_dark"]], 0.35), tint(nature_pal[["blue"]], 0.25)), CLASS_NAMES)
## y axis from the tallest bar, at most 5 labels (each class panel is only about 22 mm tall)
ay <- nice_axis(c(0, max(hist_df$proportion)), n = 3, include_zero = TRUE)
if (length(ay$breaks) > 5) ay$breaks <- ay$breaks[seq(1, length(ay$breaks), 2)]
ay$limits <- c(0, max(c(ay$breaks, max(hist_df$proportion) * 1.02)))
p_hist <- ggplot(hist_df[hist_df$n > 0, ]) +
  geom_rect(aes(xmin = bin_from, xmax = bin_to, ymin = 0, ymax = proportion, fill = true_class),
            colour = "white", linewidth = pt_line(0.25)) +
  geom_vline(xintercept = thr, linetype = "22", linewidth = pt_line(0.5), colour = nature_pal[["grey_dark"]]) +
  facet_wrap(~true_class, ncol = 1) +
  scale_fill_manual(values = cls, guide = "none") +
  scale_x_continuous(breaks = br, limits = c(0, 1), expand = c(0, 0), labels = lab01) +
  scale_y_continuous(breaks = ay$breaks, limits = ay$limits, expand = c(0, 0),
                     labels = function(b) ifelse(abs(b) < 1e-12, "0", format(b, trim = TRUE))) +
  labs(x = PROB_LABEL, y = "Proportion within class") +
  theme_nature() + theme(strip.text = element_text(size = NATURE$small_pt, face = "plain", hjust = 0,
                                                   margin = margin(0.3, 0, 0.6, 0, "mm")),
                         panel.spacing = unit(1.5, "mm"), plot.margin = margin(1, 4, 1, 1, "mm"))
fig <- p_roc + p_cm + p_hist + plot_layout(widths = c(1, 0.85, 1)) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_ml_evaluation_", MODE)
nature_check(list(p_roc, p_cm, p_hist), 183, 62)
save_nature(fig, name, 183, 62)
src <- function(part) file.path("nature_figures", paste0(name, "_source_data", part, ".csv"))
write_source(data.frame(true_class = CLASS_NAMES[test$y + 1], predicted_probability = p,
                        predicted_class = CLASS_NAMES[pred + 1]), src(""))          # one row per test case
write_source(rc, src("_roc"))
write_source(cm, src("_confusion"))
write_source(hist_df, src("_histogram"))
write_source(data.frame(
  result = c("n_train", "n_test", "auc", "auc_ci_low", "auc_ci_high", "threshold", "accuracy", "sensitivity", "specificity"),
  value = c(nrow(train), nrow(test), a, a_ci[[1]], a_ci[[2]], thr, acc, sens, spec)), src("_summary"))
pct <- function(x) sprintf("%.0f%%", 100 * x)
legend_txt <- paste0("Fig. | A logistic-regression classifier of ", OUTCOME_NAME,
  sprintf(" reaches an AUC of %.2f on held-out %s. ", a, CASES),
  "Logistic regression of the class on ",
  if (length(FEATURE_NAMES) > 1) paste(paste(head(FEATURE_NAMES, -1), collapse = ", "), "and", tail(FEATURE_NAMES, 1))
  else FEATURE_NAMES, ", fitted to ", nrow(train), " ",
  CASES, " (training set) and evaluated on ", nrow(test), " others (test set)",
  if (n_in > nrow(d)) sprintf("; %d of %d rows were excluded for missing or invalid values", as.integer(n_in - nrow(d)),
                              as.integer(n_in)), ". ",
  "a, Receiver operating characteristic curve on the test set; dashed diagonal, chance. ",
  sprintf("AUC = %.2f (95%% percentile bootstrap CI %.2f\u2013%.2f; 2,000 resamples of the test set). ", a, a_ci[[1]], a_ci[[2]]),
  "b, Confusion matrix of the test set at a predicted-probability threshold of ", sprintf("%.2f", thr), thr_how,
  ": rows, true class; columns, predicted class; each cell gives the number of ", CASES,
  ", and its shading scales with the same number (pale to dark grey). Accuracy ", pct(acc), ", sensitivity ", pct(sens),
  ", specificity ", pct(spec), ". c, Histograms of test-set predicted probabilities, one per true class (grey, ",
  CLASS_NAMES[1], ", n = ", sum(test$y == 0), "; blue, ", CLASS_NAMES[2], ", n = ", sum(test$y == 1),
  sprintf("; bins of %.2f from 0; bar height, proportion of that class); dashed line, the threshold.", bw),
  if (demo) paste0(" Data: MASS::Pima.tr and Pima.te, the 532 complete records of Pima Indian women aged 21 or over ",
                   "tested for diabetes by the US National Institute of Diabetes and Digestive and Kidney Diseases; ",
                   "4 of the 7 recorded predictors are used.")
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
