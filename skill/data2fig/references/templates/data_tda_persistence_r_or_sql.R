## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Topological data analysis: persistent homology of a point cloud (cells, samples,
##  atoms ...): a, the points; b, the persistence barcode; c, the persistence diagram.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (SIMULATED: 240 cells on a noisy
                     # cell-cycle loop in three marker genes; not real data)
## Your CSV: one row per point (a cell, a sample, a patient, an atom), with two or more numeric
## feature columns (the coordinates) and, optionally, a group column. Rows missing a feature (or
## the group) are excluded and counted.
FEATURES   <- NULL   # numeric columns used as coordinates, e.g. c("CCNE2", "CCNB1", "MKI67");
                     # NULL = every numeric column except GROUP
GROUP      <- NULL   # optional column that colours the points in panel a (up to 6 groups)
SCALE      <- TRUE   # TRUE: standardise each feature (mean 0, s.d. 1) before distances are taken;
                     # FALSE: use the values as they are (only if all features share one unit)
MAX_POINTS <- 400    # with more complete rows, every k-th row is used (k = rows / MAX_POINTS, rounded up)
MAX_DIM    <- 1      # 1: components (H0) and loops (H1); 2: also voids (H2), much slower
## Wording (NULL = the demo wording, or neutral words built from your columns)
POINTS_NOUN <- NULL  # what one row is, plural, e.g. "cells"
UNIT        <- NULL  # the unit of the features when SCALE is FALSE, e.g. "angstrom"

## =========================================================================
##  5. The figure: persistent homology of a point cloud (Vietoris-Rips filtration on
##     Euclidean distances, computed by Ripser through the ripserr package).
##     a, the points used (the two features, or the first two principal components);
##     b, the persistence barcode; c, the persistence diagram.
##     Demo message: one loop persists far longer than any other (the cell cycle).
##                                   (183 x 64 mm; document mode 110 x 112 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!MAX_DIM %in% c(1, 2)) stop("D2F-E1001: ", "MAX_DIM must be 1 or 2; nothing was saved.")
if (!is.numeric(MAX_POINTS) || length(MAX_POINTS) != 1 || MAX_POINTS < 10 || MAX_POINTS > 2000)
  stop("D2F-E1001: ", "MAX_POINTS must be one number from 10 to 2000; nothing was saved.")
