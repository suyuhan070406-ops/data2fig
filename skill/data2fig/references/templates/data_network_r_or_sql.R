## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Network analysis: a, the network drawn with its modules; b, the degree distribution;
##  c, the most connected nodes (hubs).
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (the yeast protein interaction
                     # network of von Mering et al., 2002, from the R package igraphdata)
## Your CSV: one row per edge (an interaction, a connection), with two columns naming the two
## nodes. Edges are treated as undirected; repeated edges and self-loops are counted and dropped.
FROM_COL   <- "from"     # column: one end of the edge
TO_COL     <- "to"       # column: the other end
DRAW_MAX   <- 300        # panel a draws at most this many nodes: the most connected ones
TOP_HUBS   <- 10         # panel c lists this many hubs
## Wording (NULL = the demo wording, or neutral words)
NODES_NOUN <- NULL       # what a node is, plural, e.g. "proteins", "genes", "brain regions"
EDGES_NOUN <- NULL       # what an edge is, plural, e.g. "interactions"

## =========================================================================
##  5. The figure: network analysis of an undirected edge list.
##     a, the DRAW_MAX most connected nodes and the edges among them, coloured by
##     module (communities found by greedy modularity optimisation on the whole
##     network) and sized by degree; b, the degree distribution (fraction of nodes
##     with at least k edges, log scales); c, the TOP_HUBS most connected nodes.
##     Edges are cleaned (missing ends, self-loops, repeats) in SQL or R by MODE.
##     Demo message: a few hub proteins have far more interactions than most,
##     and the network falls into modules.                    (183 x 75 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("igraph", "patchwork")) if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  if (!requireNamespace("igraphdata", quietly = TRUE)) install.packages("igraphdata", repos = cran_repos())
  ye <- get(utils::data("yeast", package = "igraphdata", envir = environment()))
  ye <- suppressMessages(igraph::upgrade_graph(ye))
  input <- as.data.frame(igraph::as_edgelist(ye), stringsAsFactors = FALSE); names(input) <- c("from", "to")
  FROM_COL <- "from"; TO_COL <- "to"
  message("Using the built-in demo data: igraphdata::yeast (von Mering et al., 2002)")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(NODES_NOUN)) NODES_NOUN <- if (demo) "proteins" else "nodes"
if (is.null(EDGES_NOUN)) EDGES_NOUN <- if (demo) "interactions" else "edges"
if (!is.numeric(DRAW_MAX) || DRAW_MAX < 10 || DRAW_MAX > 1000) stop("D2F-E1001: ", "DRAW_MAX must be a number from 10 to 1000; nothing was saved.")
if (!is.numeric(TOP_HUBS) || TOP_HUBS < 3 || TOP_HUBS > 25) stop("D2F-E1001: ", "TOP_HUBS must be a number from 3 to 25; nothing was saved.")
need_cols <- function(have) { miss <- setdiff(c(FROM_COL, TO_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set FROM_COL and TO_COL at the top; nothing was saved.") }

## ---- 5a. Read and clean the edges (the only part that differs by MODE) --------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  if (!demo) DBI::dbExecute(con, sprintf(                         # node names as written ("1.50" stays "1.50"), as in R mode
    "CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], all_varchar = true)",
    gsub("'", "''", normalizePath(DATA_FILE))))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT CAST(%s AS VARCHAR) AS a, CAST(%s AS VARCHAR) AS b FROM raw_data",
                              qi(FROM_COL), qi(TO_COL)))
  cnt <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n_in, COUNT(*) FILTER (WHERE a IS NULL OR b IS NULL) AS n_na,
                                      COUNT(*) FILTER (WHERE a = b) AS n_loop FROM obs")
  ed <- DBI::dbGetQuery(con, "SELECT DISTINCT LEAST(a, b) AS u, GREATEST(a, b) AS v FROM obs
                              WHERE a IS NOT NULL AND b IS NOT NULL AND a <> b ORDER BY u, v")
  deg <- DBI::dbGetQuery(con, "WITH e AS (SELECT DISTINCT LEAST(a, b) AS u, GREATEST(a, b) AS v FROM obs
                                          WHERE a IS NOT NULL AND b IS NOT NULL AND a <> b)
                               SELECT node, COUNT(*) AS degree FROM (SELECT u AS node FROM e UNION ALL SELECT v FROM e)
                               GROUP BY node ORDER BY node")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE, colClasses = "character")
  need_cols(names(raw))
  a <- as.character(raw[[FROM_COL]]); b <- as.character(raw[[TO_COL]])
  cnt <- data.frame(n_in = nrow(raw), n_na = sum(is.na(a) | is.na(b)), n_loop = sum(!is.na(a) & !is.na(b) & a == b))
  ok <- !is.na(a) & !is.na(b) & a != b; a <- a[ok]; b <- b[ok]
  old <- Sys.getlocale("LC_COLLATE"); invisible(Sys.setlocale("LC_COLLATE", "C"))   # compare names byte by byte, as SQL does
  u <- ifelse(a < b, a, b); v <- ifelse(a < b, b, a)
  invisible(Sys.setlocale("LC_COLLATE", old))
  ed <- unique(data.frame(u = u, v = v)); ed <- ed[order(ed$u, ed$v, method = "radix"), ]
  nd <- c(ed$u, ed$v); deg <- data.frame(node = sort(unique(nd), method = "radix")); deg$degree <- as.vector(table(nd)[deg$node])
}
rownames(ed) <- NULL; deg$degree <- as.integer(deg$degree)
n_dup <- cnt$n_in - cnt$n_na - cnt$n_loop - nrow(ed)
message(sprintf("[%s mode] rows read: %d; missing an end: %d; self-loops: %d; repeated edges: %d; %d edges among %d nodes used",
                toupper(MODE), cnt$n_in, cnt$n_na, cnt$n_loop, n_dup, nrow(ed), nrow(deg)))
