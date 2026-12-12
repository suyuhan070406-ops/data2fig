## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's pressure data: vapour pressure of mercury)
## Your CSV: one row per measurement, with a temperature column and a vapour-pressure
## column, both numbers. Rows with a missing value, a pressure of 0 or less, or a
## temperature at or below absolute zero are excluded and counted per field.
TEMP_COL      <- "temperature"   # temperature column
TEMP_UNIT     <- "C"             # its unit: "C" (degrees Celsius) or "K" (kelvin)
PRESSURE_COL  <- "pressure"      # vapour-pressure column
PRESSURE_UNIT <- "mmHg"          # its unit: "mmHg", "Torr", "Pa", "kPa", "bar" or "atm"
## Wording in the legend (NULL = "mercury" for the demo, "the sample" for your CSV)
SUBSTANCE     <- NULL            # e.g. "water"


## =========================================================================
##  5. The figure: Clausius-Clapeyron plot of a vapour-pressure curve
##     Message: ln p is close to a straight line in 1/T, whose slope gives the
##     enthalpy of vaporisation (95 % CI, in the legend); the residuals show
##     whether the enthalpy changes with temperature.            (89 x 100 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("ggtext", "patchwork"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  # the demo data have fixed columns and units (degrees C, mmHg)
  TEMP_COL <- "temperature"; PRESSURE_COL <- "pressure"; TEMP_UNIT <- "C"; PRESSURE_UNIT <- "mmHg"
  input <- data.frame(temperature = datasets::pressure$temperature,
                      pressure = datasets::pressure$pressure)
  message("Using the built-in demo data: datasets::pressure (vapour pressure of mercury)")
} else message("Reading data from ", normalizePath(DATA_FILE))
PA_PER <- c(mmHg = 101325 / 760, Torr = 101325 / 760, Pa = 1, kPa = 1000, bar = 1e5, atm = 101325)
if (!TEMP_UNIT %in% c("C", "K")) stop("D2F-E1001: ", 'TEMP_UNIT must be "C" or "K".')
if (!PRESSURE_UNIT %in% names(PA_PER))
  stop("D2F-E1001: ", "PRESSURE_UNIT must be one of: ", paste(names(PA_PER), collapse = ", "), ".")
t_off <- if (TEMP_UNIT == "C") 273.15 else 0            # add to the temperature to get kelvin
p_fac <- PA_PER[[PRESSURE_UNIT]]                         # multiply the pressure to get Pa
R_GAS  <- 8.314462618       # molar gas constant, J per K per mol (exact, SI 2019)
P_NORM <- 101325            # standard atmosphere in Pa (normal boiling point)
ink <- nature_pal[["ink"]]; minus <- "\u2212"; en <- "\u2013"
t_unit <- if (TEMP_UNIT == "C") "\u00b0C" else "K"
substance <- if (!is.null(SUBSTANCE)) SUBSTANCE else if (demo) "mercury" else "the sample"
check_cols <- function(cols, numeric_ok) {
  need <- c(TEMP_COL, PRESSURE_COL)
  if (length(setdiff(need, cols)))
    stop("D2F-E2001: ", "Column(s) not found in the data: ", paste(setdiff(need, cols), collapse = ", "),
         ". Set TEMP_COL and PRESSURE_COL at the top to your column names.")
  if (!all(numeric_ok[need]))
    stop("D2F-E2002: ", "Columns ", paste(need[!numeric_ok[need]], collapse = ", "), " must hold numbers ",
         "(temperature in ", TEMP_UNIT, ", pressure in ", PRESSURE_UNIT, ").")
}

