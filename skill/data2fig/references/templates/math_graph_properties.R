## =========================================================================
##  Nature-standard graph-theory figure: one graph, with the structure behind one
##  property highlighted, and the property decided by the script (TASK):
##    "matching"   a maximum matching; in a bipartite graph without a matching that
##                 covers the left side, the set of vertices that breaks Hall's condition
##    "euler"      an Euler circuit or trail with its edges numbered in order, or the
##                 odd-degree vertices that rule one out
##    "hamilton"   a Hamiltonian cycle (or else path), or an exhaustive search showing
##                 there is none
##    "bipartite"  the two sides, or a shortest odd cycle showing the graph is not bipartite
##    "cut"        cut vertices and bridges
##  Paste the WHOLE script into RStudio and press Source. No data file is needed: the
##  input is the edge list below. Demo: five students and the projects each can take;
##  no assignment gives every student a project.
## =========================================================================
EDGES <- "Ana-P1, Ana-P2, Ben-P1, Ben-P2, Cai-P1, Cai-P2, Dev-P2, Dev-P3, Dev-P4, Eli-P4, Eli-P5"
                       # edges as u-v pairs separated by commas (names without "-" or ","), or a
                       # data frame with columns from and to; repeat a pair for parallel edges
VERTICES <- NULL       # every vertex name, in drawing order (list isolated vertices here too);
                       # NULL = in the order they first appear in EDGES
TASK     <- "matching" # "matching", "euler", "hamilton", "bipartite" or "cut"
LAYOUT   <- "auto"     # "auto", "circle", "two columns" (a bipartite graph's sides left and right),
                       # "spring", or a data frame with columns vertex, x, y (any units)
SIDES    <- NULL       # bipartite graphs: the vertices of the left column, e.g. c("Ana", "Ben");
                       # NULL = found by the script (the side holding the first vertex)
START    <- NULL       # "euler" and "hamilton": the vertex to start from; NULL = chosen by the script
GRAPH_OF <- NULL       # what the graph shows, for the legend, e.g. "the seven bridges of Konigsberg"

## =========================================================================
##  5. The figure: the graph drawn on a millimetre canvas, the edges and vertices
##     that decide the property highlighted, a key below the drawing, and a legend
##     that states the result and why it holds.
##     Demo message: three students can only take two projects, so no assignment
##     gives every student a project (Hall's condition fails).     (89 mm wide)
## =========================================================================
TASKS <- c("matching", "euler", "hamilton", "bipartite", "cut")
if (!is.character(TASK) || length(TASK) != 1 || !TASK %in% TASKS)
  stop("TASK must be one of ", paste0("\"", TASKS, "\"", collapse = ", "), "; nothing was saved.")
demo <- is.null(GRAPH_OF) && identical(EDGES,
  "Ana-P1, Ana-P2, Ben-P1, Ben-P2, Cai-P1, Cai-P2, Dev-P2, Dev-P3, Dev-P4, Eli-P4, Eli-P5")
if (is.null(GRAPH_OF)) GRAPH_OF <- if (demo) "five students and the projects each of them can take" else "the graph"
and_list <- function(v) if (length(v) < 2) v else paste(paste(v[-length(v)], collapse = ", "), "and", v[length(v)])
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))

## ---- 5a. Read the edges and check them -----------------------------------------
if (is.data.frame(EDGES)) {
  if (!all(c("from", "to") %in% names(EDGES))) stop("EDGES as a data frame needs columns from and to; nothing was saved.")
  ed <- data.frame(from = trimws(as.character(EDGES$from)), to = trimws(as.character(EDGES$to)))
} else if (is.character(EDGES)) {
  parts <- trimws(unlist(strsplit(paste(EDGES, collapse = ","), ",", fixed = TRUE))); parts <- parts[nzchar(parts)]
  pr <- strsplit(parts, "-", fixed = TRUE)
  bad <- parts[lengths(pr) != 2 | vapply(pr, function(p) length(p) != 2 || any(!nzchar(trimws(p))), TRUE)]
  if (length(bad)) stop("Each edge must be written u-v (one hyphen, names on both sides); these are not: ",
                        paste(bad, collapse = "; "), ". Nothing was saved.")
  ed <- data.frame(from = trimws(vapply(pr, `[`, "", 1)), to = trimws(vapply(pr, `[`, "", 2)))
} else stop("EDGES must be text such as \"a-b, b-c\" or a data frame with columns from and to; nothing was saved.")
if (!nrow(ed)) stop("EDGES has no edges; nothing was saved.")
if (any(ed$from == ed$to))
  stop("Loops (an edge from a vertex to itself) are not drawn by this template: ",
       paste(unique(ed$from[ed$from == ed$to]), collapse = ", "), "; nothing was saved.")
