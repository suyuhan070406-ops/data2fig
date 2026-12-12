## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your tree in Newick format (with branch lengths); NULL = built-in demo data (ape's bird.orders tree)


## =========================================================================
##  5. The figure: phylogeny of the 23 bird orders (Sibley and Ahlquist),
##     drawn as a rectangular phylogram on an mm canvas
##     Message: the orders split from one another early and quickly; every
##     internal node lies within the first third of the root-to-tip
##     distance (grey reference line), so long terminal branches dominate.
##                                                    (89 mm wide canvas)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("ape", quietly = TRUE))
  install.packages("ape", repos = cran_repos())
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = cran_repos())
demo <- is.null(DATA_FILE)
if (demo) {
  e <- new.env(); utils::data("bird.orders", package = "ape", envir = e)
  tree <- e$bird.orders
  message("Using the built-in demo data: ape::bird.orders")
} else {
  message("Reading the tree from ", normalizePath(DATA_FILE))
  tree <- ape::read.tree(DATA_FILE)
  if (inherits(tree, "multiPhylo")) stop("D2F-E2005: ", "The file holds several trees; keep one tree per file.")
}
if (is.null(tree$edge.length)) stop("D2F-E2005: ", "The tree has no branch lengths: a phylogram needs them.")
rooted <- ape::is.rooted(tree)
if (!rooted) message("The tree is unrooted; it is drawn rooted as in the file (at its first node).")
tree$tip.label <- gsub("_", " ", tree$tip.label)          # Newick writes spaces as underscores

## ---- 5a. Tree -> edge and node tables (identical in both modes) -----------
tree <- ape::reorder.phylo(tree, "cladewise")
n_tip <- length(tree$tip.label); n_node <- tree$Nnode; ed <- tree$edge
n_na <- sum(is.na(tree$edge.length))
message(sprintf("Tree: %d tips, %d internal nodes, %d edges; branch length missing in %d",
                n_tip, n_node, nrow(ed), n_na))
if (n_na > 0) stop("D2F-E2005: ", "Some branches have no length; a phylogram cannot place them.")
depth <- ape::node.depth.edgelength(tree)                 # distance from the root
yy <- numeric(n_tip + n_node)
tips <- ed[ed[, 2] <= n_tip, 2]                           # tips in cladewise order
yy[tips] <- rev(seq_len(n_tip))                           # first tip at the top
po <- ape::reorder.phylo(tree, "postorder")$edge
for (p in rev(unique(rev(po[, 1]))))                      # parents after all their children
  yy[p] <- mean(yy[ed[ed[, 1] == p, 2]])
edges <- data.frame(parent = ed[, 1], child = ed[, 2], length = tree$edge.length,
                    label = ifelse(ed[, 2] <= n_tip, tree$tip.label[pmin(ed[, 2], n_tip)], NA_character_))
nodes <- data.frame(node = seq_len(n_tip + n_node), depth = depth, y = yy)

