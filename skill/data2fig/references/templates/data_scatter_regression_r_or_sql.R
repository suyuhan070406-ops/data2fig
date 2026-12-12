## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's penguins data, R 4.5 or later)
## Your CSV: one row per observation, with at least these three columns. Rows missing any
## of the three are excluded and counted per column.
X_COL     <- "flipper_len"   # predictor on the x axis: numbers, in the unit named in X_LABEL
Y_COL     <- "body_mass"     # response on the y axis: numbers, in the unit named in Y_LABEL
GROUP_COL <- "species"       # group of each row: text or whole numbers; 1 to 7 groups
## The fitted line(s) and the y axis
FIT       <- "auto"   # "overall": one least-squares line for all rows, points coloured by group
                      # (the message is one trend); "per_group": one line per group (the message
                      # compares groups; each group needs at least 3 complete rows with 2
                      # different x values); "auto": overall with more than 3 groups, else per group
CURVE     <- "line"   # shape of the fit: "line" = least-squares straight line; "log_y" = straight
                      # line on a logarithmic y axis (a response that changes by a constant factor;
                      # every value must be above 0); "quadratic" = least-squares curve
                      # y = a + b x + c x^2 (at least 4 rows with 3 different x values per fit).
                      # Whatever CURVE is, the legend reports whether the relationship curves (a
                      # quadratic term added to the fit, with its P value); the script never
                      # changes CURVE by itself
Y_FLOOR   <- "auto"   # lowest value the response can take, e.g. 0 for a concentration, count or
                      # mass: the y axis is not extended below it, and a fitted line or band that
                      # goes lower is cut at the axis (the legend says so); "auto" = 0 when no
                      # value is negative; NA = no floor; not used with CURVE = "log_y"
## Wording on the axes and in the legend (NULL = the demo wording, or your column names)
X_LABEL    <- NULL   # x-axis title, unit in parentheses, e.g. "Engine displacement (L)"
Y_LABEL    <- NULL   # y-axis title, unit in parentheses, e.g. "Highway fuel economy (mpg)"
GROUP_NOUN <- NULL   # what one group is, singular, e.g. "drive train"
ROW_NOUN   <- NULL   # what one row is, plural, e.g. "cars"
UNIT_COL   <- NULL   # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent

## =========================================================================
##  5. The figure: y against x with least-squares fits and their 95 %
##     confidence bands, one per group or one for all rows with the points
##     coloured by group (FIT); a straight line, a straight line on a log y
##     axis or a quadratic curve (CURVE); slopes with 95 % CIs and a test for
##     curvature in the legend. (89 x 70 mm)
##     Demo message: body mass increases with flipper length in every penguin
##     species.
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!(identical(FIT, "auto") || identical(FIT, "overall") || identical(FIT, "per_group")))
  stop("D2F-E1001: ", 'FIT must be "auto", "overall" or "per_group" (set it at the top of the script).')
if (!(identical(Y_FLOOR, "auto") || (length(Y_FLOOR) == 1 && is.na(Y_FLOOR)) ||
      (is.numeric(Y_FLOOR) && length(Y_FLOOR) == 1 && is.finite(Y_FLOOR))))
  stop("D2F-E1001: ", 'Y_FLOOR must be "auto", NA or one number: the lowest value the response can take.')
if (!(identical(CURVE, "line") || identical(CURVE, "log_y") || identical(CURVE, "quadratic")))
  stop("D2F-E1001: ", 'CURVE must be "line", "log_y" or "quadratic" (set it at the top of the script).')