vs <- unique(c(rbind(ed$from, ed$to)))
if (!is.null(VERTICES)) {
  VERTICES <- trimws(as.character(VERTICES))
  miss <- setdiff(vs, VERTICES)
  if (length(miss)) stop("VERTICES must list every vertex in EDGES; missing: ", paste(miss, collapse = ", "), "; nothing was saved.")
  if (anyDuplicated(VERTICES)) stop("VERTICES lists a name twice; nothing was saved.")
  vs <- VERTICES
}
n <- length(vs); m <- nrow(ed)
if (n > 40) stop(n, " vertices: more than 40 cannot be drawn legibly at this size; nothing was saved.")
ea <- match(ed$from, vs); eb <- match(ed$to, vs)
key_pair <- paste(pmin(ea, eb), pmax(ea, eb))
mult <- as.vector(table(key_pair)[key_pair])                  # parallel edges between the same pair
adj <- lapply(seq_len(n), function(v) sort(unique(c(eb[ea == v], ea[eb == v]))))   # simple neighbours
deg <- tabulate(c(ea, eb), nbins = n)                          # degree counts parallel edges
has_par <- any(mult > 1)
# connected components
comp <- rep(NA_integer_, n); nc <- 0
for (s in seq_len(n)) if (is.na(comp[s])) {
  nc <- nc + 1; comp[s] <- nc; q <- s
  while (length(q)) { u <- q[1]; q <- q[-1]; for (w in adj[[u]]) if (is.na(comp[w])) { comp[w] <- nc; q <- c(q, w) } }
}
if (!is.null(START) && !START %in% vs) stop("START (", START, ") is not a vertex of the graph; nothing was saved.")

## ---- 5b. Bipartite? (two-colouring by breadth-first search; else a shortest odd cycle)
side <- rep(NA_integer_, n); odd_cyc <- NULL
for (s in seq_len(n)) if (is.na(side[s])) {
  side[s] <- 1L; q <- s
  while (length(q)) { u <- q[1]; q <- q[-1]; for (w in adj[[u]]) if (is.na(side[w])) { side[w] <- 3L - side[u]; q <- c(q, w) } }
}
bip <- all(side[ea] != side[eb])
if (!bip) {
  for (s in seq_len(n)) {
    lev <- rep(NA_integer_, n); par <- lev; lev[s] <- 0L; q <- s
    while (length(q)) { u <- q[1]; q <- q[-1]; for (w in adj[[u]]) if (is.na(lev[w])) { lev[w] <- lev[u] + 1L; par[w] <- u; q <- c(q, w) } }
    up <- function(v) { p <- v; while (p[length(p)] != s) p <- c(p, par[p[length(p)]]); p }
    for (e in seq_len(m)) {
      u <- ea[e]; w <- eb[e]
      if (is.na(lev[u]) || is.na(lev[w]) || lev[u] != lev[w]) next
      pu <- up(u); pw <- up(w); i <- which(pu %in% pw)[1]; j <- match(pu[i], pw)
      cyc <- c(rev(pu[seq_len(i)]), pw[seq_len(j - 1)])
      if (length(cyc) %% 2 == 1 && (is.null(odd_cyc) || length(cyc) < length(odd_cyc))) odd_cyc <- cyc
    }
  }
}
if (bip && !is.null(SIDES)) {                                  # the user's left column
  SIDES <- trimws(as.character(SIDES)); bad <- setdiff(SIDES, vs)
  if (length(bad)) stop("SIDES names vertices that are not in the graph: ", paste(bad, collapse = ", "), "; nothing was saved.")
  left <- vs %in% SIDES
  if (any(left[ea] == left[eb]))
    stop("SIDES does not split the graph into two sides with every edge between them; nothing was saved.")
  side <- ifelse(left, 1L, 2L)
} else if (bip) side <- ifelse(side == side[1], 1L, 2L)        # the side holding the first vertex is left

