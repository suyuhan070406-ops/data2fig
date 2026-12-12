## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Both modes produce the same source data and the same figure.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's Puromycin enzyme kinetics data)
## Your CSV: one row per rate measurement, with these three columns. A Michaelis-Menten
## curve, rate = Vmax * c / (Km + c), is fitted to each state. Rows missing any of the
## three are excluded and counted per column.
STATE_COL <- "state" # condition of each row: text or whole numbers, exactly 2 different values,
                     # each measured at 3 or more different concentrations
CONC_COL  <- "conc"  # substrate concentration: numbers >= 0, in the unit named in CONC_UNIT
RATE_COL  <- "rate"  # reaction rate: numbers, in the unit named in RATE_UNIT
UNIT_COL  <- NULL    # experimental unit (preparation, culture), e.g. "prep": replicate rows of one unit at one concentration are averaged; "none" = every row is independent
STATE_NAMES <- NULL  # names written beside the curves, e.g. c(ctrl = "Control", ko = "Knockout");
                     # NULL = the values of STATE_COL with a capital first letter
## Wording on the axes and in the legend (NULL = the demo wording; set the units for your CSV)
CONC_NAME  <- NULL   # x-axis quantity, e.g. "Glucose concentration"; NULL = "Substrate concentration"
CONC_UNIT  <- NULL   # its unit; write exponents with ^, e.g. "mmol L^-1"
RATE_NAME  <- NULL   # y-axis quantity, e.g. "Uptake rate"; NULL = "Reaction rate"
RATE_UNIT  <- NULL   # its unit, e.g. "nmol min^-1 mg^-1"
STATE_NOUN <- NULL   # how the legend names the rows of one state, %s = its name from STATE_NAMES,
                     # e.g. "plants from %s"; NULL = "the %s group"

## =========================================================================
##  5. The figure: Michaelis-Menten kinetics of one reaction in two states.
##     a, rate against substrate concentration with one fit per state;
##     b, c, Vmax and Km with 95 % profile-t CIs and Holm-adjusted
##     extra-sum-of-squares F tests.                            (89 x 100 mm)
##     Demo message: puromycin treatment raises the maximum rate (Vmax) with
##     no detectable change in the Michaelis constant (Km).
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("ggtext", "patchwork"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(state = as.character(datasets::Puromycin$state), conc = datasets::Puromycin$conc,
                      rate = datasets::Puromycin$rate)
  STATE_COL <- "state"; CONC_COL <- "conc"; RATE_COL <- "rate"
  message("Using the built-in demo data: datasets::Puromycin")
} else message("Reading data from ", normalizePath(DATA_FILE))
DATA_FILE <- unit_guard(c(STATE_COL, CONC_COL), RATE_COL, between = STATE_COL)   # replicates of one unit: n = units
if (is.null(CONC_NAME)) CONC_NAME <- "Substrate concentration"
if (is.null(RATE_NAME)) RATE_NAME <- "Reaction rate"
if (is.null(CONC_UNIT)) CONC_UNIT <- if (demo) "ppm" else ""
if (is.null(RATE_UNIT)) RATE_UNIT <- if (demo) "counts min^-2" else ""
if (!nzchar(CONC_UNIT) || !nzchar(RATE_UNIT))
  message("CONC_UNIT or RATE_UNIT is not set at the top of the script: the axes will show no unit.")
