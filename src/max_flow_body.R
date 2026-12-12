
## =========================================================================
##  5. The figure: maximum flow and minimum cut (Edmonds-Karp)   (89 x 40 mm canvas)
##     Message: the maximum flow found by Edmonds-Karp equals the capacity of the
##     minimum cut, whose S-to-T edges are all saturated.
##     Network: Cormen, Leiserson, Rivest & Stein, Introduction to Algorithms,
##     3rd edn (2009), Fig. 26.1a. Edit `nodes` (layout grid) and `arcs` to redraw
##     for another network; set TEXTBOOK_VALUE to NA (or the known answer).
## =========================================================================
nodes <- data.frame(id  = c("s", "v1", "v2", "v3", "v4", "t"),
                    col = c(0, 1, 1, 2, 2, 3),            # layout column, left to right
                    row = c(0, 1, -1, 1, -1, 0))          # +1 top, 0 middle, -1 bottom
arcs <- data.frame(from = c("s", "s", "v1", "v2", "v2", "v3", "v3", "v4", "v4"),
                   to   = c("v1", "v2", "v3", "v1", "v4", "v2", "t", "v3", "t"),
                   capacity = c(16, 13, 12, 4, 14, 9, 20, 7, 4))
SOURCE <- "s"; SINK <- "t"
TEXTBOOK_VALUE <- 23                                     # CLRS 3rd edn, Fig. 26.6: |f*| = 23
# The legend names SOURCE_NOTE only while `arcs` is exactly the network in SOURCE_KEY
# (from-to:capacity); for another network it describes the network neutrally. To credit
# a different published network, set both; otherwise leave them.
SOURCE_NOTE <- "Cormen et al. (Introduction to Algorithms, 3rd edn, Fig. 26.1a)"
SOURCE_KEY  <- "s-v1:16 s-v2:13 v1-v3:12 v2-v1:4 v2-v4:14 v3-v2:9 v3-t:20 v4-v3:7 v4-t:4"

## ---- Edmonds-Karp: shortest augmenting paths found by breadth-first search ------
ids <- nodes$id; n <- length(ids)
cap <- matrix(0, n, n, dimnames = list(ids, ids))
cap[cbind(arcs$from, arcs$to)] <- arcs$capacity
Fn <- cap * 0                                            # net flow, Fn[u, v] = -Fn[v, u]
bfs_parent <- function(res) {                            # BFS tree in the residual graph
  parent <- setNames(rep(NA_character_, n), ids); parent[SOURCE] <- SOURCE
  queue <- SOURCE
  while (length(queue)) {
    u <- queue[1]; queue <- queue[-1]
    for (v in ids[res[u, ] > 0]) if (is.na(parent[v])) { parent[v] <- u; queue <- c(queue, v) }
  }
  parent
}
paths <- data.frame(step = integer(), path = character(), bottleneck = numeric())
repeat {
  par <- bfs_parent(cap - Fn)
  if (is.na(par[SINK])) break                            # no augmenting path left
  p <- SINK; while (p[1] != SOURCE) p <- c(par[[p[1]]], p)
  uv <- cbind(head(p, -1), p[-1])
  b <- min((cap - Fn)[uv])
  Fn[uv] <- Fn[uv] + b; Fn[uv[, 2:1, drop = FALSE]] <- Fn[uv[, 2:1, drop = FALSE]] - b
  paths[nrow(paths) + 1, ] <- list(nrow(paths) + 1L, paste(p, collapse = "-"), b)
}
arcs$flow <- pmax(Fn[cbind(arcs$from, arcs$to)], 0)
value <- sum(Fn[SOURCE, ])
S <- ids[!is.na(par)]                                    # reachable from s in the final residual graph
arcs$cut <- ifelse(arcs$from %in% S & !arcs$to %in% S, "S to T",
                   ifelse(!arcs$from %in% S & arcs$to %in% S, "T to S", "none"))
cut_cap <- sum(arcs$capacity[arcs$cut == "S to T"])