## ---- 5c. The property --------------------------------------------------------------
hl_edge <- rep(FALSE, m); order_lab <- rep(NA_integer_, m); role <- rep("", n); res <- list()
if (TASK == "matching") {
  mate <- rep(NA_integer_, n)
  if (bip) {                                                   # augmenting paths (Kuhn), left side first
    seen <- NULL
    try_aug <- function(u) {
      for (w in adj[[u]]) if (!seen[w]) {
        seen[w] <<- TRUE
        if (is.na(mate[w]) || try_aug(mate[w])) { mate[w] <<- u; mate[u] <<- w; return(TRUE) }
      }
      FALSE
    }
    for (u in which(side == 1L)) { seen <- rep(FALSE, n); try_aug(u) }
  } else {
    if (n > 24) stop("Maximum matching in a non-bipartite graph is searched exhaustively here, which is too slow for ",
                     "more than 24 vertices; nothing was saved.")
    best <- integer(0); cur <- integer(0)
    search <- function(avail) {
      if (length(cur) / 2 + floor(sum(avail) / 2) <= length(best) / 2) return(invisible())
      v <- which(avail)[1]
      if (is.na(v)) { if (length(cur) > length(best)) best <<- cur; return(invisible()) }
      for (w in adj[[v]]) if (avail[w]) {
        a2 <- avail; a2[c(v, w)] <- FALSE; cur <<- c(cur, v, w); search(a2); cur <<- cur[seq_len(length(cur) - 2)]
      }
      a2 <- avail; a2[v] <- FALSE; search(a2)
    }
    search(rep(TRUE, n))
    for (k in seq(1, length(best), by = 2)) { mate[best[k]] <- best[k + 1]; mate[best[k + 1]] <- best[k] }
  }
  for (u in which(!is.na(mate) & seq_len(n) < mate)) {
    e <- which((ea == u & eb == mate[u]) | (eb == u & ea == mate[u]))[1]; hl_edge[e] <- TRUE
  }
  res$size <- sum(!is.na(mate)) / 2
  res$perfect <- res$size * 2 == n
  if (bip) {
    L <- which(side == 1L); res$nL <- length(L); res$nR <- n - length(L)
    un <- L[is.na(mate[L])]
    if (length(un)) {                                          # Hall violator: left vertices reached from an
      S <- un[1]; Tn <- integer(0); q <- un[1]                 # unmatched one by alternating paths
      while (length(q)) {
        u <- q[1]; q <- q[-1]
        for (w in adj[[u]]) if (!w %in% Tn) { Tn <- c(Tn, w); if (!is.na(mate[w]) && !mate[w] %in% S) { S <- c(S, mate[w]); q <- c(q, mate[w]) } }
      }
      stopifnot(length(Tn) == length(S) - 1)
      res$S <- S; res$NS <- Tn; role[S] <- "hall_S"; role[Tn] <- "hall_N"
    }
  }
}
if (TASK == "euler") {
  used <- deg > 0; ecomp <- unique(comp[used])
  odd <- which(deg %% 2 == 1); res$odd <- odd; res$connected <- length(ecomp) == 1
  if (res$connected && length(odd) %in% c(0, 2)) {
    s <- if (!is.null(START)) match(START, vs) else if (length(odd)) odd[1] else which(used)[1]
    if (length(odd) == 2 && !s %in% odd)
      stop("An Euler trail must start at an odd-degree vertex (", and_list(vs[odd]), "); START is ", vs[s], ". Nothing was saved.")
    if (deg[s] == 0) stop("START (", vs[s], ") has no edges; nothing was saved.")
    # Hierholzer's algorithm on the multigraph (edge ids, so parallel edges count separately)
    left_e <- rep(TRUE, m); stack_v <- s; stack_e <- 0L; trail_e <- integer(0); trail_v <- integer(0)
    while (length(stack_v)) {
      v <- stack_v[length(stack_v)]
      cand <- which(left_e & (ea == v | eb == v))
      if (length(cand)) {
        e <- cand[1]; left_e[e] <- FALSE; w <- if (ea[e] == v) eb[e] else ea[e]
        stack_v <- c(stack_v, w); stack_e <- c(stack_e, e)
      } else {
        trail_v <- c(trail_v, v); trail_e <- c(trail_e, stack_e[length(stack_e)])
        stack_v <- stack_v[-length(stack_v)]; stack_e <- stack_e[-length(stack_e)]
      }
    }
    trail_v <- rev(trail_v); trail_e <- rev(trail_e)[-1]
    stopifnot(length(trail_e) == m, !anyDuplicated(trail_e))
    order_lab[trail_e] <- seq_len(m); hl_edge[] <- TRUE
    res$trail_v <- trail_v; res$kind <- if (length(odd)) "trail" else "circuit"
    role[trail_v[1]] <- "start"; if (res$kind == "trail") role[trail_v[length(trail_v)]] <- "end"
  } else role[odd] <- "odd"
}
if (TASK == "hamilton") {
  if (n > 20) stop("Hamiltonian cycles are found by exhaustive search here, which is too slow for more than 20 vertices; ",
                   "nothing was saved.")
  if (n < 3) stop("A Hamiltonian cycle needs at least 3 vertices; nothing was saved.")
  steps <- 0; LIMIT <- 3e6
  ham <- function(path, vis, cycle) {
    steps <<- steps + 1; if (steps > LIMIT) stop("The exhaustive search for a Hamiltonian ", if (cycle) "cycle" else "path",
      " passed ", LIMIT, " steps without finishing; this graph is too large for it. Nothing was saved.")
    u <- path[length(path)]
    if (length(path) == n) return(if (!cycle || path[1] %in% adj[[u]]) path else NULL)
    for (w in adj[[u]]) if (!vis[w]) { vis[w] <- TRUE; r <- ham(c(path, w), vis, cycle); if (!is.null(r)) return(r); vis[w] <- FALSE }
    NULL
  }
  s <- if (!is.null(START)) match(START, vs) else 1L
  vis <- rep(FALSE, n); vis[s] <- TRUE
  res$cycle <- if (nc == 1) ham(s, vis, TRUE) else NULL
  res$path <- NULL
  if (is.null(res$cycle) && nc == 1) for (s2 in c(s, setdiff(seq_len(n), s))) {
    vis <- rep(FALSE, n); vis[s2] <- TRUE; res$path <- ham(s2, vis, FALSE); if (!is.null(res$path)) break
  }
  seq_v <- if (!is.null(res$cycle)) c(res$cycle, res$cycle[1]) else res$path
  if (!is.null(seq_v)) {
    for (k in seq_len(length(seq_v) - 1)) {
      e <- which((ea == seq_v[k] & eb == seq_v[k + 1]) | (eb == seq_v[k] & ea == seq_v[k + 1]))[1]; hl_edge[e] <- TRUE
    }
    role[seq_v[1]] <- "start"; if (is.null(res$cycle)) role[seq_v[length(seq_v)]] <- "end"
  }
  res$seq_v <- seq_v
}
if (TASK == "bipartite") {
  if (bip) role[] <- ifelse(side == 1L, "side1", "side2") else
    for (k in seq_along(odd_cyc)) {
      u <- odd_cyc[k]; w <- odd_cyc[k %% length(odd_cyc) + 1]
      e <- which((ea == u & eb == w) | (eb == u & ea == w))[1]; hl_edge[e] <- TRUE
    }
}
if (TASK == "cut") {                                           # Tarjan: low-link by depth-first search
  disc <- rep(NA_integer_, n); low <- disc; tme <- 0; art <- rep(FALSE, n); bridge <- rep(FALSE, m)
  dfs <- function(u, pe) {
    tme <<- tme + 1; disc[u] <<- tme; low[u] <<- tme; kids <- 0
    for (e in which(ea == u | eb == u)) {
      if (identical(e, pe)) next
      w <- if (ea[e] == u) eb[e] else ea[e]
      if (is.na(disc[w])) {
        kids <- kids + 1; dfs(w, e); low[u] <<- min(low[u], low[w])
        if (low[w] > disc[u]) bridge[e] <<- TRUE
        if (pe != 0L && low[w] >= disc[u]) art[u] <<- TRUE
      } else low[u] <<- min(low[u], disc[w])
    }
    if (pe == 0L && kids > 1) art[u] <<- TRUE
  }
  for (s in seq_len(n)) if (is.na(disc[s])) dfs(s, 0L)
  hl_edge <- bridge; role[art] <- "cut"; res$art <- which(art); res$bridge <- which(bridge)
}

