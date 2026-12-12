
## =========================================================================
##  5. The figure: three algorithms on one weighted graph   (183 x 50 mm canvas)
##     a, minimum spanning tree (Kruskal); b, shortest-path tree from SOURCE
##     (Dijkstra) with distances; c, breadth-first search layers from SOURCE.
##     The weights are chosen so that the spanning tree and the shortest-path
##     tree differ (B-C, weight 2), which is the point of putting them side by side.
##     Edit `nodes` and `edges` to redraw for another graph: `ux`, `uy` are a layout
##     in any units (rescaled to fill and centre each panel), weights must be > 0.
## =========================================================================
nodes <- data.frame(id = LETTERS[1:7],
                    ux = c(0.04, 0.30, 0.34, 0.56, 0.78, 0.82, 0.98),   # layout (any units)
                    uy = c(0.55, 0.96, 0.10, 0.56, 0.96, 0.10, 0.55))
edges <- data.frame(from = c("A", "A", "B", "B", "C", "B", "D", "D", "C", "E", "F", "D"),
                    to   = c("B", "C", "C", "D", "D", "E", "E", "F", "F", "G", "G", "G"),
                    weight = c(4, 3, 2, 6, 2, 7, 3, 4, 8, 5, 6, 9))
SOURCE <- "A"

## ---- check the graph before running anything -------------------------------------
if (anyDuplicated(nodes$id))
  stop("D2F-E2005: ", "Node ids must be unique: ", paste(unique(nodes$id[duplicated(nodes$id)]), collapse = ", "))
bad <- setdiff(c(edges$from, edges$to), nodes$id)
if (length(bad)) stop("D2F-E2005: ", "Edges refer to nodes that are not in `nodes`: ", paste(unique(bad), collapse = ", "))
if (any(edges$from == edges$to)) stop("D2F-E2005: ", "Self-loops are not allowed in this figure.")
if (anyDuplicated(t(apply(edges[, c("from", "to")], 1, sort))))
  stop("D2F-E3001: ", "Each pair of nodes may be joined by at most one edge.")
if (!is.numeric(edges$weight) || anyNA(edges$weight) || any(edges$weight <= 0))
  stop("D2F-E2005: ", "Every edge needs a positive numeric weight (Dijkstra's algorithm needs weights > 0).")
if (!SOURCE %in% nodes$id) stop("D2F-E1001: ", "SOURCE (", SOURCE, ") is not one of the nodes.")

## ---- algorithms (base R) -----------------------------------------------------
kruskal <- function(nodes, edges) {
  parent <- setNames(nodes$id, nodes$id)
  find <- function(v) { while (parent[[v]] != v) v <- parent[[v]]; v }
  keep <- logical(nrow(edges))
  for (k in order(edges$weight, edges$from, edges$to)) {
    a <- find(edges$from[k]); b <- find(edges$to[k])
    if (a != b) { parent[[a]] <- b; keep[k] <- TRUE }
  }
  keep
}
dijkstra <- function(nodes, edges, s) {
  dist <- setNames(rep(Inf, nrow(nodes)), nodes$id); prev <- setNames(rep(NA_character_, nrow(nodes)), nodes$id)
  dist[s] <- 0; todo <- nodes$id
  while (length(todo)) {
    u <- todo[which.min(dist[todo])]; todo <- setdiff(todo, u)
    nb <- edges[edges$from == u | edges$to == u, ]
    for (k in seq_len(nrow(nb))) {
      v <- if (nb$from[k] == u) nb$to[k] else nb$from[k]
      if (dist[u] + nb$weight[k] < dist[v]) { dist[v] <- dist[u] + nb$weight[k]; prev[v] <- u }
    }
  }
  list(dist = dist, prev = prev)
}
bfs <- function(nodes, edges, s) {                     # neighbours visited alphabetically
  level <- setNames(rep(NA_integer_, nrow(nodes)), nodes$id)
  parent <- setNames(rep(NA_character_, nrow(nodes)), nodes$id)
  level[s] <- 0L; queue <- s
  while (length(queue)) {
    u <- queue[1]; queue <- queue[-1]
    nb <- sort(c(edges$to[edges$from == u], edges$from[edges$to == u]))
    for (v in nb) if (is.na(level[v])) { level[v] <- level[u] + 1L; parent[v] <- u; queue <- c(queue, v) }
  }
  list(level = level, parent = parent)
}
in_tree <- function(edges, parent) mapply(function(f, t)
  isTRUE(parent[t] == f) || isTRUE(parent[f] == t), edges$from, edges$to)