## ---- checks: a valid flow, max-flow = min-cut, and a brute force over all cuts ----
net_in <- sapply(ids, function(v) sum(arcs$flow[arcs$to == v]) - sum(arcs$flow[arcs$from == v]))
inner_ids <- setdiff(ids, c(SOURCE, SINK))
all_cuts <- sapply(seq(0, 2^length(inner_ids) - 1), function(m) {
  side <- c(SOURCE, inner_ids[bitwAnd(m, 2^(seq_along(inner_ids) - 1)) > 0])
  sum(arcs$capacity[arcs$from %in% side & !arcs$to %in% side])
})
stopifnot(all(arcs$flow >= 0 & arcs$flow <= arcs$capacity),          # capacity constraint
          all(net_in[inner_ids] == 0), net_in[[SINK]] == value,      # conservation
          value == cut_cap, value == min(all_cuts),                  # max flow = min cut
          all(arcs$flow[arcs$cut == "S to T"] == arcs$capacity[arcs$cut == "S to T"]),
          all(arcs$flow[arcs$cut == "T to S"] == 0),
          is.na(TEXTBOOK_VALUE) || value == TEXTBOOK_VALUE)

## ---- layout from the canvas size (drawing centred, equal margins) ---------------
W <- 89; H <- 40; R <- 3.4; RHO <- 6; M <- 1.5           # node radius, padding of S, margin (mm)
LAB_PT <- NATURE$small_pt; LAB_H <- 0.72 * LAB_PT * 25.4 / 72   # digit height (mm)
ink <- nature_pal[["ink"]]; signal <- nature_pal[["vermillion"]]
pad <- ifelse(ids %in% S, RHO, R)                        # how far ink reaches beyond a node
x0 <- M + max(pad[nodes$col == min(nodes$col)])
dx <- (W - M - max(pad[nodes$col == max(nodes$col)]) - x0) / diff(range(nodes$col))
y_bot <- M + max(pad[nodes$row == min(nodes$row)]); y_top <- H - M - max(pad[nodes$row == max(nodes$row)])
nodes$x <- x0 + (nodes$col - min(nodes$col)) * dx
nodes$y <- y_bot + (nodes$row - min(nodes$row)) / diff(range(nodes$row)) * (y_top - y_bot)
pos <- function(id) nodes[match(id, nodes$id), c("x", "y")]

# S side: the convex hull of the S nodes, padded by RHO (a rounded convex region)
blob <- do.call(rbind, lapply(which(ids %in% S), function(i) circle_df(nodes$x[i], nodes$y[i], RHO, n = 120)))
region <- blob[chull(blob$x, blob$y), ]
densify <- function(p, step = 0.2) {
  q <- rbind(p, p[1, ])
  do.call(rbind, lapply(seq_len(nrow(p)), function(i) {
    k <- max(2, ceiling(sqrt(diff(q$x[i + 0:1])^2 + diff(q$y[i + 0:1])^2) / step))
    data.frame(x = seq(q$x[i], q$x[i + 1], length.out = k), y = seq(q$y[i], q$y[i + 1], length.out = k))
  }))
}
border <- densify(region)
for (v in setdiff(ids, S)) {                             # the region must not touch any T node
  p <- pos(v); inside <- !(nrow(region) + 1) %in% chull(c(region$x, p$x), c(region$y, p$y))
  if (inside || min(sqrt((border$x - p$x)^2 + (border$y - p$y)^2)) < R + 1)
    stop("D2F-E4003: ", "The padded hull of S reaches node ", v, ": change the layout grid or RHO.")
}