check_cols <- function(have) {
  miss <- setdiff(c(STATE_COL, CONC_COL, RATE_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set STATE_COL, CONC_COL and RATE_COL at the top.")
}
check_num <- function(ok) if (!all(ok))
  stop("D2F-E2002: ", "CONC_COL (", CONC_COL, ") and RATE_COL (", RATE_COL, ") must hold numbers only; ",
       "non-numeric text was found in ", paste(c(CONC_COL, RATE_COL)[!ok], collapse = " and "), ".")

## ---- 5a. Read (the only part that differs by MODE) -------------------------
FIELDS <- c("state", "conc", "rate")
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT %s AS state, %s AS conc, %s AS rate FROM raw_data",
                              qi(STATE_COL), qi(CONC_COL), qi(RATE_COL)))
  typ <- DBI::dbGetQuery(con, "SELECT conc, rate FROM obs LIMIT 0")
  check_num(c(is.numeric(typ$conc), is.numeric(typ$rate)))
  cnt <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n, COUNT(*) - COUNT(state) AS state, COUNT(*) - COUNT(conc) AS conc,
           COUNT(*) - COUNT(rate) AS rate
    FROM obs")
  pts <- DBI::dbGetQuery(con, "
    SELECT CAST(state AS VARCHAR) AS state, CAST(conc AS DOUBLE) AS conc, CAST(rate AS DOUBLE) AS rate
    FROM obs
    WHERE state IS NOT NULL AND conc IS NOT NULL AND rate IS NOT NULL
    ORDER BY state, conc, rate")
  DBI::dbDisconnect(con, shutdown = TRUE)
  n_in <- cnt$n; n_na <- unlist(cnt[FIELDS])
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  obs <- data.frame(state = raw[[STATE_COL]], conc = raw[[CONC_COL]], rate = raw[[RATE_COL]])
  check_num(c(is.numeric(obs$conc), is.numeric(obs$rate)))
  n_in <- nrow(obs); n_na <- colSums(is.na(obs[, FIELDS]))
  k <- complete.cases(obs)
  pts <- data.frame(state = as.character(obs$state[k]), conc = as.numeric(obs$conc[k]),
                    rate = as.numeric(obs$rate[k]))
  pts <- pts[order(pts$state, pts$conc, pts$rate, method = "radix"), ]   # byte order, as in SQL
}
rownames(pts) <- NULL
message(sprintf("[%s mode] rows read: %d, used: %d, excluded: %d (missing %s %d, %s %d, %s %d)",
                toupper(MODE), n_in, nrow(pts), n_in - nrow(pts), STATE_COL, n_na[["state"]], CONC_COL,
                n_na[["conc"]], RATE_COL, n_na[["rate"]]))
if (any(pts$conc < 0)) stop("D2F-E1001: ", "CONC_COL (", CONC_COL, ") has negative concentrations: ",
                            paste(head(unique(pts$conc[pts$conc < 0]), 5), collapse = ", "))

## ---- 5b. Fits and tests (identical in both modes) -----------------------------
st <- sort(unique(pts$state), method = "radix")
if (length(st) != 2)
  stop("D2F-E1001: ", "This figure compares exactly two states; found ", length(st), " in ", STATE_COL, ": ",
       paste(head(st, 10), collapse = ", "))
n_conc <- vapply(st, function(s) length(unique(pts$conc[pts$state == s])), numeric(1))
if (any(n_conc < 3))
  stop("D2F-E3001: ", "Each state needs rates at 3 or more different concentrations; ",
       paste(sprintf("%s has %d", st, n_conc), collapse = ", "), ".")
lab <- setNames(paste0(toupper(substr(st, 1, 1)), substring(st, 2)), st)
if (!is.null(STATE_NAMES)) {
  if (!all(st %in% names(STATE_NAMES)))
    stop("D2F-E1001: ", "STATE_NAMES must name every state: ", paste(st, collapse = ", "))
  lab <- setNames(as.character(STATE_NAMES[st]), st)
}
noun <- setNames(sprintf(if (is.null(STATE_NOUN)) "the %s group" else STATE_NOUN, lab), st)
if (demo && is.null(STATE_NOUN)) noun <- c(treated = "puromycin-treated cells", untreated = "untreated cells")[st]
fit_or_stop <- function(expr, what) tryCatch(expr, error = function(e)
  stop("D2F-E1001: ", "The Michaelis-Menten fit ", what, " failed (", conditionMessage(e), "). Check that the rates ",
       "rise with concentration and level off, and that STATE_COL, CONC_COL and RATE_COL are right.",
       call. = FALSE))