mst <- kruskal(nodes, edges)
sp <- dijkstra(nodes, edges, SOURCE)
bf <- bfs(nodes, edges, SOURCE)
if (anyNA(bf$level)) stop("D2F-E1001: ", "The graph is not connected: no path from ", SOURCE, " to ",
                          paste(names(bf$level)[is.na(bf$level)], collapse = ", "), ".")
spt <- in_tree(edges, sp$prev); bft <- in_tree(edges, bf$parent)
bfs_ties <- sum(sapply(setdiff(nodes$id, SOURCE), function(v) {   # nodes with two parents a level up
  nb <- c(edges$to[edges$from == v], edges$from[edges$to == v])
  sum(bf$level[nb] == bf$level[v] - 1L) > 1 }))
message("Graph: ", nrow(nodes), " nodes, ", nrow(edges), " edges; source ", SOURCE, ".")

## ---- draw three panels on one canvas (positions from the canvas size) -------------
W <- 183; H <- 50; PW <- W / 3; R <- 3.4
MX <- 6; MY <- R + 2                                   # side and top/bottom margins (mm)
unit01 <- function(u) if (diff(range(u)) > 0) (u - min(u)) / diff(range(u)) else u * 0 + 0.5
place <- function(k) {                                 # node positions inside panel k, centred
  data.frame(id = nodes$id, x = (k - 1) * PW + MX + unit01(nodes$ux) * (PW - 2 * MX),
             y = MY + unit01(nodes$uy) * (H - 2 * MY))
}
inner <- function(p, lab) {                            # node letter with a second line inside
  list(mm_text(p$x, p$y + 0.9, p$id), mm_text(p$x, p$y - 1.5, lab, pt = 5.5))
}
pa <- place(1); pb <- place(2); pc <- place(3)
fig_graph <- nature_canvas(W, H) +
  draw_graph(transform(pa, label = id), transform(edges, highlight = mst), r = R) +
  draw_graph(transform(pb, label = ""), transform(edges, highlight = spt), r = R) +
  inner(pb, sp$dist[pb$id]) +
  draw_graph(transform(pc, label = ""), data.frame(from = edges$from, to = edges$to,
             highlight = bft), r = R) +
  inner(pc, bf$level[pc$id]) +
  mm_text((0:2) * PW + 0.5, H - 0.5, c("a", "b", "c"), pt = NATURE$tag_pt, fontface = "bold",
          hjust = 0, vjust = 1)

nature_check(fig_graph, W, H)
save_nature(fig_graph, "fig_graph_algorithms", W, H)
write_source(data.frame(edges, in_mst = mst, in_shortest_path_tree = spt, in_bfs_tree = bft),
             file.path("nature_figures", "fig_graph_algorithms_source_data.csv"))
write_source(data.frame(node = nodes$id, x_in_panel_mm = pa$x, y_mm = pa$y,
                        shortest_distance = unname(sp$dist[nodes$id]),
                        shortest_path_parent = unname(sp$prev[nodes$id]),
                        bfs_level = unname(bf$level[nodes$id]),
                        bfs_parent = unname(bf$parent[nodes$id])),
             file.path("nature_figures", "fig_graph_algorithms_source_data_nodes.csv"))

## ---- legend, built from the computed trees ------------------------------------------
ename <- function(i) paste0(edges$from[i], "\u2013", edges$to[i], " (weight ", edges$weight[i], ")")
only_mst <- which(mst & !spt); only_spt <- which(spt & !mst)
differ <- if (length(only_mst)) paste0(
  " The two trees differ: the spanning tree uses ", paste(ename(only_mst), collapse = " and "),
  ", which keeps the total weight low, whereas the shortest-path tree uses ",
  paste(ename(only_spt), collapse = " and "), ", which gives shorter routes from ", SOURCE, ".") else
  " For this graph the two trees coincide."
write_text(paste0("Fig. | Three classic algorithms on one weighted graph. Grey lines, edges ",
  "(numbers beside them, weights); blue lines, the edges each algorithm selects. a, Minimum spanning ",
  "tree found by Kruskal's algorithm (total weight ", sum(edges$weight[mst]), "). b, Shortest-path ",
  "tree from ", SOURCE, " found by Dijkstra's algorithm (total weight ", sum(edges$weight[spt]),
  "); the number under each letter is the shortest distance from ", SOURCE, ".", differ,
  " c, Breadth-first search from ", SOURCE, ", ignoring weights; the number under each letter is the ",
  "number of edges from ", SOURCE, ". Neighbours are visited in alphabetical order",
  if (bfs_ties) ", so a node reachable from two nodes one level up joins the tree through the earlier one" else "",
  "."),
  file.path("nature_figures", "fig_graph_algorithms_legend.txt"))
if (interactive()) print(fig_graph)