## ---- edges and their flow/capacity labels (placed beside, never on, a line) -------
arcs$bend <- ifelse(paste(arcs$to, arcs$from) %in% paste(arcs$from, arcs$to), 0.15, 0)
bez <- function(a, b, bend, t) {                         # point and tangent on curve_df()'s curve
  cx <- (a$x + b$x) / 2 - bend * (b$y - a$y); cy <- (a$y + b$y) / 2 + bend * (b$x - a$x)
  list(x = (1 - t)^2 * a$x + 2 * (1 - t) * t * cx + t^2 * b$x,
       y = (1 - t)^2 * a$y + 2 * (1 - t) * t * cy + t^2 * b$y,
       dx = 2 * (1 - t) * (cx - a$x) + 2 * t * (b$x - cx), dy = 2 * (1 - t) * (cy - a$y) + 2 * t * (b$y - cy))
}
lines_xy <- do.call(rbind, lapply(seq_len(nrow(arcs)), function(k) {
  a <- pos(arcs$from[k]); b <- pos(arcs$to[k]); curve_df(a$x, a$y, b$x, b$y, arcs$bend[k], n = 250)
}))
obstacles <- rbind(lines_xy, border)
gap_pts <- function(cx, cy, w, h, px, py)                # gap between a text box and points
  min(sqrt(pmax(abs(px - cx) - w / 2, 0)^2 + pmax(abs(py - cy) - h / 2, 0)^2))
arcs$label <- paste0(arcs$flow, "/", arcs$capacity)
arcs$lw <- text_width_mm(arcs$label, LAB_PT)
arcs$lx <- NA_real_; arcs$ly <- NA_real_
centre <- colMeans(nodes[, c("x", "y")])
for (k in seq_len(nrow(arcs))) {
  a <- pos(arcs$from[k]); b <- pos(arcs$to[k]); w <- arcs$lw[k]
  m <- bez(a, b, arcs$bend[k], 0.5); nx <- -m$dy / sqrt(m$dx^2 + m$dy^2); ny <- m$dx / sqrt(m$dx^2 + m$dy^2)
  away <- (m$x - centre[["x"]]) * nx + (m$y - centre[["y"]]) * ny
  pref <- if (abs(away) > 1) sign(away) else if (ny > 0 || (ny == 0 && nx < 0)) 1 else -1
  best <- NULL
  for (side in c(pref, -pref)) for (tt in c(0.5, 0.42, 0.58, 0.34, 0.66)) {
    q <- bez(a, b, arcs$bend[k], tt); L <- sqrt(q$dx^2 + q$dy^2)
    ux <- -side * q$dy / L; uy <- side * q$dx / L
    off <- 0.8 + w / 2 * abs(ux) + LAB_H / 2 * abs(uy)  # box clears its own edge by 0.8 mm
    cx <- q$x + off * ux; cy <- q$y + off * uy
    done <- which(!is.na(arcs$lx))
    clear <- min(gap_pts(cx, cy, w, LAB_H, obstacles$x, obstacles$y),
                 gap_pts(cx, cy, w, LAB_H, nodes$x, nodes$y) - R,
                 if (length(done)) min(pmax(abs(arcs$lx[done] - cx) - (arcs$lw[done] + w) / 2,
                                            abs(arcs$ly[done] - cy) - LAB_H)) else Inf,
                 cx - w / 2, W - cx - w / 2, cy - LAB_H / 2, H - cy - LAB_H / 2)
    if (is.null(best) || clear > best$clear + 1e-9) best <- list(x = cx, y = cy, clear = clear)
    if (clear >= 0.6) break
  }
  if (best$clear < 0.3) stop("D2F-E4003: ", "No clear place for the label of ", arcs$from[k], "-", arcs$to[k])
  arcs$lx[k] <- best$x; arcs$ly[k] <- best$y
}

