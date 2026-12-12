
## =========================================================================
##  5. The figure: a directed acyclic graph laid out by layers, with one
##     topological order (Kahn's algorithm)          (89 mm wide; height from the layout)
##     Edit `arcs` to redraw for another set of dependencies (short names: they are
##     drawn inside the circles, which grow to fit the longest). The node names are
##     chosen so that the alphabet is not itself a topological order: the numbers
##     under the nodes then carry information, and the alphabetical tie-break shows
##     (G is ready from the start but waits until A, C, E and B are done).
## =========================================================================
arcs <- data.frame(from = c("A", "A", "G", "C", "C", "D", "E", "E", "F", "B"),
                   to   = c("C", "D", "D", "E", "F", "F", "B", "H", "H", "H"))

## ---- check the arcs ------------------------------------------------------------
if (!nrow(arcs) || anyNA(arcs$from) || anyNA(arcs$to) || any(arcs$from == "" | arcs$to == ""))
  stop("D2F-E2005: ", "Every arc needs a `from` and a `to` node.")
if (any(arcs$from == arcs$to)) stop("D2F-E2005: ", "A node cannot depend on itself (self-loop): ",
                                    paste(unique(arcs$from[arcs$from == arcs$to]), collapse = ", "))
if (anyDuplicated(arcs[, c("from", "to")])) stop("D2F-E2005: ", "Each arc may be listed only once.")
ids <- sort(unique(c(arcs$from, arcs$to)))

## ---- Kahn's algorithm with longest-path layers -----------------------------------
indeg <- setNames(sapply(ids, function(v) sum(arcs$to == v)), ids)
layer <- setNames(rep(0L, length(ids)), ids); order_out <- character()
ready <- sort(ids[indeg == 0])
while (length(ready)) {
  u <- ready[1]; ready <- ready[-1]; order_out <- c(order_out, u)
  for (v in arcs$to[arcs$from == u]) {
    layer[v] <- max(layer[v], layer[u] + 1L)
    indeg[v] <- indeg[v] - 1L
    if (indeg[v] == 0) ready <- sort(c(ready, v))
  }
}
if (length(order_out) < length(ids))
  stop("D2F-E2005: ", "The graph has a cycle, so no topological order exists. These nodes lie on a cycle ",
       "or depend on one: ", paste(setdiff(ids, order_out), collapse = ", "), ".")
message("Graph: ", length(ids), " nodes, ", nrow(arcs), " arcs, ", max(layer) + 1, " layers.")

## ---- layout from the canvas width and the number of rows per layer --------------
W <- 89; MARGIN <- 2                                     # mm
R <- max(3.4, max(text_width_mm(ids, NATURE$text_pt)) / 2 + 0.8)   # circles fit the widest name
GAP <- max(12, 2 * R + 5.2)                              # row spacing leaves room for the numbers
MX <- R + 2.6                                            # side margin to the node centres
nl <- max(layer) + 1
nodes <- data.frame(id = ids, layer = layer[ids])
nodes <- nodes[order(nodes$layer, match(nodes$id, order_out)), ]
nodes$x <- MX + nodes$layer * (W - 2 * MX) / max(1, nl - 1)
nodes$y <- unlist(lapply(split(nodes, nodes$layer), function(d) {
  k <- nrow(d); (rev(seq_len(k)) - (k + 1) / 2) * GAP     # rows centred on y = 0
}))
skip <- layer[arcs$to] - layer[arcs$from] > 1           # arcs that skip a layer bow around
arcs$bend <- ifelse(skip, ifelse(nodes$y[match(arcs$from, nodes$id)] >=
                                 nodes$y[match(arcs$to, nodes$id)], 0.18, -0.18), 0)
num_drop <- R + 1.6                                      # number below each node centre
curve_y <- unlist(lapply(which(skip), function(i) {
  a <- nodes[match(arcs$from[i], nodes$id), ]; b <- nodes[match(arcs$to[i], nodes$id), ]
  curve_df(a$x, a$y, b$x, b$y, bend = arcs$bend[i])$y
}))
y_top <- max(nodes$y + R, curve_y)
y_bot <- min(nodes$y - num_drop - 1.2, curve_y)          # 1.2 mm ~ half the 5.5 pt digit height
H <- ceiling(y_top - y_bot + 2 * MARGIN)
nodes$y <- nodes$y - y_bot + (H - (y_top - y_bot)) / 2   # centre the drawing vertically
nodes$label <- nodes$id
pos_in_order <- match(nodes$id, order_out)
fig_dag <- nature_canvas(W, H) +
  draw_graph(nodes, transform(arcs, highlight = FALSE), r = R, directed = TRUE) +
  mm_text(nodes$x, nodes$y - num_drop, pos_in_order, pt = 5.5)

nature_check(fig_dag, W, H)
save_nature(fig_dag, "fig_topological_order", W, H)
write_source(data.frame(node = nodes$id, layer = nodes$layer, position_in_order = pos_in_order,
                        x_mm = nodes$x, y_mm = nodes$y),
             file.path("nature_figures", "fig_topological_order_source_data.csv"))
write_source(data.frame(from = arcs$from, to = arcs$to, skips_a_layer = skip),
             file.path("nature_figures", "fig_topological_order_source_data_arcs.csv"))

## ---- legend, built from the computed order ------------------------------------------
write_text(paste0("Fig. | A topological order of a directed acyclic graph (", length(ids), " tasks, ",
  nrow(arcs), " dependencies). Arrows point from a task to the tasks that depend on it; columns are ",
  "layers (the length of the longest chain of prerequisites, from 0 at the left to ", nl - 1, ")",
  if (any(skip)) "; curved arrows skip a layer and bow around the nodes in between" else "",
  ". The number under each node is its position in the topological order found by ",
  "Kahn's algorithm, which repeatedly takes a task whose prerequisites are all done, choosing ",
  "alphabetically among the ready tasks: ", paste(order_out, collapse = ", "), "."),
  file.path("nature_figures", "fig_topological_order_legend.txt"))
if (interactive()) print(fig_dag)
