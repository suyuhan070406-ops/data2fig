## =========================================================================
##  Nature-standard figure: are two graphs isomorphic?
##  a, graph G; b, graph H as given; c, H redrawn on G's layout through the isomorphism
##  found (it then looks exactly like a). If they are not isomorphic, the legend names the
##  first invariant that differs (vertex or edge count, degree sequence, triangles ...).
##  Paste the WHOLE script into RStudio and press Source. No data file is needed.
##  Demo: the Petersen graph (a pentagon around a pentagram) and the Kneser graph K(5,2)
##  (the 2-element subsets of {1, ..., 5}, joined when disjoint): the same graph.
## =========================================================================
EDGES_G <- "0-1, 1-2, 2-3, 3-4, 4-0, 0-5, 1-6, 2-7, 3-8, 4-9, 5-7, 7-9, 9-6, 6-8, 8-5"
EDGES_H <- "12-34, 12-35, 12-45, 13-24, 13-25, 13-45, 14-23, 14-25, 14-35, 15-23, 15-24, 15-34, 23-45, 24-35, 25-34"
                       # edges as u-v pairs separated by commas; names of up to 3 characters, without "-" or ",";
                       # every vertex must be in an edge (isolated vertices are not supported); up to 20 vertices
LAYOUT_G <- NULL       # data frame (vertex, x, y) for G; NULL = a circle (demo: pentagon and pentagram)
LAYOUT_H <- NULL       # data frame (vertex, x, y) for H; NULL = a circle
GRAPH_G  <- NULL       # names for the legend, e.g. "the Petersen graph"
GRAPH_H  <- NULL

## =========================================================================
##  5. The figure: graph isomorphism (igraph's VF2 search). a, G; b, H as given;
##     c, H redrawn with each vertex at the position of the G vertex it corresponds to.
##     If no isomorphism exists, c is left out and the legend names the first invariant
##     that differs.  Demo message: K(5,2) is the Petersen graph.   (183 x 66 mm)
## =========================================================================
if (!requireNamespace("igraph", quietly = TRUE)) install.packages("igraph", repos = cran_repos())
parse_edges <- function(txt, nm) {
  parts <- trimws(unlist(strsplit(paste(txt, collapse = ","), ",", fixed = TRUE))); parts <- parts[nzchar(parts)]
  if (!length(parts)) stop("D2F-E2005: ", nm, " has no edges; nothing was saved.")
  pr <- strsplit(parts, "-", fixed = TRUE)
  bad <- parts[vapply(pr, function(p) length(p) != 2 || any(!nzchar(trimws(p))), TRUE)]
  if (length(bad)) stop("D2F-E2005: ", nm, ": each edge must be written u-v; not: ", paste(bad, collapse = "; "), "; nothing was saved.")
  e <- data.frame(from = trimws(vapply(pr, `[`, "", 1)), to = trimws(vapply(pr, `[`, "", 2)))
  if (any(e$from == e$to)) stop("D2F-E2005: ", nm, ": loops are not drawn by this template; nothing was saved.")
  if (anyDuplicated(t(apply(e, 1, sort)))) stop("D2F-E2005: ", nm, ": an edge is listed twice; nothing was saved.")
  e
}
eg <- parse_edges(EDGES_G, "EDGES_G"); eh <- parse_edges(EDGES_H, "EDGES_H")
demo <- is.null(GRAPH_G) && is.null(GRAPH_H) && identical(EDGES_G, "0-1, 1-2, 2-3, 3-4, 4-0, 0-5, 1-6, 2-7, 3-8, 4-9, 5-7, 7-9, 9-6, 6-8, 8-5")
if (is.null(GRAPH_G)) GRAPH_G <- if (demo) "the Petersen graph" else "G"
if (is.null(GRAPH_H)) GRAPH_H <- if (demo) "the Kneser graph K(5,2)" else "H"
vg <- unique(c(rbind(eg$from, eg$to))); vh <- unique(c(rbind(eh$from, eh$to)))
if (length(vg) > 20 || length(vh) > 20) stop("D2F-E4003: ", "At most 20 vertices per graph can be drawn legibly here; nothing was saved.")
for (L in list(list(LAYOUT_G, vg, "LAYOUT_G"), list(LAYOUT_H, vh, "LAYOUT_H"))) if (!is.null(L[[1]]) && length(extra <- setdiff(L[[1]]$vertex, L[[2]])))
  stop("D2F-E2005: ", L[[3]], " names vertices with no edge (", paste(extra, collapse = ", "), "); every vertex must be in an edge here, so isolated vertices cannot be compared; nothing was saved.")
