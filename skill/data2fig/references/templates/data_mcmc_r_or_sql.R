## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Bayesian regression by Markov chain Monte Carlo (random-walk Metropolis, written out
##  in the script): for each predictor, a, the trace of every chain (has it mixed?) and
##  b, the posterior distribution with its 95% credible interval. Convergence (split
##  R-hat, effective sample size) and the maximum-likelihood estimates are in the legend.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo: 189 births (MASS::birthwt; Hosmer and
                     # Lemeshow): low birth weight against smoking and hypertension in pregnancy
## Your CSV: one row per subject
MODEL       <- "logistic"           # "logistic": outcome 0/1 (odds ratios); "linear": numeric outcome
OUTCOME_COL <- "low"                # the outcome column
PREDICTORS  <- c("smoke", "ht")     # 1 to 3 numeric predictor columns (0/1 for yes/no)
LABELS      <- NULL                 # names for the predictors, e.g. c("Smoking", "Hypertension"); NULL = column names
OUTCOME_NAME <- NULL                # the outcome, for the legend, e.g. "low birth weight (< 2.5 kg)"
PRIOR_SD    <- 2.5                  # normal(0, PRIOR_SD) prior on each standardised coefficient (weakly informative)
CHAINS      <- 4                    # number of chains (2 to 6)
ITER        <- 5000                 # iterations per chain, including warm-up
WARMUP      <- 1000                 # warm-up iterations discarded at the start of each chain (shaded)
SEED        <- 20261207             # random seed: the same seed gives the same draws

## =========================================================================
##  5. The figure: Bayesian regression by random-walk Metropolis. Reading and cleaning
##     the data is the only part that differs by MODE (rows are sorted by every column
##     in both modes, so the draws are identical). Predictors are standardised for
##     sampling; results are reported on the original scale. a, c, e: traces;
##     b, d, f: posterior densities with 95% credible intervals.
##     Demo message: smoking about doubles the odds of low birth weight.   (183 x 90 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  for (p in "MASS") if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
  input <- MASS::birthwt; message("Using the built-in demo data: MASS::birthwt")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (!MODEL %in% c("logistic", "linear")) stop("D2F-E1001: ", "MODEL must be \"logistic\" or \"linear\"; nothing was saved.")
if (!length(PREDICTORS) || length(PREDICTORS) > 3 || anyDuplicated(PREDICTORS)) stop("D2F-E1001: ", "PREDICTORS must name 1 to 3 different columns; nothing was saved.")
if (OUTCOME_COL %in% PREDICTORS) stop("D2F-E1001: ", "OUTCOME_COL is also among PREDICTORS; nothing was saved.")
if (!is.null(LABELS) && length(LABELS) != length(PREDICTORS)) stop("D2F-E1001: ", "LABELS must give one name per predictor; nothing was saved.")
if (!CHAINS %in% 2:6) stop("D2F-E1001: ", "CHAINS must be a whole number from 2 to 6; nothing was saved.")
if (!is.numeric(ITER) || !is.numeric(WARMUP) || WARMUP < 100 || ITER < WARMUP + 1000 || ITER > 50000) stop("D2F-E3001: ", "Use WARMUP of at least 100 and ITER at least WARMUP + 1000 (at most 50000); nothing was saved.")
if (!is.numeric(PRIOR_SD) || length(PRIOR_SD) != 1 || PRIOR_SD <= 0) stop("D2F-E1001: ", "PRIOR_SD must be one positive number; nothing was saved.")
if (is.null(LABELS)) LABELS <- if (demo && identical(PREDICTORS, c("smoke", "ht"))) c("Smoking", "Hypertension") else PREDICTORS
if (is.null(OUTCOME_NAME)) OUTCOME_NAME <- if (demo && OUTCOME_COL == "low") "low birth weight (< 2.5 kg)" else OUTCOME_COL
cols <- c(OUTCOME_COL, PREDICTORS)
need_cols <- function(have) { miss <- setdiff(cols, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ", paste(have, collapse = ", "),
                         "; set OUTCOME_COL and PREDICTORS at the top; nothing was saved.") }