## ---- 5a. Read and transform (the only part that differs by MODE) ----------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  head0 <- DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")
  check_cols(names(head0), vapply(head0, is.numeric, logical(1)))
  qi <- function(x) paste0('"', gsub('"', '""', x), '"')
  dbl <- function(v) sprintf("CAST('%.17g' AS DOUBLE)", v)
  tq <- qi(TEMP_COL); pq <- qi(PRESSURE_COL)
  cnt <- DBI::dbGetQuery(con, sprintf("
    SELECT COUNT(*) AS n,
           COUNT(*) FILTER (WHERE %1$s IS NULL) AS na_t,
           COUNT(*) FILTER (WHERE %2$s IS NULL) AS na_p,
           COUNT(*) FILTER (WHERE %1$s IS NULL AND %2$s IS NULL) AS na_both,
           COUNT(*) FILTER (WHERE %1$s IS NOT NULL AND %2$s IS NOT NULL
                              AND (%2$s <= 0 OR %1$s + %3$s <= 0)) AS bad
    FROM raw_data", tq, pq, dbl(t_off)))
  pts <- DBI::dbGetQuery(con, sprintf("
    WITH c AS (
      SELECT CAST(%1$s AS DOUBLE) AS t_in, CAST(%2$s AS DOUBLE) AS p_in
      FROM raw_data
      WHERE %1$s IS NOT NULL AND %2$s IS NOT NULL AND %2$s > 0 AND %1$s + %3$s > 0)
    SELECT t_in, p_in, t_in + %3$s AS temp_k,
           p_in * %4$s AS p_pa,
           1000.0 / (t_in + %3$s) AS inv_t,
           LN(p_in * %4$s) AS ln_p
    FROM c ORDER BY t_in, p_in", tq, pq, dbl(t_off), dbl(p_fac)))
  DBI::dbDisconnect(con, shutdown = TRUE)
  cnt <- lapply(cnt, as.integer)
  n_in <- cnt$n; na_t <- cnt$na_t; na_p <- cnt$na_p; na_both <- cnt$na_both; n_bad <- cnt$bad
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw), vapply(raw, is.numeric, logical(1)))
  tv <- as.numeric(raw[[TEMP_COL]]); pv <- as.numeric(raw[[PRESSURE_COL]])
  n_in <- nrow(raw)
  na_t <- sum(is.na(tv)); na_p <- sum(is.na(pv)); na_both <- sum(is.na(tv) & is.na(pv))
  both <- !is.na(tv) & !is.na(pv)
  ok <- both & pv > 0 & tv + t_off > 0
  n_bad <- sum(both & !ok)
  pts <- data.frame(t_in = tv[ok], p_in = pv[ok])
  pts$temp_k <- pts$t_in + t_off
  pts$p_pa <- pts$p_in * p_fac
  pts$inv_t <- 1000 / (pts$t_in + t_off)
  pts$ln_p <- log(pts$p_in * p_fac)
  pts <- pts[order(pts$t_in, pts$p_in), ]
}
rownames(pts) <- NULL
n_miss <- na_t + na_p - na_both
message(sprintf(paste("[%s mode] rows read: %d, used: %d, excluded: %d (temperature missing in %d,",
                      "pressure missing in %d, %d rows miss one or both; pressure not positive or",
                      "temperature at or below 0 K in %d)"),
                toupper(MODE), n_in, nrow(pts), n_in - nrow(pts), na_t, na_p, n_miss, n_bad))
if (nrow(pts) < 4) stop("D2F-E3001: ", "At least 4 usable rows are needed for the fits.")
if (length(unique(pts$t_in)) < 4) stop("D2F-E3001: ", "At least 4 different temperatures are needed for the fits.")

## ---- 5b. Fits (identical in both modes) -----------------------------------
# Clausius-Clapeyron: ln p = c - dH / (R T). With x = 1000/T the slope is -dH / (1000 R),
# so dH in kJ per mol = -R * slope. Unweighted least squares on ln p.
m1 <- lm(ln_p ~ inv_t, data = pts)
dh <- -R_GAS * coef(m1)[["inv_t"]]
dh_ci <- -R_GAS * rev(confint(m1)["inv_t", ])
r2 <- summary(m1)$r.squared
pts$fit_line <- unname(fitted(m1)); pts$residual <- unname(resid(m1))
# Three-term equation ln p = A + B/T + C ln T: dH changes linearly with T,
# dH(T) = R (C T - B), with heat-capacity change dCp = R C. Tested against the line
# with an extra-sum-of-squares F test (the line is the special case C = 0).
m3 <- lm(ln_p ~ I(1 / temp_k) + log(temp_k), data = pts)
B3 <- coef(m3)[[2]]; C3 <- coef(m3)[[3]]
dh_at <- function(tk) R_GAS * (C3 * tk - B3) / 1000
ft <- anova(m1, m3); f_stat <- ft$F[2]; f_p <- ft[["Pr(>F)"]][2]; f_df <- c(ft$Df[2], ft$Res.Df[2])
# normal boiling point of the three-term fit (only inside the measured range)
tb <- NA_real_
f_b <- function(tk) predict(m3, data.frame(temp_k = tk)) - log(P_NORM)
if (min(pts$p_pa) <= P_NORM && max(pts$p_pa) >= P_NORM)
  tb <- uniroot(f_b, range(pts$temp_k), tol = 1e-10)$root
# coarsely recorded pressures: rounding to the last digit given is an error of 2.5 % or more
sig_figs <- vapply(pts$p_in, function(v) {
  k <- 1; while (k < 15 && abs(signif(v, k) - v) > 1e-9 * abs(v)) k <- k + 1; k }, numeric(1))
rel_round <- 0.5 * 10^(floor(log10(pts$p_in)) - sig_figs + 1) / pts$p_in
coarse <- rel_round >= 0.025
pts$coarse <- coarse
# sensitivity: the straight line (and the F test) without the coarse values
sens <- NULL
if (any(coarse) && sum(!coarse) >= 5 && length(unique(pts$t_in[!coarse])) >= 5) {
  m1s <- lm(ln_p ~ inv_t, data = pts[!coarse, ])
  m3s <- lm(ln_p ~ I(1 / temp_k) + log(temp_k), data = pts[!coarse, ])
  sens <- list(dh = -R_GAS * coef(m1s)[["inv_t"]], ci = -R_GAS * rev(confint(m1s)["inv_t", ]),
               p = anova(m1s, m3s)[["Pr(>F)"]][2], n = sum(!coarse))
}
grid <- data.frame(inv_t = seq(min(pts$inv_t), max(pts$inv_t), length.out = 200))
grid$temp_k <- 1000 / grid$inv_t
grid$line <- predict(m1, grid)
grid$three_term_minus_line <- predict(m3, grid) - grid$line
fits <- data.frame(
  model = c("straight line", "straight line", "three-term", "three-term", "three-term"),
  quantity = c("dH_vap (kJ/mol)", "R2", "dH_vap at normal boiling point (kJ/mol)",
               "normal boiling point (K)", "dCp (J/K/mol)"),
  estimate = c(dh, r2, if (is.na(tb)) NA else dh_at(tb), tb, R_GAS * C3),
  ci_low = c(dh_ci[1], NA, NA, NA, NA), ci_high = c(dh_ci[2], NA, NA, NA, NA),
  n = nrow(pts), f_vs_line = c(NA, NA, f_stat, NA, NA), p_vs_line = c(NA, NA, f_p, NA, NA))
if (!is.null(sens))
  fits <- rbind(fits, data.frame(model = "straight line, coarse pressures left out",
    quantity = "dH_vap (kJ/mol)", estimate = sens$dh, ci_low = sens$ci[1], ci_high = sens$ci[2],
    n = sens$n, f_vs_line = NA, p_vs_line = sens$p))

## ---- 5c. Draw ---------------------------------------------------------------
num_lab <- function(b) { s <- format(b, trim = TRUE, scientific = FALSE, drop0trailing = TRUE)
                         s[b == 0] <- "0"; sub("^-", minus, s) }
every_other <- function(b) if (length(b) > 7 && length(b) %% 2 == 1)
  ifelse(seq_along(b) %% 2 == 1, num_lab(b), "") else num_lab(b)
# an axis that ends at labelled ticks at or just past the data: every 1-2-5 step is tried,
# each end at the first tick outside the data (or at a tick the data pass by at most 2 % of
# their range, kept inside by a 2 % pad); 3-7 ticks, or an odd number up to 13 with every
# other tick (both ends included) labelled. Among the steps whose ends overrun the data
# least (12 % of the data range first, then more), the one closest to n + 1 ticks is used.
ends_axis <- function(v, n = 5) {
  r <- range(v); span <- diff(r); if (span == 0) span <- abs(r[1]) + 1
  cand <- NULL
  for (e in floor(log10(span)) + (-2:1)) for (s in c(1, 2, 5)) {
    step <- s * 10^e
    lo0 <- floor(r[1] / step + 1e-9) * step; hi0 <- ceiling(r[2] / step - 1e-9) * step
    los <- c(lo0, if (lo0 + step - r[1] <= 0.02 * span) lo0 + step)
    his <- c(hi0, if (r[2] - (hi0 - step) <= 0.02 * span) hi0 - step)
    for (lo in los) for (hi in his) {
      nb <- round((hi - lo) / step) + 1
      if (nb < 3 || nb > 13 || (nb > 7 && nb %% 2 == 0)) next
      cand <- rbind(cand, data.frame(step = step, lo = lo, hi = hi, nb = nb,
                                     worst = max(r[1] - lo, hi - r[2], 0) / span))
    }
  }
  for (tol in c(0.12, 0.17, 0.25, 0.35, 0.5, Inf)) {
    ok <- cand[cand$worst <= tol, , drop = FALSE]
    if (nrow(ok)) break
  }
  ok <- ok[order(abs(ok$nb - (n + 1)), ok$worst), , drop = FALSE][1, ]
  b <- signif((round(ok$lo / ok$step) + 0:(ok$nb - 1)) * ok$step, 14)   # whole steps, no drift
  lim <- range(b); pad <- 0.02 * diff(lim)
  if (r[2] >= lim[2]) lim[2] <- r[2] + pad
  if (r[1] <= lim[1]) lim[1] <- r[1] - pad
  list(breaks = b, limits = lim)
}
ax_x <- ends_axis(pts$inv_t)
ax_y <- ends_axis(c(pts$ln_p, grid$line))
r_vals <- c(pts$residual, grid$three_term_minus_line, 0)
ax_r <- ends_axis(r_vals, n = 4)
t_name <- paste0("Temperature (", t_unit, ")")
# tc: list(breaks, labels) of the top temperature axis (labels "" = tick only)
x_scale <- function(tc) scale_x_continuous(
  breaks = ax_x$breaks, labels = every_other(ax_x$breaks), limits = ax_x$limits, expand = c(0, 0),
  sec.axis = if (!is.null(tc)) sec_axis(transform = ~ 1000 / . - t_off, breaks = tc$breaks,
                                        labels = tc$labels, name = t_name)
             else waiver())
pt_layer <- function() geom_point(shape = 21, size = 1.2, fill = "white", colour = ink, stroke = pt_stroke(0.5))
make_a <- function(tc) ggplot(pts, aes(inv_t, ln_p)) +
  geom_line(data = grid, aes(inv_t, line), colour = nature_pal[["blue"]], linewidth = pt_line(0.6)) +
  pt_layer() +
  x_scale(tc) +
  scale_y_continuous(breaks = ax_y$breaks, labels = every_other(ax_y$breaks), limits = ax_y$limits,
                     expand = c(0, 0)) +
  labs(x = NULL, y = "Vapour pressure, ln(*p*/Pa)") +
  theme_nature() +
  theme(axis.text.x.bottom = element_blank(),
        axis.title.y = ggtext::element_markdown(size = NATURE$text_pt, colour = ink),
        plot.margin = margin(1, 3, 1, 1, "mm"))
key_lab <- c(paste0("Straight line (constant \u0394*H*", md_sub("vap"), ")"),
             paste0("Three-term fit (\u0394*H*", md_sub("vap"), " linear in *T*)"))
key_plain <- c("Straight line (constant \u0394Hvap)", "Three-term fit (\u0394Hvap linear in T)")
make_b <- function(ax, key = NULL) {
  p <- ggplot(pts, aes(inv_t, residual)) +
    geom_hline(yintercept = 0, colour = nature_pal[["blue"]], linewidth = pt_line(0.5)) +
    geom_line(data = grid, aes(inv_t, three_term_minus_line), colour = nature_pal[["vermillion"]],
              linewidth = pt_line(0.5)) +
    pt_layer()
  if (!is.null(key)) p <- p +
    annotate("segment", x = key$x0, xend = key$x1, y = key$y, yend = key$y,
             colour = unname(nature_pal[c("blue", "vermillion")]), linewidth = pt_line(0.5)) +
    mm_rich(key$xt, key$y, key_lab, pt = NATURE$small_pt, hjust = 0)
  p + x_scale(NULL) +
    scale_y_continuous(breaks = ax$breaks, labels = every_other(ax$breaks), limits = ax$limits,
                       expand = c(0, 0)) +
    labs(x = paste0("Inverse temperature, 1,000/*T* (K", md_sup(paste0(minus, "1")), ")"),
         y = "Residual, ln(*p*/Pa)") +
    theme_nature() +
    theme(axis.title.x = ggtext::element_markdown(size = NATURE$text_pt, colour = ink),
          axis.title.y = ggtext::element_markdown(size = NATURE$text_pt, colour = ink),
          plot.margin = margin(1, 3, 1, 1, "mm"))
}
FIG_W <- 89; FIG_H <- 100; HEIGHTS <- c(1.9, 1)
stack <- function(a, b) a / b + plot_layout(heights = HEIGHTS) +
  plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT, colour = ink))