if (nrow(ed) < 3) stop("D2F-E3001: ", "Fewer than 3 edges remain after cleaning; nothing was saved.")

## ---- 5b. Components, modules, hubs (igraph; identical input in both modes) --------------
g <- igraph::graph_from_data_frame(ed, directed = FALSE, vertices = data.frame(name = deg$node))
comp <- igraph::components(g); big <- which.max(comp$csize)
mods <- igraph::cluster_fast_greedy(g)
memb <- as.integer(igraph::membership(mods)); Q <- igraph::modularity(mods)
msize <- table(memb); rank_m <- order(-as.vector(msize), as.integer(names(msize)))
mod_rank <- setNames(seq_along(rank_m), names(msize)[rank_m])          # module 1 = the largest
deg$component <- comp$membership; deg$module <- as.integer(mod_rank[as.character(memb)])
K <- 5; deg$mod_lab <- ifelse(deg$module <= K, paste("Module", deg$module), "Other modules")
hubs <- deg[order(-deg$degree, deg$node, method = "radix"), ][seq_len(min(TOP_HUBS, nrow(deg))), ]
# nodes drawn in a: the DRAW_MAX most connected nodes of the largest component, then their largest component
cand <- deg[deg$component == big, ]; cand <- cand[order(-cand$degree, cand$node, method = "radix"), ]
keep <- cand$node[seq_len(min(DRAW_MAX, nrow(cand)))]
sub <- igraph::induced_subgraph(g, keep); sc <- igraph::components(sub)
sub <- igraph::induced_subgraph(sub, which(sc$membership == which.max(sc$csize)))
set.seed(20261207); L <- igraph::layout_with_fr(sub, niter = 1500)
dn <- data.frame(node = igraph::V(sub)$name, x = L[, 1], y = L[, 2])
dn$degree <- deg$degree[match(dn$node, deg$node)]; dn$mod_lab <- deg$mod_lab[match(dn$node, deg$node)]
el <- igraph::as_edgelist(sub)
de <- data.frame(x = dn$x[match(el[, 1], dn$node)], y = dn$y[match(el[, 1], dn$node)],
                 xend = dn$x[match(el[, 2], dn$node)], yend = dn$y[match(el[, 2], dn$node)])

