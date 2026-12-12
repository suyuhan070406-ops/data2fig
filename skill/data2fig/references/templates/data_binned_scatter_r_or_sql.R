## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV (see below); NULL = built-in demo data (ggplot2's diamonds data)
##  Your CSV: one row per observation, with two numeric columns (X_COL, Y_COL), in any
##  units. Both axes are logarithmic, so only values above zero can be drawn: rows with a
##  missing, zero or negative value in either column are excluded and counted per column.
##  Other columns are ignored. Meant for many rows (thousands or more).
X_COL      <- "carat"  # column on the x axis (demo: mass in carats)
Y_COL      <- "price"  # column on the y axis (demo: price in US dollars)
X_LABEL    <- NULL     # x-axis title with units, e.g. "Distance (miles)"; NULL = "Mass (carat)" (demo) or X_COL
Y_LABEL    <- NULL     # y-axis title with units, e.g. "Air time (min)"; NULL = "Price (US$)" (demo) or Y_COL
COUNT_NOUN <- NULL     # plural noun for one row, e.g. "flights"; NULL = "diamonds" (demo) or "rows"

## =========================================================================
##  5. The figure: Y_COL against X_COL for every row, counted in square bins on
##     log10 axes; colour = rows per bin (log scale); line = ordinary least-squares
##     power-law fit (exponent and its robust 95 % CI in the legend only).
##     Message: how Y scales with X (pooled power-law exponent).   (89 x 75 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
BIN <- 0.02     # bin width on both axes in log10 units (each bin spans a factor of 10^0.02)
W <- 89; H <- 75
if (demo) {
  input <- data.frame(carat = ggplot2::diamonds$carat, price = ggplot2::diamonds$price)
  X_COL <- "carat"; Y_COL <- "price"
  message("Using the built-in demo data: ggplot2::diamonds")
} else message("Reading data from ", normalizePath(DATA_FILE))
first_up <- function(s) paste0(toupper(substr(s, 1, 1)), substring(s, 2))
x_lab <- if (!is.null(X_LABEL)) X_LABEL else if (demo) "Mass (carat)" else first_up(gsub("[._]+", " ", X_COL))
y_lab <- if (!is.null(Y_LABEL)) Y_LABEL else if (demo) "Price (US$)" else first_up(gsub("[._]+", " ", Y_COL))
if (!demo && (is.null(X_LABEL) || is.null(Y_LABEL)))
  message("Axis titles come from the column names; set X_LABEL and Y_LABEL to titles with units, e.g. \"Distance (miles)\".")
noun  <- if (!is.null(COUNT_NOUN)) COUNT_NOUN else if (demo) "diamonds" else "rows"
quantity <- function(lab) {            # "Mass (carat)" -> "mass"; acronyms keep their capitals
  s <- sub("\\s*\\([^()]*\\)\\s*$", "", lab)
  if (grepl("^[A-Z]{2}", s)) s else paste0(tolower(substr(s, 1, 1)), substring(s, 2))
}
xq <- quantity(x_lab); yq <- quantity(y_lab)
check_cols <- function(fields, is_num) {
  need <- c(X_COL, Y_COL); miss <- setdiff(need, fields)
  if (length(miss)) stop("D2F-E2001: ", sprintf("Column(s) %s (X_COL / Y_COL) not in the data. Columns found: %s",
                                 paste(miss, collapse = ", "), paste(fields, collapse = ", ")))
  bad <- need[!is_num[match(need, fields)]]
  if (length(bad)) stop("D2F-E2002: ", sprintf("Column(s) %s must hold numbers only (check for text such as units or '<1').",
                                paste(bad, collapse = ", ")))
}
q <- function(v) paste0('"', gsub('"', '""', v), '"')      # quote a column name for SQL

