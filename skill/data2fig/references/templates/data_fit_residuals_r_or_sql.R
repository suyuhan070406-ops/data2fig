## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's Indometh data: indometacin in plasma)
## Your CSV: one row per sample, with three columns (names set below): a subject column
## (who or what was sampled, text or number), an x column (e.g. time of the sample, a
## number) and a y column (the measured value, a number above 0: it is fitted and drawn on
## a log scale). Rows with a missing value or a y value of 0 or less are excluded and
## counted per field.
SUBJECT_COL <- "Subject"   # subject column
X_COL       <- "time"      # x column
Y_COL       <- "conc"      # y column (measured value)
## Wording for your CSV (the demo uses its own). NULL = the column name, without a unit.
X_NAME    <- NULL    # x quantity, e.g. "Time after dose"
X_UNIT    <- NULL    # x unit, e.g. "h" (also the unit of the half-lives)
Y_NAME    <- NULL    # measured quantity, e.g. "Plasma concentration"
Y_UNIT    <- NULL    # its unit, e.g. "mg l^-1" (exponents after ^ are set as superscripts)
UNIT_WORD <- NULL    # one sampled unit, e.g. "patient" (NULL = "subject")
HALF_WORD <- NULL    # name for ln 2/k (NULL = "half-life"; e.g. "halving distance")
## =========================================================================
##  5. The figure: a two-phase decline fitted with one bi-exponential curve
##     a, measured value on a log axis with one bi-exponential curve fitted to
##     all subjects pooled, by least squares on the log scale (constant relative
##     error); b, residuals ln(observed/fitted) on the same x axis.
##     Message: two exponential phases describe the decline (half-lives with
##     95 % CIs and the test against one phase are in the legend).
##                                                               (89 x 90 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("patchwork", "ggtext"))
  if (!requireNamespace(p, quietly = TRUE))
    install.packages(p, repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  # the demo data have fixed columns, units and wording
  SUBJECT_COL <- "Subject"; X_COL <- "time"; Y_COL <- "conc"
  X_NAME <- "Time after dose"; X_UNIT <- "h"; Y_NAME <- "Plasma indometacin"
  Y_UNIT <- "\u00b5g ml^-1"; UNIT_WORD <- "subject"; HALF_WORD <- "half-life"
  input <- data.frame(Subject = as.character(datasets::Indometh$Subject),
                      time = datasets::Indometh$time, conc = datasets::Indometh$conc)
  message("Using the built-in demo data: datasets::Indometh (indometacin in plasma)")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substr(s, 1, 1)), substring(s, 2))
low1 <- function(s) paste0(tolower(substr(s, 1, 1)), substring(s, 2))
if (is.null(X_NAME)) X_NAME <- cap1(X_COL)
if (is.null(Y_NAME)) Y_NAME <- cap1(Y_COL)
if (is.null(UNIT_WORD)) UNIT_WORD <- "subject"
if (is.null(HALF_WORD)) HALF_WORD <- "half-life"
if (!demo && (is.null(X_UNIT) || is.null(Y_UNIT)))
  message("Set X_NAME, X_UNIT, Y_NAME and Y_UNIT at the top so that the axis titles carry units.")
check_cols <- function(cols, numeric_ok) {
  need <- c(SUBJECT_COL, X_COL, Y_COL)
  if (length(setdiff(need, cols)))
    stop("D2F-E2001: ", "Column(s) not found in the data: ", paste(setdiff(need, cols), collapse = ", "),
         ". Set SUBJECT_COL, X_COL and Y_COL at the top to your column names.")
  num <- c(X_COL, Y_COL)
  if (!all(numeric_ok[num]))
    stop("D2F-E2002: ", "Column(s) ", paste(num[!numeric_ok[num]], collapse = ", "), " must hold numbers only.")
}