demo <- is.null(DATA_FILE)
if (demo) {
  pen_src <- "datasets::penguins"
  if (getRversion() >= "4.5.0") {
    input <- as.data.frame(datasets::penguins)[, c("species", "flipper_len", "body_mass")]
  } else if (requireNamespace("palmerpenguins", quietly = TRUE)) {     # R before 4.5: the same data
    input <- as.data.frame(palmerpenguins::penguins)[, c("species", "flipper_length_mm", "body_mass_g")]
    names(input) <- c("species", "flipper_len", "body_mass"); pen_src <- "palmerpenguins::penguins"
  } else stop("D2F-E6002: ", "The demo data datasets::penguins needs R 4.5 or later (or the palmerpenguins package); set DATA_FILE to a CSV instead.")
  input$species <- as.character(input$species)
  X_COL <- "flipper_len"; Y_COL <- "body_mass"; GROUP_COL <- "species"
  message("Using the built-in demo data: ", pen_src)
} else message("Reading data from ", normalizePath(DATA_FILE))
DATA_FILE <- unit_guard(GROUP_COL, c(X_COL, Y_COL))   # several rows per mouse, person or culture: n = units
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
low1 <- function(s) if (grepl("^[A-Z][a-z]", s)) paste0(tolower(substring(s, 1, 1)), substring(s, 2)) else s
unit_of <- function(s) if (grepl("\\(([^()]*)\\)\\s*$", s)) sub("^.*\\(([^()]*)\\)\\s*$", "\\1", s) else ""
name_of <- function(s) sub("\\s*\\([^()]*\\)\\s*$", "", s)
if (is.null(X_LABEL))    X_LABEL    <- if (demo) "Flipper length (mm)" else cap1(X_COL)
if (is.null(Y_LABEL))    Y_LABEL    <- if (demo) "Body mass (g)" else cap1(Y_COL)
if (is.null(GROUP_NOUN)) GROUP_NOUN <- if (demo) "species" else "group"
if (is.null(ROW_NOUN))   ROW_NOUN   <- if (demo) "penguins" else "observations"
check_cols <- function(have) {
  miss <- setdiff(c(X_COL, Y_COL, GROUP_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set X_COL, Y_COL and GROUP_COL at the top of the script.")
}

## ---- 5a. Read and count missing values (the only part that differs by MODE) -
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT %s AS grp, %s AS x, %s AS y FROM raw_data",
                              qi(GROUP_COL), qi(X_COL), qi(Y_COL)))
  typ <- DBI::dbGetQuery(con, "SELECT x, y FROM obs LIMIT 0")
  num_ok <- c(is.numeric(typ$x), is.numeric(typ$y))
  cnt <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(x) AS na_x, COUNT(*) - COUNT(y) AS na_y,
           COUNT(*) - COUNT(grp) AS na_grp FROM obs")
  pts <- if (!all(num_ok)) NULL else DBI::dbGetQuery(con, "
    SELECT CAST(grp AS VARCHAR) AS grp, CAST(x AS DOUBLE) AS x, CAST(y AS DOUBLE) AS y
    FROM obs WHERE grp IS NOT NULL AND x IS NOT NULL AND y IS NOT NULL")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  isnum <- function(v) is.numeric(v) || all(is.na(v))
  num_ok <- c(isnum(raw[[X_COL]]), isnum(raw[[Y_COL]]))
  cnt <- data.frame(n_in = nrow(raw), na_x = sum(is.na(raw[[X_COL]])), na_y = sum(is.na(raw[[Y_COL]])),
                    na_grp = sum(is.na(raw[[GROUP_COL]])))
  keep <- !is.na(raw[[X_COL]]) & !is.na(raw[[Y_COL]]) & !is.na(raw[[GROUP_COL]])
  pts <- if (!all(num_ok)) NULL else
    data.frame(grp = as.character(raw[[GROUP_COL]][keep]), x = as.numeric(raw[[X_COL]][keep]),
               y = as.numeric(raw[[Y_COL]][keep]))
}

## ---- 5b. Check the data and fit the line(s) (identical in both modes) -------
if (!all(num_ok))
  stop("D2F-E2002: ", "Column(s) ", paste(c(X_COL, Y_COL)[!num_ok], collapse = " and "),
       " must hold numbers (set X_COL and Y_COL at the top of the script); found text.")
n_in <- cnt$n_in; n_out <- n_in - nrow(pts)
message(sprintf("[%s mode] rows read: %d; missing %s in %d, %s in %d, %s in %d; %d rows excluded (some may miss more than one); %d used",
                toupper(MODE), n_in, X_COL, cnt$na_x, Y_COL, cnt$na_y, GROUP_COL, cnt$na_grp, n_out, nrow(pts)))
if (!nrow(pts)) stop("D2F-E2004: ", "No complete rows: every row misses ", X_COL, ", ", Y_COL, " or ", GROUP_COL, ".")
pts <- pts[order(pts$grp, pts$x, pts$y, method = "radix"), ]      # C-locale order: the same in both modes
rownames(pts) <- NULL
groups <- unique(pts$grp); k <- length(groups)
if (k > 7) stop("D2F-E4003: ", k, " groups in column '", GROUP_COL, "': at most 7 can be told apart by colour. ",
                "Combine groups or draw one figure per subset.")
