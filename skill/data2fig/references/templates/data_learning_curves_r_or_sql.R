## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (modeldata::ames, house sales in Ames, Iowa)
## Your CSV: one row per observation, with a response column and predictor columns, all
## numbers (names set below), and optionally a column used to select rows. Rows with a
## missing value in any of these columns (or, with LOG_RESPONSE, a response of 0 or less)
## are excluded and counted per field.
RESPONSE     <- "Sale_Price"            # column to predict
PREDICTORS   <- c("Gr_Liv_Area", "Year_Built", "Year_Remod_Add", "Total_Bsmt_SF", "Garage_Cars")
LOG_RESPONSE <- TRUE                    # TRUE: model log10(response) (positive, skewed values)
FILTER_COL   <- NULL                    # optional column that selects rows, e.g. "Sale_Condition"
FILTER_KEEP  <- NULL                    # values of FILTER_COL to keep, e.g. "Normal"
## Wording for your CSV (the demo uses its own)
UNIT_NAME      <- "observations"        # what one row is, plural (x-axis title), e.g. "houses"
RESPONSE_LABEL <- NULL                  # response in words, e.g. "sale price" (NULL = column name)
RESPONSE_UNIT  <- NULL                  # its unit, used when LOG_RESPONSE is FALSE, e.g. "MPa"
PREDICTOR_TEXT <- NULL                  # predictors in words for the legend (NULL = column names)
## =========================================================================
##  5. The figure: learning curves of a linear model
##     Message: how the test error of a least-squares regression falls and levels
##     off as the training set grows while the training error rises to meet it;
##     the size where the test curve levels off and the final test RMSE with a
##     95 % CI are computed and given in the legend.            (89 x 62 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = cran_repos())
demo <- is.null(DATA_FILE)
FILTER_TEXT <- NULL     # descriptions of excluded FILTER_COL values (demo only)
if (demo) {
  # the demo data have fixed columns and wording
  RESPONSE <- "Sale_Price"
  PREDICTORS <- c("Gr_Liv_Area", "Year_Built", "Year_Remod_Add", "Total_Bsmt_SF", "Garage_Cars")
  LOG_RESPONSE <- TRUE; FILTER_COL <- "Sale_Condition"; FILTER_KEEP <- "Normal"
  UNIT_NAME <- "houses"; RESPONSE_LABEL <- "sale price"; RESPONSE_UNIT <- "US$"
  PREDICTOR_TEXT <- paste("above-ground living area, year built, year remodelled, basement area",
                          "and garage capacity")
  # sale conditions in De Cock's documentation of the Ames data
  FILTER_TEXT <- c(Partial = "new houses not completed when last assessed",
                   Abnorml = "abnormal sales (trade, foreclosure or short sale)",
                   Family = "sales between family members",
                   Alloca = "allocations (linked properties with separate deeds)",
                   AdjLand = "adjoining-land purchases")
  if (!requireNamespace("modeldata", quietly = TRUE))
    install.packages("modeldata", repos = cran_repos())
  input <- as.data.frame(modeldata::ames)[, c(RESPONSE, FILTER_COL, PREDICTORS)]
  input$Sale_Condition <- as.character(input$Sale_Condition)
  message("Using the built-in demo data: modeldata::ames (house sales in Ames, Iowa)")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(RESPONSE_LABEL)) RESPONSE_LABEL <- RESPONSE
if (is.null(PREDICTOR_TEXT)) PREDICTOR_TEXT <- paste(PREDICTORS, collapse = ", ")
TEST_FRAC  <- 0.2       # fixed random test set
MIN_SIZE   <- 20        # smallest training set
REPEATS    <- 200       # random training subsets per size
N_BOOT     <- 2000      # bootstrap resamples of the test set
SEED       <- 2026
num_fields <- c(RESPONSE, PREDICTORS); FIELDS <- c(num_fields, FILTER_COL)
check_cols <- function(cols, numeric_ok) {
  if (length(setdiff(FIELDS, cols)))
    stop("D2F-E2001: ", "Column(s) not found in the data: ", paste(setdiff(FIELDS, cols), collapse = ", "),
         ". Set RESPONSE, PREDICTORS and FILTER_COL (or FILTER_COL <- NULL) at the top.")
  if (!all(numeric_ok[num_fields]))
    stop("D2F-E2002: ", "Column(s) ", paste(num_fields[!numeric_ok[num_fields]], collapse = ", "), " must hold numbers only.")
  if (!is.null(FILTER_COL) && is.null(FILTER_KEEP))
    stop("D2F-E1001: ", "Set FILTER_KEEP to the values of ", FILTER_COL, " to keep, or set FILTER_COL <- NULL.")
}