# separate Michaelis-Menten fit per state: rate = Vm * conc / (K + conc)
fit <- setNames(lapply(st, function(s)
  fit_or_stop(nls(rate ~ SSmicmen(conc, Vm, K), data = pts[pts$state == s, ]), paste("for", s))), st)
# 95 % profile-t intervals; if profiling fails for a state, Wald intervals for both (said in the legend)
ci <- lapply(fit, function(m) tryCatch(suppressMessages(confint(m)), error = function(e) NULL))
ci_type <- if (any(vapply(ci, is.null, logical(1)))) "Wald" else "profile-t"
if (ci_type == "Wald") ci <- lapply(fit, confint.default)
est <- do.call(rbind, lapply(st, function(s) {
  m <- fit[[s]]; cs <- ci[[s]]
  data.frame(state = s, n = sum(pts$state == s), Vm = coef(m)[["Vm"]], Vm_lo = cs["Vm", 1],
             Vm_hi = cs["Vm", 2], K = coef(m)[["K"]], K_lo = cs["K", 1], K_hi = cs["K", 2],
             resid_se = summary(m)$sigma, resid_df = df.residual(m), ci_type = ci_type)
}))
rownames(est) <- NULL
# joint model (one residual variance): parameters separate, or one or both shared
d2 <- data.frame(pts, s = match(pts$state, st))
v0 <- est$Vm; k0 <- est$K
m_sep <- fit_or_stop(nls(rate ~ Vm[s] * conc / (K[s] + conc), d2, start = list(Vm = v0, K = k0)), "(joint)")
m_K   <- fit_or_stop(nls(rate ~ Vm[s] * conc / (K + conc), d2, start = list(Vm = v0, K = mean(k0))), "(Km shared)")
m_V   <- fit_or_stop(nls(rate ~ Vm * conc / (K[s] + conc), d2, start = list(Vm = mean(v0), K = k0)), "(Vmax shared)")
m_all <- fit_or_stop(nls(rate ~ Vm * conc / (K + conc), d2, start = list(Vm = mean(v0), K = mean(k0))), "(all shared)")
ftest <- function(m0, what) {                                   # extra-sum-of-squares F test
  a <- anova(m0, m_sep)
  data.frame(test = what, F = a[["F value"]][2], df1 = as.integer(a$Df[2]),
             df2 = as.integer(a$Res.Df[2]), P = a[["Pr(>F)"]][2])
}
tests <- rbind(ftest(m_all, "all parameters shared"), ftest(m_V, "Vmax shared"), ftest(m_K, "Km shared"))
tests$P_holm <- c(NA, p.adjust(tests$P[2:3], "holm"))           # the two single-parameter tests
pV <- tests$P_holm[2]; pK <- tests$P_holm[3]

## ---- 5c. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]
cols <- setNames(unname(nature_pal[c("blue", "vermillion")]), st)
shp <- setNames(c(21, 24), st)                                   # circle, triangle
# a: fills at 50 % opacity so coincident measurements stay visible (thin outlines stay opaque);
# b, c: the same colour flattened onto white (tint), so error bars do not show through
fill_a <- setNames(grDevices::adjustcolor(cols, alpha.f = 0.5), st)
fill_bc <- setNames(vapply(cols, tint, character(1), amount = 0.25), st)
PT_A <- 1.4; PT_BC <- 1.8; OUTLINE <- 0.4                        # point sizes (mm), outline (pt)
# units: "^-2" becomes a 5-pt superscript on the axes and a Unicode superscript in the legend
unit_md <- function(u) {
  while (grepl("\\^-?[0-9]+", u)) {
    e <- regmatches(u, regexpr("\\^-?[0-9]+", u))
    u <- sub(e, md_sup(sub("-", "\u2212", substring(e, 2), fixed = TRUE)), u, fixed = TRUE)
  }
  u
}
unit_txt <- function(u) {
  sup <- c("-" = "\u207b", "0" = "\u2070", "1" = "\u00b9", "2" = "\u00b2", "3" = "\u00b3", "4" = "\u2074",
           "5" = "\u2075", "6" = "\u2076", "7" = "\u2077", "8" = "\u2078", "9" = "\u2079")
  while (grepl("\\^-?[0-9]+", u)) {
    e <- regmatches(u, regexpr("\\^-?[0-9]+", u))
    u <- sub(e, paste(sup[strsplit(substring(e, 2), "")[[1]]], collapse = ""), u, fixed = TRUE)
  }
  u
}
in_par <- function(u) if (nzchar(u)) paste0(" (", u, ")") else ""
xs <- seq(0, max(pts$conc), length.out = 241)
curves <- do.call(rbind, lapply(st, function(s)
  data.frame(state = s, conc = xs, rate_fit = as.numeric(predict(fit[[s]], data.frame(conc = xs))))))