## ---- 5d. Layout (mm on the canvas) ----------------------------------------------------
lay <- LAYOUT
if (is.data.frame(lay)) {
  if (!all(c("vertex", "x", "y") %in% names(lay))) stop("LAYOUT as a data frame needs columns vertex, x and y; nothing was saved.")
  miss <- setdiff(vs, as.character(lay$vertex))
  if (length(miss)) stop("LAYOUT has no position for: ", paste(miss, collapse = ", "), "; nothing was saved.")
  ux <- as.numeric(lay$x[match(vs, lay$vertex)]); uy <- as.numeric(lay$y[match(vs, lay$vertex)]); lay_kind <- "given"
} else {
  if (!lay %in% c("auto", "circle", "two columns", "spring"))
    stop("LAYOUT must be \"auto\", \"circle\", \"two columns\", \"spring\" or a data frame (vertex, x, y); nothing was saved.")
  if (lay == "auto") lay <- if (bip && TASK %in% c("matching", "bipartite")) "two columns" else "circle"
  if (lay == "two columns" && !bip) stop("LAYOUT \"two columns\" needs a bipartite graph; this one is not. Nothing was saved.")
  lay_kind <- lay
}
lab_w <- text_width_mm(vs, NATURE$text_pt)
R <- max(2.6, max(lab_w) / 2 + 0.7)                            # node radius: the name fits inside
if (R > 4.5) stop("Vertex names up to about 5 characters fit inside the circles; the longest here is \"",
                  vs[which.max(lab_w)], "\". Use shorter names (a key can be given in the legend). Nothing was saved.")