# One overall line when the message is one trend (more than 3 groups crowd an 89 mm panel
# with lines and bands); one line per group when the message compares the groups.
overall <- k > 1 && (FIT == "overall" || (FIT == "auto" && k > 3))
message(sprintf("FIT = \"%s\", %d group%s: %s", FIT, k, if (k > 1) "s" else "",
                if (overall) "one least-squares line for all rows, points coloured by group (FIT <- \"per_group\" draws one line per group)"
                else if (k > 1) "one least-squares line per group (FIT <- \"overall\" draws one line for all rows)"
                else "one least-squares line"))
log_y <- CURVE == "log_y"; quad <- CURVE == "quadratic"
if (log_y && any(pts$y <= 0))
  stop("D2F-E1001: ", sprintf(paste0('CURVE = "log_y" needs every value of %s above 0 (a logarithmic axis has no 0); ',
                      '%d are 0 or below. Set CURVE <- "line" or "quadratic".'), Y_COL, sum(pts$y <= 0)))
fd <- pts                                                 # the scale the fits are made and drawn on
if (log_y) fd$y <- log10(fd$y)
fit_ok <- function(v) length(v) >= 3 && length(unique(v)) >= 2      # a straight line
curve_ok <- function(v) length(v) >= 4 && length(unique(v)) >= 3    # a quadratic
draw_ok <- if (quad) curve_ok else fit_ok
need_txt <- if (quad) "A quadratic curve needs at least 4 complete rows with 3 different x values" else
  "A line needs at least 3 complete rows with 2 different x values"
ok_g <- vapply(groups, function(g) fit_ok(pts$x[pts$grp == g]), logical(1))
dr_g <- vapply(groups, function(g) draw_ok(pts$x[pts$grp == g]), logical(1))
if (!overall && !all(dr_g))
  stop("D2F-E4003: ", need_txt, " per group; too few in: ",
       paste(groups[!dr_g], collapse = ", "), ". Combine or remove these groups in the CSV",
       if (k > 1) paste0(", or set FIT <- \"overall\" to fit one ", if (quad) "curve" else "line",
                         " to all rows") else "", ".")
if (overall && !draw_ok(pts$x))
  stop("D2F-E9001: ", need_txt, ".")
show <- setNames(groups, groups)                          # display names
if (demo) show[show == "Adelie"] <- "Ad\u00e9lie"
# One fit: the straight line (its slope, 95 % CI and R squared are always reported) and,
# from 4 rows with 3 different x values, a quadratic fit with the P value of its x^2 term
# (does the relationship curve?). The quadratic is drawn only when CURVE = "quadratic".
fit_one <- function(d, g, curve = FALSE) {
  m <- lm(y ~ x, data = d); ci <- confint(m)["x", ]
  xm <- mean(d$x)
  q <- if (curve_ok(d$x)) lm(y ~ I(x - xm) + I((x - xm)^2), data = d)
  qc <- if (!is.null(q)) summary(q)$coefficients
  grid <- data.frame(x = seq(min(d$x), max(d$x), length.out = if (curve) 100 else 50))
  pr <- predict(if (curve) q else m, grid, interval = "confidence")
  q_slope <- function(at) if (is.null(q)) NA_real_ else coef(q)[[2]] + 2 * coef(q)[[3]] * (at - xm)
  data.frame(grp = g, x = grid$x, fit = pr[, "fit"], lwr = pr[, "lwr"], upr = pr[, "upr"],
             intercept = coef(m)[[1]], slope = coef(m)[[2]], slope_lo = ci[[1]], slope_hi = ci[[2]],
             r2 = summary(m)$r.squared, n = nrow(d),
             quad_coef = if (is.null(q)) NA_real_ else coef(q)[[3]],
             p_quadratic = if (is.null(qc) || nrow(qc) < 3) NA_real_ else qc[3, 4],
             r2_quadratic = if (is.null(q)) NA_real_ else summary(q)$r.squared,
             quad_slope_at_min = q_slope(min(d$x)), quad_slope_at_max = q_slope(max(d$x)))
}
q_cols <- c("quad_coef", "p_quadratic", "r2_quadratic")
fits <- if (any(ok_g)) do.call(rbind, lapply(groups[ok_g], function(g)
  fit_one(fd[fd$grp == g, ], g, curve = quad && !overall)))
