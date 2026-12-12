## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Topological data analysis: the Mapper graph of a point cloud (cells, patients ...).
##  a, the points on their first two principal components; b, the Mapper graph: each node is
##  a cluster of similar points, edges join clusters that share points, so branches, loops
##  and separate groups in the data show as branches, loops and pieces of the graph.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (SIMULATED: 600 cells differentiating
                     # from one stem state into two lineages, five marker genes; not real data)
## Your CSV: one row per point, two or more numeric feature columns and, optionally, a column
## to colour by. Rows missing a feature (or the colour column) are excluded and counted.
FEATURES   <- NULL   # numeric columns used as coordinates; NULL = every numeric column except COLOUR_BY
COLOUR_BY  <- NULL   # numeric column whose mean colours each node, e.g. "pseudotime"; NULL = the lens
LENS       <- "eccentricity"  # the filter that slices the data: "eccentricity" (mean distance to all other points:
                     # high at the tips of branches, low at the centre), "pc1" (first principal component), or a
                     # numeric column, e.g. "pseudotime"
INTERVALS  <- 10     # number of overlapping intervals the lens is cut into
OVERLAP    <- 0.3    # overlap between neighbouring intervals (0.1 to 0.6)
SCALE      <- TRUE   # TRUE: standardise each feature before distances; FALSE: use the values as they are
MAX_POINTS <- 1000   # with more complete rows, every k-th row is used
## Wording (NULL = the demo wording, or neutral words)
POINTS_NOUN <- NULL  # what one row is, plural, e.g. "cells"
COLOUR_NAME <- NULL  # the colour variable's name in the key and legend, e.g. "Pseudotime"

## =========================================================================
##  5. The figure: Mapper (Singh, Memoli and Carlsson, 2007). The lens (first principal
##     component or a column) is cut into INTERVALS overlapping intervals; the points in
##     each interval are clustered by single linkage, cut at the first gap in the merge
##     heights; each cluster is a node, and nodes that share points are joined.
##     a, the points used on their first two principal components; b, the Mapper graph,
##     node area = number of points, colour = mean of COLOUR_BY.
##     Demo message: the cells form one stem that splits into two lineages.  (183 x 80 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("igraph", "patchwork")) if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)
if (!is.numeric(INTERVALS) || INTERVALS < 3 || INTERVALS > 40) stop("D2F-E1001: ", "INTERVALS must be a number from 3 to 40; nothing was saved.")
if (!is.numeric(OVERLAP) || OVERLAP < 0.1 || OVERLAP > 0.6) stop("D2F-E1001: ", "OVERLAP must be a number from 0.1 to 0.6; nothing was saved.")
if (!is.numeric(MAX_POINTS) || MAX_POINTS < 30 || MAX_POINTS > 3000) stop("D2F-E1001: ", "MAX_POINTS must be a number from 30 to 3000; nothing was saved.")
demo <- is.null(DATA_FILE)
if (demo) {                                     # simulated: a stem that branches into two lineages
  set.seed(20261207); n1 <- 200; n2 <- 200; n3 <- 200
  t1 <- runif(n1, 0, 1); t2 <- runif(n2, 0, 1); t3 <- runif(n3, 0, 1)
  stem <- cbind(t1, 0, 0, 0.5 * t1, 0); a1 <- cbind(1 + t2, t2, 0, 0.5 + 0.2 * t2, 0); a2 <- cbind(1 + t3, -t3 * 0.2, t3, 0.5, 0.3 * t3)
  X0 <- rbind(stem, a1, a2) + matrix(rnorm(600 * 5, 0, 0.06), 600)
  input <- data.frame(cell = sprintf("c%03d", 1:600), X0, pseudotime = c(t1, 1 + t2, 1 + t3),
                      lineage = rep(c("stem", "lineage 1", "lineage 2"), each = 200))
  names(input)[2:6] <- c("SOX2", "GATA1", "SPI1", "MKI67", "CD34")
  FEATURES <- c("SOX2", "GATA1", "SPI1", "MKI67", "CD34"); COLOUR_BY <- "pseudotime"
  message("Using the built-in demo data: SIMULATED cells on a branching trajectory (not real data)")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(POINTS_NOUN)) POINTS_NOUN <- if (demo) "cells" else "points"