if (!requireNamespace("ripserr", quietly = TRUE)) install.packages("ripserr", repos = cran_repos())
if (!requireNamespace("patchwork", quietly = TRUE)) install.packages("patchwork", repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {                                     # simulated: cells around the cell cycle (one loop)
  set.seed(20261207); th <- runif(240, 0, 2 * pi)
  input <- data.frame(cell = sprintf("c%03d", 1:240), phase = cut(th, c(0, 2.1, 4.2, 2 * pi), labels = c("G1", "S", "G2/M")),
                      CCNE2 = 5 + 2 * cos(th) + rnorm(240, 0, 0.25), CCNB1 = 5 + 2 * sin(th) + rnorm(240, 0, 0.25),
                      MKI67 = 5 + 0.6 * sin(th + 1) + rnorm(240, 0, 0.25))
  input$phase <- as.character(input$phase)
  FEATURES <- c("CCNE2", "CCNB1", "MKI67"); GROUP <- "phase"
  message("Using the built-in demo data: SIMULATED cells on a cell-cycle loop (not real data)")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(POINTS_NOUN)) POINTS_NOUN <- if (demo) "cells" else "points"
has_grp <- !is.null(GROUP) && nzchar(GROUP)

## ---- 5a. Read, choose features, drop incomplete rows, standardise, thin (by MODE) ---
pick_features <- function(types, rowno = character()) {   # types: named logical "is numeric"
  f <- if (is.null(FEATURES)) setdiff(names(types)[types], c(GROUP, rowno)) else FEATURES
  miss <- setdiff(c(f, if (has_grp) GROUP), names(types))
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(names(types), collapse = ", "), ". Set FEATURES and GROUP at the top; nothing was saved.")
  if (length(f) < 2) stop("D2F-E3001: ", "At least two numeric feature columns are needed (found ", length(f), "); set FEATURES at the top; ",
                          "nothing was saved.")
  if (!all(types[f])) stop("D2F-E2002: ", "FEATURES must be numeric columns; not numeric: ", paste(f[!types[f]], collapse = ", "),
                           "; nothing was saved.")
  f
}
fs <- paste0("f", seq_len(64))
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  if (!demo && has_grp && GROUP %in% names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))   # the group as text,
    DBI::dbExecute(con, sprintf(                                                                 # as in R mode
      "CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], types = {'%s': 'VARCHAR'})",
      gsub("'", "''", normalizePath(DATA_FILE)), gsub("'", "''", GROUP)))
  DBI::dbExecute(con, "CREATE TABLE pts AS SELECT * FROM raw_data")          # keeps the file's row order (rowid)
  ty <- DBI::dbGetQuery(con, "SELECT * FROM pts LIMIT 0")
  isnum <- vapply(ty, is.numeric, TRUE)
  rowno <- if (is.null(FEATURES)) Filter(function(cn) isTRUE(DBI::dbGetQuery(con, sprintf(
    "SELECT bool_and(%1$s = rowid + 1) OR bool_and(%1$s = rowid) AS r FROM pts", qi(cn)))$r), names(ty)[isnum]) else character()
  FEAT <- pick_features(isnum, rowno); fs <- fs[seq_along(FEAT)]
  na_f <- unlist(DBI::dbGetQuery(con, paste0("SELECT ", paste(sprintf("COUNT(*) - COUNT(%s)", qi(c(FEAT, if (has_grp) GROUP))),
                                                              collapse = ", "), " FROM pts")))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM pts")$n
  cond <- paste(c(sprintf("%s IS NOT NULL", qi(FEAT)), if (has_grp) sprintf("%s IS NOT NULL", qi(GROUP))), collapse = " AND ")
  n_ok <- DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM pts WHERE %s", cond))$n
  k <- max(1, ceiling(n_ok / MAX_POINTS))
  z <- if (isTRUE(SCALE)) sprintf("(CAST(%1$s AS DOUBLE) - AVG(CAST(%1$s AS DOUBLE)) OVER ()) / STDDEV_SAMP(CAST(%1$s AS DOUBLE)) OVER () AS %2$s",
                                   qi(FEAT), fs) else sprintf("CAST(%s AS DOUBLE) AS %s", qi(FEAT), fs)
  d <- DBI::dbGetQuery(con, sprintf("
    WITH ok AS (SELECT rowid AS rid, %s%s FROM pts WHERE %s),
         num AS (SELECT *, ROW_NUMBER() OVER (ORDER BY rid) AS rn FROM ok)
    SELECT rid, %s%s FROM num WHERE (rn - 1) %% %d = 0 ORDER BY rid",
    paste(z, collapse = ", "), if (has_grp) sprintf(", CAST(%s AS VARCHAR) AS grp", qi(GROUP)) else "", cond,
    paste(fs, collapse = ", "), if (has_grp) ", grp" else "", k))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else {                              # names kept as written; the group read as text
    hdr <- names(read.csv(DATA_FILE, nrows = 1, check.names = FALSE))
    read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE,
             colClasses = if (has_grp && GROUP %in% hdr) setNames("character", GROUP) else NA)
  }
  isnum <- vapply(raw, is.numeric, TRUE)
  rowno <- if (is.null(FEATURES)) Filter(function(cn) { v <- raw[[cn]]; !anyNA(v) &&
    (all(v == seq_along(v)) || all(v == seq_along(v) - 1)) }, names(raw)[isnum]) else character()
  FEAT <- pick_features(isnum, rowno); fs <- fs[seq_along(FEAT)]
  na_f <- vapply(c(FEAT, if (has_grp) GROUP), function(cn) sum(is.na(raw[[cn]])), 0)
  n_in <- nrow(raw)
  ok <- Reduce(`&`, lapply(FEAT, function(f) !is.na(raw[[f]]))) & (if (has_grp) !is.na(raw[[GROUP]]) else TRUE)
  n_ok <- sum(ok); k <- max(1, ceiling(n_ok / MAX_POINTS))
  d <- data.frame(rid = which(ok) - 1)
  for (i in seq_along(FEAT)) { v <- as.numeric(raw[[FEAT[i]]][ok]); d[[fs[i]]] <- if (isTRUE(SCALE)) (v - mean(v)) / sd(v) else v }
  if (has_grp) d$grp <- as.character(raw[[GROUP]][ok])
  d <- d[(seq_len(nrow(d)) - 1) %% k == 0, ]
}
rownames(d) <- NULL
na_f <- setNames(as.numeric(na_f), c(FEAT, if (has_grp) GROUP))
message(sprintf("[%s mode] rows read: %d; missing %s; %d rows excluded; %d complete; %d used%s",
                toupper(MODE), n_in, paste(sprintf("%s in %d", names(na_f), na_f), collapse = ", "), n_in - n_ok, n_ok, nrow(d),
                if (k > 1) sprintf(" (every %d%s row)", k, c("st", "nd", "rd", rep("th", 17))[min(k, 20)]) else ""))