## ---- 5a. Read and clean (the only part that differs by MODE) ---------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  head0 <- DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")
  check_cols(names(head0), vapply(head0, is.numeric, logical(1)))
  qi <- function(x) paste0('"', gsub('"', '""', x), '"')
  complete <- paste(qi(FIELDS), "IS NOT NULL", collapse = " AND ")
  resp_ok <- if (LOG_RESPONSE) paste(qi(RESPONSE), "> 0") else "TRUE"
  keep_ok <- if (is.null(FILTER_COL)) "TRUE" else paste0("CAST(", qi(FILTER_COL), " AS VARCHAR) IN (",
    paste0("'", gsub("'", "''", FILTER_KEEP), "'", collapse = ", "), ")")
  cnt <- DBI::dbGetQuery(con, paste0("SELECT COUNT(*) AS n_in, ",
    paste0("COUNT(*) - COUNT(", qi(FIELDS), ") AS m", seq_along(FIELDS), collapse = ", "),
    ", COUNT(*) FILTER (WHERE NOT (", complete, ")) AS n_missing",
    ", COUNT(*) FILTER (WHERE ", complete, " AND NOT (", resp_ok, ")) AS n_nonpos",
    ", COUNT(*) FILTER (WHERE ", complete, " AND ", resp_ok, " AND NOT (", keep_ok, ")) AS n_filter",
    " FROM raw_data"))
  n_in <- as.integer(cnt$n_in); n_missing <- as.integer(cnt$n_missing)
  n_nonpos <- as.integer(cnt$n_nonpos); n_filter <- as.integer(cnt$n_filter)
  miss <- setNames(as.integer(unlist(cnt[paste0("m", seq_along(FIELDS))])), FIELDS)
  d <- DBI::dbGetQuery(con, paste0("SELECT ",
    paste0("CAST(", qi(num_fields), " AS DOUBLE) AS v", seq_along(num_fields), collapse = ", "),
    " FROM raw_data WHERE ", complete, " AND ", resp_ok, " AND ", keep_ok))
  names(d) <- num_fields
  filt <- if (!is.null(FILTER_COL)) DBI::dbGetQuery(con, paste0("SELECT CAST(", qi(FILTER_COL),
    " AS VARCHAR) AS value, COUNT(*) AS n FROM raw_data WHERE ", complete, " AND ", resp_ok,
    " AND NOT (", keep_ok, ") GROUP BY 1"))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw), vapply(raw, is.numeric, logical(1)))
  n_in <- nrow(raw); miss <- setNames(as.integer(colSums(is.na(raw[, FIELDS, drop = FALSE]))), FIELDS)
  ok <- complete.cases(raw[, FIELDS, drop = FALSE])
  pos <- ok & (if (LOG_RESPONSE) raw[[RESPONSE]] > 0 else TRUE)
  fv <- if (!is.null(FILTER_COL)) as.character(raw[[FILTER_COL]])
  keep <- pos & (if (is.null(FILTER_COL)) TRUE else fv %in% FILTER_KEEP)
  n_missing <- sum(!ok); n_nonpos <- sum(ok & !pos); n_filter <- sum(pos & !keep)
  d <- data.frame(lapply(raw[keep, num_fields, drop = FALSE], as.numeric), check.names = FALSE)
  filt <- if (!is.null(FILTER_COL)) { t <- table(fv[pos & !keep])
    data.frame(value = names(t), n = as.integer(t)) }
}
d <- d[do.call(order, unname(as.list(d))), , drop = FALSE]; rownames(d) <- NULL
if (!is.null(filt)) { filt$n <- as.integer(filt$n)
  filt <- filt[order(-filt$n, filt$value, method = "radix"), , drop = FALSE]; rownames(filt) <- NULL }