lens_kind <- if (tolower(LENS) %in% c("pc1", "eccentricity")) tolower(LENS) else "column"
lens_col <- if (lens_kind == "column") LENS else NULL
col_col <- COLOUR_BY
if (is.null(COLOUR_NAME)) COLOUR_NAME <- if (!is.null(col_col)) col_col else if (lens_kind == "column") lens_col else
  if (lens_kind == "pc1") "PC1" else "Eccentricity"
COLOUR_NAME <- paste0(toupper(substring(COLOUR_NAME, 1, 1)), substring(COLOUR_NAME, 2))
pick <- function(types) {
  f <- if (is.null(FEATURES)) setdiff(names(types)[types], c(col_col, lens_col)) else FEATURES
  need <- unique(c(f, col_col, lens_col)); miss <- setdiff(need, names(types))
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(names(types), collapse = ", "), "; nothing was saved.")
  if (length(f) < 2) stop("D2F-E3001: ", "At least two numeric feature columns are needed; set FEATURES; nothing was saved.")
  if (!all(types[need])) stop("D2F-E2001: ", "These columns must be numeric: ", paste(need[!types[need]], collapse = ", "), "; nothing was saved.")
  f
}
fs <- paste0("f", seq_len(64))

## ---- 5a. Read, drop incomplete rows, standardise, thin (the only part that differs by MODE) --
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, "CREATE TABLE pts AS SELECT * FROM raw_data")               # keeps the file's row order (rowid)
  ty <- DBI::dbGetQuery(con, "SELECT * FROM pts LIMIT 0")
  FEAT <- pick(vapply(ty, is.numeric, TRUE)); fs <- fs[seq_along(FEAT)]
  extra <- unique(c(col_col, lens_col)); all_c <- unique(c(FEAT, extra))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM pts")$n
  na_f <- unlist(DBI::dbGetQuery(con, paste0("SELECT ", paste(sprintf("COUNT(*) - COUNT(%s)", qi(all_c)), collapse = ", "), " FROM pts")))
  cond <- paste(sprintf("%s IS NOT NULL", qi(all_c)), collapse = " AND ")
  n_ok <- DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM pts WHERE %s", cond))$n
  k <- max(1, ceiling(n_ok / MAX_POINTS))
  z <- if (isTRUE(SCALE)) sprintf("(CAST(%1$s AS DOUBLE) - AVG(CAST(%1$s AS DOUBLE)) OVER ()) / STDDEV_SAMP(CAST(%1$s AS DOUBLE)) OVER () AS %2$s",
                                   qi(FEAT), fs) else sprintf("CAST(%s AS DOUBLE) AS %s", qi(FEAT), fs)
  ex <- if (length(extra)) paste0(", ", paste(sprintf("CAST(%s AS DOUBLE) AS %s", qi(extra), paste0("x", seq_along(extra))), collapse = ", ")) else ""
  d <- DBI::dbGetQuery(con, sprintf("
    WITH ok AS (SELECT rowid AS rid, %s%s FROM pts WHERE %s),
         num AS (SELECT *, ROW_NUMBER() OVER (ORDER BY rid) AS rn FROM ok)
    SELECT * EXCLUDE (rn) FROM num WHERE (rn - 1) %% %d = 0 ORDER BY rid",
    paste(z, collapse = ", "), ex, cond, k))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE)
  FEAT <- pick(vapply(raw, is.numeric, TRUE)); fs <- fs[seq_along(FEAT)]
  extra <- unique(c(col_col, lens_col)); all_c <- unique(c(FEAT, extra))
  n_in <- nrow(raw); na_f <- vapply(all_c, function(cn) sum(is.na(raw[[cn]])), 0)
  ok <- Reduce(`&`, lapply(all_c, function(cn) !is.na(raw[[cn]])))
  n_ok <- sum(ok); k <- max(1, ceiling(n_ok / MAX_POINTS))
  d <- data.frame(rid = which(ok) - 1)
  for (i in seq_along(FEAT)) { v <- as.numeric(raw[[FEAT[i]]][ok]); d[[fs[i]]] <- if (isTRUE(SCALE)) (v - mean(v)) / sd(v) else v }
  for (i in seq_along(extra)) d[[paste0("x", i)]] <- as.numeric(raw[[extra[i]]][ok])
  d <- d[(seq_len(nrow(d)) - 1) %% k == 0, ]
}
rownames(d) <- NULL
for (f in c(fs, if (length(extra)) paste0("x", seq_along(extra)))) d[[f]] <- signif(d[[f]], 10)      # SQL and R sum in different orders
na_f <- setNames(as.numeric(na_f), all_c)
message(sprintf("[%s mode] rows read: %d; missing %s; %d rows excluded; %d used", toupper(MODE), n_in,
                paste(sprintf("%s in %d", names(na_f), na_f), collapse = ", "), n_in - n_ok, nrow(d)))