summ <- if (!is.null(fits)) unique(fits[, c("grp", "n", "intercept", "slope", "slope_lo", "slope_hi", "r2", q_cols)])
all_fit <- if (overall) fit_one(fd, NA_character_, curve = quad)
summ_all <- if (overall) unique(all_fit[, c("n", "intercept", "slope", "slope_lo", "slope_hi", "r2", q_cols)])
drawn <- if (overall) all_fit else fits                   # the line(s) or curve(s) and band(s) in the figure
# Does the relationship curve? The x^2 term added to the drawn fit: its two-sided t test for
# one fit; for separate fits per group, an F test of one x^2 term per group (groups with at
# least 4 rows and 3 different x values). Reported in the legend whatever CURVE is; the
# script never changes CURVE by itself.
fmt_p <- function(p) {                                    # exact P; a small P as m x 10^-e
  if (p < 2.2e-16) return("P < 2.2 \u00d7 10\u207b\u00b9\u2076")
  if (p >= 0.001) return(paste0("P = ", format(signif(p, 2), scientific = FALSE)))
  e <- floor(log10(p)); m <- round(p / 10^e, 1)
  if (m >= 10) { m <- 1; e <- e + 1 }
  sup <- c("\u2070", "\u00b9", "\u00b2", "\u00b3", "\u2074", "\u2075", "\u2076", "\u2077", "\u2078", "\u2079")
  paste0("P = ", formatC(m, format = "f", digits = 1), " \u00d7 10\u207b",
         paste(sup[as.integer(strsplit(as.character(-e), "")[[1]]) + 1], collapse = ""))
}
qg <- if (overall || k == 1) character() else
  groups[vapply(groups, function(g) curve_ok(pts$x[pts$grp == g]), logical(1))]
curve_test <- "two-sided t test"
p_curve <- if (overall) summ_all$p_quadratic else if (k == 1) summ$p_quadratic[1] else
  if (length(qg) == 1) summ$p_quadratic[summ$grp == qg] else if (length(qg) >= 2) {
    curve_test <- "F test"
    dq <- fd[fd$grp %in% qg, ]; xq <- mean(dq$x)
    anova(lm(y ~ grp * x, data = dq), lm(y ~ grp * (x + I((x - xq)^2)), data = dq))[2, "Pr(>F)"]
  } else NA_real_
curved <- isTRUE(p_curve < 0.05)
alt <- switch(CURVE, line = 'CURVE <- "log_y" (a straight line on a logarithmic y axis) or CURVE <- "quadratic"',
              log_y = 'CURVE <- "quadratic"', quadratic = 'CURVE <- "line" or "log_y"')
message(if (is.na(p_curve)) "Too few rows to test whether the relationship curves." else
  if (curved && !quad) sprintf(paste0("The relationship curves (x^2 term: %s, %s). CURVE = \"%s\" is kept: the script ",
                                      "never changes the model by itself; %s draws a curve instead. The legend says so."),
                               fmt_p(p_curve), curve_test, CURVE, alt) else
  sprintf("Curvature (x^2 term added to the fit): %s, %s; CURVE = \"%s\".", fmt_p(p_curve), curve_test, CURVE))
xy <- paste(pts$x, pts$y)
n_coinc <- sum(duplicated(xy) | duplicated(xy, fromLast = TRUE))  # rows sharing their position
floor_y <- if (log_y) NA_real_ else                      # a log axis never reaches 0
  if (identical(Y_FLOOR, "auto")) { if (min(pts$y) >= 0) 0 else NA_real_ } else as.numeric(Y_FLOOR)
if (!is.na(floor_y) && min(pts$y) < floor_y)
  stop("D2F-E1001: ", sprintf("Y_FLOOR is %g, but %d value(s) of %s are below it. Set Y_FLOOR to the lowest value %s can take, or NA.",
               floor_y, sum(pts$y < floor_y), Y_COL, Y_COL))

## ---- 5c. Draw ---------------------------------------------------------------
W <- 89; H <- 70
ink <- nature_pal[["ink"]]
shade <- function(col, amount = 0.35) {                  # mix a colour with black (keeps its hue)
  m <- grDevices::col2rgb(col) / 255
  grDevices::rgb(t(m * (1 - amount)))
}
cols <- setNames(nature_series[seq_len(k)], groups)
edge <- setNames(shade(cols), groups)                    # outlines and lines: a darker shade of the fill
fill_a <- 0.45; pt_size <- 1.3                           # semi-transparent fill; points about 1.3 mm across
ax_x <- nice_axis(pts$x)
if (max(ax_x$breaks) < max(pts$x) || min(ax_x$breaks) > min(pts$x))   # axis must end at a labelled tick
  ax_x <- nice_axis(pts$x, max_over = 0.2)