message(sprintf("[%s mode] rows read: %d; missing values: %s; excluded: %d with a missing value, %d with %s <= 0, %d not kept by %s; used: %d",
                toupper(MODE), n_in, paste(names(miss), miss, collapse = ", "), n_missing, n_nonpos,
                RESPONSE, n_filter, if (is.null(FILTER_COL)) "a filter" else FILTER_COL, nrow(d)))
if (nrow(d) * (1 - TEST_FRAC) < 2 * max(MIN_SIZE, length(PREDICTORS) + 2))
  stop("D2F-E3001: ", "Too few usable rows for learning curves: ", nrow(d), " (lower MIN_SIZE or add data).")

## ---- 5b. Fixed test set, learning curves, final model (identical in both modes)
md <- data.frame(y = if (LOG_RESPONSE) log10(d[[RESPONSE]]) else d[[RESPONSE]],
                 setNames(d[PREDICTORS], paste0("p", seq_along(PREDICTORS))))
set.seed(SEED, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
is_test <- seq_len(nrow(md)) %in% sample(nrow(md), round(TEST_FRAC * nrow(md)))
train <- md[!is_test, ]; test <- md[is_test, ]
n_train <- nrow(train); n_test <- nrow(test)
form <- reformulate(paste0("p", seq_along(PREDICTORS)), "y")
rmse_on <- function(m, data) sqrt(mean((data$y - predict(m, data))^2))
steps <- sort(outer(c(1, 1.5, 2, 3, 5, 7), 10^(1:6)))           # log-spaced sizes
sizes <- c(steps[steps >= MIN_SIZE & steps < n_train], n_train)
fits <- do.call(rbind, lapply(sizes, function(s) {
  reps <- if (s < n_train) REPEATS else 1                         # the full set is fitted once
  do.call(rbind, lapply(seq_len(reps), function(r) {
    i <- if (s < n_train) sort(sample(n_train, s)) else seq_len(n_train)
    m <- lm(form, data = train[i, ])
    if (m$rank < length(PREDICTORS) + 1) stop("D2F-E1001: ", "Rank-deficient fit at ", s, " rows: raise MIN_SIZE.")
    data.frame(size = s, subset = r, train_rmse = sqrt(mean(residuals(m)^2)), test_rmse = rmse_on(m, test))
  }))
}))
lc <- do.call(rbind, lapply(c("Training", "Test"), function(k) {
  v <- if (k == "Training") fits$train_rmse else fits$test_rmse
  do.call(rbind, lapply(sizes, function(s) {
    x <- v[fits$size == s]
    data.frame(curve = k, size = s, fits = length(x), mean_rmse = mean(x),
               sd_rmse = if (length(x) > 1) sd(x) else 0)
  }))
}))
lc$lower <- lc$mean_rmse - lc$sd_rmse; lc$upper <- lc$mean_rmse + lc$sd_rmse
m_full <- lm(form, data = train)
res_test <- test$y - predict(m_full, test)
test_rmse <- sqrt(mean(res_test^2)); train_rmse <- sqrt(mean(residuals(m_full)^2))
boot <- replicate(N_BOOT, sqrt(mean(sample(res_test, replace = TRUE)^2)))
ci <- unname(quantile(boot, c(0.025, 0.975)))
tm <- lc[lc$curve == "Test", ]
# levels off: from this size on the mean test RMSE, plus 2 Monte Carlo standard errors of
# that mean, stays within 5 % of the final value (so the result does not hinge on the seed)
near <- tm$mean_rmse + 2 * tm$sd_rmse / sqrt(tm$fits) <= 1.05 * test_rmse
plateau <- tm$size[if (all(near)) 1 else max(which(!near)) + 1]

## ---- 5c. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]
cols <- c(Training = nature_pal[["grey_dark"]], Test = nature_pal[["blue"]])
big <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
band <- lc[lc$size < n_train, ]                                 # the full set is fitted once: no band
# y axis ending at labelled ticks just past the data (at most 9 ticks, or an odd number so that
# every other tick, both ends included, is labelled)
ends_axis <- function(v, n = 5) {
  span <- diff(range(v))
  for (mo in c(0.1, 0.15, 0.2, 0.25)) for (k in c(n, n + 1, n - 1, n + 2, 3)) {
    b <- pretty(range(v), n = k)
    if (length(b) >= 3 && (length(b) <= 9 || length(b) %% 2 == 1) &&
        min(b) <= min(v) && max(b) >= max(v) &&
        (min(v) - min(b)) / span <= mo && (max(b) - max(v)) / span <= mo) {
      lim <- range(b); pad <- 0.02 * diff(lim)
      if (max(v) >= lim[2] - pad) lim[2] <- lim[2] + pad
      if (min(v) <= lim[1] + pad) lim[1] <- lim[1] - pad
      return(list(breaks = b, limits = lim))
    }
  }
  nice_axis(v, n = n, max_over = 0.25)
}
ay <- ends_axis(c(band$lower, band$upper, lc$mean_rmse))
dec <- log10(range(sizes)); pad <- 10^(0.02 * diff(dec))
xlim <- range(sizes) * c(1 / pad, pad)
y_title <- if (LOG_RESPONSE) paste0("RMSE (log", md_sub(10), " ", RESPONSE_LABEL, ")") else
  paste0("RMSE (", if (!is.null(RESPONSE_UNIT)) RESPONSE_UNIT else RESPONSE_LABEL, ")")
lab_y <- function(b) { s <- format(b, scientific = FALSE, drop0trailing = TRUE, trim = TRUE)
  if (length(b) > 9 && length(b) %% 2 == 1) s[seq_along(b) %% 2 == 0] <- ""; s }
make_fig <- function(ay, xb, labs_df = NULL) {
  p <- ggplot(lc, aes(size, mean_rmse, colour = curve, fill = curve)) +
    geom_ribbon(data = band, aes(ymin = lower, ymax = upper), colour = NA, alpha = 0.2) +
    geom_line(linewidth = pt_line(0.5)) +
    geom_point(size = 1, shape = 16)
  if (!is.null(labs_df)) p <- p +
    annotate("text", x = labs_df$x, y = labs_df$y, label = labs_df$curve, vjust = 0.5, hjust = 0.5,
             size = pt_text(NATURE$small_pt), family = FONT, colour = ink)
  p + scale_colour_manual(values = cols, guide = "none") +
    scale_fill_manual(values = cols, guide = "none") +
    scale_x_log10(breaks = xb, limits = xlim, expand = c(0, 0), labels = big(xb)) +
    scale_y_continuous(breaks = ay$breaks, labels = lab_y(ay$breaks), limits = ay$limits, expand = c(0, 0)) +
    labs(x = paste0("Training-set size (", UNIT_NAME, ")"), y = y_title) +
    theme_nature() + theme(axis.title.y = ggtext::element_markdown(size = NATURE$text_pt, colour = ink),
                           plot.margin = margin(1, 3, 1, 1, "mm"))
}
FIG_W <- 89; FIG_H <- 62
xb0 <- sort(outer(c(1, 2, 5), 10^(0:6))); xb0 <- xb0[xb0 > min(sizes) & xb0 < n_train]
psz <- panel_size_mm(make_fig(ay, c(min(sizes), xb0, n_train)), FIG_W, FIG_H)
pw <- psz$width_mm[1]; ph <- psz$height_mm[1]
xm <- function(s) (log10(s) - log10(xlim[1])) / diff(log10(xlim)) * pw
# x breaks: both ends of the data (smallest and full training set) are labelled ticks;
# round 1-2-5 ticks in between are kept where their labels do not crowd a neighbour
xb <- c(min(sizes), xb0, n_train)
repeat {
  w <- text_width_mm(big(xb), NATURE$text_pt); gaps <- diff(xm(xb)) - (head(w, -1) + tail(w, -1)) / 2
  if (all(gaps >= 1.5) || length(xb) <= 2) break
  i <- which.min(gaps); drop <- if (i == 1) 2 else if (i == length(gaps)) length(xb) - 1 else
    if (gaps[i - 1] < gaps[i + 1]) i else i + 1
  xb <- xb[-drop]
}
# direct labels: each label beside its own band, above it where that curve is the upper one and
# below it where it is the lower one, at the first x (from the middle out) where the label box
# clears both bands, both lines and the other label (all in mm); if none fits, the y axis grows
# by one labelled step; failing that, the colours are named in the legend only
lab_h <- NATURE$small_pt * 25.4 / 72; gap <- 0.8
place_labels <- function(ay) {
  ym <- function(v) (v - ay$limits[1]) / diff(ay$limits) * ph
  edge <- function(k, v, at) approx(xm(lc$size[lc$curve == k]), ym(lc[[v]][lc$curve == k]),
                                    xout = at, rule = 2)$y
  placed <- NULL
  for (k in c("Test", "Training")) {
    o <- setdiff(c("Test", "Training"), k)
    w <- text_width_mm(k, NATURE$small_pt)
    cs <- seq(w / 2 + 1, pw - w / 2 - 1, by = 0.5); cs <- cs[order(abs(cs - pw / 2))]
    found <- NULL
    for (strict in c(TRUE, FALSE)) {
      for (cx in cs) {
        at <- seq(cx - w / 2 - 0.5, cx + w / 2 + 0.5, length.out = 25)
        upper_k <- edge(k, "mean_rmse", cx) >= edge(o, "mean_rmse", cx)
        for (above in if (strict) upper_k else !upper_k) {
          y0 <- if (above) max(edge(k, "upper", at)) + gap else min(edge(k, "lower", at)) - gap - lab_h
          y1 <- y0 + lab_h
          if (y0 < 0.5 || y1 > ph - 0.5) next
          clear_o <- if (strict) 0.8 else 3
          if (any(edge(o, "upper", at) > y0 - clear_o & edge(o, "lower", at) < y1 + clear_o)) next
          if (!is.null(placed) && abs(placed$cx - cx) < (placed$w + w) / 2 + 1 &&
              placed$y0 < y1 + 1 && placed$y1 > y0 - 1) next
          found <- list(cx = cx, w = w, y0 = y0, y1 = y1); break
        }
        if (!is.null(found)) break
      }
      if (!is.null(found)) break
    }
    if (is.null(found)) return(NULL)
    placed <- found
    found$curve <- k
    found$x <- 10^(log10(xlim[1]) + found$cx / pw * diff(log10(xlim)))
    found$y <- ay$limits[1] + (found$y0 + lab_h / 2) / ph * diff(ay$limits)
    assign(paste0("lab_", k), found)
  }
  data.frame(curve = c("Test", "Training"), x = c(lab_Test$x, lab_Training$x),
             y = c(lab_Test$y, lab_Training$y))
}
labs_df <- place_labels(ay)
if (is.null(labs_df)) {
  step <- diff(ay$breaks)[1]
  for (grow in list(c(0, 1), c(1, 0), c(1, 1))) {
    ay_try <- list(breaks = c(if (grow[1]) min(ay$breaks) - step, ay$breaks, if (grow[2]) max(ay$breaks) + step))
    ay_try$limits <- c(min(ay$limits[1], min(ay_try$breaks)), max(ay$limits[2], max(ay_try$breaks)))
    labs_df <- place_labels(ay_try)
    if (!is.null(labs_df)) { ay <- ay_try; break }
  }
}
if (is.null(labs_df)) message("No free place for the curve labels: the colours are named in the legend only.")
fig <- make_fig(ay, xb, labs_df)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_learning_curves_", MODE)
nature_check(fig, FIG_W, FIG_H)
save_nature(fig, name, FIG_W, FIG_H)
write_source(lc, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(fits, file.path("nature_figures", paste0(name, "_source_data_subsets.csv")))
final <- data.frame(n_train = n_train, n_test = n_test, train_rmse = train_rmse, test_rmse = test_rmse,
                    test_ci_low = ci[1], test_ci_high = ci[2],
                    error_factor = if (LOG_RESPONSE) 10^test_rmse else NA, plateau_size = plateau)
write_source(final, file.path("nature_figures", paste0(name, "_source_data_final.csv")))
if (!is.null(filt) && nrow(filt))
  write_source(filt, file.path("nature_figures", paste0(name, "_source_data_excluded.csv")))
f3 <- function(x) sub("\\.$", "", formatC(signif(x, 3), digits = 3, format = "fg", flag = "#"))
nd <- "\u2013"; pm <- "\u00b1"
miss_txt <- paste(names(miss)[miss > 0], miss[miss > 0], collapse = ", ")
filt_txt <- if (!is.null(filt) && nrow(filt)) {
  desc <- ifelse(filt$value %in% names(FILTER_TEXT), FILTER_TEXT[filt$value], paste0(FILTER_COL, " ", filt$value))
  items <- paste(big(filt$n), desc)
  paste0(if (length(items) > 1) paste0(paste(head(items, -1), collapse = ", "), " and ", tail(items, 1)) else items)
}
excl <- c(if (n_missing) sprintf("%s with a missing value (missing in %s)", big(n_missing), miss_txt),
          if (n_nonpos) sprintf("%s with %s of 0 or less", big(n_nonpos), RESPONSE_LABEL),
          if (n_filter) paste0(big(n_filter), " with ", if (demo) "a sale condition" else FILTER_COL,
                               " other than ", paste(FILTER_KEEP, collapse = " or "), ": ", filt_txt))
resp_txt <- if (LOG_RESPONSE) paste0("log10 ", RESPONSE_LABEL) else
  paste0(RESPONSE_LABEL, if (!is.null(RESPONSE_UNIT)) paste0(" (", RESPONSE_UNIT, ")"))
col_txt <- if (is.null(labs_df)) c("grey", "blue") else c("grey, labelled Training", "blue, labelled Test")
legend_txt <- paste0("Fig. | Learning curves of a linear model of ", RESPONSE_LABEL, ". Root-mean-square error ",
  "(RMSE) of ", resp_txt, " against training-set size (log scale) for a least-squares regression on ",
  PREDICTOR_TEXT, ". A fixed random ", round(100 * TEST_FRAC), "% of the ", big(nrow(d)), " ", UNIT_NAME,
  " (", big(n_test), ") was held out as the test set. ",
  "For each size from ", big(min(sizes)), " to ", big(max(sizes[sizes < n_train])), " ", UNIT_NAME, ", ", REPEATS,
  " random subsets of the other ", big(n_train), " were drawn without replacement and fitted; the full ",
  "training set was fitted once, so it has no band. Lines and points, mean RMSE on the training subset (",
  col_txt[1], ") and on the test set (", col_txt[2], "); bands, ", pm, "1 s.d. across subsets. Mean test RMSE ",
  if (tm$mean_rmse[1] >= test_rmse) "fell" else "rose", " from ", f3(tm$mean_rmse[1]), " at ", big(min(sizes)),
  " ", UNIT_NAME, " to ", f3(test_rmse), " with all ", big(n_train),
  if (plateau < n_train) paste0(" and was within 5% of that value from ", big(plateau), " ", UNIT_NAME,
                                " on (mean plus 2 Monte Carlo standard errors). ")
  else " and came within 5% of that value only with the full training set. ",
  sprintf("Final test RMSE %s (95%% percentile bootstrap CI over the test set, %s resamples, %s%s%s)",
          f3(test_rmse), big(N_BOOT), f3(ci[1]), nd, f3(ci[2])),
  if (LOG_RESPONSE) sprintf(", a multiplicative error of %.2f", 10^test_rmse),
  "; training RMSE ", f3(train_rmse),
  if (train_rmse >= ci[1] && train_rmse <= ci[2]) ", within that interval. " else ". ",
  if (length(excl)) paste0("Excluded from the ", big(n_in), " rows read: ", paste(excl, collapse = "; "), ". ")
  else "No rows were excluded. ",
  if (demo) "Data: modeldata::ames (De Cock, Journal of Statistics Education 19(3); 2011)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