if (nrow(d) < 20) stop("D2F-E3001: ", "Only ", nrow(d), " complete rows: Mapper needs at least 20 points; nothing was saved.")
if (isTRUE(SCALE) && any(!is.finite(as.matrix(d[, fs])))) stop("D2F-E1001: ", "A feature has the same value in every row; drop it from FEATURES; nothing was saved.")
X <- as.matrix(d[, fs]); n <- nrow(X)
pc <- stats::prcomp(X); P <- pc$x[, 1:2]
for (j in 1:2) if (pc$rotation[which.max(abs(pc$rotation[, j])), j] < 0) P[, j] <- -P[, j]   # fixed sign
P <- signif(P, 10); pc_var <- 100 * pc$sdev[1:2]^2 / sum(pc$sdev^2)
DX <- as.matrix(stats::dist(X))
lens <- switch(lens_kind, pc1 = P[, 1], eccentricity = signif(rowMeans(DX), 10), column = d[[paste0("x", match(lens_col, extra))]])
colv <- if (!is.null(col_col)) d[[paste0("x", match(col_col, extra))]] else lens
if (diff(range(lens)) == 0) stop("D2F-E1001: ", "The lens has the same value for every point; choose another LENS; nothing was saved.")
flat_lens <- diff(range(lens)) < 0.25 * stats::median(abs(lens))   # e.g. eccentricity on an evenly sampled circle
if (flat_lens) message("Note: the lens varies little across the points, so its slices cut noise; try LENS = \"pc1\" or a column.")

## ---- 5b. Mapper -----------------------------------------------------------------------------
a <- min(lens); b <- max(lens); len <- (b - a) / (INTERVALS - (INTERVALS - 1) * OVERLAP)
lo <- a + (seq_len(INTERVALS) - 1) * len * (1 - OVERLAP); hi <- lo + len; hi[INTERVALS] <- b
# one linkage distance for all intervals: twice the median distance from a point to its 5th nearest neighbour
eps <- 2 * stats::median(apply(DX, 1, function(r) sort(r)[min(6, length(r))]))
min_node <- max(5, ceiling(0.01 * n))                            # smaller clusters are noise (sparse tails, outliers)
nodes <- list(); node_int <- integer(0); noise <- integer(0)
for (i in seq_len(INTERVALS)) {
  idx <- which(lens >= lo[i] - 1e-12 * (b - a) & lens <= hi[i] + 1e-12 * (b - a)); if (!length(idx)) next
  cl <- if (length(idx) < 2) 1L else stats::cutree(stats::hclust(stats::as.dist(DX[idx, idx]), method = "single"), h = eps)
  for (c1 in sort(unique(cl))) {
    if (sum(cl == c1) < min_node) { noise <- union(noise, idx[cl == c1]); next }   # too few points: noise, not a node
    nodes[[length(nodes) + 1]] <- idx[cl == c1]; node_int <- c(node_int, i) }
}
nn <- length(nodes)
if (nn < 2) stop("D2F-E3001: ", "Mapper found fewer than two clusters; try more INTERVALS or another LENS; nothing was saved.")
noise <- setdiff(noise, unlist(nodes))                            # points in a node of a neighbouring interval are not noise
E <- NULL
for (u in seq_len(nn - 1)) for (v in (u + 1):nn) if (abs(node_int[u] - node_int[v]) == 1 && length(intersect(nodes[[u]], nodes[[v]])))
  E <- rbind(E, c(u, v, length(intersect(nodes[[u]], nodes[[v]]))))