# panel sizes (mm) of the stacked figure, used to place ticks and the key in mm
panel_mm <- function(fig) {
  ragg::agg_png(tempfile(fileext = ".png"), width = FIG_W, height = FIG_H, units = "mm", res = 72)
  on.exit(grDevices::dev.off())
  g <- patchwork::patchworkGrob(fig)
  sz <- function(u, total, conv) { nul <- grid::unitType(u) == "null"
    fixed <- sum(conv(u[!nul], "mm", valueOnly = TRUE))
    (total - fixed) * as.numeric(u[nul]) / sum(as.numeric(u[nul])) }
  list(w = sz(g$widths, FIG_W, grid::convertWidth)[1], h = sz(g$heights, FIG_H, grid::convertHeight))
}
tc0 <- pretty(range(pts$t_in))
pm <- panel_mm(stack(make_a(list(breaks = tc0, labels = num_lab(tc0))), make_b(ax_r)))
pw <- pm$w; ph_b <- pm$h[2]
# every point stays at least 1.1 mm inside the panel (a point just past an end tick is not cut)
clear_lim <- function(lim, v, size_mm, clear_mm = 1.1) {
  u <- clear_mm / size_mm * diff(lim)
  c(min(lim[1], min(v) - u), max(lim[2], max(v) + u))
}
ax_x$limits <- clear_lim(ax_x$limits, pts$inv_t, pw)
ax_y$limits <- clear_lim(ax_y$limits, pts$ln_p, pm$h[1])
ax_r$limits <- clear_lim(ax_r$limits, pts$residual, ph_b)
# top axis: labelled ticks at round temperatures, and a tick at every half step between
# them, labelled where its label clears both neighbours (so the ticks stay evenly stepped)
x_mm <- function(v) (v - ax_x$limits[1]) / diff(ax_x$limits) * pw
in_view <- function(t) { t <- t[t + t_off > 0]; x <- 1000 / (t + t_off)
  t[x >= ax_x$limits[1] & x <= ax_x$limits[2]] }
