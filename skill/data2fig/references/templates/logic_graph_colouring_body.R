
## =========================================================================
##  5. The figure: a proper colouring of the Petersen graph with the fewest
##     colours, found by backtracking search                  (89 x 60 mm canvas)
##     Colour and the number in each node both give the colour class, so the
##     figure does not rely on colour alone (the legend says so).
## =========================================================================
W <- 89; H <- 60; R <- 3.2; MARGIN <- 3                  # mm
INNER <- 0.48                                            # inner radius / outer radius
## Outer pentagon (first vertex at the top): its vertices span r (1 + cos 36 deg)
## vertically, so the radius and centre come from the canvas height and the drawing is
## centred with MARGIN mm above the top node and below the bottom nodes.
c36 <- cos(36 * pi / 180)
r_out <- (H - 2 * MARGIN - 2 * R) / (1 + c36)
cy <- H / 2 - r_out * (1 - c36) / 2
outer <- layout_circle(5, W / 2, cy, r_out)
inner_ <- layout_circle(5, W / 2, cy, INNER * r_out)
nodes <- data.frame(id = 0:9, rbind(outer, inner_))
edges <- rbind(data.frame(from = 0:4, to = (1:5) %% 5, part = "outer ring"),
               data.frame(from = 0:4, to = 5:9, part = "spoke"),
               data.frame(from = 5:9, to = ((0:4 + 2) %% 5) + 5, part = "inner pentagram"))

## ---- smallest k with a proper k-colouring (backtracking) -------------------------
adj <- lapply(nodes$id, function(v) c(edges$to[edges$from == v], edges$from[edges$to == v]))
colour_with <- function(k) {
  col <- rep(NA_integer_, nrow(nodes))
  try_node <- function(i) {
    if (i > nrow(nodes)) return(TRUE)
    for (c in seq_len(k)) {
      if (!any(col[adj[[i]] + 1] %in% c, na.rm = TRUE)) {
        col[i] <<- c
        if (try_node(i + 1)) return(TRUE)
        col[i] <<- NA_integer_
      }
    }
    FALSE
  }
  if (try_node(1)) col else NULL
}
k <- 1; cols <- NULL
while (is.null(cols)) { k <- k + 1; cols <- colour_with(k) }
stopifnot(all(cols[edges$from + 1] != cols[edges$to + 1]))         # proper colouring

## ---- why k - 1 colours fail when k = 3: a shortest odd cycle (BFS from each node) --
odd_cycle <- function() {
  best <- NULL
  for (s in nodes$id) {
    lev <- rep(NA_integer_, nrow(nodes)); par <- lev; lev[s + 1] <- 0L; q <- s
    while (length(q)) {
      u <- q[1]; q <- q[-1]
      for (v in adj[[u + 1]]) if (is.na(lev[v + 1])) { lev[v + 1] <- lev[u + 1] + 1L; par[v + 1] <- u; q <- c(q, v) }
    }
    up <- function(v) { p <- v; while (p[length(p)] != s) p <- c(p, par[p[length(p)] + 1]); p }
    for (e in seq_len(nrow(edges))) {
      u <- edges$from[e]; v <- edges$to[e]
      if (lev[u + 1] != lev[v + 1]) next
      pu <- up(u); pv <- up(v); i <- which(pu == pv)[1]           # paths meet at depth i
      cyc <- c(rev(pu[seq_len(i)]), pv[seq_len(i - 1)])
      if (is.null(best) || length(cyc) < length(best)) best <- cyc
    }
  }
  best
}
cyc <- if (k == 3) odd_cycle() else NULL
deg <- lengths(adj)
message("Graph: ", nrow(nodes), " nodes, ", nrow(edges), " edges; ", k, " colours needed.")

pal <- unname(nature_pal[c("orange", "sky", "green", "purple", "yellow")])[seq_len(k)]
nodes$fill <- tint(pal[cols], 0.25)
nodes$label <- cols
fig_col <- nature_canvas(W, H) + draw_graph(nodes, edges, r = R)

nature_check(fig_col, W, H)
save_nature(fig_col, "fig_graph_colouring", W, H)
write_source(data.frame(node = nodes$id, x_mm = nodes$x, y_mm = nodes$y, colour_class = cols),
             file.path("nature_figures", "fig_graph_colouring_source_data.csv"))
write_source(edges, file.path("nature_figures", "fig_graph_colouring_source_data_edges.csv"))

## ---- legend, built from the computed colouring ---------------------------------------
sizes <- as.vector(table(factor(cols, levels = seq_len(k))))
why <- if (!is.null(cyc)) paste0(" Two colours are impossible because ",
  if (setequal(cyc, 0:4)) "the outer ring is" else "the graph contains", " a cycle of ", length(cyc),
  " nodes, and a cycle with an odd number of nodes cannot alternate between two colours.") else
  paste0(" The search also showed that ", k - 1, " colours are not enough.")
write_text(paste0("Fig. | The Petersen graph needs ", k, " colours. The graph has ", nrow(nodes),
  " nodes and ", nrow(edges), " edges (an outer ring of 5, five spokes and an inner pentagram)",
  if (length(unique(deg)) == 1) paste0("; every node is joined to ", deg[1], " others") else "",
  ". A proper ", k, "-colouring, found by backtracking search, gives adjacent nodes different ",
  "colours; fill colour and the number in each node both show the colour class (1 to ", k,
  "; classes of ", paste(sizes[-k], collapse = ", "), " and ", sizes[k], " nodes).", why),
  file.path("nature_figures", "fig_graph_colouring_legend.txt"))
if (interactive()) print(fig_col)