gm <- igraph::make_empty_graph(nn, directed = FALSE)
if (!is.null(E)) gm <- igraph::add_edges(gm, as.vector(t(E[, 1:2])))
cm <- igraph::components(gm)
cyc <- igraph::ecount(gm) - nn + cm$no                            # independent loops (cycle rank)
# main structure: pieces holding at least 5 % of the points, and arms (from a tip to a branch point) of 3 or more nodes
dg <- igraph::degree(gm); piece_pts <- vapply(seq_len(cm$no), function(c1) length(unique(unlist(nodes[cm$membership == c1]))), 0)
main_piece <- piece_pts >= 0.05 * n
arm_len <- vapply(which(dg == 1), function(v) { len <- 1; prev <- v; cur <- as.integer(igraph::neighbors(gm, v))
  while (length(cur) == 1 && dg[cur] == 2) { nx <- setdiff(as.integer(igraph::neighbors(gm, cur)), prev); prev <- cur; cur <- nx; len <- len + 1 }
  if (length(cur) == 1 && dg[cur] >= 3) len else NA_real_ }, 0)    # NA: a chain with no branch point
arm_main <- sum(arm_len >= 3 & main_piece[cm$membership[which(dg == 1)]], na.rm = TRUE)
chains <- sum(vapply(which(main_piece), function(c1) { vv <- which(cm$membership == c1); sum(dg[vv] >= 3) == 0 && any(dg[vv] == 1) }, TRUE))
loops_main <- sum(vapply(which(main_piece), function(c1) { vv <- which(cm$membership == c1)
  igraph::ecount(igraph::induced_subgraph(gm, vv)) - length(vv) + 1 }, 0))
ends <- sum(igraph::degree(gm) == 1)                              # nodes with one neighbour: the tips of branches
branch_nodes <- sum(igraph::degree(gm) >= 3)
set.seed(20261207); Lm <- igraph::layout_with_fr(gm, niter = 2000)
mn <- data.frame(node = seq_len(nn), interval = node_int, size = lengths(nodes),
                 mean_colour = vapply(nodes, function(ix) mean(colv[ix]), 0), x = Lm[, 1], y = Lm[, 2])

## ---- 5c. Draw ---------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; H <- if (doc) 150 else 80
cr <- range(colv); ck <- pretty(cr, 4); ck <- ck[ck >= cr[1] & ck <= cr[2]]
ax <- nice_axis(P[, 1], n = 4); ay <- nice_axis(P[, 2], n = 4)
pa_df <- data.frame(x = P[, 1], y = P[, 2], c = colv)
key_title <- COLOUR_NAME
p_a <- ggplot(pa_df, aes(x, y, colour = c)) + geom_point(size = 0.5, shape = 16) +
  scale_colour_viridis_c(direction = -1, end = 0.85, limits = cr, breaks = ck, name = key_title) +
  scale_x_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0), labels = label_minus()) +
  scale_y_continuous(breaks = ay$breaks, limits = ay$limits, expand = c(0, 0), labels = label_minus()) +
  coord_equal(clip = "off") +
  labs(x = sprintf("PC1 (%.0f%% of variance)", pc_var[1]), y = sprintf("PC2 (%.0f%% of variance)", pc_var[2])) +
  theme_nature() + theme(legend.position = "top", legend.title.position = "top", legend.key.width = grid::unit(8, "mm"),
                         legend.key.height = grid::unit(2, "mm"),
                         legend.margin = margin(0, 0, 0, 0), plot.margin = margin(1, 3, 1, 1, "mm"))
me <- if (!is.null(E)) data.frame(x = mn$x[E[, 1]], y = mn$y[E[, 1]], xend = mn$x[E[, 2]], yend = mn$y[E[, 2]]) else NULL
p_b <- ggplot() +
  (if (!is.null(me)) geom_segment(data = me, aes(x = x, y = y, xend = xend, yend = yend), colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5))) +
  geom_point(data = mn[order(-mn$size), ], aes(x, y, size = size, fill = mean_colour), shape = 21, colour = nature_pal[["ink"]],
             stroke = pt_stroke(0.25)) +
  scale_fill_viridis_c(direction = -1, end = 0.85, limits = cr, breaks = ck, guide = "none") +
  scale_size_area(max_size = 3.2, name = paste0("Node size (", POINTS_NOUN, ")"), breaks = function(l) { b <- pretty(l, 3); b[b > 0] }) +
  coord_cartesian(clip = "off") +                                 # layout coordinates have no unit: fill the panel
  theme_void(base_size = NATURE$text_pt, base_family = FONT) +
  theme(legend.position = "bottom", legend.text = element_text(size = NATURE$small_pt), legend.title = element_text(size = NATURE$small_pt),
        legend.key.size = grid::unit(3, "mm"), legend.margin = margin(0, 0, 0, 0), plot.margin = margin(2, 2, 1, 2, "mm"))