## ---- 5a. Read, clean and bin (the only part that differs by MODE) ----------
# Bin k on an axis covers log10 values [(k - 0.5) BIN, (k + 0.5) BIN), so powers of ten
# sit at bin centres; FLOOR(v / BIN + 0.5) gives k in SQL and in R alike.
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  info <- DBI::dbGetQuery(con, "DESCRIBE raw_data")
  check_cols(info$column_name, grepl(
    "^(TINYINT|SMALLINT|INTEGER|BIGINT|HUGEINT|UTINYINT|USMALLINT|UINTEGER|UBIGINT|FLOAT|REAL|DOUBLE|DECIMAL)",
    info$column_type))
  DBI::dbExecute(con, sprintf("CREATE VIEW xy AS SELECT CAST(%s AS DOUBLE) AS x, CAST(%s AS DOUBLE) AS y FROM raw_data",
                              q(X_COL), q(Y_COL)))
  cnt <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n_in,
           COUNT(*) FILTER (WHERE x IS NULL) AS na_x, COUNT(*) FILTER (WHERE y IS NULL) AS na_y,
           COUNT(*) FILTER (WHERE x <= 0) AS np_x, COUNT(*) FILTER (WHERE y <= 0) AS np_y
    FROM xy")
  DBI::dbExecute(con, "CREATE VIEW clean AS SELECT LOG10(x) AS lx, LOG10(y) AS ly FROM xy WHERE x > 0 AND y > 0")
  bins <- DBI::dbGetQuery(con, sprintf("
    SELECT CAST(FLOOR(lx / %1$s + 0.5) AS INTEGER) AS ix,
           CAST(FLOOR(ly / %1$s + 0.5) AS INTEGER) AS iy, COUNT(*) AS n
    FROM clean GROUP BY ix, iy ORDER BY ix, iy", sprintf("CAST(%.17g AS DOUBLE)", BIN)))
  obs <- DBI::dbGetQuery(con, "SELECT lx, ly FROM clean ORDER BY lx, ly")   # every row, for the fit
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw), vapply(raw, is.numeric, logical(1)))
  x <- as.numeric(raw[[X_COL]]); y <- as.numeric(raw[[Y_COL]])
  cnt <- data.frame(n_in = nrow(raw), na_x = sum(is.na(x)), na_y = sum(is.na(y)),
                    np_x = sum(!is.na(x) & x <= 0), np_y = sum(!is.na(y) & y <= 0))
  k <- !is.na(x) & !is.na(y) & x > 0 & y > 0
  obs <- data.frame(lx = log10(x[k]), ly = log10(y[k]))
  obs <- obs[order(obs$lx, obs$ly), ]
  if (nrow(obs)) {
    bins <- aggregate(list(n = obs$lx), list(ix = floor(obs$lx / BIN + 0.5), iy = floor(obs$ly / BIN + 0.5)),
                      length)
    bins <- bins[order(bins$ix, bins$iy), ]
  } else bins <- data.frame(ix = integer(0), iy = integer(0), n = integer(0))
}
bins <- data.frame(ix = as.integer(bins$ix), iy = as.integer(bins$iy), n = as.integer(bins$n))
rownames(obs) <- NULL
n_in <- as.integer(cnt$n_in); n_used <- nrow(obs)
fails <- c(cnt$na_x, cnt$na_y, cnt$np_x, cnt$np_y)
why_col <- sprintf(c("%s missing in %d", "%s missing in %d", "%s not above zero in %d", "%s not above zero in %d"),
                   c(X_COL, Y_COL, X_COL, Y_COL), as.integer(fails))
message(sprintf("[%s mode] rows read: %d, used: %d, excluded: %d (%s; a row can fail more than one)",
                toupper(MODE), n_in, n_used, n_in - n_used, paste(why_col, collapse = ", ")))
if (n_used < 3 || length(unique(obs$lx)) < 2)
  stop("D2F-E3001: ", sprintf("Need at least 3 rows with both %s and %s above zero, and more than one distinct %s; found %d usable rows.",
               X_COL, Y_COL, X_COL, n_used))
stopifnot(sum(bins$n) == n_used)
bins$x0 <- (bins$ix - 0.5) * BIN; bins$x1 <- (bins$ix + 0.5) * BIN
bins$y0 <- (bins$iy - 0.5) * BIN; bins$y1 <- (bins$iy + 0.5) * BIN