## ---- 5c. Draw ---------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; H <- if (doc) 150 else 75          # document mode: a on top, b and c below
mod_levels <- c(paste("Module", seq_len(min(K, max(deg$module)))), if (max(deg$module) > K) "Other modules")
mcol <- setNames(c(nature_series[seq_len(min(K, max(deg$module)))], if (max(deg$module) > K) nature_pal[["grey_light"]]), mod_levels)
dn$mod_lab <- factor(dn$mod_lab, levels = mod_levels); dn <- dn[order(dn$degree), ]
p_a <- ggplot() +
  geom_segment(data = de, aes(x = x, y = y, xend = xend, yend = yend), colour = nature_pal[["grey_light"]], linewidth = pt_line(0.25)) +
  geom_point(data = dn, aes(x, y, size = degree, fill = mod_lab), shape = 21, colour = nature_pal[["ink"]], stroke = pt_stroke(0.25)) +
  scale_fill_manual(values = mcol, drop = TRUE, name = NULL) +
  scale_size_area(max_size = 2.2, name = paste0("Degree (", EDGES_NOUN, ")"), breaks = function(l) pretty(l, 3)[pretty(l, 3) > 0]) +
  coord_equal(clip = "off") +
  guides(fill = guide_legend(order = 1, ncol = 2, override.aes = list(size = 1.6)), size = guide_legend(order = 2, nrow = 1)) +
  theme_void(base_size = NATURE$text_pt, base_family = FONT) +
  theme(legend.position = "bottom", legend.box = "vertical", legend.text = element_text(size = NATURE$small_pt),
        legend.title = element_text(size = NATURE$small_pt), legend.key.size = grid::unit(2.5, "mm"),
        legend.margin = margin(0, 0, 0, 0), legend.spacing.y = grid::unit(0.5, "mm"), plot.margin = margin(1, 2, 1, 1, "mm"))
# b: degree distribution, complementary cumulative
ks <- sort(unique(deg$degree)); ccdf <- vapply(ks, function(k) mean(deg$degree >= k), 0)
dd <- data.frame(k = ks, p = ccdf)
lb <- function(v) { b <- 10^(floor(log10(min(v))):ceiling(log10(max(v)))); b }
bx <- lb(dd$k); by <- lb(dd$p); bx <- bx[bx <= max(dd$k) * 1.5 | bx == min(bx)]
xlim_b <- c(min(c(bx, dd$k / 1.3)), max(max(bx), max(dd$k) * 1.3))
by <- by[by >= min(dd$p) / 1.5 | by == max(by)]                   # no empty decade below the data
ylim_b <- c(min(c(by, dd$p / 1.3)), max(by) * if (length(by) == 1) 1.3 else 1)
if (length(bx) == 1) bx <- unique(c(bx, signif(xlim_b, 1)))       # one distinct degree: still a readable axis
if (length(by) == 1) by <- unique(c(by / 10, by)); ylim_b[1] <- min(ylim_b[1], min(by))
fmt10 <- function(b) format(b, big.mark = ",", scientific = FALSE, trim = TRUE, drop0trailing = TRUE)
p_b <- ggplot(dd, aes(k, p)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]]) +
  scale_x_log10(breaks = bx, labels = fmt10(bx), limits = xlim_b, expand = c(0, 0)) +
  scale_y_log10(breaks = by, labels = fmt10(by), limits = ylim_b, expand = c(0, 0)) +
  coord_cartesian(clip = "off") +
  labs(x = paste0("Degree, k (", EDGES_NOUN, ")"), y = "Fraction with degree \u2265 k") +
  theme_nature() + theme(plot.margin = margin(1, 3, 1, 2, "mm"))
# c: hubs
hubs$lab <- factor(hubs$node, levels = rev(hubs$node))
hubs$mod_f <- factor(hubs$mod_lab, levels = mod_levels)
ax_h <- nice_axis(c(0, hubs$degree), include_zero = TRUE)
p_c <- ggplot(hubs, aes(degree, lab, fill = mod_f)) +
  geom_col(width = 0.7, colour = NA) +
  scale_fill_manual(values = mcol, guide = "none") +
  scale_x_continuous(breaks = ax_h$breaks, limits = ax_h$limits, expand = c(0, 0)) +
  labs(x = paste0("Degree (", EDGES_NOUN, ")"), y = NULL) +
  theme_nature() + theme(plot.margin = margin(1, 2, 1, 2, "mm"))
