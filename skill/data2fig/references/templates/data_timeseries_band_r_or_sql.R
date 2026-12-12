## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's LakeHuron series)
## Your CSV: one row per time point (at least 10), with at least these two columns
TIME_COL  <- "year"   # time: numbers (e.g. year or decimal year), equally spaced; gaps allowed, no repeats
VALUE_COL <- "level"  # the value at that time: numbers, in the unit named in VALUE_LABEL
## Wording on the axes and in the legend (NULL = the demo wording, or names from your CSV)
TIME_LABEL  <- NULL   # x-axis title, e.g. "Year"
VALUE_LABEL <- NULL   # y-axis title with its unit, e.g. "Lynx trapped (animals per year)"
SERIES_NAME <- NULL   # what the series is, starting the legend title, e.g. "Canadian lynx trappings"

## =========================================================================
##  5. The figure: a time series with a smooth trend and its 95 % confidence
##     band. The trend is a penalized spline fitted together with AR(1) or
##     AR(2) errors (chosen by AIC), so the band allows for the correlation
##     between successive values. Demo message: the level of Lake Huron fell
##     from 1875 to 1972.                                          (89 x 55 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("mgcv", "nlme"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(year = as.numeric(time(datasets::LakeHuron)), level = as.numeric(datasets::LakeHuron))
  TIME_COL <- "year"; VALUE_COL <- "level"
  if (is.null(TIME_LABEL))  TIME_LABEL  <- "Year"
  if (is.null(VALUE_LABEL)) VALUE_LABEL <- "Lake Huron level (ft)"
  if (is.null(SERIES_NAME)) SERIES_NAME <- "The level of Lake Huron"
  message("Using the built-in demo data: datasets::LakeHuron")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(TIME_LABEL))  TIME_LABEL  <- cap1(TIME_COL)