W <- if (n > 18) 183 else 89; MARGIN <- 2
if (lay_kind == "two columns") {
  Lv <- which(side == 1L); Rv <- which(side == 2L)
  rows <- max(length(Lv), length(Rv)); gap <- max(2 * R + 3, 7)
  rowL <- seq_along(Lv) + (rows - length(Lv)) %/% 2; rowR <- rep(NA_integer_, length(Rv))
  if (TASK == "matching") {                                    # matched partners on the same row
    for (i in seq_along(Lv)) if (!is.na(mate[Lv[i]])) rowR[match(mate[Lv[i]], Rv)] <- rowL[i]
  } else {                                                     # right side ordered by its neighbours' rows (fewer crossings)
    bary <- vapply(Rv, function(v) { nb <- intersect(adj[[v]], Lv); if (length(nb)) mean(rowL[match(nb, Lv)]) else Inf }, 0)
    o <- order(bary, seq_along(Rv)); rowR[o] <- NA
    free <- seq_len(rows); for (j in o) { k <- free[which.min(abs(free - min(bary[j], rows)))]; rowR[j] <- k; free <- setdiff(free, k) }
  }
  free <- setdiff(seq_len(rows), rowR)
  rowR[is.na(rowR)] <- free[seq_len(sum(is.na(rowR)))]
  Hg <- (rows - 1) * gap + 2 * R
  ux <- uy <- rep(NA_real_, n)
  ux[Lv] <- 0; ux[Rv] <- 1
  uy[Lv] <- (rows - rowL) * gap; uy[Rv] <- (rows - rowR) * gap
} else if (lay_kind == "circle") {
  a <- (90 - 360 * (seq_len(n) - 1) / n) * pi / 180; ux <- cos(a); uy <- sin(a)
} else if (lay_kind == "spring") {                             # Fruchterman-Reingold from a circle (deterministic)
  a <- (90 - 360 * (seq_len(n) - 1) / n) * pi / 180; P <- cbind(cos(a), sin(a)); k <- sqrt(4 / n)
  for (it in 1:400) {
    D <- matrix(0, n, 2)
    for (i in seq_len(n)) {
      d <- t(P[i, ] - t(P)); dist <- pmax(sqrt(rowSums(d^2)), 1e-3)
      D[i, ] <- D[i, ] + colSums(d / dist * (k^2 / dist))
    }
    for (e in seq_len(m)) {
      d <- P[ea[e], ] - P[eb[e], ]; dist <- max(sqrt(sum(d^2)), 1e-3); f <- d / dist * dist^2 / k
      D[ea[e], ] <- D[ea[e], ] - f; D[eb[e], ] <- D[eb[e], ] + f
    }
    temp <- 0.1 * (1 - it / 400) + 0.002; len <- pmax(sqrt(rowSums(D^2)), 1e-9)
    P <- P + D / len * pmin(len, temp)
  }
  ux <- P[, 1]; uy <- P[, 2]
}
## key items, then the canvas height
key <- list()
add_key <- function(type, label, col = NULL, fill = NULL) key[[length(key) + 1]] <<- list(type = type, label = label, col = col, fill = fill)
acc <- nature_pal[["blue"]]
f_orange <- tint(nature_pal[["orange"]], 0.35); f_purple <- tint(nature_pal[["purple"]], 0.35); f_blue <- tint(nature_pal[["blue"]], 0.3)
if (TASK == "matching") { add_key("edge", "Matched edge", acc)
  if (!is.null(res$S)) { add_key("vertex", "Set S", fill = f_orange); add_key("vertex", "Its neighbours N(S)", fill = f_purple) } }
if (TASK == "euler") {
  if (!is.null(res$trail_v)) { add_key("vertex", "Start", fill = f_blue); if (res$kind == "trail") add_key("vertex", "End", fill = f_orange)
    add_key("text", "1, 2, ... order of the edges") } else if (length(res$odd)) add_key("vertex", "Odd degree", fill = f_orange) }
if (TASK == "hamilton" && !is.null(res$seq_v)) { add_key("edge", if (!is.null(res$cycle)) "Hamiltonian cycle" else "Hamiltonian path", acc)
  add_key("vertex", "Start", fill = f_blue); if (is.null(res$cycle)) add_key("vertex", "End", fill = f_orange) }