for (f in fs) d[[f]] <- signif(d[[f]], 10)                       # SQL and R sum in different orders
if (n_ok < 5) stop("D2F-E3001: ", "Only ", n_ok, " complete rows: persistent homology needs more points; nothing was saved.")
if (isTRUE(SCALE) && any(!is.finite(as.matrix(d[, fs]))))
  stop("D2F-E1001: ", "A feature has the same value in every row, so it cannot be standardised; drop it from FEATURES; nothing was saved.")
X <- as.matrix(d[, fs]); n <- nrow(X)
if (has_grp) { groups <- sort(unique(d$grp), method = "radix")
  if (length(groups) > 6) stop("D2F-E4003: ", "GROUP has ", length(groups), " values; at most 6 can be told apart by colour; nothing was saved.") }

## ---- 5b. Persistent homology (Ripser) and the projection for panel a ------------------
ph <- as.data.frame(ripserr::vietoris_rips(X, max_dim = MAX_DIM))
names(ph)[1:3] <- c("dim", "birth", "death")
ph$persistence <- ph$death - ph$birth
fin <- is.finite(ph$death)
top_d <- max(ph$death[fin], ph$birth)
by_dim <- split(ph, ph$dim)
h1 <- ph[ph$dim == 1, ]; h1 <- h1[order(-h1$persistence), ]
if (length(FEAT) == 2) { P <- X; pc_lab <- FEAT; pc_var <- NULL } else {
  pc <- stats::prcomp(X, center = TRUE, scale. = FALSE); P <- pc$x[, 1:2]
  for (j in 1:2) if (pc$rotation[which.max(abs(pc$rotation[, j])), j] < 0) P[, j] <- -P[, j]   # fixed sign
  pc_var <- 100 * pc$sdev[1:2]^2 / sum(pc$sdev^2); pc_lab <- sprintf("PC%d (%.0f%% of variance)", 1:2, pc_var)
}
P <- signif(P, 10)                                               # R and SQL mode agree to rounding