fig <- (if (doc) p_a / (p_b + p_c + plot_layout(widths = c(1, 0.8))) + plot_layout(heights = c(1.3, 1)) else
        p_a + p_b + p_c + plot_layout(widths = c(1.5, 1, 0.8))) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_network_", MODE)
nature_check(list(p_a, p_b, p_c), W, H)
save_nature(fig, name, W, H)
out_n <- deg[, c("node", "degree", "component", "module")]
out_n$drawn_x <- dn$x[match(out_n$node, dn$node)]; out_n$drawn_y <- dn$y[match(out_n$node, dn$node)]
write_source(out_n, file.path("nature_figures", paste0(name, "_source_data_nodes.csv")))
write_source(ed, file.path("nature_figures", paste0(name, "_source_data_edges.csv")))
write_source(dd, file.path("nature_figures", paste0(name, "_source_data_degree_distribution.csv")))
num <- function(v, d = 3) as.character(signif(v, d)); big_n <- function(v) format(v, big.mark = ",", trim = TRUE)
legend_txt <- paste0("Fig. | Network of ", big_n(nrow(deg)), " ", NODES_NOUN, " joined by ", big_n(nrow(ed)), " ", EDGES_NOUN,
  " (undirected). ",
  if (comp$no > 1) paste0("It has ", comp$no, " connected components; ", if (sum(comp$csize == max(comp$csize)) > 1)
    paste0(sum(comp$csize == max(comp$csize)), " of them share the largest size, ", big_n(max(comp$csize)), " ", NODES_NOUN, ", and the first is drawn")
    else paste0("the largest holds ", big_n(comp$csize[big]), " ", NODES_NOUN), ". ") else "The network is connected. ",
  "a, ", if (nrow(dn) == comp$csize[big]) paste0("All ", nrow(dn), " ", NODES_NOUN, " of the largest component") else
    paste0("The ", nrow(dn), " ", NODES_NOUN, " that remain connected among the ", min(DRAW_MAX, comp$csize[big]),
           " most connected of the largest component"), " and the ", EDGES_NOUN, " among them ",
  "(Fruchterman\u2013Reingold layout, fixed seed); node area is proportional to degree in the whole network, and colour gives the module. ",
  "Modules were found by greedy modularity optimisation on the whole network (igraph cluster_fast_greedy): ", max(deg$module),
  " modules, modularity Q = ", sprintf("%.2f", Q), "; the ", min(K, max(deg$module)), " largest are coloured (",
  paste0(seq_len(min(K, max(deg$module))), ": ", big_n(as.vector(sort(msize, decreasing = TRUE))[seq_len(min(K, max(deg$module)))]),
         collapse = ", "), " ", NODES_NOUN, ")", if (max(deg$module) > K) ", the others grey" else "", ". ",
  "b, Degree distribution: the fraction of ", NODES_NOUN, " with at least k ", EDGES_NOUN, ", on log scales. Mean degree ",
  sprintf("%.1f", mean(deg$degree)), ", median ", stats::median(deg$degree), ", maximum ", max(deg$degree), ". ",
  "c, The ", nrow(hubs), " most connected ", NODES_NOUN, ", coloured by module as in a. ",
  "Rows read: ", big_n(cnt$n_in), if (cnt$n_na + cnt$n_loop + n_dup > 0) paste0("; dropped: ",
    paste(c(if (cnt$n_na) paste(cnt$n_na, "missing an end"), if (cnt$n_loop) paste(cnt$n_loop, if (cnt$n_loop == 1) "self-loop" else "self-loops"),
            if (n_dup) paste(big_n(n_dup), if (n_dup == 1) "repeated edge" else "repeated edges")), collapse = ", ")) else "", ". ",
  "Degree is the number of distinct partners; no test of significance is made.",
  if (demo) " Data: yeast protein interactions, von Mering et al., Nature 417, 399\u2013403 (2002), from the R package igraphdata." else
    paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