long <- c(vg, vh)[text_width_mm(c(vg, vh), NATURE$small_pt) > 2 * 3.2 - 0.8]
if (length(long)) stop("D2F-E4003: ", "Vertex names too wide for their circles: ", paste(unique(long), collapse = ", "), "; use names of up to 3 characters; nothing was saved.")
g <- igraph::graph_from_data_frame(eg, directed = FALSE, vertices = data.frame(name = vg))
h <- igraph::graph_from_data_frame(eh, directed = FALSE, vertices = data.frame(name = vh))

## ---- 5a. Isomorphic? If so, a mapping; if not, the first invariant that differs ---------------
iso <- igraph::vcount(g) == igraph::vcount(h) && igraph::ecount(g) == igraph::ecount(h) && igraph::isomorphic(g, h, method = "vf2")
map <- NULL
if (iso) {
  m <- as.integer(igraph::isomorphisms(g, h, method = "vf2")[[1]])     # m[i]: the H vertex matched to G vertex i
  ok <- function(mm) all(apply(igraph::as_edgelist(g, names = FALSE), 1, function(e) igraph::are_adjacent(h, mm[e[1]], mm[e[2]])))
  if (!ok(m)) { m2 <- order(m); if (ok(m2)) m <- m2 else stop("D2F-E9002: ", "Internal check of the isomorphism failed; nothing was saved.") }
  map <- data.frame(G = vg, H = vh[m])
}
inv <- function(x) list(vertices = igraph::vcount(x), edges = igraph::ecount(x), degrees = unname(sort(igraph::degree(x), decreasing = TRUE)),
  components = igraph::components(x)$no, bipartite = igraph::is_bipartite(x), triangles = sum(igraph::count_triangles(x)) / 3,
  girth = { gi <- suppressWarnings(igraph::girth(x)$girth); if (is.null(gi) || !is.finite(gi) || gi == 0) Inf else gi })
ig <- inv(g); ih <- inv(h)
first_diff <- if (iso) NULL else { d <- names(ig)[!mapply(identical, ig, ih)]; if (length(d)) d[1] else "none" }
fmt_inv <- function(k, v) switch(k, degrees = paste(v, collapse = ", "), bipartite = if (v) "bipartite" else "not bipartite",
                                 girth = if (is.infinite(v)) "none (no cycle)" else v, v)

## ---- 5b. Layouts and drawing on one canvas ------------------------------------------------------
W <- 183; H <- 66; PW <- W / 3; R <- 3.2
lay_of <- function(L, vs, kind) {
  if (!is.null(L)) { if (!all(vs %in% L$vertex)) stop("D2F-E1001: ", "A LAYOUT is missing positions for some vertices; nothing was saved.")
    return(cbind(as.numeric(L$x[match(vs, L$vertex)]), as.numeric(L$y[match(vs, L$vertex)]))) }
  if (kind == "petersen") { a <- (90 - 72 * 0:4) * pi / 180; return(rbind(cbind(cos(a), sin(a)), 0.45 * cbind(cos(a), sin(a)))) }
  a <- (90 - 360 * (seq_along(vs) - 1) / length(vs)) * pi / 180; cbind(cos(a), sin(a))
}
LG <- lay_of(LAYOUT_G, vg, if (demo && is.null(LAYOUT_G)) "petersen" else "circle"); LH <- lay_of(LAYOUT_H, vh, "circle")
to_mm <- function(P, x0) { rx <- range(P[, 1]); ry <- range(P[, 2]); s <- min((PW - 2 * R - 6) / max(diff(rx), 1e-9), (H - 2 * R - 12) / max(diff(ry), 1e-9))
  cbind(x0 + PW / 2 + (P[, 1] - mean(rx)) * s, 4 + R + (H - 12 - 2 * R) / 2 + (P[, 2] - mean(ry)) * s) }