if (TASK == "bipartite") { if (bip) { add_key("vertex", "Side 1", fill = f_blue); add_key("vertex", "Side 2", fill = f_orange) }
  else add_key("edge", paste0("Odd cycle (", length(odd_cyc), " vertices)"), acc) }
if (TASK == "cut") { if (length(res$bridge)) add_key("edge", "Bridge", acc); if (length(res$art)) add_key("vertex", "Cut vertex", fill = f_orange) }
key_pt <- NATURE$small_pt; key_h <- if (length(key)) 6 else 0
if (lay_kind == "two columns") H <- Hg + 2 * MARGIN + key_h + 1 else H <- if (W > 100) 95 else 75
H <- ceiling(max(H, 30))
## fit the layout into the drawing area, keeping its aspect (two columns: fixed rows)
area <- c(x0 = MARGIN + R, x1 = W - MARGIN - R, y0 = key_h + MARGIN + R, y1 = H - MARGIN - R)
if (lay_kind == "two columns") {
  colx <- if (W < 100) c(W * 0.3, W * 0.7) else c(W * 0.35, W * 0.65)
  vx <- ifelse(ux == 0, colx[1], colx[2]); vy <- area[["y0"]] + uy
} else {
  rx <- range(ux); ry <- range(uy); sx_ <- max(diff(rx), 1e-9); sy_ <- max(diff(ry), 1e-9)
  scx <- (area[["x1"]] - area[["x0"]]) / sx_; scy <- (area[["y1"]] - area[["y0"]]) / sy_
  if (lay_kind == "spring") {                                   # a spring layout has no true shape: fill the area,
    scx <- min(scx, 3 * scy); scy <- min(scy, 3 * scx)          # stretching one way at most 3 times the other
  } else scx <- scy <- min(scx, scy)                            # circle and given positions keep their shape
  vx <- (area[["x0"]] + area[["x1"]]) / 2 + (ux - mean(rx)) * scx
  vy <- (area[["y0"]] + area[["y1"]]) / 2 + (uy - mean(ry)) * scy
}
if (lay_kind %in% c("circle", "spring") && n > 1) {          # push apart vertices that would sit too close
  need <- 2 * R + 2.5
  for (it in 1:400) {
    moved <- FALSE
    for (i in 1:(n - 1)) for (j in (i + 1):n) {
      dx <- vx[j] - vx[i]; dy <- vy[j] - vy[i]; d <- sqrt(dx^2 + dy^2)
      if (d < need) { if (d < 1e-6) { dx <- 1; dy <- 0; d <- 1 }
        sh <- (need - d) / 2 + 0.01; vx[i] <- vx[i] - dx / d * sh; vy[i] <- vy[i] - dy / d * sh
        vx[j] <- vx[j] + dx / d * sh; vy[j] <- vy[j] + dy / d * sh; moved <- TRUE }
    }
    vx <- pmin(pmax(vx, area[["x0"]]), area[["x1"]]); vy <- pmin(pmax(vy, area[["y0"]]), area[["y1"]])
    if (!moved) break
  }
}
dmin <- min(dist(cbind(vx, vy)))
if (n > 1 && dmin < 2 * R + 0.8) stop("Two vertices would overlap at this size (closest centres ", round(dmin, 1),
  " mm apart). Use LAYOUT \"circle\" or \"spring\", or give positions further apart; nothing was saved.")