tw <- in_view(pretty(range(pts$t_in), n = 5))
tc <- list(breaks = tw, labels = num_lab(tw))
if (length(tw) >= 2) {
  half <- diff(tw)[1] / 2
  hs <- in_view(c(min(tw) - half, tw + half))
  tb_all <- sort(c(tw, hs)); lab <- ifelse(tb_all %in% tw, num_lab(tb_all), "")
  for (m in hs) {
    i <- which(tb_all == m); nbr <- c(i - 1, i + 1); nbr <- nbr[nbr >= 1 & nbr <= length(tb_all)]
    room <- abs(x_mm(1000 / (tb_all[nbr] + t_off)) - x_mm(1000 / (m + t_off)))
    need <- (text_width_mm(num_lab(m), NATURE$text_pt) +
             text_width_mm(num_lab(tb_all[nbr]), NATURE$text_pt)) / 2 + 1.5
    if (all(room >= need)) lab[i] <- num_lab(m)
  }
  tc <- list(breaks = tb_all, labels = lab)
}
p_a <- make_a(tc)

# key for panel b: the first place along the top or bottom edge where the key clears every
# point (by 2.5 mm, so that no point reads as a key entry), the zero line and the curve
# (all measured in mm); if none, the axis grows by one labelled step; if still none, the
# colours are named in the legend only
key_w <- 4 + 1 + max(text_width_mm(key_plain, NATURE$small_pt)) + 0.3; key_h <- 6.2; inset <- 1
place_key <- function(ax) {
  y_mm <- function(v) (v - ax$limits[1]) / diff(ax$limits) * ph_b
  px <- x_mm(pts$inv_t); py <- y_mm(pts$residual)
  cx <- x_mm(grid$inv_t); cy <- y_mm(grid$three_term_minus_line); zy <- y_mm(0)
  free <- function(x0, y0) {
    x1 <- x0 + key_w; y1 <- y0 + key_h
    !any(px > x0 - 2.5 & px < x1 + 2.5 & py > y0 - 2.5 & py < y1 + 2.5) &&
      !any(cx > x0 - 0.6 & cx < x1 + 0.6 & cy > y0 - 0.6 & cy < y1 + 0.6) &&
      !(zy > y0 - 0.6 && zy < y1 + 0.6)
  }
  xs <- unique(c(inset, pw - inset - key_w, seq(inset, pw - inset - key_w, by = 2)))
  for (y0 in c(ph_b - inset - key_h, inset)) for (x0 in xs) if (free(x0, y0)) {
    to_x <- function(m) ax_x$limits[1] + m / pw * diff(ax_x$limits)
    to_y <- function(m) ax$limits[1] + m / ph_b * diff(ax$limits)
    return(list(x0 = to_x(x0), x1 = to_x(x0 + 4), xt = to_x(x0 + 5),
                y = to_y(y0 + key_h - c(1.4, 4.8))))
  }
  NULL
}
key <- place_key(ax_r)
step_r <- diff(ax_r$breaks)[1]
add <- if (length(ax_r$breaks) > 7) 1:2 else 1             # one labelled step
for (side in c("top", "bottom")) {
  if (!is.null(key)) break
  ax_try <- ax_r
  if (side == "top") {
    ax_try$breaks <- c(ax_r$breaks, max(ax_r$breaks) + step_r * add)
    ax_try$limits <- c(ax_r$limits[1], max(ax_try$breaks))
  } else {
    ax_try$breaks <- c(min(ax_r$breaks) - step_r * rev(add), ax_r$breaks)
    ax_try$limits <- c(min(ax_try$breaks), ax_r$limits[2])
  }
  ax_try$breaks <- signif(ax_try$breaks, 12)
  key <- place_key(ax_try); if (!is.null(key)) ax_r <- ax_try
}
if (is.null(key)) message("No free place for the key in panel b: the line colours are named in the legend.")
p_b <- make_b(ax_r, key)
fig <- stack(p_a, p_b)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_clausius_clapeyron_", MODE)
nature_check(list(p_a, p_b), FIG_W, FIG_H)
save_nature(fig, name, FIG_W, FIG_H)
src <- pts
names(src)[1:2] <- c(paste0("temperature_", if (TEMP_UNIT == "C") "degC" else "K"),
                     paste0("pressure_", PRESSURE_UNIT))
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(fits, file.path("nature_figures", paste0(name, "_source_data_fits.csv")))
write_source(grid, file.path("nature_figures", paste0(name, "_source_data_curves.csv")))