## ---- 5a. Read and clean (the only part that differs by MODE) -------------------------------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  if (!demo) DBI::dbExecute(con, sprintf("CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], all_varchar = true)",
                                         gsub("'", "''", normalizePath(DATA_FILE))))      # text in both modes: yes/no and TRUE/FALSE read the same
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  num_sql <- function(c) sprintf("CASE WHEN lower(trim(CAST(%1$s AS VARCHAR))) IN ('yes', 'true') THEN 1.0 WHEN lower(trim(CAST(%1$s AS VARCHAR))) IN ('no', 'false') THEN 0.0
    WHEN isfinite(TRY_CAST(CAST(%1$s AS VARCHAR) AS DOUBLE)) THEN TRY_CAST(CAST(%1$s AS VARCHAR) AS DOUBLE) END", c)
  sel <- paste(sprintf("%s AS v%d", vapply(vapply(cols, qi, ""), num_sql, ""), seq_along(cols)), collapse = ", ")
  DBI::dbExecute(con, paste("CREATE VIEW obs AS SELECT", sel, "FROM raw_data"))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  vs <- paste0("v", seq_along(cols))
  dat <- DBI::dbGetQuery(con, sprintf("SELECT %s FROM obs WHERE %s ORDER BY %s", paste(vs, collapse = ", "),
                                      paste(vs, "IS NOT NULL", collapse = " AND "), paste(vs, collapse = ", ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE, colClasses = "character")
  need_cols(names(raw)); n_in <- nrow(raw)
  num_r <- function(x) { x <- trimws(as.character(x)); l <- tolower(x)                       # the same rules as the SQL above
    v <- ifelse(l %in% c("yes", "true"), 1, ifelse(l %in% c("no", "false"), 0, suppressWarnings(as.numeric(ifelse(grepl("^[+-]?0[xX]", x), NA, x)))))
    v[!is.finite(v)] <- NA; v }
  dat <- as.data.frame(lapply(cols, function(cc) num_r(raw[[cc]])))
  names(dat) <- paste0("v", seq_along(cols)); dat <- dat[complete.cases(dat), , drop = FALSE]
  dat <- dat[do.call(order, c(unname(as.list(dat)), list(method = "radix"))), , drop = FALSE]
}
rownames(dat) <- NULL; names(dat) <- c("y", paste0("x", seq_along(PREDICTORS)))
message(sprintf("[%s mode] rows read: %d; %d complete rows", toupper(MODE), n_in, nrow(dat)))
n <- nrow(dat); k <- length(PREDICTORS)
if (n < 10 * (k + 1)) stop("D2F-E3001: ", "Too few complete rows (", n, ") for ", k, " predictor(s); nothing was saved.")
if (MODEL == "logistic" && any(!dat$y %in% c(0, 1))) stop("D2F-E1001: ", "For MODEL \"logistic\" the outcome must be 0 or 1; nothing was saved.")
if (MODEL == "logistic" && (sum(dat$y) < 5 || sum(1 - dat$y) < 5)) stop("D2F-E3001: ", "Fewer than 5 rows with each outcome; nothing was saved.")
sds <- vapply(dat[-1], stats::sd, 0); if (any(sds == 0)) stop("D2F-E2005: ", "A predictor has the same value on every row; nothing was saved.")
if (k > 1) { cm <- abs(stats::cor(dat[-1])); diag(cm) <- 0; if (max(cm) > 0.98) { ij <- which(cm == max(cm), arr.ind = TRUE)[1, ]
  stop("D2F-E1001: ", "Predictors ", PREDICTORS[ij[1]], " and ", PREDICTORS[ij[2]], " are almost perfectly correlated (r = ", signif(stats::cor(dat[[ij[1] + 1]], dat[[ij[2] + 1]]), 6),
       "); keep one of them; nothing was saved.") } }

## ---- 5b. Metropolis sampling on standardised predictors (same in both modes) ---------------------
mns <- vapply(dat[-1], mean, 0); X <- cbind(1, scale(as.matrix(dat[-1]), center = mns, scale = sds)); y <- dat$y
lin <- MODEL == "linear"; d <- k + 1 + lin
my <- if (lin) mean(y) else 0; sy <- if (lin) stats::sd(y) else 1; y_raw <- y
if (lin) { if (sy == 0) stop("D2F-E2005: ", "The outcome has the same value on every row; nothing was saved."); y <- (y - my) / sy }   # the prior is on the standardised scale
logpost <- function(th) { b <- th[1:(k + 1)]; eta <- drop(X %*% b)
  ll <- if (lin) sum(stats::dnorm(y, eta, exp(th[d]), log = TRUE)) else sum(stats::plogis(ifelse(y == 1, eta, -eta), log.p = TRUE))
  ll + stats::dnorm(b[1], 0, 10, log = TRUE) + sum(stats::dnorm(b[-1], 0, PRIOR_SD, log = TRUE)) }   # flat prior on log sigma
sep <- FALSE
mle <- if (lin) stats::lm(y ~ X - 1) else withCallingHandlers(stats::glm(y ~ X - 1, family = binomial),
  warning = function(w) { if (grepl("fitted probabilities numerically 0 or 1|did not converge", conditionMessage(w))) sep <<- TRUE; invokeRestart("muffleWarning") })
if (sep || (!lin && any(abs(stats::coef(mle)[-1]) > 8))) stop("D2F-E2005: ", "A predictor separates the outcome almost perfectly (the odds ratio runs off towards 0 or infinity); ",
  "a logistic regression cannot estimate it from these data; drop or merge that predictor; nothing was saved.")
th0 <- c(stats::coef(mle), if (lin) log(summary(mle)$sigma)); V <- stats::vcov(mle)
if (lin) V <- rbind(cbind(V, 0), c(rep(0, k + 1), 1 / (2 * n)))
L <- t(chol((2.38^2 / d) * V))
set.seed(SEED)
draws <- array(NA_real_, c(ITER, CHAINS, d)); acc <- numeric(CHAINS)
for (ch in seq_len(CHAINS)) {
  th <- th0 + 2 * drop(t(chol(V)) %*% stats::rnorm(d)); lp <- logpost(th)                      # start about 2 SD away
  for (it in seq_len(ITER)) { prop <- th + drop(L %*% stats::rnorm(d)); lq <- logpost(prop)
    if (log(stats::runif(1)) < lq - lp) { th <- prop; lp <- lq; if (it > WARMUP) acc[ch] <- acc[ch] + 1 }
    draws[it, ch, ] <- th }
}
acc_rate <- sum(acc) / (CHAINS * (ITER - WARMUP))
orig <- function(b) { c(my + sy * (b[1] - sum(b[2:(k + 1)] * mns / sds)), sy * b[2:(k + 1)] / sds) }   # back to the original scale
beta <- array(NA_real_, c(ITER, CHAINS, k + 1))
for (ch in seq_len(CHAINS)) beta[, ch, ] <- t(apply(draws[, ch, 1:(k + 1), drop = FALSE][, 1, ], 1, orig))
keep <- (WARMUP + 1):ITER
rhat <- function(m) { h <- floor(nrow(m) / 2); s <- cbind(m[1:h, , drop = FALSE], m[(h + 1):(2 * h), , drop = FALSE])   # split R-hat
  W <- mean(apply(s, 2, stats::var)); B <- h * stats::var(colMeans(s)); sqrt(((h - 1) / h * W + B / h) / W) }
ess <- function(m) { nn <- nrow(m); rho <- rowMeans(apply(m, 2, function(v) stats::acf(v, lag.max = min(nn - 1, 1000), plot = FALSE)$acf[, 1, 1]))
  s <- 0; t <- 1; while (t + 1 < length(rho)) { pr <- rho[t + 1] + rho[t + 2]; if (!is.finite(pr) || pr < 0) break; s <- s + pr; t <- t + 2 }  # Geyer
  ncol(m) * nn / (-1 + 2 * (1 + s)) }
summ <- do.call(rbind, lapply(seq_len(k), function(j) { m <- beta[keep, , j + 1]; v <- as.vector(m)
  data.frame(parameter = PREDICTORS[j], label = LABELS[j], mean = mean(v), median = stats::median(v), lo = unname(stats::quantile(v, 0.025)),
             hi = unname(stats::quantile(v, 0.975)), p_positive = mean(v > 0), rhat = rhat(m), ess = ess(m),
             mle = unname(sy * stats::coef(mle)[j + 1] / sds[j])) }))
ok_conv <- all(summ$rhat < 1.01) && all(summ$ess > 400)
eff0 <- function(v) if (lin) v else exp(v); num0 <- function(v) as.character(signif(v, 3))
tiny <- summ$label[num0(eff0(summ$lo)) == num0(eff0(summ$hi))]
if (length(tiny)) stop("D2F-E2005: ", "The effect per unit of ", paste(tiny, collapse = ", "), " is too small to show at three significant digits; rescale that predictor ",
  "(e.g. income in units of 10,000 rather than 1); nothing was saved.")

## ---- 5c. Draw ----------------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; HR <- 42; H <- HR * k + 6
cc <- unname(nature_pal[c("blue", "orange", "green", "purple", "vermillion", "sky")])[seq_len(CHAINS)]
eff <- function(v) if (lin) v else exp(v); num <- function(v, d = 3) sub("^-", "\u2212", as.character(signif(v, d)))
plots <- list()
for (j in seq_len(k)) {
  tr <- data.frame(iter = rep(seq_len(ITER), CHAINS), chain = factor(rep(seq_len(CHAINS), each = ITER)), value = as.vector(beta[, , j + 1]))
  tr <- tr[tr$iter %% max(1, ITER %/% 2500) == 0, ]                     # at most 2500 points per chain drawn
  ax_v <- nice_axis(tr$value, n = 4)
  pt_ <- ggplot(tr, aes(iter, value, colour = chain)) +
    annotate("rect", xmin = 0, xmax = WARMUP, ymin = ax_v$limits[1], ymax = ax_v$limits[2], fill = nature_pal[["grey_pale"]], colour = NA) +
    geom_line(linewidth = pt_line(0.25)) + scale_colour_manual(values = cc, guide = "none") +
    scale_x_continuous(breaks = pretty(c(0, ITER))[pretty(c(0, ITER)) <= ITER], limits = c(0, ITER), expand = c(0, 0)) +
    scale_y_continuous(breaks = ax_v$breaks, limits = ax_v$limits, expand = c(0, 0), labels = label_minus()) +
    labs(x = "Iteration", y = paste0(LABELS[j], "\n", if (lin) "(coefficient)" else "(log odds)")) + theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
  v <- eff(as.vector(beta[keep, , j + 1])); dn <- stats::density(if (lin) v else log(v), n = 512); dd <- data.frame(x = eff(dn$x), y = dn$y)
  lo <- eff(summ$lo[j]); hi <- eff(summ$hi[j]); md <- eff(summ$median[j])
  pd <- ggplot() + geom_area(data = dd[dd$x >= lo & dd$x <= hi, ], aes(x, y), fill = tint(nature_pal[["blue"]], 0.7)) +
    geom_line(data = dd, aes(x, y), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
    geom_vline(xintercept = if (lin) 0 else 1, colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5), linetype = "22") +
    annotate("segment", x = md, xend = md, y = 0, yend = stats::approx(dd$x, dd$y, md)$y, colour = nature_pal[["ink"]], linewidth = pt_line(0.5))
  rx <- range(c(dd$x, if (lin) 0 else 1)); ymax <- max(dd$y)
  if (lin) { ax_x <- nice_axis(rx, n = 3); pd <- pd + scale_x_continuous(breaks = ax_x$breaks, limits = ax_x$limits, expand = c(0, 0), labels = label_minus()) }
  else { cand <- 2^(-10:10); b <- cand[cand >= rx[1] / 1.0001 & cand <= rx[2] * 1.0001]
    lims <- c(max(cand[cand <= rx[1]]), min(cand[cand >= rx[2]])); b <- cand[cand >= lims[1] & cand <= lims[2]]
    if (length(b) > 7) { b <- lims[1] * 4^(0:ceiling(log(lims[2] / lims[1], 4))); lims <- range(b) }   # every other power of 2, ending on a tick
    pd <- pd + scale_x_log10(breaks = b, limits = lims, expand = c(0, 0), labels = format(b, drop0trailing = TRUE, trim = TRUE)) }
  pd <- pd + scale_y_continuous(breaks = NULL, limits = c(0, ymax * 1.05), expand = c(0, 0)) +
    labs(x = paste0(LABELS[j], if (lin) ", coefficient" else ", odds ratio (log scale)"), y = "Posterior density") + theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
  plots <- c(plots, list(pt_, pd))
}
fig <- wrap_plots(plots, ncol = 2, widths = c(2, 1)) + plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_mcmc_", MODE)
nature_check(plots, W, H)
save_nature(fig, name, W, H)
write_source(dat, file.path("nature_figures", paste0(name, "_source_data_rows.csv")))
thin <- seq(WARMUP + 1, ITER, by = max(1, (ITER - WARMUP) %/% 1000))
dr <- do.call(rbind, lapply(seq_len(CHAINS), function(ch) data.frame(chain = ch, iteration = thin, beta[thin, ch, , drop = FALSE][, 1, ])))
names(dr) <- c("chain", "iteration", "intercept", PREDICTORS)
write_source(dr, file.path("nature_figures", paste0(name, "_source_data_draws.csv")))
write_source(summ, file.path("nature_figures", paste0(name, "_source_data_summary.csv")))
tags <- letters[seq_len(2 * k)]
eff_txt <- paste(vapply(seq_len(k), function(j) paste0(LABELS[j], ": ", if (lin) "coefficient " else "odds ratio ", num(eff(summ$median[j])), " (95% credible interval ",
  num(eff(summ$lo[j])), " to ", num(eff(summ$hi[j])), "; probability that ", if (lin) "it is positive, " else "it exceeds 1, ", num(summ$p_positive[j], 2),
  "; maximum likelihood ", num(eff(summ$mle[j])), ")"), ""), collapse = "; ")
legend_txt <- paste0("Fig. | Bayesian ", MODEL, " regression of ", OUTCOME_NAME, " on ", paste(tolower(LABELS), collapse = " and "), " in ", n, " subjects",
  if (!lin) paste0(" (", sum(y_raw), " with the outcome)") else "", ". ",
  paste0(tags[c(TRUE, FALSE)], collapse = ", "), ", Traces of ", CHAINS, " chains (colours) of random-walk Metropolis sampling, ", format(ITER, big.mark = ","),
  " iterations each from dispersed starts; the first ", format(WARMUP, big.mark = ","), " (shaded) are discarded as warm-up. ",
  paste0(tags[c(FALSE, TRUE)], collapse = ", "), ", Posterior density of each ", if (lin) "coefficient" else "odds ratio", " from the remaining draws, with its 95% credible interval (shaded), posterior median (line) and ",
  if (lin) "zero" else "an odds ratio of 1", " (dashed). ", eff_txt, ". ",
  "Priors: normal(0, ", PRIOR_SD, ") on each coefficient of the standardised predictors", if (lin) " and outcome" else "", " and normal(0, 10) on the intercept", if (lin) ", flat on log \u03c3" else "", ". ",
  "Acceptance rate ", num(100 * acc_rate, 2), "%; split R-hat ", sprintf("%.3f", max(summ$rhat)), " at most and effective sample size ", round(min(summ$ess)), " at least",
  if (ok_conv) " (below 1.01 and above 400: the chains agree)" else ": NOT converged by the usual rule (R-hat below 1.01, effective size above 400); run longer before using these numbers", ". ",
  if (n_in > n) paste0(n_in - n, " of ", n_in, if (n_in - n == 1) " rows was" else " rows were", " excluded for a missing or non-numeric value. ") else "",
  if (demo) "Data: 189 births at Baystate Medical Center, 1986 (Hosmer and Lemeshow), from R's MASS package." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
