## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV (see below); NULL = built-in demo data (MASS::Pima.tr and Pima.te combined)
##  Your CSV: one row per case (patient, customer, sample), with
##    - an outcome column (OUTCOME_COL) with exactly two values; POSITIVE names the value
##      that counts as a positive case (compared as text, ignoring case);
##    - two or more numeric predictor columns, in any units (FEATURES, or every numeric
##      column other than the outcome). Text columns other than the outcome are ignored.
##  Rows with a missing value in the outcome or any predictor are excluded and counted
##  per column. Each class needs enough cases for 5-fold cross-validation.
OUTCOME_COL  <- "type"  # column holding the two classes
POSITIVE     <- "Yes"   # value of OUTCOME_COL that is a positive case
FEATURES     <- NULL    # predictor columns, e.g. c("age", "bmi"); NULL = every numeric column except the outcome
OUTCOME_NAME <- NULL    # what is predicted, for the legend, e.g. "churn"; NULL = "diabetes" (demo) or "<OUTCOME_COL> = <POSITIVE>"
CASE_NOUN    <- NULL    # plural noun for one row, e.g. "customers"; NULL = "women" (demo) or "cases"


## =========================================================================
##  5. The figure: four classifiers compared by repeated stratified cross-validation.
##     Message: which classifiers reach the highest cross-validated AUC (mean over
##     repeats with a 95 % DeLong CI; paired DeLong tests in the legend).
##     89 mm wide; the height follows from how far the repeat points stack.
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
REPEATS <- 20; FOLDS <- 5; K <- 15
if (demo) {
  input <- rbind(MASS::Pima.tr, MASS::Pima.te); input$type <- as.character(input$type)
  OUTCOME_COL <- "type"; POSITIVE <- "Yes"; FEATURES <- NULL
  message("Using the built-in demo data: MASS::Pima.tr and Pima.te combined")
} else message("Reading data from ", normalizePath(DATA_FILE))
outcome_name <- if (!is.null(OUTCOME_NAME)) OUTCOME_NAME else if (demo) "diabetes" else
  paste0(OUTCOME_COL, " = ", POSITIVE)
noun <- if (!is.null(CASE_NOUN)) CASE_NOUN else if (demo) "women" else "cases"
pick_features <- function(fields, is_num) {     # predictors: FEATURES, or every numeric column but the outcome
  if (!OUTCOME_COL %in% fields)
    stop("D2F-E2001: ", sprintf("The outcome column '%s' (OUTCOME_COL) is not in the data. Columns found: %s",
                 OUTCOME_COL, paste(fields, collapse = ", ")))
  if (!is.null(FEATURES)) {
    miss <- setdiff(FEATURES, fields)
    if (length(miss)) stop("D2F-E1001: ", "FEATURES not found in the data: ", paste(miss, collapse = ", "))
    bad <- FEATURES[!is_num[match(FEATURES, fields)]]
    if (length(bad)) stop("D2F-E2002: ", "FEATURES must be numeric columns; not numeric: ", paste(bad, collapse = ", "))
    f <- setdiff(FEATURES, OUTCOME_COL)
  } else {
    f <- setdiff(fields[is_num], OUTCOME_COL)
    ignored <- setdiff(fields[!is_num], OUTCOME_COL)
    if (length(ignored)) message("Ignored non-numeric columns: ", paste(ignored, collapse = ", "))
  }
  if (length(f) < 2)
    stop("D2F-E3001: ", sprintf("Need at least two numeric predictor columns besides '%s'; found %d.", OUTCOME_COL, length(f)))
  f
}
q  <- function(v) paste0('"', gsub('"', '""', v), '"')     # SQL identifier
sq <- function(v) paste0("'", gsub("'", "''", v), "'")     # SQL text literal