## ---- names S and T, and the cut capacity beside the dashed outline it belongs to ----
clearance <- function(cx, cy, w, h, boxes) {             # boxes: data.frame(x, y, w, h)
  min(gap_pts(cx, cy, w, h, obstacles$x, obstacles$y), gap_pts(cx, cy, w, h, nodes$x, nodes$y) - R,
      pmax(abs(boxes$x - cx) - (boxes$w + w) / 2, abs(boxes$y - cy) - (boxes$h + h) / 2),
      cx - w / 2, W - cx - w / 2, cy - h / 2, H - cy - h / 2)
}
in_region <- function(x, y) {                            # inside the convex S region
  q <- rbind(region, region[1, ])
  cr <- sapply(seq_len(nrow(region)), function(i)
    (q$x[i + 1] - q$x[i]) * (y - q$y[i]) - (q$y[i + 1] - q$y[i]) * (x - q$x[i]))
  apply(cr <= 0, 1, all) | apply(cr >= 0, 1, all)
}
grid_xy <- expand.grid(x = seq(0, W, by = 0.5), y = seq(0, H, by = 0.5))
grid_xy$inS <- in_region(grid_xy$x, grid_xy$y)
boxes <- data.frame(x = arcs$lx, y = arcs$ly, w = arcs$lw, h = LAB_H)
place_text <- function(cand, w, h, anchor = NULL, cap = 2.5) {  # clear by `cap` mm, then nearest
  cl <- mapply(function(cx, cy) clearance(cx, cy, w, h, boxes), cand$x, cand$y)  # to an anchor point
  if (max(cl) < 0.6) stop("D2F-E4003: ", "No free spot for a text label: enlarge the canvas.")
  near <- if (is.null(anchor)) 0 else
    apply(sqrt(outer(cand$x, anchor$x, "-")^2 + outer(cand$y, anchor$y, "-")^2), 1, min)
  best <- which.max(100 * pmin(cl, cap) - near)
  boxes[nrow(boxes) + 1, ] <<- c(cand$x[best], cand$y[best], w, h)
  cand[best, c("x", "y")]
}
CAP_H <- 0.72 * NATURE$text_pt * 25.4 / 72
set_S <- place_text(grid_xy[grid_xy$inS, ], text_width_mm("S", NATURE$text_pt), CAP_H, pos(SOURCE))
Tn <- setdiff(ids, S)                                    # T: the nodes outside S
t_anchor <- as.list(colMeans(nodes[match(Tn, ids), c("x", "y"), drop = FALSE]))   # T among its nodes
set_T <- place_text(grid_xy[!grid_xy$inS, ], text_width_mm("T", NATURE$text_pt), CAP_H, t_anchor)
# c(S, T) is a label of the cut: next to the dashed outline where the cut edges cross it
cross_xy <- do.call(rbind, lapply(which(arcs$cut == "S to T"), function(k) {
  a <- pos(arcs$from[k]); b <- pos(arcs$to[k]); cv <- curve_df(a$x, a$y, b$x, b$y, arcs$bend[k], n = 250)
  cv[which(!in_region(cv$x, cv$y))[1], ]
}))
cut_txt <- paste0("*c*(*S*, *T*) = ", cut_cap)           # markdown: no italic-correction gaps
cut_w <- text_width_mm(paste0("c(S, T) = ", cut_cap), NATURE$text_pt)
cut_xy <- place_text(grid_xy[!grid_xy$inS, ], cut_w, CAP_H + 0.6, cross_xy, cap = 1.5)

## ---- draw ---------------------------------------------------------------------
layers_flow <- function() {
  L <- list(annotate("polygon", x = region$x, y = region$y, fill = tint(nature_pal[["grey_light"]], 0.55),
                     colour = NA),
            annotate("path", x = c(region$x, region$x[1]), y = c(region$y, region$y[1]),
                     colour = nature_pal[["grey_dark"]], linewidth = pt_line(0.5), linetype = "22"))
  style <- ifelse(arcs$cut == "S to T", "cut", ifelse(arcs$flow > 0, "flow", "empty"))
  for (k in order(style == "cut")) {                     # cut edges on top
    a <- pos(arcs$from[k]); b <- pos(arcs$to[k]); cut <- style[k] == "cut"
    col <- switch(style[k], cut = signal, flow = ink, empty = nature_pal[["grey_dark"]])
    e <- edge_arrow(a$x, a$y, b$x, b$y, R, R, bend = arcs$bend[k],
                    len = if (cut) 1.6 else 1.3, width = if (cut) 1.25 else 1)
    L[[length(L) + 1]] <- annotate("path", x = e$line$x, y = e$line$y, colour = col,
                                   linewidth = pt_line(if (cut) 0.75 else 0.5))   # cut: thicker (legend)
    L[[length(L) + 1]] <- annotate("polygon", x = e$head$x, y = e$head$y, fill = col, colour = NA)
  }
  for (i in seq_len(n)) {
    c1 <- circle_df(nodes$x[i], nodes$y[i], R)
    L[[length(L) + 1]] <- annotate("polygon", x = c1$x, y = c1$y, fill = "white", colour = ink,
                                   linewidth = pt_line(0.5))
  }
  node_lab <- ifelse(grepl("[0-9]$", ids),
                     paste0("*", sub("[0-9]+$", "", ids), "*", md_sub(sub("^[^0-9]+", "", ids))),
                     paste0("*", ids, "*"))
  c(L, list(mm_rich(nodes$x, nodes$y, node_lab),
            mm_text(arcs$lx, arcs$ly, arcs$label, pt = LAB_PT),
            mm_rich(c(set_S$x, set_T$x), c(set_S$y, set_T$y), c("*S*", "*T*")),
            mm_rich(cut_xy$x, cut_xy$y, cut_txt)))
}