# The y axis covers the data and the fitted line(s), never below Y_FLOOR. Confidence bands
# do not size it: where a band runs past the axis it is cut at the panel edge by
# coord_cartesian() (nothing is dropped, the interval is not changed) and the legend says so.
# Log axis (CURVE = "log_y"; values in log10 units): 1-2-5 ticks (1-3-10, then decades, when
# there would be more than 8), ending at a labelled tick at or just past the data.
log_axis <- function(v) {
  r <- range(v); dec <- 10^seq(floor(r[1]) - 1, ceiling(r[2]) + 1)
  for (m in list(c(1, 2, 5), c(1, 3), 1)) {
    b <- log10(sort(as.vector(outer(m, dec))))
    lo <- max(b[b <= r[1] + 1e-9]); hi <- min(b[b >= r[2] - 1e-9])
    br <- b[b >= lo - 1e-9 & b <= hi + 1e-9]
    if (length(br) <= 8) break
  }
  lim <- c(lo, hi); pad <- 0.02 * diff(lim)               # marks exactly at a limit would be cut in half
  if (r[2] >= hi - 1e-9) lim[2] <- hi + pad
  if (r[1] <= lo + 1e-9) lim[1] <- lo - pad
  list(breaks = br, limits = lim,
       labels = vapply(10^br, function(z) format(signif(z, 3), big.mark = ",", scientific = FALSE, trim = TRUE), ""))
}
yv <- c(fd$y, drawn$fit)
if (!is.na(floor_y)) yv <- pmax(yv, floor_y)
if (log_y) ax_y <- log_axis(yv) else {
  ax_y <- nice_axis(yv)
  if (max(ax_y$breaks) < max(yv) || min(ax_y$breaks) > min(yv)) ax_y <- nice_axis(yv, max_over = 0.2)
}
make_fig <- function(guide) {
  p <- ggplot(fd, aes(x, y))
  p <- if (overall) p +
    geom_ribbon(data = drawn, aes(x = x, ymin = lwr, ymax = upr), inherit.aes = FALSE,
                fill = nature_pal[["grey_mid"]], alpha = 0.3, colour = NA)
  else p +
    geom_ribbon(data = drawn, aes(x = x, ymin = lwr, ymax = upr, fill = grp), inherit.aes = FALSE,
                alpha = 0.18, colour = NA, show.legend = FALSE)
  p <- p + geom_point(aes(fill = grp, colour = grp), shape = 21, size = pt_size, stroke = pt_stroke(0.3))
  p <- if (overall) p + geom_line(data = drawn, aes(x, fit), colour = ink, linewidth = pt_line(0.75))
  else p + geom_line(data = drawn, aes(x, fit, colour = grp), linewidth = pt_line(0.5), show.legend = FALSE)
  p +
    scale_colour_manual(values = edge, labels = show, breaks = groups, name = NULL, guide = guide) +
    scale_fill_manual(values = scales::alpha(cols, fill_a), labels = show, breaks = groups, name = NULL,
                      guide = guide) +
    scale_x_continuous(breaks = ax_x$breaks, expand = c(0, 0)) +
    scale_y_continuous(breaks = ax_y$breaks, expand = c(0, 0),
                       labels = if (log_y) ax_y$labels else label_minus(big.mark = ",")) +
    coord_cartesian(xlim = ax_x$limits, ylim = ax_y$limits, expand = FALSE) +
    labs(x = X_LABEL, y = Y_LABEL) +
    theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
}
fig <- make_fig("none")