## ---- 5a. Read, count missing values (the only part that differs by MODE) ----
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  if (!demo)                       # read the outcome as text, as R does (DuckDB would turn Yes/No into true/false)
    DBI::dbExecute(con, sprintf(
      "CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto(%s, nullstr = ['NA', ''], types = {%s: 'VARCHAR'})",
      sq(normalizePath(DATA_FILE)), sq(OUTCOME_COL)))
  info <- DBI::dbGetQuery(con, "DESCRIBE raw_data")
  feat <- pick_features(info$column_name, grepl(
    "^(TINYINT|SMALLINT|INTEGER|BIGINT|HUGEINT|UTINYINT|USMALLINT|UINTEGER|UBIGINT|FLOAT|REAL|DOUBLE|DECIMAL)",
    info$column_type))
  used <- c(OUTCOME_COL, feat)
  na_q <- DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n_in, %s FROM raw_data",
    paste(sprintf("COUNT(*) - COUNT(%s) AS %s", q(used), q(paste0("na_", used))), collapse = ", ")))
  n_in <- na_q$n_in; na_n <- setNames(as.numeric(na_q[1, paste0("na_", used)]), used)
  classes <- DBI::dbGetQuery(con, sprintf(
    "SELECT DISTINCT LOWER(CAST(%1$s AS VARCHAR)) AS v FROM raw_data WHERE %1$s IS NOT NULL", q(OUTCOME_COL)))$v
  d <- DBI::dbGetQuery(con, sprintf(
    "SELECT CAST(LOWER(CAST(%s AS VARCHAR)) = LOWER(%s) AS INTEGER) AS y, %s FROM raw_data WHERE %s",
    q(OUTCOME_COL), sq(POSITIVE),
    paste(sprintf("CAST(%s AS DOUBLE) AS %s", q(feat), paste0("x", seq_along(feat))), collapse = ", "),
    paste(sprintf("%s IS NOT NULL", q(used)), collapse = " AND ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  n_in <- nrow(raw)
  feat <- pick_features(names(raw), vapply(raw, is.numeric, logical(1)))
  used <- c(OUTCOME_COL, feat)
  na_n <- vapply(used, function(v) sum(is.na(raw[[v]])), numeric(1))
  classes <- unique(tolower(as.character(raw[[OUTCOME_COL]][!is.na(raw[[OUTCOME_COL]])])))
  k <- complete.cases(raw[, used])
  d <- data.frame(y = as.integer(tolower(as.character(raw[[OUTCOME_COL]][k])) == tolower(POSITIVE)))
  for (i in seq_along(feat)) d[[paste0("x", i)]] <- as.numeric(raw[[feat[i]]][k])
}
classes <- sort(classes, method = "radix")
if (!tolower(POSITIVE) %in% classes)
  stop("D2F-E1001: ", sprintf("POSITIVE = '%s' is not a value of '%s'. Values found: %s", POSITIVE, OUTCOME_COL,
               paste(head(classes, 10), collapse = ", ")))
if (length(classes) != 2)
  stop("D2F-E1001: ", sprintf("'%s' must have exactly two values; found %d: %s", OUTCOME_COL, length(classes),
               paste(head(classes, 10), collapse = ", ")))
d <- d[do.call(order, unname(as.list(d))), , drop = FALSE]; rownames(d) <- NULL   # same row order in both modes
n_ex <- n_in - nrow(d)
na_txt <- if (any(na_n > 0)) {
  paste(sprintf("%s %d", names(na_n)[na_n > 0], as.integer(na_n[na_n > 0])), collapse = ", ")
} else "none"
xs <- paste0("x", seq_along(feat)); p <- length(feat)
flat <- xs[vapply(xs, function(v) length(unique(d[[v]])) < 2, logical(1))]
if (length(flat)) {
  message("Excluded predictors with no variation: ", paste(feat[match(flat, xs)], collapse = ", "))
  keep <- !xs %in% flat; feat <- feat[keep]; d <- d[c("y", xs[keep])]
  xs <- paste0("x", seq_along(feat)); names(d) <- c("y", xs); p <- length(feat)
  if (p < 2) stop("D2F-E3001: ", "Fewer than two predictors vary: nothing to compare.")
}
n1 <- sum(d$y == 1); n0 <- sum(d$y == 0)
message(sprintf("[%s mode] rows read: %d, used: %d, excluded for missing values: %d (missing per column: %s); %d positive, %d negative",
                toupper(MODE), n_in, nrow(d), n_ex, na_txt, n1, n0))
if (min(n1, n0) < 2 * FOLDS)
  stop("D2F-E3001: ", sprintf("Each class needs at least %d complete rows for %d-fold cross-validation; found %d positive and %d negative.",
               2 * FOLDS, FOLDS, n1, n0))
if (floor(min(n1, n0) * (FOLDS - 1) / FOLDS) <= p + 1)
  stop("D2F-E1001: ", sprintf("Quadratic discriminant analysis needs more than %d cases of each class in every training fold (smaller class: %d rows); set fewer FEATURES.",
               p + 1, min(n1, n0)))

## ---- 5b. Repeated stratified cross-validation, DeLong CIs and tests (identical in both modes) ----
fitpred <- list(
  "Logistic regression" = function(tr, te) predict(glm(y ~ ., binomial, tr), te, type = "response"),
  "Linear discriminant" = function(tr, te) predict(MASS::lda(y ~ ., tr), te)$posterior[, "1"],
  "Quadratic discriminant" = function(tr, te) predict(MASS::qda(y ~ ., tr), te)$posterior[, "1"],
  "k-nearest neighbours" = function(tr, te) {
    mu <- colMeans(tr[, xs]); s <- apply(tr[, xs], 2, sd); s[s == 0] <- 1
    a <- scale(tr[, xs], mu, s); b <- scale(te[, xs], mu, s)
    cl <- class::knn(a, b, factor(tr$y), k = K, prob = TRUE)
    ifelse(cl == "1", attr(cl, "prob"), 1 - attr(cl, "prob")) })
meth <- names(fitpred); m <- length(meth)
delong <- function(y, S) {        # AUCs of the score columns of S and their covariance (DeLong et al. 1988)
  pos <- y == 1; m1 <- sum(pos); m0 <- sum(!pos)
  a <- numeric(ncol(S)); V10 <- matrix(0, m1, ncol(S)); V01 <- matrix(0, m0, ncol(S))
  for (j in seq_len(ncol(S))) {
    tz <- rank(S[, j]); tx <- rank(S[pos, j]); ty <- rank(S[!pos, j])
    a[j] <- (sum(tz[pos]) - m1 * (m1 + 1) / 2) / (m1 * m0)
    V10[, j] <- (tz[pos] - tx) / m0; V01[, j] <- 1 - (tz[!pos] - ty) / m1
  }
  list(auc = a, cov = stats::cov(V10) / m1 + stats::cov(V01) / m0)
}
set.seed(2026)
cv <- lapply(seq_len(REPEATS), function(r) {
  fold <- integer(nrow(d))
  for (cls in 0:1) { i <- which(d$y == cls); fold[i] <- sample(rep_len(seq_len(FOLDS), length(i))) }
  S <- matrix(0, nrow(d), m, dimnames = list(NULL, meth))
  for (mname in meth) for (f in seq_len(FOLDS))
    S[fold == f, mname] <- fitpred[[mname]](d[fold != f, ], d[fold == f, ])
  delong(d$y, S)
})
A <- do.call(rbind, lapply(cv, `[[`, "auc")); colnames(A) <- meth
Sig <- Reduce(`+`, lapply(cv, `[[`, "cov")) / REPEATS        # DeLong covariance, averaged over repeats
dimnames(Sig) <- list(meth, meth)
res <- data.frame(method = rep(meth, each = REPEATS), rep = rep(seq_len(REPEATS), m), auc = as.vector(A))
mu <- colMeans(A); se <- sqrt(diag(Sig)); zq <- qnorm(0.975)
lg <- log(mu / (1 - mu)); se_lg <- se / (mu * (1 - mu))      # CI on the logit scale stays inside 0-1
summ <- data.frame(method = meth, mean_auc = mu, se = se,
                   ci_lo = plogis(lg - zq * se_lg), ci_hi = plogis(lg + zq * se_lg),
                   min_repeat = apply(A, 2, min), max_repeat = apply(A, 2, max), row.names = NULL)
ord <- meth[order(mu)]                                       # bottom to top: lowest mean AUC at the bottom
pr <- t(combn(rev(ord), 2))                                  # every pair, higher-ranked method first
tests <- data.frame(method_a = pr[, 1], method_b = pr[, 2])
tests$difference <- mu[tests$method_a] - mu[tests$method_b]
tests$se <- sqrt(Sig[cbind(tests$method_a, tests$method_a)] + Sig[cbind(tests$method_b, tests$method_b)] -
                 2 * Sig[cbind(tests$method_a, tests$method_b)])
tests$z <- tests$difference / tests$se
tests$p <- 2 * pnorm(-abs(tests$z)); tests$p_holm <- p.adjust(tests$p, "holm")

## ---- 5c. Layout from the data: x axis covers points and CIs; repeats stacked above each row ----
W <- 89; H0 <- 60; ink <- nature_pal[["ink"]]
# x axis: 4-7 labelled ticks; each end tick lies at most 10 % of the data range beyond the
# points and CIs, or at most 2 % inside them (the axis then ends 2 % past the data, so
# its end sits just beyond a labelled tick). Ticks may sit on odd multiples of half a step.
auc_axis <- function(v, max_over = 0.1, max_in = 0.02) {
  r <- range(v); span <- max(diff(r), 1e-6); tol <- 1e-9
  for (s in sort(as.vector(outer(c(1, 2, 2.5, 5), 10^(floor(log10(span)) - 2:0)))))
    for (anchor in c(0, s / 2)) {
      lo <- floor((r[1] - anchor) / s + tol) * s + anchor              # tick at or below the data
      a <- if (r[1] - lo > tol && lo + s - r[1] <= max_in * span) lo + s else lo
      hi <- ceiling((r[2] - anchor) / s - tol) * s + anchor            # tick at or above the data
      b <- if (hi - r[2] > tol && r[2] - (hi - s) <= max_in * span) hi - s else hi
      n <- round((b - a) / s) + 1
      if (n >= 4 && n <= 7 && (r[1] - a) / span <= max_over && (b - r[2]) / span <= max_over) {
        pad <- 0.02 * (max(b, r[2]) - min(a, r[1]))  # a mark exactly at a limit would be cut in half
        lim <- c(if (r[1] - a > tol) a else r[1] - pad, if (b - r[2] > tol) b else r[2] + pad)
        return(list(breaks = round(seq(a, b, length.out = n), 10), limits = lim))
      }
    }
  nice_axis(v)
}
ax <- auc_axis(c(res$auc, summ$ci_lo, summ$ci_hi))
x_title <- sprintf("Cross-validated AUC (%d \u00d7 %d-fold)", REPEATS, FOLDS)
base_plot <- function(yl) {
  ggplot() +
    scale_x_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0)) +
    scale_y_discrete(limits = ord) +                     # rows 1..m; repeats drawn at row + offset
    coord_cartesian(ylim = yl, expand = FALSE) +
    labs(x = x_title, y = NULL) +
    theme_nature() + theme(axis.ticks.y = element_blank(), axis.line.y = element_blank(),
                           plot.margin = margin(1, 3, 1, 1, "mm"))
}
probe <- base_plot(c(0.5, m + 0.5)) + geom_point(aes(x = mu, y = seq_len(m)))
ps <- panel_size_mm(probe, W, H0); pw <- ps$width_mm[1]; fixed_v <- H0 - ps$height_mm[1]
swarm_up <- function(x_mm, dd) {    # lowest height (mm, from 0 upwards) where each point clears the others
  y <- numeric(length(x_mm)); done <- integer(0)
  for (i in order(x_mm)) {
    near <- done[abs(x_mm[done] - x_mm[i]) < dd]
    cand <- sort(c(0, y[near] + sqrt(pmax(dd^2 - (x_mm[near] - x_mm[i])^2, 0))))
    for (c0 in cand) if (all((x_mm[near] - x_mm[i])^2 + (y[near] - c0)^2 >= dd^2 - 1e-9)) break
    y[i] <- c0; done <- c(done, i)
  }
  y
}
PT_REP <- 1.0; PT_MEAN <- 1.4; DD <- 1.2      # point sizes (mm) and centre spacing of the repeat points
GAP <- 1.5                                    # mm from the CI line to the lowest repeat point
res$x_mm <- (res$auc - ax$limits[1]) / diff(ax$limits) * pw
res$up_mm <- NA_real_
for (mname in meth) { k <- res$method == mname; res$up_mm[k] <- swarm_up(res$x_mm[k], DD) }
top_mm <- GAP + max(res$up_mm) + PT_REP / 2                  # highest repeat point above its CI line
pitch <- max(7, top_mm + PT_MEAN / 2 + 1.5)                  # row spacing in mm
yl <- c(1 - 2.5 / pitch, m + (top_mm + 1) / pitch)
H <- ceiling(fixed_v + diff(yl) * pitch)
if (H > NATURE$max_height_mm) stop("D2F-E4003: ", sprintf("The repeat points stack too high (figure %d mm tall).", H))
yl[2] <- yl[2] + (H - fixed_v - diff(yl) * pitch) / pitch    # spend the rounding at the top
res$row <- match(res$method, ord); res$y <- res$row + (GAP + res$up_mm) / pitch
summ$row <- match(summ$method, ord)