fig_flow <- nature_canvas(W, H) + layers_flow()
nature_check(fig_flow, W, H)
save_nature(fig_flow, "fig_max_flow", W, H)
write_source(arcs[, c("from", "to", "capacity", "flow", "cut")],
             file.path("nature_figures", "fig_max_flow_source_data.csv"))
write_source(data.frame(node = ids, side = ifelse(ids %in% S, "S", "T"),
                        role = ifelse(ids == SOURCE, "source", ifelse(ids == SINK, "sink", "inner")),
                        x_mm = round(nodes$x, 2), y_mm = round(nodes$y, 2)),
             file.path("nature_figures", "fig_max_flow_source_data_nodes.csv"))
write_source(transform(paths, flow_value_after = cumsum(bottleneck)),
             file.path("nature_figures", "fig_max_flow_source_data_augmenting_paths.csv"))
cut_terms <- arcs$capacity[arcs$cut == "S to T"]
back <- arcs[arcs$cut == "T to S", ]
key_of <- function(k) paste(sort(strsplit(k, " ")[[1]]), collapse = " ")
net_key <- paste(paste0(arcs$from, "-", arcs$to, ":", arcs$capacity), collapse = " ")
network_txt <- if (!is.na(SOURCE_NOTE) && key_of(net_key) == key_of(SOURCE_KEY))
  paste0("Flow network of ", SOURCE_NOTE) else
  paste0("A flow network of ", n, " nodes and ", nrow(arcs), " edges, source ", SOURCE, " and sink ", SINK)
write_text(paste0("Fig. | A maximum flow and a minimum cut have the same value. ", network_txt,
  "; arrows are directed edges labelled ",
  "flow/capacity for the maximum flow found by the Edmonds\u2013Karp algorithm, which augments along ",
  "paths of fewest edges found by breadth-first search in the residual graph: ",
  paste0(gsub("-", ", ", paths$path), " (bottleneck ", paths$bottleneck, ")", collapse = "; "),
  ", giving |f| = ", value, ". Grey edges carry no flow. Shaded region with dashed outline, the set S = {",
  paste(S, collapse = ", "), "} of nodes still reachable from ", SOURCE, " in the final residual graph; ",
  "the other nodes form T = {", paste(Tn, collapse = ", "), "}. ",
  "Vermilion, thicker edges cross the cut from S to T and are saturated, so the cut capacity c(S, T), ",
  "labelled beside the outline, is ", paste(cut_terms, collapse = " + "), " = ", cut_cap, " = |f|",
  if (nrow(back)) paste0("; the edge", if (nrow(back) > 1) "s" else "", " from T to S (",
    paste(back$from, back$to, sep = " to ", collapse = ", "), ") carr", if (nrow(back) > 1) "y" else "ies",
    " no flow") else "",
  ". A search over all ", length(all_cuts), " s\u2013t cuts finds none with capacity below ",
  min(all_cuts), "."),
  file.path("nature_figures", "fig_max_flow_legend.txt"))
if (interactive()) print(fig_flow)