kj <- paste0(" kJ mol\u207b\u00b9"); jkm <- " J K\u207b\u00b9 mol\u207b\u00b9"
num <- function(x, d) sub("^-", minus, sprintf(paste0("%.", d, "f"), x))
fmt_t <- function(x) format(signif(x, 4), trim = TRUE)       # temperatures as given, at most 4 digits
t_rng <- paste0(fmt_t(min(pts$t_in)), en, fmt_t(max(pts$t_in)), " ", t_unit)
dhv <- "\u0394Hvap"
conv <- switch(PRESSURE_UNIT, Pa = "", mmHg = "converted from mmHg; 1 mmHg = 101,325/760 Pa; ",
               Torr = "converted from Torr; 1 Torr = 101,325/760 Pa; ", kPa = "converted from kPa; ",
               bar = "converted from bar; 1 bar = 100,000 Pa; ", atm = "converted from atm; 1 atm = 101,325 Pa; ")
three <- paste0("The three-term fit is ", if (f_p < 0.05) "better" else "not better",
  " (extra-sum-of-squares F test, F", f_df[1], ",", f_df[2], " = ", sprintf("%.2f", f_stat),
  ", P = ", fmt_p(f_p), "), with a heat-capacity change of vaporisation of ", num(R_GAS * C3, 1), jkm,
  if (!is.na(tb)) paste0(", and gives ", dhv, " = ", sprintf("%.1f", dh_at(tb)), kj,
                         " at its normal boiling point (", if (TEMP_UNIT == "C") sprintf("%.1f", tb - 273.15)
                         else sprintf("%.1f", tb), " ", t_unit, ")"), ". ")
