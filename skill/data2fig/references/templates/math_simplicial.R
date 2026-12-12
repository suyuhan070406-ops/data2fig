## =========================================================================
##  Nature-standard figure of a simplicial complex: its vertices, edges and filled
##  triangles, with the Euler characteristic and the Betti numbers computed.
##  Paste the WHOLE script into RStudio and press Source. No data file is needed.
##  Demo: a triangulated annulus (a ring): Euler characteristic 0, one piece, one hole.
## =========================================================================
SIMPLICES <- "a-b-g, b-g-h, b-c-h, c-h-i, c-d-i, d-i-j, d-e-j, e-j-k, e-f-k, f-k-l, f-a-l, a-g-l"
                     # the simplices as vertex names joined by "-", separated by commas: a-b-c is a filled
                     # triangle, a-b an edge, a a vertex; every face is added (a-b-c brings a-b, b-c, a-c)
                     # short vertex names (1 to 3 characters, no spaces), up to 60 vertices
LAYOUT  <- NULL      # data frame (vertex, x, y) for the drawing; NULL = demo positions, or a spring layout
COMPLEX_OF <- NULL   # what the complex is, for the legend, e.g. "a triangulated disc"

## =========================================================================
##  5. The figure: a simplicial complex (up to triangles) drawn in the plane, with
##     V, E, F, the Euler characteristic V - E + F and the Betti numbers b0, b1, b2
##     (ranks of the boundary matrices over the integers mod 2). The legend checks
##     that b0 - b1 + b2 equals the Euler characteristic.
##     Demo message: the ring has Euler characteristic 0 and one hole.  (89 x 75 mm)
## =========================================================================
parts <- trimws(unlist(strsplit(paste(SIMPLICES, collapse = ","), ",", fixed = TRUE))); parts <- parts[nzchar(parts)]
if (!length(parts)) stop("D2F-E1001: ", "SIMPLICES is empty; nothing was saved.")
smp <- lapply(strsplit(parts, "-", fixed = TRUE), function(p) sort(unique(trimws(p)), method = "radix"))
if (any(vapply(smp, function(p) any(!nzchar(p)), TRUE))) stop("D2F-E2005: ", "A simplex has an empty vertex name; nothing was saved.")
if (any(lengths(smp) > 3)) stop("D2F-E2005: ", "Only vertices, edges and triangles can be drawn in the plane (a simplex has more than 3 vertices); nothing was saved.")
key <- function(p) paste(p, collapse = "-")
V <- sort(unique(unlist(smp)), method = "radix")
E <- unique(unlist(lapply(smp, function(p) if (length(p) >= 2) lapply(utils::combn(p, 2, simplify = FALSE), key) else NULL)))
Fc <- unique(vapply(Filter(function(p) length(p) == 3, smp), key, ""))
if (is.null(E)) E <- character(); E <- sort(E, method = "radix"); Fc <- sort(Fc, method = "radix")
nV <- length(V); nE <- length(E); nF <- length(Fc)
if (nV > 60) stop("D2F-E4003: ", "At most 60 vertices can be drawn legibly here; nothing was saved.")
long <- V[text_width_mm(V, NATURE$small_pt) > 2 * 2.4 - 0.6]
if (length(long)) stop("D2F-E4003: ", "Vertex names too wide for their circles: ", paste(long, collapse = ", "), "; use shorter names; nothing was saved.")
demo <- is.null(COMPLEX_OF) && identical(SIMPLICES, "a-b-g, b-g-h, b-c-h, c-h-i, c-d-i, d-i-j, d-e-j, e-j-k, e-f-k, f-k-l, f-a-l, a-g-l")
if (is.null(COMPLEX_OF)) COMPLEX_OF <- if (demo) "a triangulated annulus (ring)" else "the complex"

## ---- 5a. Boundary matrices over Z/2 and their ranks --------------------------------------------
rank2 <- function(M) {                                           # Gaussian elimination mod 2
  if (!length(M) || !nrow(M) || !ncol(M)) return(0L); r <- 0L
  for (j in seq_len(ncol(M))) { piv <- which(M[, j] == 1 & seq_len(nrow(M)) > r)
    if (!length(piv)) next; r <- r + 1L; p <- piv[1]; if (p != r) { tmp <- M[r, ]; M[r, ] <- M[p, ]; M[p, ] <- tmp }
    rows <- which(M[, j] == 1); rows <- rows[rows != r]; if (length(rows)) M[rows, ] <- (M[rows, , drop = FALSE] + matrix(M[r, ], length(rows), ncol(M), byrow = TRUE)) %% 2
    if (r == nrow(M)) break }
  r
}
D1 <- matrix(0L, nV, nE); for (k in seq_len(nE)) D1[match(strsplit(E[k], "-")[[1]], V), k] <- 1L
D2 <- matrix(0L, nE, nF); for (k in seq_len(nF)) { p <- strsplit(Fc[k], "-")[[1]]; D2[match(vapply(utils::combn(p, 2, simplify = FALSE), key, ""), E), k] <- 1L }
r1 <- rank2(D1); r2 <- rank2(D2)
b0 <- nV - r1; b1 <- (nE - r1) - r2; b2 <- nF - r2; chi <- nV - nE + nF
stopifnot(b0 - b1 + b2 == chi)

