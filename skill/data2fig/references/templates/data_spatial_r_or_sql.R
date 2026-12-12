## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Spatial point pattern (cells in a tissue section, plants in a plot ...): a, the points
##  with their Voronoi tessellation; b, Ripley's L function against complete spatial
##  randomness; c (with two or more types), the cross-type L function against independence.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (Hughes' amacrine cells in a rabbit retina,
                     # from the R package spatstat.data)
## Your CSV: one row per point with its x and y position (in one unit) and, optionally, its type.
## Rows missing a position (or the type) are excluded and counted.
X_COL    <- "x"      # column: horizontal position
Y_COL    <- "y"      # column: vertical position
TYPE_COL <- NULL     # optional column: the point's type (2 or 3 types), e.g. "cell_type"
WINDOW   <- NULL     # the observed rectangle c(xmin, xmax, ymin, ymax); NULL = the smallest rectangle
                     # holding the points (use the real field of view if you know it)
UNIT     <- NULL     # the unit of x and y, e.g. "\u00b5m"
N_SIM    <- 99       # simulations for the envelopes (99 gives a test at the 0.01 level per distance)
CROSS_NULL <- "shift" # panel c's null model: "shift" (are the two types placed independently? one type is shifted
                     # at random on a torus) or "labels" (are the types assigned at random to fixed positions?)
R_MAX    <- NULL     # the largest distance analysed; NULL = a quarter of the shorter side of the window
POINTS_NOUN <- NULL  # what a point is, plural, e.g. "cells"

## =========================================================================
##  5. The figure: spatial point pattern analysis.
##     a, the points and their Voronoi tessellation (deldir), clipped to the window;
##     b, L(r) - r for all points (Ripley's K with translation edge correction,
##        L = sqrt(K / pi)) with the envelope of N_SIM patterns of complete spatial
##        randomness (CSR) with the same number of points, and a global test;
##     c, with types: the cross-type L(r) - r of the first two types with the envelope
##        of N_SIM random toroidal shifts of the second type (independence of the two
##        patterns), or of N_SIM random relabellings (CROSS_NULL "labels").
##     Demo message: on and off amacrine cells are each regularly spaced, and the
##     two types are arranged independently of each other.      (183 x 70 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("deldir", "patchwork")) if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)
if (!is.numeric(N_SIM) || N_SIM < 19 || N_SIM > 999) stop("D2F-E1001: ", "N_SIM must be a number from 19 to 999; nothing was saved.")
if (!CROSS_NULL %in% c("shift", "labels")) stop("D2F-E1001: ", "CROSS_NULL must be \"shift\" or \"labels\"; nothing was saved.")
demo <- is.null(DATA_FILE)
if (demo) {
  if (!requireNamespace("spatstat.data", quietly = TRUE)) install.packages("spatstat.data", repos = cran_repos())
  am <- get(utils::data("amacrine", package = "spatstat.data", envir = environment()))
  mult <- am$window$units$multiplier                              # 1 unit = 662 micrometres
  input <- data.frame(x = am$x * mult, y = am$y * mult, type = as.character(am$marks))
  X_COL <- "x"; Y_COL <- "y"; TYPE_COL <- "type"; WINDOW <- c(am$window$xrange, am$window$yrange) * mult
  if (is.null(UNIT)) UNIT <- "\u00b5m"
  message("Using the built-in demo data: spatstat.data::amacrine (Hughes' amacrine cells, rabbit retina)")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(POINTS_NOUN)) POINTS_NOUN <- if (demo) "cells" else "points"