# Key in the first corner of the panel that no point or band reaches (tested in mm)
ps <- panel_size_mm(fig, W, H)
ux <- diff(ax_x$limits) / ps$width_mm; uy <- diff(ax_y$limits) / ps$height_mm   # data units per mm
key_lab <- unname(show[groups])
row_mm <- 3; inset <- 1.5; clear <- 1
key_w <- pt_size + 1 + max(text_width_mm(key_lab, NATURE$small_pt)); key_h <- k * row_mm
bands <- split(drawn, if (overall) rep(1L, nrow(drawn)) else drawn$grp)
free_corner <- function(left, top) {
  x0 <- if (left) ax_x$limits[1] + inset * ux else ax_x$limits[2] - (inset + key_w) * ux
  y1 <- if (top) ax_y$limits[2] - inset * uy else ax_y$limits[1] + (inset + key_h) * uy
  bx <- c(x0 - clear * ux, x0 + (key_w + clear) * ux); by <- c(y1 - (key_h + clear) * uy, y1 + clear * uy)
  r <- pt_size / 2
  hit <- any(fd$x >= bx[1] - r * ux & fd$x <= bx[2] + r * ux & fd$y >= by[1] - r * uy & fd$y <= by[2] + r * uy)
  for (f in bands) {
    xs <- c(bx, f$x[f$x > bx[1] & f$x < bx[2]])
    lo <- stats::approx(f$x, f$lwr, xs)$y; hi <- stats::approx(f$x, f$upr, xs)$y; ok <- !is.na(lo)
    if (any(hi[ok] >= by[1] & lo[ok] <= by[2])) hit <- TRUE
  }
  if (hit) NULL else c(x0 = x0, y1 = y1)
}
pos <- NULL
for (cn in list(c(TRUE, TRUE), c(FALSE, TRUE), c(FALSE, FALSE), c(TRUE, FALSE)))
  if (is.null(pos)) pos <- free_corner(cn[1], cn[2])
if (!is.null(pos)) {
  ky <- pos[["y1"]] - (seq_len(k) - 0.5) * row_mm * uy
  fig <- fig +
    annotate("point", x = pos[["x0"]] + pt_size / 2 * ux, y = ky, shape = 21, size = pt_size,
             stroke = pt_stroke(0.3), colour = unname(edge), fill = scales::alpha(unname(cols), fill_a)) +
    annotate("text", x = pos[["x0"]] + (pt_size + 1) * ux, y = ky, label = key_lab, hjust = 0,
             size = pt_text(NATURE$small_pt), family = FONT, colour = ink)
} else {                                                   # no free corner: key above the panel
  fig <- make_fig("legend") +
    theme(legend.position = "top", legend.justification = "left", legend.margin = margin(0, 0, 0, 0),
          legend.box.spacing = unit(0.5, "mm"), legend.key.spacing.x = unit(2, "mm"))
  message("No corner of the panel is free of data: the key is drawn above the panel.")
}

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_scatter_regression_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
src <- pts; names(src) <- c(GROUP_COL, X_COL, Y_COL)
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
fit_tab <- if (overall) rbind(data.frame(fit = if (quad) "overall, drawn as a quadratic curve" else "overall, drawn",
                                         grp = NA_character_, summ_all),
                              if (!is.null(summ)) data.frame(fit = "per group, not drawn", summ)) else summ
fit_tab$y_scale <- if (log_y) "log10" else "linear"       # intercept and slope are on this scale of y
write_source(fit_tab, file.path("nature_figures", paste0(name, "_source_data_fits.csv")))
bands_out <- drawn[, c("grp", "x", "fit", "lwr", "upr")]   # the bands in full, also where cut
if (log_y) bands_out[c("fit", "lwr", "upr")] <- 10^bands_out[c("fit", "lwr", "upr")]   # back on the y scale
write_source(bands_out, file.path("nature_figures", paste0(name, "_source_data_bands.csv")))
fmt3 <- function(v) sub("\\.$", "", sub("^-", "\u2212", formatC(signif(v, 3), digits = 3, format = "fg", flag = "#")))
yn <- name_of(Y_LABEL); xn <- low1(name_of(X_LABEL))
xu <- unit_of(X_LABEL); yu <- unit_of(Y_LABEL)
per_unit <- if (nzchar(xu) && nzchar(yu)) paste0(" ", yu, " per ", xu) else ""
per_x <- if (nzchar(xu)) xu else paste("unit of", xn)
pct <- function(b) 100 * (10^b - 1)                       # a log10 slope as the % change per x unit
slope_of <- function(s, lab = "") if (log_y)
  sprintf("%s%s%% per %s (95%% CI %s to %s%%; R\u00b2 = %.2f; n = %d)", lab, fmt3(pct(s$slope)), per_x,
          fmt3(pct(s$slope_lo)), fmt3(pct(s$slope_hi)), s$r2, as.integer(s$n)) else
  sprintf("%s%s%s (95%% CI %s to %s; R\u00b2 = %.2f; n = %d)", lab, fmt3(s$slope), per_unit,
          fmt3(s$slope_lo), fmt3(s$slope_hi), s$r2, as.integer(s$n))
at_x <- function(v) {                                     # an x value with its unit
  v <- true_minus(format(signif(v, 3), big.mark = ",", trim = TRUE))
  if (nzchar(xu)) paste(v, xu) else v
}
grp_txt <- if (!is.null(summ))
  paste(slope_of(summ, if (k > 1) paste0(unname(show[summ$grp]), ", ") else ""), collapse = "; ") else ""