## ---- 5e. Draw -------------------------------------------------------------------------------
ink <- nature_pal[["ink"]]
paths <- list()                                                # each edge as a path trimmed at the node circles
grp_seen <- list()
for (e in seq_len(m)) {
  k <- key_pair[e]; i <- sum(key_pair[seq_len(e)] == k); tot <- mult[e]
  bend <- if (tot == 1) 0 else seq(-0.22, 0.22, length.out = tot)[i]
  if (ea[e] > eb[e]) bend <- -bend                              # same bow whichever way the pair was written
  d <- curve_df(vx[ea[e]], vy[ea[e]], vx[eb[e]], vy[eb[e]], bend = bend, n = 80)
  d0 <- sqrt((d$x - vx[ea[e]])^2 + (d$y - vy[ea[e]])^2); d1 <- sqrt((d$x - vx[eb[e]])^2 + (d$y - vy[eb[e]])^2)
  paths[[e]] <- d[d0 >= R & d1 >= R, ]
}
# order labels (Euler): beside the edge, on the side and at the point farthest from other marks
lab_pos <- NULL
if (any(!is.na(order_lab))) {
  allp <- do.call(rbind, lapply(seq_len(m), function(e) cbind(paths[[e]]$x, paths[[e]]$y, e)))
  placed <- matrix(numeric(), 0, 2); lab_pos <- data.frame(e = integer(), x = numeric(), y = numeric(), lab = character())
  for (e in order(order_lab)) {
    p <- paths[[e]]; best <- NULL; bs <- -Inf
    for (tt in c(0.5, 0.38, 0.62, 0.28, 0.72)) {
      j <- max(2, min(nrow(p) - 1, round(tt * nrow(p)))); tx <- p$x[j + 1] - p$x[j - 1]; ty <- p$y[j + 1] - p$y[j - 1]
      l <- sqrt(tx^2 + ty^2); nx <- -ty / l; ny <- tx / l
      for (sg in c(1, -1)) {
        cx <- p$x[j] + sg * 1.9 * nx; cy <- p$y[j] + sg * 1.9 * ny
        dl <- min(sqrt((allp[, 1] - cx)^2 + (allp[, 2] - cy)^2))
        dn <- min(sqrt((vx - cx)^2 + (vy - cy)^2)) - R
        dp <- if (nrow(placed)) min(sqrt((placed[, 1] - cx)^2 + (placed[, 2] - cy)^2)) - 2 else Inf
        inside <- cx > 1 && cx < W - 1 && cy > key_h + 1 && cy < H - 1
        sc <- min(dl, dn, dp) - if (inside) 0 else 10
        if (sc > bs) { bs <- sc; best <- c(cx, cy) }
      }
    }
    placed <- rbind(placed, best)
    lab_pos <- rbind(lab_pos, data.frame(e = e, x = best[1], y = best[2], lab = as.character(order_lab[e])))
  }
}
fill_of <- c(hall_S = f_orange, hall_N = f_purple, start = f_blue, end = f_orange, odd = f_orange,
             side1 = f_blue, side2 = f_orange, cut = f_orange)
fills <- ifelse(role == "", "white", fill_of[role])
L <- list()
for (e in order(hl_edge)) L[[length(L) + 1]] <- annotate("path", x = paths[[e]]$x, y = paths[[e]]$y,
  colour = if (hl_edge[e]) acc else nature_pal[["grey_mid"]], linewidth = pt_line(if (hl_edge[e]) 1 else 0.5))
for (i in seq_len(n)) { c1 <- circle_df(vx[i], vy[i], R)
  L[[length(L) + 1]] <- annotate("polygon", x = c1$x, y = c1$y, fill = fills[i], colour = ink, linewidth = pt_line(0.5)) }
L[[length(L) + 1]] <- mm_text(vx, vy, vs, pt = NATURE$text_pt)
if (!is.null(lab_pos)) L[[length(L) + 1]] <- mm_text(lab_pos$x, lab_pos$y, lab_pos$lab, pt = NATURE$small_pt)
# key: one row below the drawing
kx <- MARGIN; ky <- key_h / 2
for (it in key) {
  if (it$type == "edge") { L[[length(L) + 1]] <- annotate("segment", x = kx, xend = kx + 5, y = ky, yend = ky, colour = it$col,
                                                          linewidth = pt_line(1)); kx <- kx + 6 }
  if (it$type == "vertex") { c1 <- circle_df(kx + 1.6, ky, 1.6)
    L[[length(L) + 1]] <- annotate("polygon", x = c1$x, y = c1$y, fill = it$fill, colour = ink, linewidth = pt_line(0.5)); kx <- kx + 4.2 }
  L[[length(L) + 1]] <- mm_text(kx, ky, it$label, pt = key_pt, hjust = 0)
  kx <- kx + text_width_mm(it$label, key_pt) + 4
}
if (length(key) && kx - 4 > W - MARGIN) stop("The key does not fit on one line at ", W, " mm; nothing was saved.")
fig <- nature_canvas(W, H) + L

## ---- 5f. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_graph_", TASK)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_source(data.frame(vertex = vs, x_mm = round(vx, 3), y_mm = round(vy, 3), degree = deg, component = comp,
                        side = if (bip) side else NA, role = role),
             file.path("nature_figures", paste0(name, "_source_data_vertices.csv")))
write_source(data.frame(from = ed$from, to = ed$to, highlighted = hl_edge, order = order_lab),
             file.path("nature_figures", paste0(name, "_source_data_edges.csv")))

nm <- function(i) vs[i]
deg_txt <- function(i) paste0(nm(i), " (", deg[i], ")")
basic <- paste0("The graph has ", n, " vertices and ", m, " edges", if (has_par) " (parallel edges counted separately)" else "",
                if (nc > 1) paste0(" in ", nc, " connected components") else "", ". ")