## ---- 5b. Power-law fit on every row (identical in both modes) ---------------
m <- lm(ly ~ lx, data = obs)
b0 <- coef(m)[[1]]; b1 <- coef(m)[[2]]; r2 <- summary(m)$r.squared
Xm <- cbind(1, obs$lx); e <- residuals(m); nn <- nrow(Xm)
XtXi <- solve(crossprod(Xm))
V_hc1 <- XtXi %*% crossprod(Xm * e) %*% XtXi * nn / (nn - 2)   # heteroscedasticity-robust (HC1) covariance
se_hc1 <- sqrt(diag(V_hc1)); tq <- qt(0.975, nn - 2)
ci <- cbind(c(b0, b1) - tq * se_hc1, c(b0, b1) + tq * se_hc1)

## ---- 5c. Axes: log10 positions, 1-2-5 labels, minor ticks at 3, 4, 6-9 ------
# Each axis ends at a labelled value: the next 1-2-5 value if it is at most 10 % of the
# range beyond the bins, else the next whole value (e.g. 300, 6), which is then labelled;
# only if neither is that close does the axis end 2 % beyond the bins. Labels that would
# touch on an axis len_mm long are thinned (powers of ten and the axis ends are kept).
log_axis <- function(lo, hi, len_mm, horiz, max_over = 0.1) {
  e <- seq(floor(lo) - 1, ceiling(hi) + 1); span <- hi - lo; tol <- 1e-9
  v <- sort(as.vector(outer(c(1, 2, 5), 10^e))); lv <- log10(v)
  w <- sort(as.vector(outer(1:9, 10^e))); lw <- log10(w)
  end_at <- function(cand, side) {
    d <- if (side < 0) lo - cand else cand - hi
    ok <- d >= -tol & d / span <= max_over
    if (any(ok)) which(ok)[which.min(d[ok])] else NA_integer_
  }
  lim <- numeric(2); extra <- integer(0)
  for (i in 1:2) {
    s <- c(-1, 1)[i]; a <- end_at(lv, s)
    if (!is.na(a)) lim[i] <- lv[a]
    else {
      a <- end_at(lw, s)
      if (!is.na(a)) { lim[i] <- lw[a]; extra <- c(extra, a) }
      else lim[i] <- if (s < 0) lo - 0.02 * span else hi + 0.02 * span
    }
  }
  keep <- lv >= lim[1] - tol & lv <= lim[2] + tol
  br <- c(lv[keep], lw[extra]); val <- c(v[keep], w[extra])
  o <- order(br); br <- br[o]; val <- val[o]
  dup <- c(FALSE, diff(br) < tol); br <- br[!dup]; val <- val[!dup]
  lab <- formatC(val, format = "fg", big.mark = ",")
  is_end <- abs(br - lim[1]) < tol | abs(br - lim[2]) < tol
  p10 <- function(b) abs(b - round(b)) < tol
  clash <- function() {                 # TRUE for each neighbouring pair of labels that would touch
    pos <- (br - lim[1]) / diff(lim) * len_mm
    size <- if (horiz) text_width_mm(lab, NATURE$small_pt) else rep(2.2, length(lab))
    diff(pos) < (head(size, -1) + tail(size, -1)) / 2 + 1
  }
  drop_near_ends <- function(ends_only) repeat {   # a label too close to its neighbour: drop the inner one
    cl <- if (length(br) > 2) which(clash()) else integer(0)
    if (ends_only) cl <- cl[is_end[cl] | is_end[cl + 1]]
    if (!length(cl)) break
    pair <- cl[1] + 0:1; cand <- pair[!is_end[pair]]
    if (!length(cand)) break
    drop <- if (any(!p10(br[cand]))) cand[!p10(br[cand])][1] else cand[1]
    br <<- br[-drop]; val <<- val[-drop]; lab <<- lab[-drop]; is_end <<- is_end[-drop]
  }
  drop_near_ends(TRUE)                  # first make room beside the end labels
  if (length(br) > 2 && any(clash())) { # still crowded: label powers of ten and the axis ends only
    k <- p10(br) | is_end; br <- br[k]; val <- val[k]; lab <- lab[k]; is_end <- is_end[k]
  }
  drop_near_ends(FALSE)
  mv <- w[!w %in% val]
  room <- 0.015 * diff(lim)                            # no minor tick right at an axis end
  list(breaks = br, labels = lab, limits = lim,
       minor = log10(mv)[log10(mv) > lim[1] + room & log10(mv) < lim[2] - room])
}
ax_y <- log_axis(min(bins$y0), max(bins$y1), H - 14, FALSE)     # first pass: approximate panel size
ax_x <- log_axis(min(bins$x0), max(bins$x1), W - 24, TRUE)