if (is.null(VALUE_LABEL)) VALUE_LABEL <- cap1(VALUE_COL)
UNIT <- if (grepl("\\([^()]*\\)\\s*$", VALUE_LABEL)) sub("^.*\\(([^()]*)\\)\\s*$", "\\1", VALUE_LABEL) else ""
if (is.null(SERIES_NAME)) SERIES_NAME <- sub("\\s*\\([^()]*\\)\\s*$", "", VALUE_LABEL)
if (TIME_COL == VALUE_COL) stop("D2F-E1001: ", "TIME_COL and VALUE_COL must be two different columns.")
check_cols <- function(have) {
  miss <- setdiff(c(TIME_COL, VALUE_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set TIME_COL and VALUE_COL at the top.")
}
need_numeric <- function(ok, col, what) if (!ok)
  stop("D2F-E2002: ", "Column '", col, "' must hold numbers (", what, "); it holds text or dates.")

## ---- 5a. Read and count missing values (the only part that differs by MODE) -
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT %s AS t, %s AS v FROM raw_data", qi(TIME_COL), qi(VALUE_COL)))
  ty <- DBI::dbGetQuery(con, "SELECT t, v FROM obs LIMIT 0")
  need_numeric(is.numeric(ty$t), TIME_COL, "TIME_COL"); need_numeric(is.numeric(ty$v), VALUE_COL, "VALUE_COL")
  cnt <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(t) AS na_t, COUNT(*) - COUNT(v) AS na_v,
    COUNT(*) - COUNT(t + v) AS na_any FROM obs")
  d <- DBI::dbGetQuery(con, "SELECT CAST(t AS DOUBLE) AS time, CAST(v AS DOUBLE) AS value FROM obs
    WHERE t IS NOT NULL AND v IS NOT NULL ORDER BY time")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  need_numeric(is.numeric(raw[[TIME_COL]]) || all(is.na(raw[[TIME_COL]])), TIME_COL, "TIME_COL")
  need_numeric(is.numeric(raw[[VALUE_COL]]) || all(is.na(raw[[VALUE_COL]])), VALUE_COL, "VALUE_COL")
  obs <- data.frame(time = as.numeric(raw[[TIME_COL]]), value = as.numeric(raw[[VALUE_COL]]))
  cnt <- data.frame(n_in = nrow(obs), na_t = sum(is.na(obs$time)), na_v = sum(is.na(obs$value)),
                    na_any = sum(!complete.cases(obs)))
  d <- obs[complete.cases(obs), ]
  d <- d[order(d$time), ]
}
rownames(d) <- NULL

## ---- 5b. Check, then fit the trend with correlated errors (identical in both modes)
n_in <- as.integer(cnt$n_in); n <- nrow(d)
message(sprintf("[%s mode] rows read: %d; missing %s in %d, %s in %d (%d rows miss at least one); used: %d",
                toupper(MODE), n_in, TIME_COL, as.integer(cnt$na_t), VALUE_COL, as.integer(cnt$na_v),
                as.integer(cnt$na_any), n))
if (n < 10) stop("D2F-E3001: ", "At least 10 time points with both values are needed for a trend; found ", n, ".")
if (anyDuplicated(d$time)) stop("D2F-E2001: ", "Time ", d$time[duplicated(d$time)][1], " appears more than once in column '",
  TIME_COL, "'. Give one row per time point (e.g. the mean of repeats).")
step <- min(diff(d$time)); ti <- (d$time - d$time[1]) / step
if (any(abs(ti - round(ti)) > 1e-6)) stop("D2F-E2001: ", "Times in column '", TIME_COL, "' must be equally spaced (gaps are ",
  "allowed): the smallest step is ", step, ", and time ", d$time[which.max(abs(ti - round(ti)))],
  " is not a whole number of steps from the start.")
d$ti <- as.integer(round(ti))                                  # position on the regular time grid
d$run <- cumsum(c(1, diff(d$ti) > 1))                          # the data line breaks at gaps
K <- max(5, min(20, n %/% 4))                                  # spline basis size (penalized, so an upper bound)
fits <- list(NULL, NULL); aic <- c(Inf, Inf)
for (p in 1:2) {
  fits[[p]] <- tryCatch(mgcv::gamm(value ~ s(time, k = K), data = d, method = "REML",
                                   correlation = nlme::corARMA(form = ~ ti, p = p)), error = function(e) NULL)
  if (!is.null(fits[[p]])) aic[p] <- AIC(fits[[p]]$lme)
}
p_ar <- if (all(is.infinite(aic))) 0L else which.min(aic)
if (p_ar == 0L) {
  message("The trend could not be fitted with correlated errors; using independent errors (see legend).")
  g <- mgcv::gam(value ~ s(time, k = K), data = d, method = "REML")
  phi <- numeric(); r_norm <- residuals(g, type = "pearson")
} else {
  g <- fits[[p_ar]]$gam
  phi <- unname(coef(fits[[p_ar]]$lme$modelStruct$corStruct, unconstrained = FALSE))
  r_norm <- residuals(fits[[p_ar]]$lme, type = "normalized")   # should be white noise if the error model fits
}
edf <- sum(g$edf)  - 1                                         # trend only (the intercept takes 1)
lb_lag <- min(10, n %/% 5)
lb <- Box.test(r_norm, lag = lb_lag, type = "Ljung-Box", fitdf = p_ar)
Xp <- predict(g, d, type = "lpmatrix"); b <- coef(g); V <- vcov(g)
z <- qnorm(0.975)
d$trend <- drop(Xp %*% b); d$se <- sqrt(rowSums((Xp %*% V) * Xp))
d$lwr <- d$trend - z * d$se; d$upr <- d$trend + z * d$se
chg <- function(i, j) {                                        # change in the trend from point i to j, 95 % CI
  a <- Xp[j, ] - Xp[i, ]; e <- sum(a * b); s <- sqrt(drop(t(a) %*% V %*% a))
  c(from = d$time[i], to = d$time[j], est = e, lo = e - z * s, hi = e + z * s)
}
sig <- function(cc) cc[["lo"]] > 0 || cc[["hi"]] < 0
changes <- NULL                                                # a fall then a rise (or the reverse), if both are clear
for (k in unique(c(which.min(d$trend), which.max(d$trend)))) if (k > 1 && k < n) {
  a1 <- chg(1, k); a2 <- chg(k, n)
  if (sig(a1) && sig(a2) && sign(a1[["est"]]) != sign(a2[["est"]])) { changes <- rbind(a1, a2); break }
}
if (is.null(changes)) changes <- rbind(chg(1, n))
changes <- as.data.frame(changes); rownames(changes) <- NULL

## ---- 5c. Draw -----------------------------------------------------------------
time_axis <- function(t) {                                     # round steps; ends at or just past the data
  r <- range(t); span <- diff(r); best <- NULL
  for (e in floor(log10(span)) - 2:0) for (m in c(1, 2, 2.5, 5)) {
    s <- m * 10^e; lo <- floor(r[1] / s + 1e-9) * s; hi <- ceiling(r[2] / s - 1e-9) * s
    nb <- round((hi - lo) / s) + 1
    if (nb < 4 || nb > 7) next
    over <- max(r[1] - lo, hi - r[2]) / span
    if (is.null(best) || over < best$over - 1e-9)
      best <- list(breaks = signif(seq(lo, hi, length.out = nb), 12), limits = c(lo, hi), over = over)
  }
  if (is.null(best) || best$over > 0.1) return(nice_axis(t))
  pad <- 0.02 * diff(best$limits)                              # keep marks at an end off the axis line
  if (r[1] <= best$limits[1]) best$limits[1] <- best$limits[1] - pad
  if (r[2] >= best$limits[2]) best$limits[2] <- best$limits[2] + pad
  best[c("breaks", "limits")]
}
# The y axis covers the data and the trend; the band does not size it. Where the band runs
# past the axis it is cut at the panel edge by coord_cartesian() (nothing is dropped, the
# interval is not changed) and the legend says so.
yr <- c(d$value, d$trend)
ax <- time_axis(d$time); ay <- nice_axis(yr)
if (max(ay$breaks) < max(yr) || min(ay$breaks) > min(yr))    # the axis must end at a labelled tick
  ay <- nice_axis(yr, max_over = 0.2)
band_out <- function(ay) c(below = any(d$lwr < ay$limits[1]), above = any(d$upr > ay$limits[2]))
draw <- function(ax, ay) {
  cut <- any(band_out(ay))
  ggplot(d, aes(time)) +
    geom_ribbon(aes(ymin = lwr, ymax = upr), fill = tint(nature_pal[["blue"]], 0.7)) +
    geom_line(aes(y = value, group = run), colour = nature_pal[["grey_dark"]], linewidth = pt_line(0.5)) +
    geom_point(aes(y = value), colour = nature_pal[["grey_dark"]], size = 0.45, shape = 16) +
    geom_line(aes(y = trend), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
    scale_x_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0)) +
    scale_y_continuous(breaks = ay$breaks, limits = if (!cut) ay$limits, expand = c(0, 0),
                       labels = label_minus()) +
    (if (cut) coord_cartesian(ylim = ay$limits, expand = FALSE)  # band cut at the panel edge
     else coord_cartesian(clip = "off")) +                       # points at a limit are drawn whole
    labs(x = TIME_LABEL, y = VALUE_LABEL) +
    theme_nature() + theme(plot.margin = margin(1.5, 3, 1, 1, "mm"))
}
clear_ends <- function(a, v, len_mm, gap_mm = 0.5) {         # keep points gap_mm clear of the axis lines
  u <- diff(a$limits) / len_mm                                 # data units per mm
  if (min(v) - a$limits[1] < gap_mm * u) a$limits[1] <- min(v) - gap_mm * u
  if (a$limits[2] - max(v) < gap_mm * u) a$limits[2] <- max(v) + gap_mm * u
  a
}
ps <- panel_size_mm(draw(ax, ay), 89, 55)
ax <- clear_ends(ax, d$time, ps$width_mm); ay <- clear_ends(ay, d$value, ps$height_mm)
fig <- draw(ax, ay)
cut_side <- names(which(band_out(ay)))                         # "below", "above": where the band is cut

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_timeseries_band_", MODE)
nature_check(fig, 89, 55)
save_nature(fig, name, 89, 55)
write_source(d[, c("time", "value", "trend", "se", "lwr", "upr")],
             file.path("nature_figures", paste0(name, "_source_data.csv")))
model <- rbind(
  data.frame(result = "error model", estimate = p_ar, ci_low = NA, ci_high = NA,
             note = if (p_ar) paste0("AR(", p_ar, ") on the regular time grid, chosen by AIC") else "independent errors"),
  data.frame(result = paste0("AIC with AR(", 1:2, ") errors"), estimate = ifelse(is.finite(aic), aic, NA),
             ci_low = NA, ci_high = NA, note = ifelse(is.finite(aic), "REML", "did not converge")),
  if (length(phi)) data.frame(result = paste0("AR coefficient ", seq_along(phi)), estimate = phi,
                              ci_low = NA, ci_high = NA, note = "per time step"),
  data.frame(result = "trend effective degrees of freedom", estimate = edf, ci_low = NA, ci_high = NA, note = ""),
  data.frame(result = sprintf("Ljung-Box P, normalized residuals, %d lags", lb_lag), estimate = lb$p.value,
             ci_low = NA, ci_high = NA, note = "no remaining autocorrelation if large"),
  data.frame(result = sprintf("trend change from %s to %s", format(changes$from), format(changes$to)),
             estimate = changes$est, ci_low = changes$lo, ci_high = changes$hi, note = "95% CI"))
write_source(model, file.path("nature_figures", paste0(name, "_source_data_model.csv")))
en <- "\u2013"
u <- if (nzchar(UNIT)) paste0(" ", UNIT) else ""
dp <- max(0, 2 - floor(log10(max(abs(unlist(changes[, c("est", "lo", "hi")])), 1e-12))))
num <- function(v, d = dp) sub("^-", "\u2212", formatC(v, digits = d, format = "f"))
ft <- function(t) format(t, trim = TRUE)
verb <- function(e) if (e > 0) "rose" else "fell"
title <- if (nrow(changes) == 2) sprintf("%s %s from %s to %s, then %s.", SERIES_NAME, verb(changes$est[1]),
                                         ft(changes$from[1]), ft(changes$to[1]), verb(changes$est[2])) else
  if (sig(unlist(changes[1, ]))) sprintf("%s %s from %s to %s.", SERIES_NAME, verb(changes$est[1]),
                                        ft(changes$from[1]), ft(changes$to[1])) else
  sprintf("%s showed no clear trend from %s to %s.", SERIES_NAME, ft(d$time[1]), ft(d$time[n]))
chg_txt <- paste(sprintf("%s to %s, %s%s (95%% CI %s to %s)", ft(changes$from), ft(changes$to), num(changes$est), u,
                         num(changes$lo), num(changes$hi)), collapse = "; ")
legend_txt <- paste0("Fig. | ", title, " ",
  sprintf("Grey line and points, observed values (%d time points, %s%s%s%s); ", n, ft(d$time[1]), en, ft(d$time[n]),
          if (max(d$run) > 1) ", line broken at gaps" else ""),
  "blue line, smooth trend; band, approximate pointwise 95% confidence interval of the trend. ",
  sprintf("The trend is a penalized regression spline (effective d.f. %.1f) fitted by REML ", edf),
  if (p_ar) paste0(sprintf("together with AR(%d) errors (mgcv::gamm; AR coefficient%s %s per time step), so the band ",
                           p_ar, if (p_ar > 1) "s" else "", paste(num(phi, 2), collapse = " and ")),
                   "allows for the correlation between successive values; ",
                   if (is.finite(aic[3L - p_ar]))
                     sprintf("AR(%d) was chosen over AR(%d) by AIC (%.1f vs %.1f)", p_ar, 3L - p_ar, aic[p_ar], aic[3L - p_ar])
                   else sprintf("AR(%d) was used as the AR(%d) model did not converge", p_ar, 3L - p_ar),
                   sprintf(", and its normalized residuals show %s (Ljung%sBox, %d lags, P = %s). ",
                           if (lb$p.value >= 0.05) "no clear remaining autocorrelation" else
                             "some remaining autocorrelation, so the band may still be too narrow",
                           en, lb_lag, fmt_p(lb$p.value)))
  else sprintf(paste0("assuming independent errors, as models with correlated errors did not converge; residual ",
                      "autocorrelation (Ljung%sBox, %d lags, P = %s) would make the band too narrow. "),
               en, lb_lag, fmt_p(lb$p.value)),
  sprintf("Change in the trend: %s.", chg_txt),
  if (length(cut_side)) sprintf(paste0(" Where the band runs %s the y axis it is cut at the edge of the panel; ",
                                       "the band itself is unchanged and is given in full in the source data."),
                                paste(cut_side, collapse = " and ")) else "",
  if (n_in > n) sprintf(" %d of %d rows were left out for missing values.", n_in - n, n_in) else "",
  if (demo) paste0(" Data: R dataset LakeHuron, annual level of Lake Huron in feet (Brockwell, P. J. & Davis, R. A. ",
                   "Time Series and Forecasting Methods, 2nd edn, Series A, p. 555; Springer, 1991).")
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