panel <- function(vs, ed, M, x0, fill) {
  nodes <- data.frame(id = vs, x = M[, 1], y = M[, 2], label = vs, fill = fill)
  draw_graph(nodes, data.frame(from = ed$from, to = ed$to), r = R, label_pt = NATURE$small_pt)
}
MG <- to_mm(LG, 0); MH <- to_mm(LH, PW)
fig <- nature_canvas(W, H) + panel(vg, eg, MG, 0, "white") + panel(vh, eh, MH, PW, "white")
tags <- c("a", "b", if (iso) "c")
if (iso) { MC <- MG; MC[, 1] <- MC[, 1] + 2 * PW; MHc <- MC[match(vh, map$H), , drop = FALSE]
  fig <- fig + panel(vh, eh, MHc, 2 * PW, tint(nature_pal[["blue"]], 0.8)) }
for (k in seq_along(tags)) fig <- fig + mm_text((k - 1) * PW + 1, H - 2, tags[k], pt = NATURE$tag_pt, fontface = "bold", hjust = 0, vjust = 1)

## ---- 5c. Check, save, source data, legend --------------------------------------------------
name <- "fig_isomorphism"
nature_check(fig, W, H)
save_nature(fig, name, W, H)
if (iso) write_source(map, file.path("nature_figures", paste0(name, "_source_data_mapping.csv")))
write_source(data.frame(invariant = names(ig), G = vapply(names(ig), function(k) as.character(fmt_inv(k, ig[[k]])), ""),
                        H = vapply(names(ih), function(k) as.character(fmt_inv(k, ih[[k]])), "")),
             file.path("nature_figures", paste0(name, "_source_data_invariants.csv")))
pairs_txt <- if (iso && nrow(map) <= 16) paste0(" The correspondence: ", paste0(map$G, " \u2192 ", map$H, collapse = ", "), ".") else ""
legend_txt <- paste0("Fig. | ", if (iso) paste0(cap1 <- paste0(toupper(substring(GRAPH_H, 1, 1)), substring(GRAPH_H, 2)), if (demo) " is " else " is isomorphic to ", GRAPH_G) else
    paste0(paste0(toupper(substring(GRAPH_G, 1, 1)), substring(GRAPH_G, 2)), " and ", GRAPH_H, " are not isomorphic"), ". ",
  "a, ", paste0(toupper(substring(GRAPH_G, 1, 1)), substring(GRAPH_G, 2)), " (", ig$vertices, " vertices, ", ig$edges, if (ig$edges == 1) " edge" else " edges", "). b, ", paste0(toupper(substring(GRAPH_H, 1, 1)), substring(GRAPH_H, 2)), " (", ih$vertices, " vertices, ", ih$edges, if (ih$edges == 1) " edge" else " edges", "). ",
  if (iso) paste0("c, The same graph H, each vertex moved to the position of the vertex of G it corresponds to under an isomorphism ",
    "found by igraph's VF2 search: every edge of H then lies on an edge of G, so the two drawings coincide.", pairs_txt,
    " Both have degree sequence (", fmt_inv("degrees", ig$degrees), "), ", ig$triangles, if (ig$triangles == 1) " triangle" else " triangles", " and girth ", fmt_inv("girth", ig$girth), ".") else
  if (first_diff != "none") paste0("They differ in ", first_diff, ": ", GRAPH_G, " ", fmt_inv(first_diff, ig[[first_diff]]), ", ",
    GRAPH_H, " ", fmt_inv(first_diff, ih[[first_diff]]), "; isomorphic graphs agree in every invariant, so no isomorphism exists.") else
    "They agree in vertex and edge count, degree sequence, components, bipartiteness, triangles and girth, yet igraph's exhaustive VF2 search finds no isomorphism.")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