has_type <- !is.null(TYPE_COL) && nzchar(TYPE_COL)
unit_txt <- if (is.null(UNIT)) "units" else UNIT
need <- c(X_COL, Y_COL, if (has_type) TYPE_COL)
need_cols <- function(have) { miss <- setdiff(need, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set X_COL, Y_COL and TYPE_COL at the top; nothing was saved.") }

## ---- 5a. Read the positions, count missing values (the only part that differs by MODE) ----------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  if (!demo && has_type) DBI::dbExecute(con, sprintf(
    "CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], types = {'%s': 'VARCHAR'})",
    gsub("'", "''", normalizePath(DATA_FILE)), gsub("'", "''", TYPE_COL)))
  DBI::dbExecute(con, "CREATE TABLE pts AS SELECT * FROM raw_data")
  cnt <- DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(TRY_CAST(%s AS DOUBLE)) AS na_x,
                                       COUNT(*) - COUNT(TRY_CAST(%s AS DOUBLE)) AS na_y, %s AS na_t FROM pts",
                                      qi(X_COL), qi(Y_COL), if (has_type) sprintf("COUNT(*) - COUNT(%s)", qi(TYPE_COL)) else "0"))
  d <- DBI::dbGetQuery(con, sprintf("SELECT rowid AS rid, CAST(%s AS DOUBLE) AS x, CAST(%s AS DOUBLE) AS y%s FROM pts
                                     WHERE TRY_CAST(%s AS DOUBLE) IS NOT NULL AND TRY_CAST(%s AS DOUBLE) IS NOT NULL%s ORDER BY rid",
    qi(X_COL), qi(Y_COL), if (has_type) sprintf(", CAST(%s AS VARCHAR) AS type", qi(TYPE_COL)) else "",
    qi(X_COL), qi(Y_COL), if (has_type) sprintf(" AND %s IS NOT NULL", qi(TYPE_COL)) else ""))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else {
    hdr <- names(read.csv(DATA_FILE, nrows = 1, check.names = FALSE))
    read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE,
             colClasses = if (has_type && TYPE_COL %in% hdr) setNames("character", TYPE_COL) else NA)
  }
  need_cols(names(raw))
  xv <- suppressWarnings(as.numeric(raw[[X_COL]])); yv <- suppressWarnings(as.numeric(raw[[Y_COL]]))
  tv <- if (has_type) as.character(raw[[TYPE_COL]]) else NULL
  cnt <- data.frame(n_in = nrow(raw), na_x = sum(is.na(xv)), na_y = sum(is.na(yv)), na_t = if (has_type) sum(is.na(tv)) else 0)
  ok <- !is.na(xv) & !is.na(yv) & (if (has_type) !is.na(tv) else TRUE)
  d <- data.frame(rid = which(ok) - 1, x = xv[ok], y = yv[ok]); if (has_type) d$type <- tv[ok]
}
rownames(d) <- NULL; n <- nrow(d)
message(sprintf("[%s mode] rows read: %d; missing or non-numeric %s in %d, %s in %d%s; %d used", toupper(MODE), cnt$n_in,
                X_COL, cnt$na_x, Y_COL, cnt$na_y, if (has_type) sprintf(", %s missing in %d", TYPE_COL, cnt$na_t) else "", n))
if (n < 10) stop("D2F-E3001: ", "Only ", n, " points with a position: a spatial analysis needs at least 10; nothing was saved.")
if (anyDuplicated(d[, c("x", "y")])) message("Note: ", sum(duplicated(d[, c("x", "y")])), " points share a position with another.")
win <- if (is.null(WINDOW)) c(range(d$x), range(d$y)) else WINDOW
if (is.null(WINDOW) && (win[1] == win[2] || win[3] == win[4]))
  stop("D2F-E1001: ", "All points lie on one line, so the smallest rectangle holding them has no area; set WINDOW to the observed field; nothing was saved.")
if (!is.numeric(win) || length(win) != 4 || win[1] >= win[2] || win[3] >= win[4])
  stop("D2F-E1001: ", "WINDOW must be c(xmin, xmax, ymin, ymax) with xmin < xmax and ymin < ymax; nothing was saved.")
outside <- sum(d$x < win[1] | d$x > win[2] | d$y < win[3] | d$y > win[4])
if (outside) stop("D2F-E1001: ", outside, if (outside == 1) " point lies" else " points lie", " outside WINDOW; set WINDOW to the observed field; nothing was saved.")
Wx <- win[2] - win[1]; Wy <- win[4] - win[3]; A <- Wx * Wy
if (has_type) {
  types <- names(sort(table(d$type), decreasing = TRUE)); types <- types[order(-table(d$type)[types], types, method = "radix")]
  if (length(types) < 2) { has_type <- FALSE } else if (length(types) > 3)
    stop("D2F-E4003: ", TYPE_COL, " has ", length(types), " types; at most 3 can be shown; nothing was saved.")
}
rmax <- if (is.null(R_MAX)) min(Wx, Wy) / 4 else R_MAX
if (!is.numeric(rmax) || rmax <= 0 || rmax > min(Wx, Wy) / 2) stop("D2F-E1001: ", "R_MAX must be positive and at most half the shorter side of the window; nothing was saved.")
rs <- seq(0, rmax, length.out = 101)