## ---- 5b. One segment row per edge (the only part that differs by MODE) ----
if (MODE == "sql") {
  con <- duck_raw(edges)
  duckdb::duckdb_register(con, "nodes", nodes)
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM raw_data")$n
  seg <- DBI::dbGetQuery(con, "
    SELECT e.parent, e.child, e.label, CAST(e.length AS DOUBLE) AS length,
           p.depth AS x_parent, c.depth AS x_child, p.y AS y_parent, c.y AS y_child
    FROM raw_data e
    JOIN nodes p ON p.node = e.parent
    JOIN nodes c ON c.node = e.child
    WHERE e.length IS NOT NULL
    ORDER BY e.child")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- edges; n_in <- nrow(raw)
  raw <- raw[!is.na(raw$length), ]
  p <- nodes[match(raw$parent, nodes$node), ]; c <- nodes[match(raw$child, nodes$node), ]
  seg <- data.frame(parent = raw$parent, child = raw$child, label = raw$label,
                    length = as.numeric(raw$length), x_parent = p$depth, x_child = c$depth,
                    y_parent = p$y, y_child = c$y)
  seg <- seg[order(seg$child), ]
}
seg$parent <- as.integer(seg$parent); seg$child <- as.integer(seg$child)
rownames(seg) <- NULL
message(sprintf("[%s mode] edges read: %d, used: %d, excluded for missing length: %d",
                toupper(MODE), n_in, nrow(seg), n_in - nrow(seg)))

## ---- 5c. Statistics for the legend, scale bar, number format ---------------
tip_seg <- seg[seg$child <= n_tip, ]; int_nodes <- nodes[nodes$node > n_tip, ]
root_tip <- range(tip_seg$x_child)                       # root-to-tip distances
max_int <- max(int_nodes$depth)                          # deepest internal node
term_rng <- range(tip_seg$length); int_len <- seg$length[seg$child > n_tip]
sb <- c(1, 2, 5, 10, 20, 50, 100) * 10^floor(log10(max(root_tip)) - 1)
sb <- max(sb[sb <= max(root_tip) / 4])                   # scale bar: 1-2-5 value, about a quarter
dec <- max(0, 1 - floor(log10(sb) + 1e-9))               # one decimal below the scale bar's digit
fmt <- function(v) trimws(ifelse(v != 0 & round(v, dec) == 0, formatC(v, format = "fg", digits = 2),
                          formatC(v, format = "f", digits = dec)))
sb_txt <- trimws(formatC(sb, format = "fg", digits = 1))

## ---- 5d. Draw on an mm canvas ------------------------------------------------
W <- 89; M <- 1.5; GAP <- 1; LW <- 0.5 * 25.4 / 72      # LW: 0.5 pt line weight in mm
PITCH <- min(3.2, (NATURE$max_height_mm - 8.5) / max(1, n_tip - 1))   # tip spacing within 170 mm
PT_TIP <- min(NATURE$text_pt, floor(PITCH / 0.4 * 2) / 2)            # tip text shrinks with spacing
if (PT_TIP < NATURE$min_pt) stop("D2F-E1001: ", sprintf(paste0(
  "%d tips leave %.2f mm per tip within the %d mm height limit, too little for %g pt labels. ",
  "Split the tree into clades drawn side by side on a 183 mm canvas, or into separate figures."),
  n_tip, PITCH, NATURE$max_height_mm, NATURE$min_pt))
lab_w <- text_width_mm(tip_seg$label, PT_TIP)
edge_l <- M - LW / 2                                     # left ink edge: the root's vertical line
u <- min((W - edge_l - M - GAP - lab_w) / tip_seg$x_child)   # mm per unit: right margin = left margin
H <- ceiling(8.5 + (n_tip - 1) * PITCH - 1e-9)
y_top <- H - 2
to_x <- function(v) M + v * u
to_y <- function(r) y_top - (n_tip - r) * PITCH          # r: tip rank, n_tip at the top
hor <- data.frame(x = to_x(seg$x_parent), xend = to_x(seg$x_child), y = to_y(seg$y_child))
par_id <- sort(unique(seg$parent))                       # one vertical per node, lowest to highest child
ver <- data.frame(x = to_x(seg$x_parent[match(par_id, seg$parent)]),
                  y = to_y(as.numeric(tapply(seg$y_child, seg$parent, min))) - LW / 2,
                  yend = to_y(as.numeric(tapply(seg$y_child, seg$parent, max))) + LW / 2)
ref_ok <- min(root_tip) > max_int &&                      # no tip label would cross the line, and
  max_int < 0.75 * max(root_tip)                          # the nodes sit early enough to show it
y_bar <- to_y(1) - 4.5
bar_lab <- if (demo) paste0(sb_txt, " \u00b0C (\u0394*T*", md_sub("50H"), ")") else sb_txt
fig <- nature_canvas(W, H)
if (ref_ok) fig <- fig +
  annotate("segment", x = to_x(max_int), xend = to_x(max_int), y = to_y(1) - 1.5, yend = min(H - 0.5, to_y(n_tip) + 1),
           linewidth = pt_line(0.25), colour = nature_pal[["grey_mid"]], linetype = "22", lineend = "butt")
fig <- fig +
  geom_segment(data = ver, aes(x = x, xend = x, y = y, yend = yend), colour = nature_pal[["ink"]],
               linewidth = pt_line(0.5), lineend = "butt") +
  geom_segment(data = hor, aes(x = x, xend = xend, y = y, yend = y), colour = nature_pal[["ink"]],
               linewidth = pt_line(0.5), lineend = "butt") +
  mm_text(to_x(tip_seg$x_child) + GAP, to_y(tip_seg$y_child), tip_seg$label, pt = PT_TIP, hjust = 0) +
  annotate("segment", x = M, xend = M + sb * u, y = y_bar, yend = y_bar,
           linewidth = pt_line(0.5), colour = nature_pal[["ink"]], lineend = "butt") +
  mm_rich(M + sb * u + 1.2, y_bar - 0.27 * NATURE$small_pt * 25.4 / 72, bar_lab,   # bar at mid cap height
          pt = NATURE$small_pt, hjust = 0)

## ---- 5e. Check, save, source data, legend ---------------------------------
name <- paste0("fig_phylo_tree_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_csv_utf8(seg, file.path("nature_figures", paste0(name, "_source_data.csv")), row.names = FALSE)
un <- if (demo) " \u00b0C" else ""                      # unit of branch length
pct <- 100 * max_int / max(root_tip)                    # deepest internal node, % of root-to-tip
legend_txt <- paste0("Fig. | ",
  if (demo) "Phylogeny of the bird orders from DNA\u2013DNA hybridization. " else "Phylogenetic tree. ",
  "Rectangular phylogram of ", n_tip, " tips and ", n_node, " internal nodes",
  if (!rooted) ", rooted as in the file" else "", "; ",
  if (demo) paste0("the height of each node above the tips is the \u0394T50H (\u00b0C; the difference in ",
                   "median melting temperature between homoduplex and hybrid DNA) between the lineages it ",
                   "joins, with branch lengths calculated from Sibley and Ahlquist (1990, fig. 353); ",
                   "scale bar, ", sb_txt, " \u00b0C. ")
  else paste0("horizontal branch length is in the units of the tree file; scale bar, ", sb_txt, " units. "),
  "Vertical lines carry no length. ",
  if (fmt(root_tip[1]) == fmt(root_tip[2])) paste0("Every tip lies ", fmt(root_tip[1]), un, " from the root")
  else paste0("Tips lie ", fmt(root_tip[1]), "\u2013", fmt(root_tip[2]), un, " from the root"),
  ", whereas every internal node lies within ", fmt(max_int), un, " of it (",
  sprintf(if (pct > 99.5 && pct < 100) "%.1f%%" else "%.0f%%", pct), " of the way to the farthest tip",
  if (ref_ok) "; grey dashed line, the deepest internal node" else "", "); terminal branches are ",
  fmt(term_rng[1]), "\u2013", fmt(term_rng[2]), un, " long",
  if (length(int_len)) paste0(" and internal branches ", fmt(min(int_len)), "\u2013", fmt(max(int_len)), un)
  else "", ". ",
  if (demo) "Data: ape dataset bird.orders (Sibley and Ahlquist, Phylogeny and Classification of Birds; 1990)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