## ---- 5d. Draw -------------------------------------------------------------------
fig <- base_plot(yl) +
  geom_errorbar(data = summ, aes(xmin = ci_lo, xmax = ci_hi, y = row), width = 0, orientation = "y",
                linewidth = pt_line(0.5), colour = ink) +
  geom_point(data = res, aes(auc, y), shape = 21, size = PT_REP, fill = nature_pal[["grey_light"]],
             colour = nature_pal[["grey_dark"]], stroke = pt_stroke(0.25)) +
  geom_point(data = summ, aes(mean_auc, row), shape = 21, size = PT_MEAN, fill = nature_pal[["blue"]],
             colour = ink, stroke = pt_stroke(0.5))

## ---- 5e. Check, save, source data, legend ---------------------------------
name <- paste0("fig_benchmark_dots_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
out <- function(part) file.path("nature_figures", paste0(name, "_source_data", part, ".csv"))
write_source(data.frame(method = res$method, repeat_no = res$rep, auc = res$auc, row = res$row, y_drawn = res$y), out(""))
write_source(cbind(summ[c("method", "mean_auc", "se", "ci_lo", "ci_hi", "min_repeat", "max_repeat")],
                   n_positive = n1, n_negative = n0, repeats = REPEATS, folds = FOLDS), out("_summary"))
write_source(tests, out("_tests"))
en <- "\u2013"; minus <- "\u2212"
and_list <- function(x) if (length(x) == 1) x else paste(paste(head(x, -1), collapse = ", "), "and", tail(x, 1))
best <- ord[m]
tied <- tests$method_b[tests$method_a == best & tests$p_holm >= 0.05]
title <- if (length(tied) == m - 1) {
  sprintf("The %d classifiers reach similar cross-validated AUCs (%.3f%s%.3f); no pairwise difference is significant",
          m, min(mu), en, max(mu))
} else if (length(tied)) {
  sprintf("%s has the highest cross-validated AUC (%.3f), not significantly different from %s",
          best, mu[best], and_list(sprintf("%s (%.3f)", tied, mu[tied])))
} else sprintf("%s has the highest cross-validated AUC (%.3f), above every other classifier", best, mu[best])
pair_txt <- paste(sprintf("%s %s %s, %s%.3f (P = %s)", tests$method_a, minus, tests$method_b,
                          ifelse(tests$difference < 0, minus, ""), abs(tests$difference), fmt_p(tests$p_holm)),
                  collapse = "; ")
legend_txt <- paste0(
  "Fig. | ", title, ". Area under the receiver operating characteristic curve (AUC) for predicting ", outcome_name,
  " from ", p, " predictors in ", nrow(d), " ", noun, " (", n1, " positive, ", n0, " negative), estimated by ",
  FOLDS, "-fold stratified cross-validation repeated ", REPEATS, " times with different splits. ",
  "Grey circles, AUC of each repeat (split-to-split variation), stacked upwards above their method so that each ",
  "can be counted; their horizontal position is exact. Blue circles and bars, mean AUC over the repeats and 95% ",
  "confidence interval from DeLong's variance of the out-of-fold AUC averaged over the repeats (logit scale; ",
  "uncertainty from sampling ", noun, ", not from refitting). Differences in mean AUC (paired DeLong test on the ",
  "same out-of-fold predictions, two-sided, Holm-adjusted over ", nrow(tests), " pairs): ", pair_txt, ". ",
  "k-nearest neighbours uses k = ", K, " on predictors standardised within each training fold. ",
  if (n_ex > 0) paste0(n_ex, " of ", n_in, " rows had missing values and were excluded (", na_txt, "). ") else "",
  if (demo) paste0("Predictors: ", paste(feat, collapse = ", "), ". Data: MASS::Pima.tr and Pima.te, the ", nrow(d),
                   " complete records of Pima Indian women tested for diabetes after dropping the mainly missing ",
                   "serum insulin (Smith et al. 1988, via Ripley 1996).")
  else paste0("Predictors: ", paste(feat, collapse = ", "), ". Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