## ---- 5b. Ripley's K and L (translation correction), envelopes, tests ------------------------------
Lfun <- function(x1, y1, x2 = NULL, y2 = NULL) {                  # L(r) - r; one pattern, or cross-type if x2 given
  cross <- !is.null(x2); if (!cross) { x2 <- x1; y2 <- y1 }
  dx <- abs(outer(x1, x2, "-")); dy <- abs(outer(y1, y2, "-")); dd <- sqrt(dx^2 + dy^2)
  w <- A / ((Wx - dx) * (Wy - dy)); if (!cross) diag(dd) <- Inf
  keep <- dd <= rmax; dk <- dd[keep]; wk <- w[keep]; o <- order(dk); cs <- cumsum(wk[o])
  K <- vapply(rs, function(r) { j <- findInterval(r, dk[o]); if (j) cs[j] else 0 }, 0)
  K <- K * A / (if (cross) length(x1) * length(x2) else length(x1) * (length(x1) - 1))
  sqrt(K / pi) - rs
}
set.seed(20261207)
L_obs <- Lfun(d$x, d$y)
L_sim <- vapply(seq_len(N_SIM), function(s) Lfun(runif(n, win[1], win[2]), runif(n, win[3], win[4])), numeric(length(rs)))
env <- data.frame(r = rs, obs = L_obs, lo = apply(L_sim, 1, min), hi = apply(L_sim, 1, max))
mad_p <- function(obs, sims) { st <- max(abs(obs)); (1 + sum(apply(abs(sims), 2, max) >= st)) / (ncol(sims) + 1) }
p_csr <- mad_p(L_obs, L_sim)
runs_out <- function(e) {                                         # distance ranges where the curve leaves the envelope
  side <- ifelse(e$obs > e$hi, "above", ifelse(e$obs < e$lo, "below", "")); side[1] <- ""   # r = 0 is degenerate
  rr <- rle(side)
  for (i in seq_along(rr$values)) if (rr$values[i] == "" && rr$lengths[i] <= 3 && i > 1 && i < length(rr$values) &&
      rr$values[i - 1] != "" && rr$values[i - 1] == rr$values[i + 1]) rr$values[i] <- rr$values[i - 1]   # bridge short gaps
  rr <- rle(inverse.rle(rr)); en <- cumsum(rr$lengths); st <- en - rr$lengths + 1
  k <- rr$values != "" & rr$lengths >= 3                         # ignore runs shorter than 3 steps of r
  data.frame(side = rr$values[k], from = e$r[st[k]], to = e$r[en[k]])
}
out_all <- runs_out(env)
cross <- NULL
if (has_type) {
  i1 <- d$type == types[1]; i2 <- d$type == types[2]
  C_obs <- Lfun(d$x[i1], d$y[i1], d$x[i2], d$y[i2])
  keep12 <- i1 | i2; lab <- d$type[keep12]; xx <- d$x[keep12]; yy <- d$y[keep12]
  C_sim <- vapply(seq_len(N_SIM), function(s) {
    if (CROSS_NULL == "labels") { l <- sample(lab); Lfun(xx[l == types[1]], yy[l == types[1]], xx[l == types[2]], yy[l == types[2]]) }
    else { u <- runif(1, 0, Wx); v <- runif(1, 0, Wy)              # shift the second type on a torus
      Lfun(d$x[i1], d$y[i1], win[1] + (d$x[i2] - win[1] + u) %% Wx, win[3] + (d$y[i2] - win[3] + v) %% Wy) }
  }, numeric(length(rs)))
  cross <- data.frame(r = rs, obs = C_obs, lo = apply(C_sim, 1, min), hi = apply(C_sim, 1, max))
  p_lab <- mad_p(C_obs - rowMeans(C_sim), C_sim - rowMeans(C_sim)); out_cross <- runs_out(cross)
  per_type <- lapply(types, function(t) { it <- d$type == t
    list(n = sum(it), L = Lfun(d$x[it], d$y[it]),
         sims = vapply(seq_len(N_SIM), function(s) Lfun(runif(sum(it), win[1], win[2]), runif(sum(it), win[3], win[4])), numeric(length(rs)))) })
}
# Voronoi tessellation clipped to the window
vt <- deldir::deldir(d$x, d$y, rw = win, suppressMsge = TRUE)
segs <- vt$dirsgs[, c("x1", "y1", "x2", "y2")]
first <- match(paste(format(d$x, digits = 17), format(d$y, digits = 17)), paste(format(d$x, digits = 17), format(d$y, digits = 17)))
kept_area <- setNames(vt$summary$dir.area, vt$ind.orig)            # deldir keeps the first of duplicated points
areas <- unname(kept_area[as.character(first)]) / tabulate(first, nbins = n)[first]   # duplicates share their cell