## ---- 5c. Draw --------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; H <- if (doc) 112 else 64          # document mode: two rows (a and c, then b) fit the page
dim_col <- c("0" = nature_pal[["blue"]], "1" = nature_pal[["orange"]], "2" = nature_pal[["purple"]])
dim_lab <- c("0" = "H0, components", "1" = "H1, loops", "2" = "H2, voids")
dims <- names(by_dim)
unit_txt <- if (isTRUE(SCALE)) "standardised units" else if (!is.null(UNIT)) UNIT else "feature units"
# a: the points
pa_df <- data.frame(x = P[, 1], y = P[, 2], grp = if (has_grp) d$grp else "all")
gcols <- if (has_grp) setNames(nature_series[seq_along(groups)], groups) else c(all = nature_pal[["ink"]])
fit_axis <- function(x, k, zero = FALSE) {                 # at most about k labelled ticks, axis ends on ticks
  r <- range(c(x, if (zero) 0)); b <- pretty(r, n = k); b <- b[b >= min(b[b <= r[1]]) & b <= max(b[b >= r[2]])]
  lim <- range(b); pad <- 0.03 * diff(lim); list(breaks = b, limits = c(lim[1] - if (zero) pad else 0, lim[2]))
}
SHOW <- 30
make_panels <- function(nt) {
ax_pa <- fit_axis(pa_df$x, nt); ay_pa <- fit_axis(pa_df$y, nt)
p_a <- ggplot(pa_df, aes(x, y, colour = grp)) +
  geom_point(size = 0.7, shape = 16) +
  scale_colour_manual(values = gcols, name = if (has_grp) GROUP else NULL, guide = if (has_grp) "legend" else "none") +
  scale_x_continuous(breaks = ax_pa$breaks, limits = ax_pa$limits, expand = c(0, 0), labels = label_minus()) +
  scale_y_continuous(breaks = ay_pa$breaks, limits = ay_pa$limits, expand = c(0, 0), labels = label_minus()) +
  coord_equal(clip = "off") +
  labs(x = paste0(pc_lab[1], if (length(FEAT) == 2) paste0(" (", unit_txt, ")") else ""),
       y = paste0(pc_lab[2], if (length(FEAT) == 2) paste0(" (", unit_txt, ")") else "")) +
  theme_nature() + theme(legend.position = "top", legend.margin = margin(0, 0, 0, 0),
                         legend.key.size = grid::unit(2.5, "mm"), plot.margin = margin(1, 2, 1, 1, "mm"))
# b: the barcode (all H1 and H2 bars up to 30 per dimension, the 30 longest H0 bars)
bars <- do.call(rbind, lapply(dims, function(dd) { b <- by_dim[[dd]]; b <- b[order(-b$persistence, b$birth), ]
  b$shown <- seq_len(nrow(b)) <= SHOW; b }))
bs <- bars[bars$shown, ]
ax_x <- fit_axis(c(0, top_d), nt + 1, zero = TRUE)               # starts just left of 0: bars clear the axis line
inf_x <- ax_x$limits[2]
bs$x_end <- ifelse(is.finite(bs$death), bs$death, inf_x)
gapb <- 2; ypos <- numeric(nrow(bs)); y0 <- 0; centres <- c()
for (dd in rev(dims)) { i <- which(bs$dim == as.numeric(dd)); ypos[i] <- y0 + rev(seq_along(i)); centres[dd] <- y0 + (length(i) + 1) / 2
  y0 <- y0 + length(i) + gapb }
bs$y <- ypos
p_b <- ggplot(bs) +
  geom_segment(aes(x = birth, xend = x_end, y = y, yend = y, colour = factor(dim)), linewidth = pt_line(0.75)) +
  (if (any(!is.finite(bs$death))) geom_segment(data = bs[!is.finite(bs$death), ], aes(x = x_end - 0.03 * diff(ax_x$limits), xend = x_end, y = y, yend = y),
     colour = dim_col[["0"]], linewidth = pt_line(0.75), arrow = grid::arrow(length = grid::unit(1, "mm"), type = "closed"))) +
  scale_colour_manual(values = dim_col, guide = "none") +
  scale_x_continuous(breaks = ax_x$breaks, limits = ax_x$limits, expand = c(0, 0), labels = label_minus()) +
  scale_y_continuous(breaks = unname(centres[dims]), labels = unname(dim_lab[dims]), limits = c(0, y0 - gapb + 1), expand = c(0, 0)) +
  coord_cartesian(clip = "off") +
  labs(x = paste0("Distance threshold, r (", unit_txt, ")"), y = NULL) +
  theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
# c: the persistence diagram (birth against death; an infinite death drawn on the top line)
ax_c <- fit_axis(c(0, top_d), nt, zero = TRUE)                 # births at 0 sit clear of the axis line
inf_y <- ax_c$limits[2] + 0.15 * diff(ax_c$limits)          # far enough above the last tick for its label
pc_df <- data.frame(dim = factor(ph$dim), birth = ph$birth, death = ifelse(is.finite(ph$death), ph$death, inf_y))
pc_df <- pc_df[order(pc_df$dim, decreasing = TRUE), ]
p_c <- ggplot(pc_df, aes(birth, death, colour = dim, shape = dim)) +
  annotate("segment", x = 0, y = 0, xend = max(ax_c$breaks), yend = max(ax_c$breaks), colour = nature_pal[["grey_mid"]],
           linewidth = pt_line(0.5)) +
  (if (any(!is.finite(ph$death))) annotate("segment", x = 0, xend = ax_c$limits[2], y = inf_y, yend = inf_y,
     colour = nature_pal[["grey_light"]], linewidth = pt_line(0.5), linetype = "dashed")) +
  geom_point(size = 1.1, stroke = pt_stroke(0.5), fill = NA) +
  scale_colour_manual(values = dim_col[dims], labels = dim_lab[dims], name = NULL) +
  scale_shape_manual(values = c("0" = 16, "1" = 17, "2" = 15)[dims], labels = dim_lab[dims], name = NULL) +
  guides(colour = guide_legend(nrow = if (doc || length(dims) > 2) 2 else 1, byrow = TRUE),
         shape = guide_legend(nrow = if (doc || length(dims) > 2) 2 else 1, byrow = TRUE)) +
  scale_x_continuous(breaks = ax_c$breaks, limits = ax_c$limits, expand = c(0, 0), labels = label_minus()) +
  scale_y_continuous(breaks = c(ax_c$breaks, if (any(!is.finite(ph$death))) inf_y),
                     labels = c(true_minus(format(ax_c$breaks, trim = TRUE)), if (any(!is.finite(ph$death))) "\u221e"),
                     limits = c(ax_c$limits[1], if (any(!is.finite(ph$death))) inf_y + 0.02 * diff(ax_c$limits) else ax_c$limits[2]),
                     expand = c(0, 0)) +
  coord_equal(clip = "off") +
  labs(x = paste0("Birth (", unit_txt, ")"), y = paste0("Death (", unit_txt, ")")) +
  theme_nature() + theme(legend.position = "top", legend.margin = margin(0, 0, 0, 0), legend.key.size = grid::unit(2.5, "mm"),
                         plot.margin = margin(1, 1, 1, 2, "mm"))
fig <- (if (doc) (p_a + p_c) / p_b + plot_layout(heights = c(1.15, 1)) else p_a + p_b + p_c + plot_layout(widths = c(1, 1.25, 1))) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
list(p_a = p_a, p_b = p_b, p_c = p_c, fig = fig)
}
# Fewer ticks until no tick label touches another: the figure is rendered as save_nature() would and its
# text is audited (panel widths depend on the equal-scale panels a and c, so they are measured, not guessed)
labels_collide <- function(fg) {
  sp <- fig_spec(); f2 <- if (sp$target == "document") zoom_plot(fg, sp) else fg
  tmp <- tempfile(fileext = ".pdf"); nature_pdf_device()(tmp, width = W * sp$zoom / 25.4, height = H * sp$zoom / 25.4, bg = "white")
  tryCatch({ g <- plot_grob(f2); grid::grid.draw(g) }, finally = grDevices::dev.off())
  length(nature_audit_pdf(tmp)$overlaps) > 0
}
for (nt in c(5, 4, 3, 2)) { pn <- make_panels(nt); if (!labels_collide(pn$fig)) break }
p_a <- pn$p_a; p_b <- pn$p_b; p_c <- pn$p_c; fig <- pn$fig; bs <- NULL

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_tda_persistence_", MODE)
nature_check(list(p_a, p_b, p_c), W, H)
save_nature(fig, name, W, H)
pts_out <- d; names(pts_out)[match(fs, names(pts_out))] <- FEAT; names(pts_out)[names(pts_out) == "rid"] <- "row"
if (has_grp) names(pts_out)[names(pts_out) == "grp"] <- GROUP
pts_out$panel_a_x <- P[, 1]; pts_out$panel_a_y <- P[, 2]
write_source(pts_out, file.path("nature_figures", paste0(name, "_source_data_points.csv")))
write_source(transform(ph[, c("dim", "birth", "death", "persistence")]), file.path("nature_figures", paste0(name, "_source_data_persistence.csv")))