# fitted line over the observed X values, clipped to the plotted Y range
xr <- range(obs$lx)
if (b1 != 0) { xy <- sort((ax_y$limits - b0) / b1); xr <- c(max(xr[1], xy[1]), min(xr[2], xy[2])) }
fit_line <- data.frame(x = xr, y = b0 + b1 * xr)

## ---- 5d. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]
cmax <- max(bins$n)
cbrk <- 10^(0:floor(log10(cmax)))                     # colour bar labels: powers of ten,
if (length(cbrk) < 3) cbrk <- sort(c(cbrk, 3 * cbrk))   # or 1-3 steps for a short range
cbrk <- cbrk[cbrk <= cmax]
cb_title <- paste(first_up(noun), "per bin")
cb_labels <- formatC(cbrk, format = "d", big.mark = ",")
cb_mm <- max(20, log10(cmax) / max(diff(log10(cbrk)), 1) *            # bar long enough that its
             (max(text_width_mm(cb_labels, NATURE$small_pt)) + 1.5))   # labels keep 1.5 mm apart
fit_layers <- function(d) list(                          # one 0.6 pt ink line on a thin white edge,
  geom_line(data = d, aes(x, y), inherit.aes = FALSE, colour = "white", linewidth = pt_line(1)),
  geom_line(data = d, aes(x, y), inherit.aes = FALSE, colour = ink, linewidth = pt_line(0.6)))
make_fig <- function() {                                 # so it stays visible on dark bins
  right_mm <- if (abs(tail(ax_x$breaks, 1) - ax_x$limits[2]) < 1e-9)     # room for a label at the end
    max(2, text_width_mm(tail(ax_x$labels, 1), NATURE$small_pt) / 2 + 0.5) else 2
  ggplot(bins) +
    geom_rect(aes(xmin = x0, xmax = x1, ymin = y0, ymax = y1, fill = n, colour = n),
              linewidth = pt_line(0.25)) +               # outline = fill colour: no seams between bins
    fit_layers(fit_line) +
    scale_fill_viridis_c(direction = -1, end = 0.85, transform = "log10", limits = c(1, cmax),
                         breaks = cbrk, labels = cb_labels, name = cb_title,
                         guide = guide_colourbar(direction = "horizontal", theme = theme(
                           legend.title.position = "top", legend.key.width = unit(cb_mm, "mm"),
                           legend.key.height = unit(2, "mm"), legend.ticks = element_blank()))) +
    scale_colour_viridis_c(direction = -1, end = 0.85, transform = "log10", limits = c(1, cmax),
                           guide = "none") +
    scale_x_continuous(breaks = ax_x$breaks, labels = ax_x$labels, minor_breaks = ax_x$minor) +
    scale_y_continuous(breaks = ax_y$breaks, labels = ax_y$labels, minor_breaks = ax_y$minor) +
    guides(x = guide_axis(minor.ticks = TRUE), y = guide_axis(minor.ticks = TRUE)) +
    coord_cartesian(xlim = ax_x$limits, ylim = ax_y$limits, expand = FALSE) +
    labs(x = x_lab, y = y_lab) +
    theme_nature() +
    theme(axis.minor.ticks.length = unit(0.6, "mm"), legend.margin = margin(0, 0, 0, 0),
          legend.title = element_text(size = NATURE$small_pt, margin = margin(b = 1, unit = "mm")),
          plot.margin = margin(2, right_mm, 1, 1, "mm"))
}
pan <- panel_size_mm(make_fig(), W, H)                   # second pass: fit the labels to the measured panel
ax_y <- log_axis(min(bins$y0), max(bins$y1), pan$height_mm, FALSE)
ax_x <- log_axis(min(bins$x0), max(bins$x1), pan$width_mm, TRUE)
fig <- make_fig()