ax <- nice_axis(pts$conc, include_zero = TRUE)
# one rate scale for a and b (deliberate, so b reads against a): data, fitted curves, Vmax intervals
ay <- nice_axis(c(pts$rate, curves$rate_fit, est$Vm_lo, est$Vm_hi), include_zero = TRUE)
p_a0 <- ggplot(pts, aes(conc, rate)) +
  geom_line(data = curves, aes(conc, rate_fit, colour = state), linewidth = pt_line(0.75)) +
  geom_point(aes(fill = state, shape = state), size = PT_A, colour = ink, stroke = pt_stroke(OUTLINE)) +
  scale_colour_manual(values = cols, guide = "none") +
  scale_fill_manual(values = fill_a, guide = "none") +
  scale_shape_manual(values = shp, guide = "none") +
  scale_x_continuous(breaks = ax$breaks) +
  scale_y_continuous(breaks = ay$breaks) +
  coord_cartesian(xlim = ax$limits, ylim = ay$limits, expand = FALSE, clip = "off") +
  labs(x = paste0(CONC_NAME, in_par(unit_md(CONC_UNIT))), y = paste0(RATE_NAME, in_par(unit_md(RATE_UNIT)))) +
  theme_nature() +
  theme(axis.title.x = ggtext::element_markdown(size = NATURE$text_pt, colour = ink),
        axis.title.y = ggtext::element_markdown(size = NATURE$text_pt, colour = ink),
        plot.margin = margin(1, 3, 2, 1, "mm"))

# b, c: estimate with 95 % CI per state; bracket and Holm-adjusted P above the last tick
# (the panel extends above it, the axis line stops at the last labelled tick). The P labels
# read "P =" and the legend says once that both are Holm-adjusted (say a thing once).
par_panel <- function(col, ytitle, p, a) {
  e <- data.frame(state = est$state, x = seq_along(est$state), y = est[[col]],
                  lo = est[[paste0(col, "_lo")]], hi = est[[paste0(col, "_hi")]])
  sp <- diff(a$limits); yb <- a$limits[2] + 0.06 * sp; tk <- 0.04 * sp
  ggplot(e, aes(x, y)) +
    geom_errorbar(aes(ymin = lo, ymax = hi), width = 0.14, linewidth = pt_line(0.5), colour = ink) +
    geom_point(aes(fill = state, shape = state), size = PT_BC, colour = ink, stroke = pt_stroke(OUTLINE)) +
    annotate("segment", x = c(1, 1, 2), xend = c(2, 1, 2), y = yb, yend = c(yb, yb - tk, yb - tk),
             linewidth = pt_line(0.5), colour = ink) +
    mm_rich(1.5, yb + 0.04 * sp, p_rich(p), pt = NATURE$small_pt, vjust = 0) +
    scale_fill_manual(values = fill_bc, guide = "none") +
    scale_shape_manual(values = shp, guide = "none") +
    scale_x_continuous(breaks = e$x, labels = unname(lab[e$state])) +
    scale_y_continuous(breaks = a$breaks, guide = guide_axis(cap = "upper")) +
    coord_cartesian(xlim = c(0.5, 2.5), ylim = a$limits + c(0, 0.18 * sp), expand = FALSE, clip = "off") +
    labs(x = NULL, y = ytitle) +
    theme_nature() +
    theme(axis.title.y = ggtext::element_markdown(size = NATURE$text_pt, colour = ink, lineheight = 1.15),
          plot.margin = margin(1, 1, 1, 1, "mm"))
}
# estimates are drawn from zero; more than 7 ticks are thinned to every m-th tick when
# m divides the run, so the axis still ends at a labelled tick
thin_axis <- function(a, max_n = 7) {
  k <- length(a$breaks) - 1
  m <- Filter(function(m) k %% m == 0 && k / m + 1 <= max_n, seq_len(k))
  if (length(a$breaks) > max_n && length(m)) a$breaks <- a$breaks[seq(1, k + 1, by = m[1])]
  a
}
p_b <- par_panel("Vm", paste0("Maximum rate,<br>*V*", md_sub("max"), in_par(unit_md(RATE_UNIT))), pV, ay)
p_c <- par_panel("K", paste0("Michaelis constant,<br>*K*", md_sub("m"), in_par(unit_md(CONC_UNIT))), pK,
                 thin_axis(nice_axis(c(est$K_lo, est$K_hi), include_zero = TRUE)))