num <- function(v) true_minus(as.character(signif(v, 3)))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
cnt <- vapply(dims, function(dd) nrow(by_dim[[dd]]), 0)
hidden <- vapply(dims, function(dd) max(0, nrow(by_dim[[dd]]) - SHOW), 0)
loop_txt <- if (nrow(h1) == 0) "No loop (H1 feature) appears. " else paste0(
  "The most persistent loop is born at r = ", num(h1$birth[1]), " and dies at r = ", num(h1$death[1]),
  " (persistence ", num(h1$persistence[1]), ")",
  if (nrow(h1) > 1) paste0(", ", trimws(formatC(h1$persistence[1] / max(h1$persistence[2], 1e-300), digits = 2, format = "fg")),
                           " times the next longest (", num(h1$persistence[2]), ")") else ", the only loop", ". ")
h2 <- ph[ph$dim == 2, ]; h2 <- h2[order(-h2$persistence), ]
void_txt <- if (MAX_DIM < 2) "" else if (nrow(h2) == 0) "No void (H2 feature) appears. " else paste0(
  "The most persistent void is born at r = ", num(h2$birth[1]), " and dies at r = ", num(h2$death[1]),
  " (persistence ", num(h2$persistence[1]), ")",
  if (nrow(h2) > 1) paste0(", ", trimws(formatC(h2$persistence[1] / max(h2$persistence[2], 1e-300), digits = 2, format = "fg")),
                           " times the next longest (", num(h2$persistence[2]), ")") else ", the only void", ". ")