## ---- 5c. Draw ---------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; H <- if (doc) 150 else 70
tcols <- if (has_type) setNames(unname(nature_pal[c("blue", "orange", "purple")][seq_along(types)]), types) else c(all = nature_pal[["ink"]])
d$tf <- if (has_type) factor(d$type, levels = types) else factor("all")
bx <- pretty(win[1:2], 4); bx <- bx[bx >= win[1] & bx <= win[2]]; by <- pretty(win[3:4], 3); by <- by[by >= win[3] & by <= win[4]]
p_a <- ggplot() +
  annotate("rect", xmin = win[1], xmax = win[2], ymin = win[3], ymax = win[4], fill = NA, colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5)) +
  geom_segment(data = segs, aes(x = x1, y = y1, xend = x2, yend = y2), colour = nature_pal[["grey_light"]], linewidth = pt_line(0.25)) +
  geom_point(data = d, aes(x, y, colour = tf), size = 0.7, shape = 16) +
  scale_colour_manual(values = tcols, name = NULL, guide = if (has_type) "legend" else "none") +
  scale_x_continuous(breaks = bx, labels = label_minus(), expand = c(0, 0)) +
  scale_y_continuous(breaks = by, labels = label_minus(), expand = c(0, 0)) +
  coord_equal(xlim = win[1:2] + c(-0.02, 0.02) * Wx, ylim = win[3:4] + c(-0.02, 0.02) * Wy, expand = FALSE, clip = "off") +
  labs(x = paste0("Horizontal position (", unit_txt, ")"), y = paste0("Vertical position (", unit_txt, ")")) +
  theme_nature() + theme(legend.position = "top", legend.margin = margin(0, 0, 0, 0), plot.margin = margin(1, 3, 1, 1, "mm"))
env_plot <- function(e, ylab, col) {
  ay <- nice_axis(c(e$lo, e$hi, e$obs, 0))
  br <- pretty(c(0, rmax), 4); br <- br[br <= rmax * (1 + 1e-9)]; axr <- list(breaks = br, limits = c(0, rmax))
  ggplot(e) +
    geom_ribbon(aes(r, ymin = lo, ymax = hi), fill = nature_pal[["grey_light"]], colour = NA) +
    annotate("segment", x = 0, xend = rmax, y = 0, yend = 0, colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.25)) +
    geom_line(aes(r, obs), colour = col, linewidth = pt_line(0.75)) +
    scale_x_continuous(breaks = axr$breaks, limits = axr$limits, expand = c(0, 0)) +
    scale_y_continuous(breaks = ay$breaks, limits = ay$limits, expand = c(0, 0), labels = label_minus()) +
    labs(x = paste0("Distance, r (", unit_txt, ")"), y = ylab) +
    theme_nature() + theme(plot.margin = margin(1, 3, 1, 2, "mm"))
}
p_b <- if (!has_type) env_plot(env, paste0("L(r) \u2212 r (", unit_txt, ")"), nature_pal[["ink"]]) else {
  # each type against its own CSR envelope (tinted bands in the type's colour)
  pe <- do.call(rbind, lapply(seq_along(types), function(i) data.frame(type = types[i], r = rs, obs = per_type[[i]]$L,
          lo = apply(per_type[[i]]$sims, 1, min), hi = apply(per_type[[i]]$sims, 1, max))))
  pe$type <- factor(pe$type, levels = types)
  ay <- nice_axis(c(pe$lo, pe$hi, pe$obs, 0)); br <- pretty(c(0, rmax), 4); br <- br[br <= rmax * (1 + 1e-9)]
  ggplot(pe) +
    geom_ribbon(aes(r, ymin = lo, ymax = hi, fill = type), alpha = 0.25, colour = NA) +
    annotate("segment", x = 0, xend = rmax, y = 0, yend = 0, colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.25)) +
    geom_line(aes(r, obs, colour = type), linewidth = pt_line(0.75)) +
    scale_fill_manual(values = tcols, guide = "none") + scale_colour_manual(values = tcols, name = NULL) +
    scale_x_continuous(breaks = br, limits = c(0, rmax), expand = c(0, 0)) +
    scale_y_continuous(breaks = ay$breaks, limits = ay$limits, expand = c(0, 0), labels = label_minus()) +
    labs(x = paste0("Distance, r (", unit_txt, ")"), y = paste0("L(r) \u2212 r (", unit_txt, ")")) +
    theme_nature() + theme(legend.position = "top", legend.margin = margin(0, 0, 0, 0), plot.margin = margin(1, 3, 1, 2, "mm"))
}
p_c <- if (!is.null(cross)) env_plot(cross, paste0("Cross L(r) \u2212 r (", unit_txt, ")"), nature_pal[["ink"]]) else NULL
pl <- Filter(Negate(is.null), list(p_a, p_b, p_c))
fig <- (if (doc) p_a / (if (!is.null(p_c)) p_b + p_c else p_b) + plot_layout(heights = c(1.2, 1)) else
        Reduce(`+`, pl) + plot_layout(widths = c(1.5, rep(1, length(pl) - 1)))) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_spatial_", MODE)