zero_in <- if (!is.null(summ)) summ$slope_lo <= 0 & summ$slope_hi >= 0 else logical()
zero_txt <- if (any(zero_in) && !all(zero_in) && k > 1)
  paste0("The 95% CI of the slope includes zero for ", paste(unname(show[summ$grp[zero_in]]), collapse = ", "), ". ") else
  if (length(zero_in) && all(zero_in)) paste0("The 95% CI of every ", if (overall) "separate " else "", "slope includes zero. ") else ""
if (overall) {
  s <- summ_all
  title <- if (s$slope_lo > 0) paste0(cap1(yn), " increases with ", xn) else
    if (s$slope_hi < 0) paste0(cap1(yn), " decreases with ", xn) else paste0(cap1(yn), " against ", xn)
  fit_txt <- paste0(if (quad) paste0(
                      "the black curve and grey band are one quadratic least-squares fit to all ", nrow(pts), " ",
                      ROW_NOUN, " with its 95% confidence band for the mean (R\u00b2 = ", sprintf("%.2f", s$r2_quadratic),
                      "); its slope is ", fmt3(all_fit$quad_slope_at_min[1]), per_unit, " at ", at_x(min(pts$x)),
                      " and ", fmt3(all_fit$quad_slope_at_max[1]), per_unit, " at ", at_x(max(pts$x)), ". ",
                      "Straight-line slope for comparison: ")
                    else if (log_y) paste0(
                      "the black line and grey band are one least-squares fit of log10 ", low1(yn), " to all ",
                      nrow(pts), " ", ROW_NOUN, " with its 95% confidence band for the mean, on a logarithmic y axis. ",
                      "Slope (R\u00b2 on the log scale): ")
                    else paste0("the black line and grey band are one least-squares fit to all ", nrow(pts), " ", ROW_NOUN,
                                " with its 95% confidence band for the mean. ", "Slope: "),
                    slope_of(s), ". ",
                    if (s$slope_lo <= 0 && s$slope_hi >= 0) "The 95% CI of the slope includes zero. " else "",
                    if (!is.null(summ)) paste0("Slopes fitted separately for each ", GROUP_NOUN, " (not drawn): ",
                                               grp_txt, ". ") else "",
                    zero_txt,
                    if (!all(ok_g)) paste0("Too few rows for a separate slope: ",
                                           paste(unname(show[groups[!ok_g]]), collapse = ", "), ". ") else "")
} else {
  every <- if (k > 1) paste(" in every", GROUP_NOUN) else ""
  title <- if (all(summ$slope_lo > 0)) paste0(cap1(yn), " increases with ", xn, every) else
    if (all(summ$slope_hi < 0)) paste0(cap1(yn), " decreases with ", xn, every) else
    paste0(cap1(yn), " against ", xn, if (k > 1) paste(" by", GROUP_NOUN) else "")
  fit_txt <- paste0(if (quad) "curves and bands are quadratic least-squares fits" else
                      if (log_y) paste0("lines and bands are least-squares fits of log10 ", low1(yn)) else
                      "lines and bands are least-squares fits",
                    " with 95% confidence bands for the mean",
                    if (k > 1) paste0(", fitted separately for each ", GROUP_NOUN) else "",
                    if (log_y) ", on a logarithmic y axis" else "", ". ",
                    if (quad) paste0("R\u00b2 of the curve", if (k > 1) "s" else "", ": ",
                                     paste0(if (k > 1) paste0(unname(show[summ$grp]), " ") else "",
                                            sprintf("%.2f", summ$r2_quadratic), collapse = ", "),
                                     ". Straight-line slope", if (k > 1) "s" else "", " for comparison: ")
                    else paste0("Slope", if (k > 1) "s" else "", if (log_y) " (R\u00b2 on the log scale)" else "", ": "),
                    grp_txt, ". ", zero_txt)
}
# Bands (or lines) that run past the y axis are cut at the panel edge: say so
lim <- ax_y$limits; tol <- 1e-9 * max(1, abs(lim))
below <- any(drawn$lwr < lim[1] - tol); above <- any(drawn$upr > lim[2] + tol)
line_out <- any(drawn$fit < lim[1] - tol | drawn$fit > lim[2] + tol)
many <- !overall && length(unique(drawn$grp)) > 1
cut_txt <- if (below || above) paste0(
  "Where the 95% confidence band", if (many) "s",
  if (line_out) paste0(" and fitted ", if (quad) "curve" else "line", if (many) "s"),
  if (many || line_out) " run " else " runs ", paste(c(if (below) "below", if (above) "above"), collapse = " and "),
  " the y axis",
  if (below && !is.na(floor_y))
    paste0(", which is not extended below ", true_minus(format(floor_y, trim = TRUE)), if (nzchar(yu)) paste0(" ", yu),
           if (identical(Y_FLOOR, "auto")) paste0(" as no ", low1(yn), " value is negative")
           else paste0(", the lowest value ", low1(yn), " can take")) else "",
  ", ", if (many || line_out) "they are" else "it is", " cut at the edge of the panel; the ",
  if (line_out) "fit and band" else "band", if (many) "s" else "",
  if (many || line_out) " themselves are unchanged and are given in full" else " itself is unchanged and is given in full",
  " in the source data. ") else ""