# Colour bar and fit key go into empty corners of the panel (no bin, no line beneath);
# corners are tried in order and measured in mm of the final figure.
pan <- panel_size_mm(fig, W, H)
ux <- diff(ax_x$limits) / pan$width_mm; uy <- diff(ax_y$limits) / pan$height_mm   # data units per mm
inset <- 1.5
key_lab <- "Power-law fit (least squares)"
box_cb <- c(max(cb_mm, text_width_mm(cb_title, NATURE$small_pt)) + 1, 8.5)   # w, h in mm
box_key <- c(5 + text_width_mm(key_lab, NATURE$small_pt) + 1, 3)
line_pts <- data.frame(x = seq(xr[1], xr[2], length.out = 200))
line_pts$y <- b0 + b1 * line_pts$x
corner_box <- function(cn, box) {                       # cn: c(0 left / 1 right, 0 bottom / 1 top)
  x0 <- if (cn[1] == 0) ax_x$limits[1] + inset * ux else ax_x$limits[2] - (inset + box[1]) * ux
  y0 <- if (cn[2] == 0) ax_y$limits[1] + inset * uy else ax_y$limits[2] - (inset + box[2]) * uy
  c(x0, x0 + box[1] * ux, y0, y0 + box[2] * uy)
}
is_free <- function(b) {
  !any(bins$x1 > b[1] & bins$x0 < b[2] & bins$y1 > b[3] & bins$y0 < b[4]) &&
    !any(line_pts$x > b[1] & line_pts$x < b[2] & line_pts$y > b[3] & line_pts$y < b[4])
}
corners <- list(c(0, 1), c(1, 0), c(1, 1), c(0, 0))     # top-left, bottom-right, top-right, bottom-left
free_cb <- Filter(function(cn) is_free(corner_box(cn, box_cb)), corners)
if (length(free_cb)) {
  cn <- free_cb[[1]]
  fig <- fig + theme(legend.position = "inside", legend.justification.inside = cn,
                     legend.position.inside = c(abs(cn[1] - inset / pan$width_mm),
                                                abs(cn[2] - inset / pan$height_mm)))
} else {
  cn <- c(-1, -1); fig <- fig + theme(legend.position = "right")
  message("No empty corner for the colour bar: it is placed right of the panel.")
}
free_key <- Filter(function(k) !identical(k, cn) && is_free(corner_box(k, box_key)), corners)
key_drawn <- length(free_key) > 0
if (key_drawn) {
  kb <- corner_box(free_key[[1]], box_key); ky <- (kb[3] + kb[4]) / 2
  seg <- data.frame(x = kb[1] + c(0, 4) * ux, y = ky)
  fig <- fig + fit_layers(seg) +
    annotate("text", x = kb[1] + 5 * ux, y = ky, label = key_lab, hjust = 0,
             size = pt_text(NATURE$small_pt), family = FONT, colour = ink)
} else message("No empty corner for the fit key: the fit is described in the legend only.")