## ---- 5b. Layout and drawing ------------------------------------------------------------------
W <- 89; H <- 75; R <- 2.4
if (!is.null(LAYOUT)) { if (!all(V %in% LAYOUT$vertex)) stop("D2F-E1001: ", "LAYOUT is missing positions for some vertices; nothing was saved.")
  P <- cbind(as.numeric(LAYOUT$x[match(V, LAYOUT$vertex)]), as.numeric(LAYOUT$y[match(V, LAYOUT$vertex)]))
} else if (demo) { a <- (90 - 60 * 0:5) * pi / 180; a2 <- a - 30 * pi / 180
  P <- rbind(cbind(cos(a), sin(a)), 0.45 * cbind(cos(a2), sin(a2)))       # outer a..f, inner g..l
} else {
  if (!requireNamespace("igraph", quietly = TRUE)) install.packages("igraph", repos = cran_repos())
  ge <- do.call(rbind, strsplit(E, "-")); g <- igraph::graph_from_edgelist(if (length(ge)) ge else matrix(character(), 0, 2), directed = FALSE)
  g <- igraph::add_vertices(g, length(setdiff(V, igraph::V(g)$name)), name = setdiff(V, igraph::V(g)$name))
  set.seed(20261207); L <- igraph::layout_with_fr(g, niter = 2000); P <- L[match(V, igraph::V(g)$name), , drop = FALSE]
}
rx <- range(P[, 1]); ry <- range(P[, 2]); s <- min((W - 2 * R - 6) / max(diff(rx), 1e-9), (H - 2 * R - 14) / max(diff(ry), 1e-9))
X <- W / 2 + (P[, 1] - mean(rx)) * s; Y <- 6 + (H - 14) / 2 + (P[, 2] - mean(ry)) * s + 2
fig <- nature_canvas(W, H)
for (f in Fc) { p <- match(strsplit(f, "-")[[1]], V); fig <- fig + annotate("polygon", x = X[p], y = Y[p], fill = tint(nature_pal[["blue"]], 0.7), colour = NA) }
nodes <- data.frame(id = V, x = X, y = Y, label = V)
fig <- fig + draw_graph(nodes, data.frame(from = sub("-.*", "", E), to = sub(".*-", "", E)), r = R, label_pt = NATURE$small_pt)
fig <- fig + mm_text(W / 2, 2.5, paste0("V \u2212 E + F = ", nV, " \u2212 ", nE, " + ", nF, " = ", chi,
                                         "   b0 = ", b0, ", b1 = ", b1, ", b2 = ", b2), pt = NATURE$small_pt)

## ---- 5c. Check, save, source data, legend --------------------------------------------------
name <- "fig_simplicial"
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_source(data.frame(dimension = c(rep(0, nV), rep(1, nE), rep(2, nF)), simplex = c(V, E, Fc)),
             file.path("nature_figures", paste0(name, "_source_data_simplices.csv")))
write_source(data.frame(quantity = c("V", "E", "F", "Euler characteristic", "b0", "b1", "b2"), value = c(nV, nE, nF, chi, b0, b1, b2)),
             file.path("nature_figures", paste0(name, "_source_data_counts.csv")))
nw <- function(k, w, pl = paste0(w, "s")) paste(k, if (k == 1) w else pl)
legend_txt <- paste0("Fig. | ", paste0(toupper(substring(COMPLEX_OF, 1, 1)), substring(COMPLEX_OF, 2)), " as a simplicial complex. ",
  nw(nV, "vertex", "vertices"), " (circles), ", nw(nE, "edge"), " (lines) and ", nw(nF, "triangle"), " (filled); every face of each listed simplex is included. ",
  "Euler characteristic \u03c7 = V \u2212 E + F = ", chi, ". Betti numbers over the integers mod 2, from the ranks of the boundary matrices: ",
  "b0 = ", b0, " (", nw(b0, "connected piece"), "), b1 = ", b1, " (", nw(b1, "independent hole", "independent holes"), " bounded by edges), b2 = ", b2,
  " (", nw(b2, "enclosed cavity", "enclosed cavities"), "); b0 \u2212 b1 + b2 = ", chi, " = \u03c7, as it must. ",
  "The drawing places the vertices in the plane; the counts depend only on which simplices are listed, not on the positions.",
  if (b2 > 0) " An enclosed cavity cannot be drawn flat without overlap, so some filled triangles lie on top of others." else "")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