# Curvature: the test result and, when the relationship curves, what it means for a straight line
many_t <- curve_test == "F test"
rel <- if (many_t) "relationships curve" else "relationship curves"
on_log <- if (log_y) " on the logarithmic axis" else ""
stat_txt <- if (!is.na(p_curve)) paste0("(",
  if (quad) { if (many_t) "quadratic terms" else "quadratic term" } else
    if (many_t) paste0("quadratic terms added to the ", GROUP_NOUN, " lines") else "quadratic term added to the straight line",
  ": ", fmt_p(p_curve), ", ", curve_test,
  if (many_t && length(qg) < k) paste0(", using the ", length(qg), " of ", k,
                                       " groups with at least 4 rows and 3 different x values") else "", ")")
curv_txt <- if (is.na(p_curve)) "Too few rows to test whether the relationship curves. " else if (!curved)
  paste0("There is no evidence that the ", rel, on_log, " ", stat_txt, ". ") else if (quad)
  paste0("The ", rel, " ", stat_txt, ". ") else if (many_t)
  paste0("The ", rel, on_log, " ", stat_txt, ": the straight lines give the average slope of each ", GROUP_NOUN,
         ", not how the slope changes along the range. ") else {
  cf <- if (overall) summ_all else summ[1, ]
  ends <- if (cf$quad_coef > 0) "too low at both ends of the range and too high in the middle" else
    "too high at both ends of the range and too low in the middle"
  ln <- cf$intercept + cf$slope * range(pts$x)            # the straight line at the ends of the range
  floor_txt <- if (!is.na(floor_y) && any(ln < floor_y)) {
    x0 <- (floor_y - cf$intercept) / cf$slope
    where <- if (all(ln < floor_y)) "over the whole range" else paste(if (cf$slope > 0) "below" else "above", at_x(x0))
    paste0(", and ", where, " it predicts ", if (identical(Y_FLOOR, "auto"))
      paste0("negative ", low1(yn), ", lower than any observed value") else
      paste0(low1(yn), " below ", true_minus(format(floor_y, trim = TRUE)), if (nzchar(yu)) paste0(" ", yu),
             ", the lowest value it can take"))
  } else ""
  paste0("The ", rel, on_log, " ", stat_txt, ": compared with a quadratic fit, the straight line is ", ends,
         floor_txt, ". ")
}
na_n <- c(cnt$na_x, cnt$na_y, cnt$na_grp)
miss_txt <- if (n_out == 0) "No values were missing." else
  paste0(n_out, " of ", n_in, " rows were excluded for missing values (", low1(name_of(X_LABEL)), " missing in ",
         na_n[1], ", ", low1(yn), " in ", na_n[2], ", ", GROUP_NOUN, " in ", na_n[3],
         if (sum(na_n) > n_out) "; some rows miss more than one" else "", ").")
legend_txt <- paste0("Fig. | ", title, ". ", cap1(low1(yn)), " against ", xn, " for ", nrow(pts), " ", ROW_NOUN,
  if (k > 1) paste0(" in ", k, " groups (", GROUP_NOUN, ", colours as in the key)") else "", ". ",
  "Each point is one of the ", ROW_NOUN, ", drawn with a semi-transparent fill so that overlapping points show darker",
  if (n_coinc > 0) paste0(" (", n_coinc, " share their exact position with another)") else "", "; ",
  fit_txt, curv_txt, cut_txt, miss_txt, " ",
  if (demo) "Data: R dataset penguins (Gorman, Williams and Fraser, PLoS ONE 9, e90081; 2014)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