fig <- (if (doc) p_a / p_b + plot_layout(heights = c(1, 1.2)) else p_a + p_b + plot_layout(widths = c(1, 1.4))) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_mapper_", MODE)
nature_check(list(p_a, p_b), W, H)
save_nature(fig, name, W, H)
pts_out <- data.frame(row = d$rid, pc1 = P[, 1], pc2 = P[, 2], lens = lens, colour = colv)
pts_out$nodes <- vapply(seq_len(n), function(i) paste(which(vapply(nodes, function(ix) i %in% ix, TRUE)), collapse = ";"), "")
write_source(pts_out, file.path("nature_figures", paste0(name, "_source_data_points.csv")))
write_source(mn, file.path("nature_figures", paste0(name, "_source_data_nodes.csv")))
if (!is.null(E)) write_source(data.frame(from = E[, 1], to = E[, 2], shared_points = E[, 3]),
                              file.path("nature_figures", paste0(name, "_source_data_edges.csv")))
num <- function(v) true_minus(as.character(signif(v, 3)))
nw <- function(k, w, pl = paste0(w, "s")) paste(k, if (k == 1) w else pl)
shape_txt <- paste0("The graph has ", nw(nn, "node"), " and ", nw(igraph::ecount(gm), "edge"), " in ", nw(cm$no, "connected piece"), ". ",
  "Its main structure, ignoring spurs shorter than 3 nodes and pieces with fewer than 5% of the ", POINTS_NOUN, ": ",
  nw(sum(main_piece), "piece"), if (arm_main) paste0(", ", nw(arm_main, "arm"), " (from a tip to a branch point, 3 or more nodes long)") else "",
  if (chains) paste0(", ", nw(chains, "unbranched chain")) else "", ", ", nw(loops_main, "independent loop"), ". ",
  if (flat_lens) "The lens varies little across the points, so the slices may cut noise rather than shape; another lens may be more telling. " else "")
legend_txt <- paste0("Fig. | Mapper graph of ", n, " ", POINTS_NOUN, ". ",
  "a, The ", POINTS_NOUN, if (k > 1) paste0(" used (every ", k, "th of the ", n_ok, " complete rows)") else "",
  " on the first two principal components of the ", length(FEAT), " features (", paste(FEAT, collapse = ", "), "; ",
  if (isTRUE(SCALE)) "each standardised to mean 0 and s.d. 1" else "as given", "), coloured by ", tolower(COLOUR_NAME), ". ",
  "b, The Mapper graph (Singh, M\u00e9moli and Carlsson, 2007): the lens (", switch(lens_kind, pc1 = "the first principal component",
    eccentricity = "eccentricity, each point's mean distance to all others", column = lens_col),
  ") was cut into ", INTERVALS, " intervals overlapping by ", round(100 * OVERLAP), "%; the ", POINTS_NOUN, " in each interval were ",
  "clustered by single linkage on Euclidean distance, cut at ", num(eps), " (twice the median distance to the 5th nearest neighbour)",
  if (length(noise)) paste0("; clusters of fewer than ", min_node, " ", POINTS_NOUN, " were left out as noise (", nw(length(noise), sub("s$", "", POINTS_NOUN), POINTS_NOUN), ")") else "",
  "; ",
  "each cluster is a node (area proportional to the number of ", POINTS_NOUN, ", colour the mean ", tolower(COLOUR_NAME),
  "), and clusters that share ", POINTS_NOUN, " are joined. ", shape_txt,
  "The graph depends on the lens, the intervals, the overlap and the clustering rule; it summarises the shape of the data and is not ",
  "a statistical test. ",
  if (n_in > n_ok) paste0(n_in - n_ok, " of ", n_in, " rows were excluded for a missing value (",
    paste(sprintf("%s missing in %d", names(na_f)[na_f > 0], na_f[na_f > 0]), collapse = ", "), "). ") else "No values were missing. ",
  if (demo) "Data: SIMULATED cells on a branching differentiation trajectory (five marker genes), not real data." else
    paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
