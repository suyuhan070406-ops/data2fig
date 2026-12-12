## =========================================================================
##  5. The figure: a binary search tree built by inserting keys in order,
##     its in-order traversal (sorted) and one search path   (89 mm wide)
##     Nodes sit at their depth (rows) and their in-order rank (columns), so
##     a grey line drops each key straight onto the in-order traversal.
##     Edit KEYS (distinct numbers, in insertion order) and SEARCH_KEY to redraw.
## =========================================================================
KEYS   <- c(50, 30, 70, 20, 40, 60, 80, 35, 45, 65, 10, 85)
SEARCH_KEY <- 45
ink <- nature_pal[["ink"]]; signal <- nature_pal[["blue"]]

## ---- build the tree by repeated insertion (base R) --------------------------------
n <- length(KEYS)
if (anyDuplicated(KEYS)) stop("D2F-E1001: ", "KEYS must be distinct.")
left <- right <- parent <- rep(NA_integer_, n); depth <- integer(n)
for (i in seq_len(n)[-1]) {                           # node i holds KEYS[i]; node 1 is the root
  u <- 1L
  repeat {
    if (KEYS[i] < KEYS[u]) { if (is.na(left[u])) { left[u] <- i; break }; u <- left[u] }
    else { if (is.na(right[u])) { right[u] <- i; break }; u <- right[u] }
  }
  parent[i] <- u; depth[i] <- depth[u] + 1L
}
in_order <- function(u) if (is.na(u)) integer() else c(in_order(left[u]), u, in_order(right[u]))
ino <- in_order(1L)
if (!identical(KEYS[ino], sort(KEYS))) stop("D2F-E9002: ", "In-order traversal is not sorted: the tree is wrong.")
rank <- match(seq_len(n), ino)                         # column of each node
search_path <- function(k) {
  path <- integer(); u <- 1L
  while (!is.na(u)) {
    path <- c(path, u)
    if (k == KEYS[u]) break
    u <- if (k < KEYS[u]) left[u] else right[u]
  }
  path
}
sp <- search_path(SEARCH_KEY); found <- KEYS[sp[length(sp)]] == SEARCH_KEY

## ---- second, independent check -------------------------------------------------------
# (1) the same tree from the recursive definition: the first key is the root, the
#     smaller keys (in their order) form the left subtree, the larger ones the right
ref_parent <- function(k, p = NA_real_) {
  if (!length(k)) return(numeric())
  c(setNames(p, k[1]), ref_parent(k[k < k[1]], k[1]), ref_parent(k[k > k[1]], k[1]))
}
rp <- ref_parent(KEYS)
stopifnot(identical(unname(rp[as.character(KEYS)]), KEYS[parent]))
# (2) every node is greater than all ancestors it lies right of, smaller than the rest
for (v in seq_len(n)) { c_ <- v; a <- parent[v]
  while (!is.na(a)) { stopifnot(if (isTRUE(left[a] == c_)) KEYS[v] < KEYS[a] else KEYS[v] > KEYS[a])
                      c_ <- a; a <- parent[a] } }
# (3) a successful search visits exactly the ancestors of the target: depth + 1 comparisons
if (found) { anc <- sp[length(sp)]; while (!is.na(parent[anc[1]])) anc <- c(parent[anc[1]], anc)
             stopifnot(identical(anc, sp), length(sp) == depth[sp[length(sp)]] + 1L) }

## ---- layout from the canvas width and the tree height -------------------------------
W <- 89; M <- 1.5; R <- 2.8; G <- 9.5; CH <- 4.2; LINE <- 2.2
S <- (W - 2 * M) / n                                    # column width = array cell width
xcol <- function(j) M + S * (j - 0.5)                    # centred: equal side margins
top <- -1                                               # build downwards from 0, then shift
y_lab1 <- top - LINE / 2                                # insertion order, one line of text
y_root <- y_lab1 - LINE / 2 - 3.2 - R
y_ino  <- y_root - max(depth) * G - R - 4.5 - CH / 2
y_lab2 <- y_ino - CH / 2 - 0.7
y_key  <- y_lab2 - LINE - 0.6 - LINE / 2
H <- ceiling(-(y_key - LINE / 2 - 1) * 2) / 2
sh <- function(y) y + H

