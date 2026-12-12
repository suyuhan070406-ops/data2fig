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
  stop("D2F-E1001: ", "TASK must be one of ", paste0("\"", TASKS, "\"", collapse = ", "), "; nothing was saved.")
demo <- is.null(GRAPH_OF) && identical(EDGES,
  "Ana-P1, Ana-P2, Ben-P1, Ben-P2, Cai-P1, Cai-P2, Dev-P2, Dev-P3, Dev-P4, Eli-P4, Eli-P5")
if (is.null(GRAPH_OF)) GRAPH_OF <- if (demo) "five students and the projects each of them can take" else "the graph"
and_list <- function(v) if (length(v) < 2) v else paste(paste(v[-length(v)], collapse = ", "), "and", v[length(v)])
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
nw <- function(k, word, plural = paste0(word, "s")) paste(k, if (k == 1) word else plural)   # "1 edge", "2 edges"

## ---- 5a. Read the edges and check them -----------------------------------------
if (is.data.frame(EDGES)) {
  if (!all(c("from", "to") %in% names(EDGES))) stop("D2F-E1001: ", "EDGES as a data frame needs columns from and to; nothing was saved.")
  ed <- data.frame(from = trimws(as.character(EDGES$from)), to = trimws(as.character(EDGES$to)))
} else if (is.character(EDGES)) {
  parts <- trimws(unlist(strsplit(paste(EDGES, collapse = ","), ",", fixed = TRUE))); parts <- parts[nzchar(parts)]
  pr <- strsplit(parts, "-", fixed = TRUE)
  bad <- parts[lengths(pr) != 2 | vapply(pr, function(p) length(p) != 2 || any(!nzchar(trimws(p))), TRUE)]
  if (length(bad)) stop("D2F-E2005: ", "Each edge must be written u-v (one hyphen, names on both sides); these are not: ",
                        paste(bad, collapse = "; "), "; nothing was saved.")
  ed <- data.frame(from = trimws(vapply(pr, `[`, "", 1)), to = trimws(vapply(pr, `[`, "", 2)))
} else stop("D2F-E1001: ", "EDGES must be text such as \"a-b, b-c\" or a data frame with columns from and to; nothing was saved.")
if (!nrow(ed)) stop("D2F-E2005: ", "EDGES has no edges; nothing was saved.")
if (any(ed$from == ed$to))
  stop("D2F-E2005: ", "Loops (an edge from a vertex to itself) are not drawn by this template: ",
       paste(unique(ed$from[ed$from == ed$to]), collapse = ", "), "; nothing was saved.")
vs <- unique(c(rbind(ed$from, ed$to)))
if (!is.null(VERTICES)) {
  VERTICES <- trimws(as.character(VERTICES))
  miss <- setdiff(vs, VERTICES)
  if (length(miss)) stop("D2F-E1001: ", "VERTICES must list every vertex in EDGES; missing: ", paste(miss, collapse = ", "), "; nothing was saved.")
  if (anyDuplicated(VERTICES)) stop("D2F-E1001: ", "VERTICES lists a name twice; nothing was saved.")
  vs <- VERTICES
}
n <- length(vs); m <- nrow(ed)
if (n > 40) stop("D2F-E4003: ", n, " vertices: more than 40 cannot be drawn legibly at this size; nothing was saved.")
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
if (!is.null(START) && !START %in% vs) stop("D2F-E1001: ", "START (", START, ") is not a vertex of the graph; nothing was saved.")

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
if (!bip && !is.null(SIDES))
  stop("D2F-E1001: ", "SIDES is given, but the graph is not bipartite (it has an odd cycle), so it has no two sides; nothing was saved.")