ordn <- function(k) paste0(k, if (k %% 100 %in% 11:13) "th" else c("th", "st", "nd", "rd", rep("th", 6))[k %% 10 + 1])
thin_txt <- if (k > 1) paste0(" (every ", ordn(k), " of the ", n_ok, " complete rows, to keep the computation fast)") else ""
h0f <- ph[ph$dim == 0 & is.finite(ph$death), ]; h0f <- h0f[order(-h0f$death), ]
comp_txt <- if (nrow(h0f) >= 2 && h0f$death[1] > 3 * h0f$death[2]) paste0("The last two groups of ", POINTS_NOUN,
  " join only at r = ", num(h0f$death[1]), ", ", trimws(formatC(h0f$death[1] / h0f$death[2], digits = 2, format = "fg")),
  " times the scale at which any other component disappears (", num(h0f$death[2]), "): the points form separate clusters. ") else ""
rowno_txt <- if (length(rowno)) paste0(" Column", if (length(rowno) > 1) "s " else " ", paste(rowno, collapse = ", "),
  if (length(rowno) > 1) " hold" else " holds", " row numbers and", if (length(rowno) > 1) " were" else " was", " not used.") else ""
legend_txt <- paste0("Fig. | Persistent homology of ", n, " ", POINTS_NOUN, ". ",
  "a, The ", POINTS_NOUN, " used", thin_txt, ", shown ",
  if (length(FEAT) == 2) "in their two features" else paste0("on the first two principal components of the ",
    length(FEAT), " features (", paste(FEAT, collapse = ", "), ")"),
  if (has_grp) paste0(", coloured by ", GROUP) else "", ". ",
  "b, Persistence barcode of the Vietoris\u2013Rips filtration on Euclidean distances between ",
  if (isTRUE(SCALE)) "standardised features (each feature to mean 0 and s.d. 1)" else "the features as given",
  ", computed with Ripser (R package ripserr): each bar is one topological feature, from the distance threshold r at ",
  "which it appears to the one at which it disappears. ",
  cap1(paste(vapply(dims, function(dd) paste0(c("0" = "blue", "1" = "orange", "2" = "purple")[[dd]], ", ", dim_lab[[dd]], " (",
    cnt[[dd]], if (hidden[[dd]] > 0) paste0(", the ", SHOW, " longest drawn") else "", ")"), ""), collapse = "; ")),
  if (any(!is.finite(ph$death))) "; the one component that never dies is drawn to the end of the axis with an arrowhead" else "",
  ". c, The same features as points (birth, death); the height of a point above the diagonal (death minus birth) is its persistence",
  if (any(!is.finite(ph$death))) paste0("; the feature that never dies is drawn on the dashed line marked \u221e") else "", ". ",
  comp_txt, loop_txt, void_txt,
  "Persistence describes the shape of these points; no test of significance is made. ",
  if (n_in > n_ok) paste0(n_in - n_ok, " of ", n_in, " rows were excluded for a missing value (",
    paste(sprintf("%s missing in %d", names(na_f)[na_f > 0], na_f[na_f > 0]), collapse = ", "), "). ") else "No values were missing. ",
  rowno_txt, if (demo) " Data: SIMULATED cells on a cell-cycle loop (three marker genes), not real data." else paste0(" Data: ", basename(DATA_FILE), "."))
legend_txt <- gsub("  +", " ", legend_txt)
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