FIG_W <- 89; FIG_H <- 100
compose <- function(pa) pa / (p_b | p_c) + plot_layout(heights = c(1.35, 1)) +
  plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT, hjust = 0, vjust = 1),
        plot.tag.location = "plot", plot.tag.position = c(0, 1))   # letters at each panel's top-left corner

# Labels for the two states: a symbol and the name beside each curve, on the side away from
# the other curve, at the place nearest 60 % of the x axis where the label clears every
# point by 1.2 mm and both curves by 0.5 mm; if there is none, a two-row key in the panel
# corner with the fewest marks. Distances are in mm of panel a at final size.
panel_a_mm <- function(fig) {
  ragg::agg_png(tempfile(fileext = ".png"), width = FIG_W, height = FIG_H, units = "mm", res = 72)
  on.exit(grDevices::dev.off())
  g <- patchwork::patchworkGrob(fig)
  mm <- function(u, total, conv) {
    nul <- grid::unitType(u) == "null"; v <- numeric(length(u))
    v[!nul] <- conv(u[!nul], "mm", valueOnly = TRUE)
    v[nul] <- (total - sum(v[!nul])) * as.numeric(u[nul]) / sum(as.numeric(u[nul]))
    v
  }
  L <- g$layout[g$layout$name == "panel-1", ][1, ]
  c(w = sum(mm(g$widths, FIG_W, grid::convertWidth)[L$l:L$r]),
    h = sum(mm(g$heights, FIG_H, grid::convertHeight)[L$t:L$b]))
}
pa_mm <- panel_a_mm(compose(p_a0))
# a y-axis title longer than panel a is high goes on two lines (quantity, then unit)
if (nzchar(RATE_UNIT) &&
    text_width_mm(paste0(RATE_NAME, in_par(unit_txt(RATE_UNIT))), NATURE$text_pt) > pa_mm[["h"]] - 2) {
  p_a0 <- p_a0 + labs(y = paste0(RATE_NAME, "<br>(", unit_md(RATE_UNIT), ")")) +
    theme(axis.title.y = ggtext::element_markdown(size = NATURE$text_pt, colour = ink, lineheight = 1.15))
  pa_mm <- panel_a_mm(compose(p_a0))
}
ux <- diff(ax$limits) / pa_mm[["w"]]; uy <- diff(ay$limits) / pa_mm[["h"]]   # data units per mm
SYM_GAP <- 1.6                                                   # symbol centre to text start (mm)
tw <- setNames(text_width_mm(unname(lab), NATURE$small_pt), st)
fx <- seq(0, max(pts$conc), length.out = 2001)
fy <- vapply(st, function(s) as.numeric(predict(fit[[s]], data.frame(conc = fx))), numeric(length(fx)))
obst <- data.frame(x = c(pts$conc, rep(fx, 2)), y = c(pts$rate, as.vector(fy)),
                   r = c(rep(PT_A / 2 + 1.2, nrow(pts)), rep(0.15 + 0.5, 2 * length(fx))))  # clearance (mm)