## ---- 5a. Read and clean (the only part that differs by MODE) --------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  head0 <- DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")
  check_cols(names(head0), vapply(head0, is.numeric, logical(1)))
  qi <- function(x) paste0('"', gsub('"', '""', x), '"')
  sq <- qi(SUBJECT_COL); xq <- qi(X_COL); yq <- qi(Y_COL)
  cnt <- DBI::dbGetQuery(con, sprintf("
    SELECT COUNT(*) AS n_in,
           COUNT(*) FILTER (WHERE %1$s IS NULL) AS miss_subject,
           COUNT(*) FILTER (WHERE %2$s IS NULL) AS miss_x,
           COUNT(*) FILTER (WHERE %3$s IS NULL) AS miss_y,
           COUNT(*) FILTER (WHERE %3$s <= 0)    AS not_positive
    FROM raw_data", sq, xq, yq))
  d <- DBI::dbGetQuery(con, sprintf("
    SELECT CAST(%1$s AS VARCHAR) AS subject, CAST(%2$s AS DOUBLE) AS x, CAST(%3$s AS DOUBLE) AS y
    FROM raw_data
    WHERE %1$s IS NOT NULL AND %2$s IS NOT NULL AND %3$s > 0
    ORDER BY subject, x, y", sq, xq, yq))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw), vapply(raw, is.numeric, logical(1)))
  sv <- raw[[SUBJECT_COL]]; xv <- as.numeric(raw[[X_COL]]); yv <- as.numeric(raw[[Y_COL]])
  cnt <- data.frame(n_in = nrow(raw), miss_subject = sum(is.na(sv)), miss_x = sum(is.na(xv)),
                    miss_y = sum(is.na(yv)), not_positive = sum(!is.na(yv) & yv <= 0))
  k <- !is.na(sv) & !is.na(xv) & !is.na(yv) & yv > 0
  d <- data.frame(subject = as.character(sv[k]), x = xv[k], y = yv[k])
  d <- d[order(d$subject, d$x, d$y, method = "radix"), ]   # byte order, as DuckDB sorts
}
rownames(d) <- NULL
cnt <- lapply(cnt, as.integer)
n_excl <- cnt$n_in - nrow(d)
message(sprintf(paste("[%s mode] rows read: %d; missing: %s %d, %s %d, %s %d; %s not positive: %d;",
                      "%d rows excluded (some may miss more than one field), %d used"),
                toupper(MODE), cnt$n_in, SUBJECT_COL, cnt$miss_subject, X_COL, cnt$miss_x, Y_COL,
                cnt$miss_y, Y_COL, cnt$not_positive, n_excl, nrow(d)))
if (nrow(d) < 6 || length(unique(d$x)) < 5)
  stop("D2F-E3001: ", "The bi-exponential fit needs at least 6 usable rows at 5 or more different x values.")

## ---- 5b. Pooled bi-exponential fit on the log scale (identical in both modes) ----
# ln y = ln( exp(lA1 - exp(lrc1) x) + exp(lA2 - exp(lrc2) x) ): one curve for all subjects,
# least squares on ln y (constant relative error). Starting values from SSbiexp.
st <- tryCatch(getInitial(y ~ SSbiexp(x, A1, lrc1, A2, lrc2), data = d), error = function(e) NULL)
if (is.null(st)) stop("D2F-E3002: ", "No starting values for a bi-exponential fit were found: the data may not ",
                      "decline in two phases.")
fit_log <- function(s) tryCatch(nls(log(y) ~ log(exp(lA1 - exp(lrc1) * x) + exp(lA2 - exp(lrc2) * x)),
                                    data = d, start = s, control = nls.control(maxiter = 500)),
                                error = function(e) NULL)
m <- fit_log(list(lA1 = log(abs(st[["A1"]])), lrc1 = st[["lrc1"]],
                  lA2 = log(abs(st[["A2"]])), lrc2 = st[["lrc2"]]))
if (is.null(m)) {                                       # second try: start from the unweighted fit
  m_u <- tryCatch(nls(y ~ SSbiexp(x, A1, lrc1, A2, lrc2), data = d), error = function(e) NULL)
  if (!is.null(m_u)) { cu <- coef(m_u)
    m <- fit_log(list(lA1 = log(abs(cu[["A1"]])), lrc1 = cu[["lrc1"]],
                      lA2 = log(abs(cu[["A2"]])), lrc2 = cu[["lrc2"]])) }
}
if (is.null(m)) stop("D2F-E3002: ", "The bi-exponential model could not be fitted to these data on the log scale.")
est <- coef(m); se <- summary(m)$coefficients[, "Std. Error"]
rse <- summary(m)$sigma; dfr <- df.residual(m)
rates <- c("lrc1", "lrc2")
ci <- tryCatch(suppressMessages(confint(m, parm = rates)), error = function(e) NULL)
ci_kind <- "profile-t"                                   # profile likelihood intervals
if (is.null(ci) || any(!is.finite(ci))) {                # profiling can fail on flat surfaces
  ci <- cbind(est[rates] - qt(0.975, dfr) * se[rates], est[rates] + qt(0.975, dfr) * se[rates])
  rownames(ci) <- rates; ci_kind <- "Wald t"
  message("Profiling failed: Wald t intervals are used for the rate constants.")
}
ord <- rates[order(-est[rates])]                         # fast phase (larger rate) first
amp <- c(lrc1 = "lA1", lrc2 = "lA2")
half <- function(lrc) log(2) / exp(lrc)                  # ln 2 / k, in the unit of x
phases <- data.frame(phase = c("fast", "slow"), amplitude = exp(unname(est[amp[ord]])),
                     log_rate = unname(est[ord]), log_rate_lo = unname(ci[ord, 1]),
                     log_rate_hi = unname(ci[ord, 2]), half_life = half(unname(est[ord])),
                     half_life_lo = half(unname(ci[ord, 2])), half_life_hi = half(unname(ci[ord, 1])),
                     ci = ci_kind)
# one phase against two: ln y = ln A - k x is a straight line in x (extra-sum-of-squares F test)
m0 <- lm(log(y) ~ x, data = d)
rss0 <- sum(resid(m0)^2); rss1 <- sum(resid(m)^2); f_df <- c(df.residual(m0) - dfr, dfr)
f_stat <- ((rss0 - rss1) / f_df[1]) / (rss1 / f_df[2])
f_p <- pf(f_stat, f_df[1], f_df[2], lower.tail = FALSE)
tests <- data.frame(quantity = c("residual s.e. (ln units)", "F, one vs two phases"),
                    estimate = c(rse, f_stat), df1 = c(dfr, f_df[1]), df2 = c(NA, f_df[2]),
                    p = c(NA, f_p), n = nrow(d), subjects = length(unique(d$subject)))
d$fitted <- exp(as.numeric(fitted(m))); d$residual_ln <- as.numeric(resid(m))
curve <- data.frame(x = seq(min(d$x), max(d$x), length.out = 200))
curve$fit <- exp(as.numeric(predict(m, curve)))
n_shared <- local({ k <- paste(d$x, d$y); sum(k %in% k[duplicated(k)]) })   # drawn on top of each other
x_first <- min(d$x); x_last <- max(d$x)
sd_at <- function(t) if (sum(d$x == t) >= 3) sd(d$residual_ln[d$x == t]) else NA

## ---- 5c. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]; minus <- "\u2212"; en <- "\u2013"
sup_chr <- c("-" = "\u207b", "0" = "\u2070", "1" = "\u00b9", "2" = "\u00b2", "3" = "\u00b3",
             "4" = "\u2074", "5" = "\u2075", "6" = "\u2076", "7" = "\u2077", "8" = "\u2078", "9" = "\u2079")
pow_re <- "\\^-?[0-9]+"
unit_md <- function(u) {                                 # "mg l^-1": exponent drawn at 5 pt
  while (grepl(pow_re, u)) { e <- regmatches(u, regexpr(pow_re, u))
    u <- sub(pow_re, md_sup(sub("-", minus, substring(e, 2), fixed = TRUE)), u) }
  u }
unit_txt <- function(u) {                                # the same unit in the legend text
  while (grepl(pow_re, u)) { e <- regmatches(u, regexpr(pow_re, u))
    u <- sub(pow_re, paste(sup_chr[strsplit(substring(e, 2), "")[[1]]], collapse = ""), u) }
  u }
with_unit <- function(name, u, f = identity) if (is.null(u)) name else paste0(name, " (", f(u), ")")
x_u <- if (is.null(X_UNIT)) "" else paste0(" ", X_UNIT)          # after a half-life
num2 <- function(x) sub("\\.$", "", formatC(signif(x, 2), digits = 2, format = "fg", flag = "#"))
lab_num <- function(b) vapply(b, function(v) sub("^-", minus, format(v, scientific = FALSE,
                              drop0trailing = TRUE, trim = TRUE)), "")
# Log axis: ticks at 1-2-5 or 1-3 steps per decade, whichever ends closer to the data.
log_axis <- function(x) {
  r <- log10(range(x)); best <- NULL
  for (s in list(c(1, 2, 5), c(1, 3))) {
    b <- sort(signif(as.vector(outer(s, 10^((floor(r[1]) - 1):(ceiling(r[2]) + 1)))), 6))
    lo <- max(b[log10(b) <= r[1] + 1e-9]); hi <- min(b[log10(b) >= r[2] - 1e-9])
    over <- (r[1] - log10(lo)) + (log10(hi) - r[2])
    if (is.null(best) || over < best$over - 1e-9) best <- list(breaks = b[b >= lo & b <= hi], over = over)
  }
  list(breaks = best$breaks, limits = range(best$breaks))
}
# Residual axis, symmetric about zero: ends at the smallest labelled tick that keeps every
# point clear_mm inside the panel, with 3-7 ticks (5 preferred).
sym_axis <- function(r_max, panel_mm, clear_mm = 1.1) {
  best <- NULL
  for (e in floor(log10(r_max)) + (-1:1)) for (s in c(1, 2, 2.5, 5)) {
    step <- s * 10^e; E <- ceiling(r_max / step - 1e-9) * step
    while (E - r_max < clear_mm / panel_mm * 2 * E) E <- E + step
    nb <- 2 * round(E / step) + 1
    if (nb >= 3 && nb <= 7 && (is.null(best) || E < best$E - 1e-12 ||        # then closest to 5 ticks
                               (abs(E - best$E) < 1e-12 && abs(nb - 5) < abs(best$nb - 5))))
      best <- list(E = E, step = step, nb = nb)
  }
  b <- signif(seq(-best$E, best$E, by = best$step), 10)
  list(breaks = b, limits = c(-best$E, best$E))
}
# Panel sizes (mm) of the stacked figure; limits widened so that every mark stays
# clear_mm inside the panel ends (marks never touch an axis line).
panel_mm <- function(fig, width_mm, height_mm) {
  ragg::agg_png(tempfile(fileext = ".png"), width = width_mm, height = height_mm, units = "mm", res = 72)
  on.exit(grDevices::dev.off())
  g <- patchwork::patchworkGrob(fig)
  sz <- function(u, total, conv) { nul <- grid::unitType(u) == "null"
    fixed <- sum(conv(u[!nul], "mm", valueOnly = TRUE))
    (total - fixed) * as.numeric(u[nul]) / sum(as.numeric(u[nul])) }
  list(w = sz(g$widths, width_mm, grid::convertWidth)[1], h = sz(g$heights, height_mm, grid::convertHeight))
}
clear_ends <- function(lim, rng, panel_mm, clear_mm = 1.1) {
  u <- clear_mm / panel_mm * diff(lim)
  c(min(lim[1], rng[1] - u), max(lim[2], rng[2] + u))
}
FIG_W <- 89; FIG_H <- 90; HEIGHTS <- c(1, 0.55)
ax <- nice_axis(d$x)
ay <- log_axis(c(d$y, curve$fit))
r_max <- max(abs(d$residual_ln))
pt_style <- list(shape = 21, size = 1.2, stroke = pt_stroke(0.4), colour = ink,
                 fill = grDevices::adjustcolor(ink, alpha.f = 0.3))
x_scale <- scale_x_continuous(breaks = ax$breaks, labels = lab_num(ax$breaks), limits = ax$limits,
                              expand = c(0, 0))
md_axis <- ggtext::element_markdown(size = NATURE$text_pt, colour = ink)
plural <- function(w, n) if (n == 1) w else paste0(w, "s")
n_subj <- length(unique(d$subject))
key_lab <- c(sprintf("%d %s from %d %s", nrow(d), plural("sample", nrow(d)), n_subj, plural(UNIT_WORD, n_subj)),
             "Bi-exponential fit, pooled")
make_fit <- function(ylim, key = NULL) {
  p <- ggplot(d, aes(x, y)) +
    do.call(geom_point, pt_style) +
    geom_line(data = curve, aes(x, fit), colour = nature_pal[["blue"]], linewidth = pt_line(0.6))
  if (!is.null(key)) p <- p +
    do.call(annotate, c(list("point", x = key$xg, y = key$y[1]), pt_style)) +
    annotate("segment", x = key$x0, xend = key$x1, y = key$y[2], yend = key$y[2],
             colour = nature_pal[["blue"]], linewidth = pt_line(0.6)) +
    mm_text(key$xt, key$y, hjust = 0, pt = NATURE$small_pt, label = key_lab)
  p + x_scale +
    scale_y_continuous(trans = "log10", breaks = ay$breaks, labels = lab_num(ay$breaks),
                       limits = ylim, expand = c(0, 0)) +
    labs(x = NULL, y = with_unit(Y_NAME, Y_UNIT, unit_md)) +
    theme_nature() +
    theme(axis.text.x = element_blank(), axis.title.y = md_axis,
          plot.margin = margin(1, 3, 1, 1, "mm"))
}
make_res <- function(ar) {
  ggplot(d, aes(x, residual_ln)) +
    geom_hline(yintercept = 0, colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5)) +
    do.call(geom_point, pt_style) +
    x_scale +
    scale_y_continuous(breaks = ar$breaks, labels = lab_num(ar$breaks), limits = ar$limits, expand = c(0, 0)) +
    labs(x = with_unit(X_NAME, X_UNIT, unit_md), y = "ln(observed/fitted)") +
    theme_nature() +
    theme(axis.title.x = md_axis, plot.margin = margin(1, 3, 1, 1, "mm"))
}
stack_panels <- function(a, b) a / b + plot_layout(heights = HEIGHTS) +
  plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
pm <- panel_mm(stack_panels(make_fit(ay$limits), make_res(sym_axis(r_max, 25))), FIG_W, FIG_H)
pw <- pm$w; ph <- pm$h
ay$limits <- 10^clear_ends(log10(ay$limits), log10(range(c(d$y, curve$fit))), ph[1])
ar <- sym_axis(r_max, ph[2])
# key for panel a: the first place along the top or bottom edge where it clears every
# point and the curve (in mm); if none, the marks are named in the legend only
key_w <- 4 + 1 + max(text_width_mm(key_lab, NATURE$small_pt)) + 0.3; key_h <- 5.6; inset <- 1.5
x_mm <- function(v) (v - ax$limits[1]) / diff(ax$limits) * pw
ly <- log10(ay$limits); y_mm <- function(v) (log10(v) - ly[1]) / diff(ly) * ph[1]
place_key <- function() {
  px <- x_mm(d$x); py <- y_mm(d$y); cx <- x_mm(curve$x); cy <- y_mm(curve$fit)
  free <- function(x0, y0) { x1 <- x0 + key_w; y1 <- y0 + key_h
    !any(px > x0 - 2.5 & px < x1 + 2.5 & py > y0 - 2.5 & py < y1 + 2.5) &&
      !any(cx > x0 - 0.6 & cx < x1 + 0.6 & cy > y0 - 0.6 & cy < y1 + 0.6) }
  xs <- unique(c(pw - inset - key_w, inset, rev(seq(inset, pw - inset - key_w, by = 2))))
  for (y0 in c(ph[1] - inset - key_h, inset)) for (x0 in xs) if (free(x0, y0)) {
    to_x <- function(v) ax$limits[1] + v / pw * diff(ax$limits)
    to_y <- function(v) 10^(ly[1] + v / ph[1] * diff(ly))
    return(list(xg = to_x(x0 + 2), x0 = to_x(x0), x1 = to_x(x0 + 4), xt = to_x(x0 + 5),
                y = to_y(y0 + key_h - c(1.4, 4.2))))
  }
  NULL
}
key <- place_key()
if (is.null(key)) message("No free place for the key in panel a: the marks are named in the legend only.")
p_fit <- make_fit(ay$limits, key); p_res <- make_res(ar)
fig <- stack_panels(p_fit, p_res)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_fit_residuals_", MODE)
nature_check(list(p_fit, p_res), FIG_W, FIG_H)
save_nature(fig, name, FIG_W, FIG_H)
src <- d; names(src)[1:3] <- c(SUBJECT_COL, X_COL, Y_COL)
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(curve, file.path("nature_figures", paste0(name, "_source_data_curve.csv")))
write_source(phases, file.path("nature_figures", paste0(name, "_source_data_phases.csv")))
write_source(tests, file.path("nature_figures", paste0(name, "_source_data_tests.csv")))
sd0 <- sd_at(x_first); sd1 <- sd_at(x_last)
x_txt <- low1(X_NAME); y_u <- if (is.null(Y_UNIT)) "" else paste0(" ", unit_txt(Y_UNIT))
hw <- HALF_WORD; hws <- if (grepl("life$", hw)) sub("life$", "lives", hw) else paste0(hw, "s")
legend_txt <- paste0("Fig. | A pooled bi-exponential fit gives ", hws, " of ", num2(phases$half_life[1]),
  x_u, " and ", num2(phases$half_life[2]), x_u,
  if (demo) " for plasma indometacin after an intravenous dose", ". ",
  "a, ", Y_NAME, " (logarithmic axis", if (!is.null(Y_UNIT)) paste0(",", y_u), ") against ", x_txt,
  " for ", key_lab[1], " (circles, semi-transparent",
  if (n_shared > 0) sprintf("; the %d samples that share their %s and value with another appear darker",
                            n_shared, x_txt), "). ",
  "Blue line, bi-exponential model y = A1 exp(", minus, "k1 x) + A2 exp(", minus, "k2 x) fitted to all ",
  plural(UNIT_WORD, 2), " pooled (one curve; differences between ", plural(UNIT_WORD, 2),
  " are not modelled) by nonlinear least squares on ln y, which assumes a constant relative error. ",
  "Two phases fit ", if (f_p < 0.05) "better" else "no better", " than one (extra-sum-of-squares F test against ",
  "a single exponential, F", f_df[1], ",", f_df[2], " = ", sprintf("%.1f", f_stat), ", P = ", fmt_p(f_p), "). ",
  cap1(hws), " ln 2/k with 95% ", ci_kind, " confidence intervals: fast phase ",
  num2(phases$half_life[1]), x_u, " (", num2(phases$half_life_lo[1]), en, num2(phases$half_life_hi[1]),
  x_u, "), slow phase ", num2(phases$half_life[2]), x_u, " (", num2(phases$half_life_lo[2]), en,
  num2(phases$half_life_hi[2]), x_u, "). These intervals treat the ", nrow(d), " samples as independent, ",
  "although they come from ", n_subj, " ", plural(UNIT_WORD, n_subj), " (repeated measures), so they understate ",
  "the uncertainty. b, Residuals, ln(observed/fitted), against ", x_txt, "; grey line, zero. ",
  "Residual standard error ", num2(rse), " (natural-log units, about ", sprintf("%.0f", 100 * (exp(rse) - 1)),
  "% relative error; ", dfr, " degrees of freedom)",
  if (!is.na(sd0) && !is.na(sd1)) sprintf("; the s.d. of the residuals is %s at %s%s and %s at %s%s",
                                          num2(sd0), format(x_first), x_u, num2(sd1), format(x_last), x_u), ". ",
  if (n_excl > 0) sprintf(paste0("%d of %d rows were excluded (%s missing in %d, %s missing in %d, %s missing ",
                                 "in %d, %s 0 or less in %d). "), n_excl, cnt$n_in, SUBJECT_COL, cnt$miss_subject,
                          X_COL, cnt$miss_x, Y_COL, cnt$miss_y, Y_COL, cnt$not_positive)
  else "No rows were excluded. ",
  if (demo) paste0("Data: R dataset Indometh (Kwan et al., J. Pharmacokinet. Biopharm. 4, 255", en, "280; 1976).")
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