## ---- 5e. Check, save, source data, legend ---------------------------------
name <- paste0("fig_binned_scatter_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
out <- function(part) file.path("nature_figures", paste0(name, "_source_data", part, ".csv"))
sx <- gsub("[^A-Za-z0-9]+", "_", X_COL); sy <- gsub("[^A-Za-z0-9]+", "_", Y_COL)
src <- data.frame(bins$ix * BIN, bins$iy * BIN, 10^bins$x0, 10^bins$x1, 10^bins$y0, 10^bins$y1, bins$n)
names(src) <- c(paste0("log10_", c(sx, sy), "_centre"), paste0(sx, c("_from", "_to")),
                paste0(sy, c("_from", "_to")), "count")
write_source(src, out(""))
write_source(data.frame(term = c(sprintf("intercept (log10 %s at %s = 1)", Y_COL, X_COL), "slope (power-law exponent)"),
                        estimate = c(b0, b1), se_hc1 = se_hc1, ci95_low = ci[, 1], ci95_high = ci[, 2],
                        r_squared = r2, n = n_used, row.names = NULL), out("_fit"))
line_src <- data.frame(10^fit_line$x, 10^fit_line$y); names(line_src) <- c(X_COL, Y_COL)
write_source(line_src, out("_line"))
en <- "\u2013"
big <- function(x) formatC(x, format = "d", big.mark = ",")
num <- function(x) trimws(ifelse(abs(x) >= 1000, formatC(round(x), format = "d", big.mark = ","),
                                 formatC(x, format = "fg", digits = 4, big.mark = ",")))
# Gaps in the observed Y values wider than one bin, inside the central 98 % of values, show
# as a nearly empty band across the cloud: name them, so the band is read as data.
u <- sort(unique(obs$ly)); qy <- quantile(obs$ly, c(0.01, 0.99), names = FALSE)
g <- which(diff(u) > BIN & u[-length(u)] >= qy[1] & u[-1] <= qy[2])
gaps <- sprintf("%s and %s", num(10^u[g]), num(10^u[g + 1]))
gap_txt <- if (length(gaps)) paste0("No observed ", yq, " lies between ", paste(gaps, collapse = ", or between "),
  ", hence the nearly empty band", if (length(gaps) > 1) "s", " across the cloud. ") else ""
trend <- if (ci[2, 1] > 0) "rises" else if (ci[2, 2] < 0) "falls" else NA
title <- if (is.na(trend)) sprintf("%s shows no clear power-law trend with %s (exponent %.2f, 95%% CI includes 0)",
                                   first_up(yq), xq, b1) else
  sprintf("%s %s with %s (pooled power-law exponent %.2f)", first_up(yq), trend, xq, b1)
why <- sprintf(c("%s missing in %s", "%s missing in %s", "%s not above zero in %s", "%s not above zero in %s"),
               c(xq, yq, xq, yq), big(fails))[fails > 0]
legend_txt <- paste0("Fig. | ", title, ". ", first_up(yq), " against ", xq, " for ", big(n_used), " ", noun,
  " on logarithmic axes, counted in square bins ", BIN, " log10 units wide on both axes (each bin spans a factor of ",
  sprintf("%.3f", 10^BIN), " on each axis; powers of ten lie at bin centres). Colour gives the number of ", noun,
  " per bin on a logarithmic scale (", big(nrow(bins)), " occupied bins holding ", big(min(bins$n)), en, big(cmax),
  " ", noun, "; empty bins are white). Line (black with a thin white edge", if (key_drawn) ", key in the panel",
  "), ordinary least-squares fit of log10 ", yq, " on log10 ", xq, " over all ", big(n_used), " ", noun,
  ", drawn over the observed range of ", xq, " and clipped to the plotted ", yq, " range: power-law exponent ",
  sprintf("%.3f (95%% CI %.3f to %.3f; t interval with heteroscedasticity-robust HC1 standard errors), R%s = %.3f",
          b1, ci[2, 1], ci[2, 2], "\u00b2", r2),
  ". The exponent is a descriptive pooled slope, not adjusted for ",
  if (demo) "cut, colour or clarity. " else "other variables. ",
  if (demo) sprintf(paste0("Prices in the source stop at US$%s, which the line reaches at %.1f carats, so the cloud ",
                           "flattens against the top of the axis and the heaviest diamonds lie below the line. ",
                           "Masses are heaped at and just above round values (such as 0.3, 0.5, 0.7, 1, 1.5 and ",
                           "2 carats), hence the dark vertical stripes. "),
                    num(10^max(obs$ly)), 10^((max(obs$ly) - b0) / b1)) else "",
  "Observed ranges: ", yq, " ", num(10^min(obs$ly)), en, num(10^max(obs$ly)), ", ", xq, " ",
  num(10^min(obs$lx)), en, num(10^max(obs$lx)), " (units as on the axes). ", gap_txt,
  if (n_in > n_used) paste0(big(n_in - n_used), " of ", big(n_in), " rows were excluded (", paste(why, collapse = ", "),
                            if (length(why) > 1) "; a row can fail more than one", "). ")
  else paste0("All ", big(n_in), " rows were used. "),
  if (demo) "Data: ggplot2 dataset diamonds (Wickham, ggplot2: Elegant Graphics for Data Analysis; 2016)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