box_of <- function(x, y, s) c(x0 = x - PT_A / 2 * ux, x1 = x + (SYM_GAP + tw[[s]]) * ux,
                              y0 = y - 1.2 * uy, y1 = y + 1.2 * uy)
n_hits <- function(b, placed) {
  h <- sum(obst$x >= b[["x0"]] - obst$r * ux & obst$x <= b[["x1"]] + obst$r * ux &
           obst$y >= b[["y0"]] - obst$r * uy & obst$y <= b[["y1"]] + obst$r * uy)
  for (q in placed) h <- h + (b[["x0"]] < q[["x1"]] + 0.5 * ux && q[["x0"]] < b[["x1"]] + 0.5 * ux &&
                                b[["y0"]] < q[["y1"]] + 0.5 * uy && q[["y0"]] < b[["y1"]] + 0.5 * uy)
  h
}
inside <- function(b) b[["x0"]] >= ax$limits[1] + ux && b[["x1"]] <= ax$limits[2] &&
  b[["y0"]] >= ay$limits[1] + uy && b[["y1"]] <= ay$limits[2]
cand <- expand.grid(f = seq(0.04, 0.96, by = 0.01), d = c(2, 2.75, 3.5, 4.5, 6))
cand <- cand[order(abs(cand$f - 0.6) + 0.04 * (cand$d - 2)), ]
key <- NULL; placed <- list()
for (s in st[order(-est$Vm)]) {                                  # higher plateau first
  o <- setdiff(st, s); hit <- FALSE
  for (i in seq_len(nrow(cand))) {
    x <- ax$limits[1] + cand$f[i] * diff(ax$limits)
    if (x > max(fx)) next
    yo <- approx(fx, fy[, s], x)$y; yt <- approx(fx, fy[, o], x)$y
    y <- yo + (if (yo >= yt) 1 else -1) * cand$d[i] * uy
    b <- box_of(x, y, s)
    if (inside(b) && n_hits(b, placed) == 0) { hit <- TRUE; break }
  }
  if (!hit) { key <- NULL; break }
  placed[[s]] <- b; key <- rbind(key, data.frame(state = s, x = x, y = y))
}
if (is.null(key)) {                                              # fallback: a key in a corner
  kw <- (PT_A / 2 + SYM_GAP + max(tw)) * ux; rh <- 2.8 * uy; pad <- 1.5
  corners <- expand.grid(right = c(FALSE, TRUE), top = c(TRUE, FALSE))
  ks <- lapply(seq_len(nrow(corners)), function(i) {
    x <- if (corners$right[i]) ax$limits[2] - pad * ux - kw + PT_A / 2 * ux else ax$limits[1] + (pad + PT_A / 2) * ux
    y1 <- if (corners$top[i]) ay$limits[2] - pad * uy - rh / 2 else ay$limits[1] + pad * uy + 1.5 * rh
    data.frame(state = st, x = x, y = y1 - c(0, rh))
  })
  hits <- vapply(ks, function(k) sum(vapply(seq_len(nrow(k)), function(j)
    n_hits(box_of(k$x[j], k$y[j], k$state[j]), list()), numeric(1))), numeric(1))
  key <- ks[[which.min(hits)]]
}
p_a <- p_a0 +
  annotate("point", x = key$x, y = key$y, shape = shp[key$state], fill = fill_a[key$state], colour = ink,
           size = PT_A, stroke = pt_stroke(OUTLINE)) +
  annotate("text", x = key$x + SYM_GAP * ux, y = key$y, label = lab[key$state], hjust = 0,
           size = pt_text(NATURE$small_pt), family = FONT, colour = ink)