lit <- ""
if (demo) {
  LIT_DH <- 59.11; LIT_TB <- 356.7          # CRC Handbook of Chemistry and Physics, 84th edn (2003)
  pct <- 100 * (dh - LIT_DH) / LIT_DH
  inside <- LIT_DH >= dh_ci[1] && LIT_DH <= dh_ci[2]
  lit <- paste0("The tabulated value for mercury at its normal boiling point (", LIT_TB, " ", t_unit, ") is ",
    sprintf("%.2f", LIT_DH), kj, " (CRC Handbook, 84th edn); the straight-line value is ",
    sprintf("%.1f%%", abs(pct)), if (pct >= 0) " higher" else " lower",
    if (inside) " and its 95% CI includes it. " else paste0(" and its 95% CI excludes it",
      if (f_p < 0.05) paste0(", because the line assumes one ", dhv, " over ", t_rng, " and so averages a ",
                             dhv, " that ", if (C3 < 0) "falls" else "rises",
                             " with temperature, which makes the residuals in b curve"), ". "))
}
rounding <- if (any(coarse)) paste0("The ", sum(coarse), " pressure", if (sum(coarse) > 1) "s",
  " recorded to only ", paste(sort(unique(sig_figs[coarse])), collapse = " or "), " significant figure",
  if (max(sig_figs[coarse]) > 1) "s", " (", fmt_t(min(pts$t_in[coarse])), en, fmt_t(max(pts$t_in[coarse])),
  " ", t_unit, "; rounding error ", sprintf("%.0f", 100 * min(rel_round[coarse])), en,
  sprintf("%.0f", 100 * max(rel_round[coarse])), "%) scatter more about the line",
  if (!is.null(sens)) paste0("; without them, ", dhv, " = ", sprintf("%.2f", sens$dh), kj, " (95% CI ",
    sprintf("%.2f", sens$ci[1]), en, sprintf("%.2f", sens$ci[2]), ") and the three-term test gives P = ",
    fmt_p(sens$p)), ". ") else ""