nodes <- data.frame(id = seq_len(n), x = xcol(rank), y = sh(y_root - depth * G), label = KEYS)
nodes$fill <- ifelse(nodes$id == sp[length(sp)] & found, tint(signal, 0.7), "white")
edges <- data.frame(from = parent[-1], to = 2:n)
edges$highlight <- edges$from %in% sp & edges$to %in% sp
cells <- function(y) annotate("rect", xmin = xcol(1:n) - S / 2, xmax = xcol(1:n) + S / 2,
                              ymin = y - CH / 2, ymax = y + CH / 2, fill = "white",
                              colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5))
rel <- ifelse(SEARCH_KEY < KEYS[sp], "<", ifelse(SEARCH_KEY > KEYS[sp], ">", "="))
steps <- paste(SEARCH_KEY, rel, KEYS[sp])
key_txt <- paste0("Search for ", SEARCH_KEY, ": ", paste(steps, collapse = ", "), " (",
                  length(sp), " comparisons", if (!found) ", not found", ")")
ring <- do.call(rbind, lapply(sp, function(u) transform(circle_df(nodes$x[u], nodes$y[u], R), id = u)))

fig_bst <- nature_canvas(W, H) +
  annotate("segment", x = nodes$x, xend = nodes$x, y = nodes$y - R, yend = sh(y_ino + CH / 2),
           colour = nature_pal[["grey_light"]], linewidth = pt_line(0.5)) +
  cells(sh(y_ino)) +
  mm_text(xcol(1:n), sh(y_ino), KEYS[ino]) +
  draw_graph(nodes, edges, r = R, accent = signal) +
  geom_path(data = ring, aes(x = x, y = y, group = id), colour = signal, linewidth = pt_line(1)) +
  mm_text(M, sh(y_lab1), paste0("Insertion order: ", paste(KEYS, collapse = ", ")),
          pt = NATURE$small_pt, hjust = 0) +
  mm_text(M, sh(y_lab2), "In-order traversal (sorted)", pt = NATURE$small_pt, hjust = 0, vjust = 1) +
  annotate("segment", x = M, xend = M + 4, y = sh(y_key), yend = sh(y_key), colour = signal,
           linewidth = pt_line(1)) +
  mm_text(M + 5, sh(y_key), key_txt, pt = NATURE$small_pt, hjust = 0)

nature_check(fig_bst, W, H)
save_nature(fig_bst, "fig_binary_search_tree", W, H)
write_csv_utf8(data.frame(key = KEYS, insertion_step = seq_len(n), parent_key = KEYS[parent],
                          side = ifelse(is.na(parent), "root", ifelse(KEYS < KEYS[parent], "left", "right")),
                          depth = depth, in_order_rank = rank, on_search_path = seq_len(n) %in% sp),
               file.path("nature_figures", "fig_binary_search_tree_source_data.csv"), row.names = FALSE)
write_text(paste0("Fig. | A binary search tree and its in-order traversal. Inserting the keys in the ",
  "order given at the top (each key moves left past larger keys and right past smaller ones until it ",
  "finds an empty place) builds a tree of height ", max(depth), ". Each node sits on the row of its ",
  "depth and in the column of its rank, so the grey lines drop every key onto the in-order traversal ",
  "(left subtree, node, right subtree), which lists the keys in increasing order. Blue, the search for ",
  SEARCH_KEY, ": it compares ", SEARCH_KEY, " with ", paste(KEYS[sp], collapse = ", "), " and ",
  if (found) paste0("finds it after ", length(sp), " comparisons, one per level from the root to depth ",
                    depth[sp[length(sp)]], ".")
  else paste0("stops after ", length(sp), " comparisons at an empty place: the key is absent.")),
  file.path("nature_figures", "fig_binary_search_tree_legend.txt"))
if (interactive()) print(fig_bst)