fig <- compose(p_a)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_michaelis_menten_", MODE)
nature_check(list(p_a, p_b, p_c), FIG_W, FIG_H)
save_nature(fig, name, FIG_W, FIG_H)
src <- function(part) file.path("nature_figures", paste0(name, "_source_data", part, ".csv"))
write_source(pts, src(""))                 # every measurement drawn in a
write_source(est, src("_fits"))            # estimates and CIs drawn in b and c
write_source(tests, src("_tests"))
write_source(curves, src("_curves"))       # the fitted curves drawn in a
hiV <- est$state[which.max(est$Vm)]; hiK <- est$state[which.max(est$K)]
title <- paste0(
  if (pV < 0.05) sprintf("The maximum rate is higher in %s than in %s", noun[[hiV]], noun[[setdiff(st, hiV)]])
  else sprintf("The maximum rate does not differ detectably between %s and %s", noun[[st[1]]], noun[[st[2]]]),
  if (pK < 0.05) sprintf(", and the Michaelis constant is higher in %s.", noun[[hiK]])
  else ", with no detectable difference in the Michaelis constant.")
title <- paste0(toupper(substr(title, 1, 1)), substring(title, 2))
sg <- function(x) trimws(formatC(signif(x, 3), digits = 3, format = "fg"))
nd <- "\u2013"
u_txt <- function(u) if (nzchar(u)) paste0(" ", unit_txt(u)) else ""
par_txt <- paste(sprintf("%s, Vmax = %s%s (%s%s%s), Km = %s%s (%s%s%s)",
                         lab[est$state], sg(est$Vm), u_txt(RATE_UNIT), sg(est$Vm_lo), nd, sg(est$Vm_hi),
                         sg(est$K), u_txt(CONC_UNIT), sg(est$K_lo), nd, sg(est$K_hi)), collapse = "; ")
ft <- function(i) sprintf("F(%d, %d) = %.2f", tests$df1[i], tests$df2[i], tests$F[i])
low1 <- function(s) if (grepl("^[A-Z][a-z]", s)) paste0(tolower(substring(s, 1, 1)), substring(s, 2)) else s
legend_txt <- paste0("Fig. | ", title, " a, ", RATE_NAME, " against ", low1(CONC_NAME), "; points are ",
  if (is.character(UNIT_COL) && !identical(UNIT_COL, "none")) paste0("means of the replicates of each ", UNIT_COL, " at each concentration (") else "single measurements (", paste(sprintf("%s, %s, n = %d", c("circles", "triangles"), lab[st], est$n), collapse = "; "),
  "), with semi-transparent fills so that coincident measurements stay visible; lines are Michaelis", nd,
  "Menten fits, rate = Vmax \u00d7 c/(Km + c), by nonlinear least squares for each state separately. ",
  "b, c, Maximum rate Vmax (b) and Michaelis constant Km (c); points, estimates; bars, 95% ", ci_type,
  " confidence intervals", if (ci_type == "Wald") " (profile intervals could not be computed)", ". ",
  "Estimates (95% CI): ", par_txt, ". Extra-sum-of-squares F tests of a joint model ",
  "with one residual variance: all parameters shared versus separate, ", ft(1), ", P = ", fmt_p(tests$P[1]),
  "; Vmax shared versus separate, ", ft(2), ", P = ", fmt_p(pV), "; Km shared versus separate, ", ft(3),
  ", P = ", fmt_p(pK), " (these two P values are Holm-adjusted for two tests and are the P values shown in b and c). ",
  if (n_in == nrow(pts)) sprintf("All %d measurements were used. ", n_in)
  else sprintf("%d of %d rows were excluded for missing values (%s). ", n_in - nrow(pts), n_in,
               paste(sprintf("%s in %d", c(STATE_COL, CONC_COL, RATE_COL), n_na[FIELDS])[n_na[FIELDS] > 0],
                     collapse = ", ")),
  if (demo) paste0("Data: R dataset Puromycin (Treloar, M.Sc. thesis, University of Toronto, 1974; ",
                   "Bates and Watts, Nonlinear Regression Analysis and Its Applications, Wiley, 1988).")
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