if (bip && !is.null(SIDES)) {                                  # the user's left column
  SIDES <- trimws(as.character(SIDES)); bad <- setdiff(SIDES, vs)
  if (length(bad)) stop("D2F-E1001: ", "SIDES names vertices that are not in the graph: ", paste(bad, collapse = ", "), "; nothing was saved.")
  left <- vs %in% SIDES
  if (any(left[ea] == left[eb]))
    stop("D2F-E1001: ", "SIDES does not split the graph into two sides with every edge between them; nothing was saved.")
  side <- ifelse(left, 1L, 2L)
} else if (bip) {                                              # in each connected part, the side holding the first
  for (cc in seq_len(nc)) {                                    # vertex of most edges (u in u-v) goes left
    vv <- which(comp == cc); if (length(vv) == 1) { side[vv] <- 1L; next }   # an isolated vertex: left column
    ee <- which(comp[ea] == cc); s1 <- side[vv[1]]
    a1 <- sum(side[ea[ee]] == s1)                              # edges written from s1's side
    left_col <- if (a1 >= length(ee) - a1) s1 else 3L - s1
    side[vv] <- ifelse(side[vv] == left_col, 1L, 2L)
  }
}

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
  } else {                                                     # Edmonds' blossom algorithm (any graph)
    mt <- rep(0L, n); pp <- rep(0L, n); base <- seq_len(n); used <- rep(FALSE, n); blos <- rep(FALSE, n)
    lca <- function(a, b) {
      u2 <- rep(FALSE, n)
      repeat { a <- base[a]; u2[a] <- TRUE; if (mt[a] == 0L) break; a <- pp[mt[a]] }
      repeat { b <- base[b]; if (u2[b]) return(b); b <- pp[mt[b]] }
    }
    mark_path <- function(v, b, child) {
      while (base[v] != b) { blos[base[v]] <<- TRUE; blos[base[mt[v]]] <<- TRUE; pp[v] <<- child; child <- mt[v]; v <- pp[mt[v]] }
    }
    find_path <- function(root) {
      used[] <<- FALSE; pp[] <<- 0L; base <<- seq_len(n); used[root] <<- TRUE; q <- root
      while (length(q)) {
        v <- q[1]; q <- q[-1]
        for (to in adj[[v]]) {
          if (base[v] == base[to] || mt[v] == to) next
          if (to == root || (mt[to] != 0L && pp[mt[to]] != 0L)) {
            cb <- lca(v, to); blos[] <<- FALSE; mark_path(v, cb, to); mark_path(to, cb, v)
            for (i in seq_len(n)) if (blos[base[i]]) { base[i] <<- cb; if (!used[i]) { used[i] <<- TRUE; q <- c(q, i) } }
          } else if (pp[to] == 0L) {
            pp[to] <<- v
            if (mt[to] == 0L) return(to)
            used[mt[to]] <<- TRUE; q <- c(q, mt[to])
          }
        }
      }
      0L
    }
    for (v in seq_len(n)) if (mt[v] == 0L) {
      t1 <- find_path(v)
      while (t1 != 0L) { pv <- pp[t1]; ppv <- mt[pv]; mt[t1] <- pv; mt[pv] <- t1; t1 <- ppv }
    }
    mate <- ifelse(mt == 0L, NA_integer_, mt)
    stopifnot(all(is.na(mate) | mate[ifelse(is.na(mate), 1L, mate)] == seq_len(n)))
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
      stop("D2F-E1001: ", "An Euler trail must start at an odd-degree vertex (", and_list(vs[odd]), "); START is ", vs[s], "; nothing was saved.")
    if (deg[s] == 0) stop("D2F-E2005: ", "START (", vs[s], ") has no edges; nothing was saved.")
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
  if (n < 3) stop("D2F-E3001: ", "A Hamiltonian cycle needs at least 3 vertices; nothing was saved.")
  nb <- if (bip) c(sum(side == 1L), sum(side == 2L)) else NULL
  res$why_none <- if (nc > 1) "disconnected" else if (bip && nb[1] != nb[2]) "unbalanced" else NULL
  res$path_impossible <- nc > 1 || (bip && abs(nb[1] - nb[2]) > 1)
  if (n > 20 && is.null(res$why_none))
    stop("D2F-E2005: ", "Hamiltonian cycles are found by exhaustive search here, which is too slow for more than 20 vertices; ",
         "nothing was saved.")
  steps <- 0; LIMIT <- 3e6
  ham <- function(path, vis, cycle) {
    steps <<- steps + 1; if (steps > LIMIT) stop("D2F-E1001: ", "The exhaustive search for a Hamiltonian ", if (cycle) "cycle" else "path",
      " passed ", LIMIT, " steps without finishing; this graph is too large for it; nothing was saved.")
    u <- path[length(path)]
    if (length(path) == n) return(if (!cycle || path[1] %in% adj[[u]]) path else NULL)
    for (w in adj[[u]]) if (!vis[w]) { vis[w] <- TRUE; r <- ham(c(path, w), vis, cycle); if (!is.null(r)) return(r); vis[w] <- FALSE }
    NULL
  }
  s <- if (!is.null(START)) match(START, vs) else 1L
  vis <- rep(FALSE, n); vis[s] <- TRUE
  res$cycle <- if (is.null(res$why_none)) ham(s, vis, TRUE) else NULL
  res$path <- NULL
  if (is.null(res$cycle) && !res$path_impossible && n <= 20) for (s2 in c(s, setdiff(seq_len(n), s))) {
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
  if (!all(c("vertex", "x", "y") %in% names(lay))) stop("D2F-E1001: ", "LAYOUT as a data frame needs columns vertex, x and y; nothing was saved.")
  miss <- setdiff(vs, as.character(lay$vertex))
  if (length(miss)) stop("D2F-E1001: ", "LAYOUT has no position for: ", paste(miss, collapse = ", "), "; nothing was saved.")
  given <- cbind(as.numeric(lay$x[match(vs, lay$vertex)]), as.numeric(lay$y[match(vs, lay$vertex)])); asked <- "given"
} else {
  if (!is.character(lay) || length(lay) != 1 || !lay %in% c("auto", "circle", "two columns", "spring"))
    stop("D2F-E1001: ", "LAYOUT must be \"auto\", \"circle\", \"two columns\", \"spring\" or a data frame (vertex, x, y); nothing was saved.")
  if (lay == "two columns" && !bip) stop("D2F-E1001: ", "LAYOUT \"two columns\" needs a bipartite graph; this one is not; nothing was saved.")
  asked <- lay
}
lab_w <- text_width_mm(vs, NATURE$text_pt)
R <- max(2.6, max(lab_w) / 2 + 0.7)                            # node radius: the name fits inside
if (R > 4.5) stop("D2F-E4003: ", "Vertex names up to about 5 characters fit inside the circles; the longest here is \"",
                  vs[which.max(lab_w)], "\". Use shorter names (a key can be given in the legend); nothing was saved.")
W <- if (n > 18) 183 else 89; MARGIN <- 2
sp_ <- fig_spec(); max_h <- if (sp_$target == "document") sp_$max_height_mm / sp_$zoom else NATURE$max_height_mm
lay_kind <- asked
if (bip && (asked == "two columns" || (asked == "auto" && TASK %in% c("matching", "bipartite")))) {
  Lv <- which(side == 1L); Rv <- which(side == 2L); rows <- max(length(Lv), length(Rv))
  gap <- max(2 * R + 3, 7)
  if ((rows - 1) * gap + 2 * R + 2 * MARGIN + 7 > max_h) gap <- 2 * R + 1.5            # tighter rows
  if ((rows - 1) * gap + 2 * R + 2 * MARGIN + 7 > max_h) {
    if (asked == "two columns") stop("D2F-E2001: ", rows, " vertices on one side do not fit in two columns within the ", max_h,
      " mm height limit; use LAYOUT \"spring\" or \"circle\"; nothing was saved.")
    lay_kind <- "auto"                                         # fall back to the free layouts below
  } else lay_kind <- "two columns"
}
if (lay_kind == "two columns") {
  rowL <- seq_along(Lv) + (rows - length(Lv)) %/% 2; rowR <- rep(NA_integer_, length(Rv))
  if (TASK == "matching") {                                    # matched partners on the same row
    for (i in seq_along(Lv)) if (!is.na(mate[Lv[i]])) rowR[match(mate[Lv[i]], Rv)] <- rowL[i]
  } else {                                                     # right side ordered by its neighbours' rows (fewer crossings)
    bary <- vapply(Rv, function(v) { nb <- intersect(adj[[v]], Lv); if (length(nb)) mean(rowL[match(nb, Lv)]) else Inf }, 0)
    free <- seq_len(rows); for (j in order(bary, seq_along(Rv))) { k <- free[which.min(abs(free - min(bary[j], rows)))]; rowR[j] <- k; free <- setdiff(free, k) }
  }
  free <- setdiff(seq_len(rows), rowR); rowR[is.na(rowR)] <- free[seq_len(sum(is.na(rowR)))]
  Hg <- (rows - 1) * gap + 2 * R
  ux <- uy <- rep(NA_real_, n); ux[Lv] <- 0; ux[Rv] <- 1
  uy[Lv] <- (rows - rowL) * gap; uy[Rv] <- (rows - rowR) * gap
}
# free layouts: a circle, or a spring layout (Fruchterman-Reingold with a pull to the centre) started from a
# circle; several vertex orders are tried and the drawing with no edge passing behind a vertex and the fewest
# crossings is kept
on_circle <- function(ord) { a <- (90 - 360 * (seq_len(n) - 1) / n) * pi / 180; P <- matrix(0, n, 2); P[ord, ] <- cbind(cos(a), sin(a)); P }
spring_from <- function(ord) {
  P <- on_circle(ord); k <- sqrt(4 / n)
  for (it in 1:300) {
    D <- matrix(0, n, 2)
    for (i in seq_len(n)) { d <- t(P[i, ] - t(P)); dist <- pmax(sqrt(rowSums(d^2)), 1e-3); D[i, ] <- colSums(d / dist * (k^2 / dist)) }
    for (e in seq_len(m)) { d <- P[ea[e], ] - P[eb[e], ]; dist <- max(sqrt(sum(d^2)), 1e-3); f <- d / dist * dist^2 / k
      D[ea[e], ] <- D[ea[e], ] - f; D[eb[e], ] <- D[eb[e], ] + f }
    D <- D - 0.15 * P / k                                       # gravity keeps parts and isolated vertices together
    temp <- 0.1 * (1 - it / 300) + 0.002; len <- pmax(sqrt(rowSums(D^2)), 1e-9); P <- P + D / len * pmin(len, temp)
  }
  P
}
bfs_from <- function(s0) { o <- integer(0); for (st in c(s0, seq_len(n))) if (!st %in% o) { q <- st; o <- c(o, st)
  while (length(q)) { u <- q[1]; q <- q[-1]; for (w in adj[[u]]) if (!w %in% o) { o <- c(o, w); q <- c(q, w) } } }; o }
orders <- unique(list(seq_len(n), bfs_from(1L), rev(seq_len(n)), order(-deg, seq_len(n)), bfs_from(which.max(deg)),
                      { b <- bfs_from(1L); c(b[c(TRUE, FALSE)], b[c(FALSE, TRUE)]) }))
cands <- list()
if (lay_kind == "given") cands <- list(list(P = given, kind = "given"))
if (lay_kind == "circle") cands <- list(list(P = on_circle(seq_len(n)), kind = "circle"))   # the user's vertex order
if (lay_kind %in% c("spring", "auto")) for (o in orders) cands[[length(cands) + 1]] <- list(P = spring_from(o), kind = "spring")
if (lay_kind == "auto") for (o in orders[seq_len(min(2, length(orders)))]) cands[[length(cands) + 1]] <- list(P = on_circle(o), kind = "circle")
## key items, then the canvas height
key <- list()
add_key <- function(type, label, col = NULL, fill = NULL) key[[length(key) + 1]] <<- list(type = type, label = label, col = col, fill = fill)
acc <- nature_pal[["blue"]]
f_orange <- tint(nature_pal[["orange"]], 0.35); f_purple <- tint(nature_pal[["purple"]], 0.35); f_blue <- tint(nature_pal[["blue"]], 0.3)
if (TASK == "matching") { add_key("edge", "Matched edge", acc)
  if (!is.null(res$S)) { add_key("vertex", "Set S", fill = f_orange); add_key("vertex", "Its neighbours N(S)", fill = f_purple) } }
if (TASK == "euler") {
  if (!is.null(res$trail_v)) { add_key("vertex", "Start", fill = nature_pal[["grey_dark"]]); if (res$kind == "trail") add_key("vertex", "End", fill = f_orange)
    add_key("text", "1, 2, ... order of the edges") } else if (length(res$odd)) add_key("vertex", "Odd degree", fill = f_orange) }
if (TASK == "hamilton" && !is.null(res$seq_v)) { add_key("edge", if (!is.null(res$cycle)) "Hamiltonian cycle" else "Hamiltonian path", acc)
  add_key("vertex", "Start", fill = nature_pal[["grey_dark"]]); if (is.null(res$cycle)) add_key("vertex", "End", fill = f_orange) }
if (TASK == "bipartite") { if (bip) { add_key("vertex", "Side 1", fill = f_blue); add_key("vertex", "Side 2", fill = f_orange) }
  else add_key("edge", paste0("Odd cycle (", length(odd_cyc), " vertices)"), acc) }
if (TASK == "cut") { if (length(res$bridge)) add_key("edge", "Bridge", acc); if (length(res$art)) add_key("vertex", "Cut vertex", fill = f_orange) }
key_pt <- NATURE$small_pt; key_h <- if (length(key)) 6 else 0
if (lay_kind == "two columns") H <- Hg + 2 * MARGIN + key_h + 1 else H <- if (W > 100) 95 else 75
H <- ceiling(max(H, 30))
## fit each candidate into the drawing area, push apart vertices that sit too close, and score it
area <- c(x0 = MARGIN + R, x1 = W - MARGIN - R, y0 = key_h + MARGIN + R, y1 = H - MARGIN - R)
fit_mm <- function(P, kind) {
  rx <- range(P[, 1]); ry <- range(P[, 2]); sx_ <- max(diff(rx), 1e-9); sy_ <- max(diff(ry), 1e-9)
  scx <- (area[["x1"]] - area[["x0"]]) / sx_; scy <- (area[["y1"]] - area[["y0"]]) / sy_
  if (kind == "spring") { scx <- min(scx, 3 * scy); scy <- min(scy, 3 * scx) } else scx <- scy <- min(scx, scy)
  x <- (area[["x0"]] + area[["x1"]]) / 2 + (P[, 1] - mean(rx)) * scx; y <- (area[["y0"]] + area[["y1"]]) / 2 + (P[, 2] - mean(ry)) * scy
  if (kind != "given" && n > 1) {
    need <- 2 * R + 2.5
    for (it in 1:300) {
      moved <- FALSE
      for (i in 1:(n - 1)) for (j in (i + 1):n) {
        dx <- x[j] - x[i]; dy <- y[j] - y[i]; d <- sqrt(dx^2 + dy^2)
        if (d < need) { if (d < 1e-6) { dx <- 1; dy <- 0; d <- 1 }
          sh <- (need - d) / 2 + 0.01; x[i] <- x[i] - dx / d * sh; y[i] <- y[i] - dy / d * sh
          x[j] <- x[j] + dx / d * sh; y[j] <- y[j] + dy / d * sh; moved <- TRUE }
      }
      x <- pmin(pmax(x, area[["x0"]]), area[["x1"]]); y <- pmin(pmax(y, area[["y0"]]), area[["y1"]])
      if (!moved) break
    }
  }
  cbind(x, y)
}
bend0 <- vapply(seq_len(m), function(e) { k <- key_pair[e]; i <- sum(key_pair[seq_len(e)] == k); tot <- mult[e]
  b <- if (tot == 1) 0 else seq(-0.22, 0.22, length.out = tot)[i]; if (ea[e] > eb[e]) -b else b }, 0)
edge_pts <- function(V, e, b) curve_df(V[ea[e], 1], V[ea[e], 2], V[eb[e], 1], V[eb[e], 2], bend = b, n = 60)
passes <- function(V, e, b) {                                  # vertices (not its ends) that edge e runs behind
  d <- edge_pts(V, e, b); others <- setdiff(seq_len(n), c(ea[e], eb[e]))
  others[vapply(others, function(w) min(sqrt((d$x - V[w, 1])^2 + (d$y - V[w, 2])^2)) < R + 0.6, TRUE)]
}
crossings <- function(V) {
  if (m < 2) return(0); cnt <- 0
  for (a1 in 1:(m - 1)) for (a2 in (a1 + 1):m) {
    if (length(intersect(c(ea[a1], eb[a1]), c(ea[a2], eb[a2])))) next
    p <- V[ea[a1], ]; r <- V[eb[a1], ] - p; q <- V[ea[a2], ]; s2 <- V[eb[a2], ] - q
    den <- r[1] * s2[2] - r[2] * s2[1]; if (abs(den) < 1e-12) next
    t1 <- ((q - p)[1] * s2[2] - (q - p)[2] * s2[1]) / den; u1 <- ((q - p)[1] * r[2] - (q - p)[2] * r[1]) / den
    if (t1 > 0 && t1 < 1 && u1 > 0 && u1 < 1) cnt <- cnt + 1
  }
  cnt
}
if (lay_kind == "two columns") {
  colx <- if (W < 100) c(W * 0.3, W * 0.7) else c(W * 0.35, W * 0.65)
  V <- cbind(ifelse(ux == 0, colx[1], colx[2]), area[["y0"]] + uy); bend_e <- bend0; lay_used <- "two columns"
} else {
  best <- NULL
  for (cd in cands) {
    V <- fit_mm(cd$P, cd$kind)
    if (n > 1 && min(dist(V)) < 2 * R + 0.8) next
    nconf <- sum(vapply(seq_len(m), function(e) length(passes(V, e, bend0[e])), 0))
    sc <- nconf * 1000 + crossings(V)
    if (is.null(best) || sc < best$sc) best <- list(V = V, sc = sc, kind = cd$kind)
  }
  if (is.null(best)) stop("D2F-E1001: ", "Two vertices would overlap at this size. Use LAYOUT \"circle\" or \"spring\", or give positions ",
                          "further apart; nothing was saved.")
  V <- best$V; lay_used <- best$kind; bend_e <- bend0
  for (e in seq_len(m)) if (length(passes(V, e, bend_e[e]))) {   # bow an edge that runs behind a vertex
    for (b in c(0.2, -0.2, 0.35, -0.35, 0.5, -0.5)) if (!length(passes(V, e, b))) { bend_e[e] <- b; break }
  }
  bad <- which(vapply(seq_len(m), function(e) length(passes(V, e, bend_e[e])) > 0, TRUE))
  if (length(bad)) stop("D2F-E2005: ", "Edge ", ed$from[bad[1]], "-", ed$to[bad[1]], " would run behind vertex ", vs[passes(V, bad[1], bend_e[bad[1]])[1]],
    " and look like two edges. Give positions with LAYOUT (a data frame vertex, x, y)",
    if (lay_kind != "auto") " or try LAYOUT \"auto\"" else "", "; nothing was saved.")
}
vx <- V[, 1]; vy <- V[, 2]
n_cross <- crossings(V)

## ---- 5e. Draw -------------------------------------------------------------------------------
ink <- nature_pal[["ink"]]
paths <- list()                                                # each edge as a path trimmed at the node circles
grp_seen <- list()
for (e in seq_len(m)) {
  d <- curve_df(vx[ea[e]], vy[ea[e]], vx[eb[e]], vy[eb[e]], bend = bend_e[e], n = 80)
  d0 <- sqrt((d$x - vx[ea[e]])^2 + (d$y - vy[ea[e]])^2); d1 <- sqrt((d$x - vx[eb[e]])^2 + (d$y - vy[eb[e]])^2)
  paths[[e]] <- d[d0 >= R & d1 >= R, ]
}
# order labels (Euler): beside the edge, on the side and at the point farthest from other marks
lab_pos <- NULL
if (any(!is.na(order_lab))) {
  allp <- do.call(rbind, lapply(seq_len(m), function(e) cbind(paths[[e]]$x, paths[[e]]$y, e)))
  # a label belongs to its edge only if every other edge is clearly farther away than its own
  placed <- matrix(numeric(), 0, 2); lab_pos <- data.frame(e = integer(), x = numeric(), y = numeric(), lab = character())
  for (e in order(order_lab)) {
    p <- paths[[e]]; best <- NULL; bs <- -Inf
    for (tt in c(0.5, 0.38, 0.62, 0.28, 0.72)) {
      j <- max(2, min(nrow(p) - 1, round(tt * nrow(p)))); tx <- p$x[j + 1] - p$x[j - 1]; ty <- p$y[j + 1] - p$y[j - 1]
      l <- sqrt(tx^2 + ty^2); nx <- -ty / l; ny <- tx / l
      for (sg in c(1, -1)) {
        cx <- p$x[j] + sg * 1.9 * nx; cy <- p$y[j] + sg * 1.9 * ny
        oth <- allp[allp[, 3] != e, , drop = FALSE]
        dl <- if (nrow(oth)) min(sqrt((oth[, 1] - cx)^2 + (oth[, 2] - cy)^2)) - 1.9 else Inf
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
fill_of <- c(hall_S = f_orange, hall_N = f_purple, start = nature_pal[["grey_dark"]], end = f_orange, odd = f_orange,
             side1 = f_blue, side2 = f_orange, cut = f_orange)
fills <- ifelse(role == "", "white", fill_of[role])
L <- list()
for (e in order(hl_edge)) L[[length(L) + 1]] <- annotate("path", x = paths[[e]]$x, y = paths[[e]]$y,
  colour = if (hl_edge[e]) acc else nature_pal[["grey_mid"]], linewidth = pt_line(if (hl_edge[e]) 1 else 0.5))
for (i in seq_len(n)) { c1 <- circle_df(vx[i], vy[i], R)
  L[[length(L) + 1]] <- annotate("polygon", x = c1$x, y = c1$y, fill = fills[i], colour = ink, linewidth = pt_line(0.5)) }
for (i in seq_len(n)) L[[length(L) + 1]] <- mm_text(vx[i], vy[i], vs[i], pt = NATURE$text_pt,
                                                    colour = if (role[i] == "start") "white" else nature_pal[["ink"]])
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
if (length(key) && kx - 4 > W - MARGIN) stop("D2F-E4003: ", "The key does not fit on one line at ", W, " mm; nothing was saved.")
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
basic <- paste0("The graph has ", nw(n, "vertex", "vertices"), " and ", nw(m, "edge"), if (has_par) " (parallel edges counted separately)" else "",
                if (nc > 1) paste0(" in ", nc, " connected components") else "", ". ")
res_txt <- switch(TASK,
  matching = paste0(
    if (res$perfect) paste0("A perfect matching (blue): all ", n, " vertices are matched in ", res$size, " pairs, found by ",
      if (bip) "augmenting paths" else "Edmonds' blossom algorithm", ". ")
    else paste0("A maximum matching has ", nw(res$size, "edge"), " (blue)", if (bip) paste0(" in this bipartite graph (left column ",
      nw(res$nL, "vertex", "vertices"), ", right column ", res$nR, ")") else "", "; no matching is larger",
      if (bip) " (found by augmenting paths)" else " (found by Edmonds' blossom algorithm)", ". "),
    if (!is.null(res$S)) paste0("No matching covers every vertex of the left column, because Hall's condition fails: the ",
      nw(length(res$S), "vertex", "vertices"), " of S = {", paste(nm(sort(res$S)), collapse = ", "), "} ",
      if (length(res$NS)) paste0(if (length(res$S) == 1) "is" else "are", " joined only to the ", nw(length(res$NS), "vertex", "vertices"), " of N(S) = {",
        paste(nm(sort(res$NS)), collapse = ", "), "}") else paste(if (length(res$S) == 1) "is" else "are", "joined to no vertex"), ", and |N(S)| < |S|. ") else
    if (bip && !res$perfect && res$size == res$nL) "Every vertex of the left column is matched (Hall's condition holds). " else ""),
  euler = if (!is.null(res$trail_v)) paste0("All ", m, " edges lie in one connected component and ",
      if (res$kind == "circuit") "every vertex has even degree, so the graph has an Euler circuit"
      else paste0("exactly two vertices have odd degree (", and_list(deg_txt(res$odd)), "), so it has an Euler trail between them, but no circuit"),
      ". One, found by Hierholzer's algorithm, is numbered 1 to ", m, " beside the edges, from ", nm(res$trail_v[1]),
      if (res$kind == "circuit") " back to itself" else paste0(" to ", nm(res$trail_v[length(res$trail_v)])), ": ",
      paste(nm(res$trail_v), collapse = "\u2013"), ". ")
    else paste0(if (!res$connected) "The edges lie in more than one connected component, so no single trail can use them all. " else "",
      if (length(res$odd) > 2) paste0("Vertices ", and_list(nm(res$odd)), " have odd degree (", and_list(deg[res$odd]),
        "); an Euler circuit needs none and an Euler trail exactly two, so the graph has neither. ") else ""),
  hamilton = if (!is.null(res$cycle)) paste0("A Hamiltonian cycle (blue), found by backtracking search, visits every vertex once: ",
      paste(nm(c(res$cycle, res$cycle[1])), collapse = "\u2013"), ". ")
    else paste0(if (identical(res$why_none, "disconnected")) "The graph is not connected, so it has no Hamiltonian cycle or path. " else
      if (identical(res$why_none, "unbalanced")) paste0("The graph is bipartite with sides of ", sum(side == 1L), " and ", sum(side == 2L),
        " vertices; a Hamiltonian cycle alternates between the sides, so it needs equal sides and there is none. ",
        if (res$path_impossible) "A Hamiltonian path would need sides that differ by at most one, so there is none either. " else
        if (!is.null(res$path)) paste0("It has a Hamiltonian path (blue): ", paste(nm(res$path), collapse = "\u2013"), ". ") else
        if (n > 20) "A Hamiltonian path was not searched for (more than 20 vertices). " else "It has no Hamiltonian path either. ") else
      paste0("An exhaustive backtracking search found no Hamiltonian cycle. ",
        if (!is.null(res$path)) paste0("It has a Hamiltonian path (blue): ", paste(nm(res$path), collapse = "\u2013"), ". ")
        else "It has no Hamiltonian path either. ")),
  bipartite = if (bip) paste0("Every edge joins side 1 (blue; ", and_list(nm(which(side == 1L))),
      ") to side 2 (orange; ", and_list(nm(which(side == 2L))), "), found by breadth-first two-colouring. ")
    else paste0("It contains a cycle with an odd number of vertices (blue; ",
      paste(nm(c(odd_cyc, odd_cyc[1])), collapse = "\u2013"), "), which cannot alternate between two sides. ",
      "It is a shortest odd cycle, found by breadth-first search. "),
  cut = paste0(if (length(res$art)) paste0("Cut vertices (orange), whose removal ", if (nc > 1) "increases the number of connected components" else
      "disconnects the graph", ": ", and_list(nm(res$art)), ". ") else "There is no cut vertex. ",
    if (length(res$bridge)) paste0("Bridges (blue), edges whose removal ", if (nc > 1) "increases the number of components" else "disconnects it", ": ",
      and_list(paste0(ed$from[res$bridge], "\u2013", ed$to[res$bridge])), ". ") else "There is no bridge. ",
    "Both found by depth-first search (Tarjan's low-link method)", if (has_par) "; parallel edges are never bridges" else "", ". "))
title <- switch(TASK,
  matching = if (!is.null(res$S)) paste0("No matching covers the left column of ", GRAPH_OF) else
    paste0(if (res$perfect) "A perfect matching of " else "A maximum matching of ", GRAPH_OF),
  euler = if (!is.null(res$trail_v)) paste0("An Euler ", res$kind, " of ", GRAPH_OF) else paste0(cap1(GRAPH_OF), " has no Euler circuit or trail"),
  hamilton = if (!is.null(res$cycle)) paste0("A Hamiltonian cycle of ", GRAPH_OF) else paste0(cap1(GRAPH_OF), " has no Hamiltonian cycle"),
  bipartite = if (bip) paste0(cap1(GRAPH_OF), " is bipartite") else paste0(cap1(GRAPH_OF), " is not bipartite"),
  cut = paste0("Cut vertices and bridges of ", GRAPH_OF))
legend_txt <- paste0("Fig. | ", title, ". ", basic, res_txt,
  if (lay_used == "two columns") "Vertices are drawn in two columns, one per side. " else
    if (bip && TASK %in% c("matching", "bipartite") && identical(LAYOUT, "auto")) "The two sides are too many for two columns at this size, so a spring layout is used. " else "",
  if (n_cross > 0) paste0("In this drawing edges cross", if (n_cross <= 20) paste0(" ", nw(n_cross, "time")) else "",
                          "; crossings are not vertices. ") else "",
  if (demo) "Made-up example." else "")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