nature_check(pl, W, H)
save_nature(fig, name, W, H)
pts_out <- d[, c("rid", "x", "y", if (has_type) "type")]; names(pts_out)[1] <- "row"; pts_out$voronoi_area <- areas
write_source(pts_out, file.path("nature_figures", paste0(name, "_source_data_points.csv")))
write_source(env, file.path("nature_figures", paste0(name, "_source_data_L.csv")))
if (!is.null(cross)) write_source(cross, file.path("nature_figures", paste0(name, "_source_data_cross_L.csv")))
num <- function(v) true_minus(as.character(signif(v, 3)))
fmt_runs <- function(o, above, below) if (!nrow(o)) "inside the envelope at every distance" else
  paste0(paste0(ifelse(o$side == "above", above, below), " for r from ", num(o$from), " to ", num(o$to), " ", unit_txt), collapse = "; ")
type_txt <- if (has_type) paste0(" of ", length(types), " types (", paste0(vapply(seq_along(types), function(i) paste0(types[i], ": ",
                                  sum(d$type == types[i]), ", ", c("blue", "orange", "purple")[i]), ""), collapse = "; "), ")") else ""
per_txt <- if (has_type) paste0(" Each type on its own, against its own CSR envelope (the coloured bands in b): ", paste0(vapply(seq_along(types), function(i) {
  pt <- per_type[[i]]; paste0(types[i], ": ", fmt_runs(runs_out(data.frame(r = rs, obs = pt$L, lo = apply(pt$sims, 1, min), hi = apply(pt$sims, 1, max))),
                                                   "clustered", "more regular than random"), " (P = ", fmt_p(mad_p(pt$L, pt$sims)), ")") }, ""), collapse = "; "), ".") else ""
legend_txt <- paste0("Fig. | Spatial pattern of ", n, " ", POINTS_NOUN, type_txt, " in a ", num(Wx), " \u00d7 ", num(Wy), " ", unit_txt, " window",
  if (is.null(WINDOW)) " (the smallest rectangle holding the points; the true field of view was not given)" else "", ". ",
  "a, Positions and Voronoi tessellation (deldir): each grey cell holds the region closer to its point than to any other ",
  "(median cell area ", num(stats::median(areas)), " ", unit_txt, "\u00b2). ",
  "b, Ripley's L function", if (has_type) " of each type" else paste0(" of all ", POINTS_NOUN),
  ", shown as L(r) \u2212 r (K with translation edge correction, L = \u221a(K/\u03c0)); ",
  if (has_type) "coloured bands" else "grey band", ": the range of ", N_SIM, " patterns of complete spatial randomness with the same number of points. ",
  "Above the band means clustering, below it regular spacing, at that distance. ", if (has_type) "All types together " else "The pattern ", "is ", fmt_runs(out_all, "clustered", "more regular than random"),
  "; global maximum-deviation test against CSR, P = ", fmt_p(p_csr),
  if (p_csr >= 0.05) ", so over the whole range there is no evidence against complete spatial randomness" else "", ".", per_txt,
  if (!is.null(cross)) paste0(" c, Cross-type L(r) \u2212 r between the types ", types[1], " and ", types[2], "; grey band: ", N_SIM,
    if (CROSS_NULL == "shift") paste0(" random shifts of the ", types[2], " type on a torus (each type keeps its own spacing; ",
      "the null model is that the two types are placed independently)") else
      " random relabellings of the types over the same positions (the null model is that types are assigned at random)",
    ". Above the band means the types attract, below that they avoid each other. ",
    "The curve is ", fmt_runs(out_cross, "above the band (attraction)", "below the band (avoidance)"),
    "; global test against ", if (CROSS_NULL == "shift") "independence" else "random labelling", ", P = ", fmt_p(p_lab),
    if (p_lab >= 0.05) paste0(", so over the whole range there is no evidence against ", if (CROSS_NULL == "shift") "independence" else "random labelling") else "",
    ".") else "",
  " Envelopes are pointwise; only the global tests give a P value for the whole curve. ",
  if (cnt$n_in > n) paste0(cnt$n_in - n, " of ", cnt$n_in, " rows were excluded for a missing value. ") else "No values were missing. ",
  if (demo) "Data: Hughes' amacrine cells (on and off) in a rabbit retina, from the R package spatstat.data." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