excl <- if (n_in == nrow(pts)) "No rows were excluded. " else
  paste0(n_in - nrow(pts), " of ", n_in, " rows were excluded (temperature missing in ", na_t,
         ", pressure missing in ", na_p, ", not physical in ", n_bad, "). ")
key_txt <- if (is.null(key)) "" else " (key)"
legend_txt <- paste0("Fig. | Clausius", en, "Clapeyron plot of the vapour pressure of ", substance,
  ". a, Natural logarithm of vapour pressure (", conv, "p in Pa) against inverse temperature (T in kelvin",
  if (TEMP_UNIT == "C") paste0(", ", t_unit, " + 273.15"), ") for ", nrow(pts), " measurements, ", t_rng,
  " (open circles; top axis, temperature). Blue line, straight line fitted by unweighted least squares ",
  "to ln p; its slope times ", minus, "R gives the enthalpy of vaporisation, ", dhv, " = ",
  sprintf("%.2f", dh), kj, " (95% CI ", sprintf("%.2f", dh_ci[1]), en, sprintf("%.2f", dh_ci[2]),
  "; R\u00b2 = ", sprintf("%.5f", r2), "; R = 8.314", jkm, "). b, Residuals from the straight line ",
  "(open circles; blue line, zero) and the difference between the three-term fit ln p = A + B/T + C ln T, ",
  "which lets ", dhv, " change linearly with T, and the straight line (vermillion line)", key_txt, ". ",
  three, lit, rounding, excl,
  if (demo) "Data: R dataset pressure (Weast, Handbook of Chemistry and Physics, CRC Press; 1973)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