res_txt <- switch(TASK,
  matching = paste0(
    if (res$perfect) paste0("A perfect matching: all ", n, " vertices are matched in ", res$size, " pairs. ")
    else paste0("A maximum matching has ", res$size, " edges (blue)", if (bip) paste0(" in this bipartite graph (left column ",
      res$nL, " vertices, right column ", res$nR, ")") else "", "; no matching is larger",
      if (bip) " (found by augmenting paths)" else " (exhaustive search)", ". "),
    if (!is.null(res$S)) paste0("No matching covers every vertex of the left column, because Hall's condition fails: the ",
      length(res$S), " vertices of S = {", paste(nm(sort(res$S)), collapse = ", "), "} are joined only to the ", length(res$NS),
      " vertices of N(S) = {", paste(nm(sort(res$NS)), collapse = ", "), "}, and |N(S)| < |S|. ") else
    if (bip && !res$perfect && res$size == res$nL) "Every vertex of the left column is matched (Hall's condition holds). " else ""),
  euler = if (!is.null(res$trail_v)) paste0("All ", m, " edges lie in one connected component and ",
      if (res$kind == "circuit") "every vertex has even degree, so the graph has an Euler circuit"
      else paste0("exactly two vertices have odd degree (", and_list(deg_txt(res$odd)), "), so it has an Euler trail between them, but no circuit"),
      ". One, found by Hierholzer's algorithm, is numbered 1 to ", m, " beside the edges, from ", nm(res$trail_v[1]),
      if (res$kind == "circuit") " back to itself" else paste0(" to ", nm(res$trail_v[length(res$trail_v)])), ": ",
      paste(nm(res$trail_v), collapse = "\u2013"), ". ")
    else paste0(if (!res$connected) "The edges lie in more than one connected component, so no single trail can use them all. " else "",
      if (length(res$odd) > 2) paste0(length(res$odd), " vertices have odd degree (", and_list(deg_txt(res$odd)),
        "); an Euler circuit needs none and an Euler trail exactly two, so the graph has neither. ") else ""),
  hamilton = if (!is.null(res$cycle)) paste0("A Hamiltonian cycle (blue), found by backtracking search, visits every vertex once: ",
      paste(nm(c(res$cycle, res$cycle[1])), collapse = "\u2013"), ". ")
    else paste0(if (nc > 1) "The graph is not connected, so it has no Hamiltonian cycle or path. " else
      paste0("An exhaustive backtracking search found no Hamiltonian cycle. ",
        if (!is.null(res$path)) paste0("It has a Hamiltonian path (blue): ", paste(nm(res$path), collapse = "\u2013"), ". ")
        else "It has no Hamiltonian path either. ")),
  bipartite = if (bip) paste0("Every edge joins side 1 (blue; ", and_list(nm(which(side == 1L))),
      ") to side 2 (orange; ", and_list(nm(which(side == 2L))), "), found by breadth-first two-colouring. ")
    else paste0("It contains a cycle with an odd number of vertices (blue; ",
      paste(nm(c(odd_cyc, odd_cyc[1])), collapse = "\u2013"), "), which cannot alternate between two sides. ",
      "It is a shortest odd cycle, found by breadth-first search. "),
  cut = paste0(if (length(res$art)) paste0("Cut vertices (orange), whose removal disconnects the graph: ", and_list(nm(res$art)), ". ")
      else "There is no cut vertex. ",
    if (length(res$bridge)) paste0("Bridges (blue), edges whose removal disconnects it: ",
      and_list(paste0(ed$from[res$bridge], "\u2013", ed$to[res$bridge])), ". ") else "There is no bridge. ",
    "Both found by depth-first search (Tarjan's low-link method)", if (has_par) "; parallel edges are never bridges" else "", ". "))
title <- switch(TASK,
  matching = if (!is.null(res$S)) paste0("No matching covers the left column of ", GRAPH_OF) else
    paste0(if (res$perfect) "A perfect matching of " else "A maximum matching of ", GRAPH_OF),
  euler = if (!is.null(res$trail_v)) paste0("An Euler ", res$kind, " of ", GRAPH_OF) else paste0(cap1(GRAPH_OF), " has no Euler trail"),
  hamilton = if (!is.null(res$cycle)) paste0("A Hamiltonian cycle of ", GRAPH_OF) else paste0(cap1(GRAPH_OF), " has no Hamiltonian cycle"),
  bipartite = if (bip) paste0(cap1(GRAPH_OF), " is bipartite") else paste0(cap1(GRAPH_OF), " is not bipartite"),
  cut = paste0("Cut vertices and bridges of ", GRAPH_OF))
legend_txt <- paste0("Fig. | ", title, ". ", basic, res_txt,
  if (lay_kind == "two columns") "Vertices are drawn in two columns, one per side. " else "",
  if (demo) "Made-up example." else "")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
