## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (SeuratObject's pbmc_small: 80 cells, 3 clusters)
## Your CSV: long format, one row per cell and gene, zeros included, with four columns:
##   cell    cell (or sample) id
##   cluster cluster label (text or numbers)
##   gene    gene name, as written in MARKERS below
##   value   normalised expression, 0 or more (e.g. log-normalised counts, ln(1 + CP10k));
##           a value above 0 counts as "expressed". Log-ratios or centred values (below 0)
##           stop the script. Rows missing any field are excluded and counted per field.
## Genes to show, each named by the cell type it marks (left to right within a type);
## genes not in the data are skipped. The default is a canonical human PBMC panel.
MARKERS <- c(CD3E = "T cell", CD3D = "T cell", GNLY = "NK cell", NKG7 = "NK cell",
             MS4A1 = "B cell", CD79A = "B cell", CD14 = "Monocyte", LYZ = "Monocyte",
             PPBP = "Platelet", PF4 = "Platelet")
## Wording (NULL = the demo's wording for the demo data; generic wording for your CSV)
EXPR_UNIT    <- NULL  # unit of value for the colour key, e.g. "ln(1 + CP10k)"; NULL = demo unit / none
CLUSTER_NOUN <- NULL  # what a row is, e.g. "diagnosis" (y-axis title, legend); NULL = "cluster"
CELLS_NOUN   <- NULL  # what is counted, plural, e.g. "samples"; NULL = "cells"


## =========================================================================
##  5. The figure: marker-gene dot plot of single-cell clusters
##     Message: which cell-type markers are detected most often in which
##     cluster (demo: monocyte markers in cluster 1, B-cell markers in
##     cluster 2; T-cell, NK-cell and platelet markers all in cluster 0).
##     Dot size is the percentage of cells expressing the gene, colour the
##     mean expression over all cells of the cluster.            (89 x 50 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = cran_repos())
demo <- is.null(DATA_FILE)
if (!length(MARKERS) || is.null(names(MARKERS)) || any(names(MARKERS) == "") || anyDuplicated(names(MARKERS)))
  stop("D2F-E1001: ", "MARKERS must name each gene once, with the cell type it marks, e.g. c(CD3E = \"T cell\", CD14 = \"Monocyte\").")
cap <- function(s) paste0(toupper(substr(s, 1, 1)), substring(s, 2))
cl_noun <- if (is.null(CLUSTER_NOUN)) "cluster" else CLUSTER_NOUN
cells <- if (is.null(CELLS_NOUN)) "cells" else CELLS_NOUN
unit <- if (!is.null(EXPR_UNIT)) EXPR_UNIT else if (demo) "ln(1 + CP10k)" else NULL
FIELDS <- c("cell", "cluster", "gene", "value")
col_check <- function(have) {
  gone <- setdiff(FIELDS, have)
  if (length(gone)) stop("D2F-E2001: ", "Missing column(s) in the data: ", paste(gone, collapse = ", "),
                         ". The CSV needs the columns cell, cluster, gene and value (see the settings).")
}
if (demo) {
  if (!requireNamespace("SeuratObject", quietly = TRUE))
    install.packages("SeuratObject", repos = cran_repos())
  pbmc <- SeuratObject::pbmc_small
  ex <- SeuratObject::LayerData(pbmc, layer = "data")          # log-normalised expression
  g <- intersect(names(MARKERS), rownames(ex))
  ex <- as.matrix(ex[g, , drop = FALSE])
  # one long table (cell, cluster, gene, value): the same input for both modes
  input <- data.frame(cell = rep(colnames(ex), each = length(g)),
                      cluster = rep(as.character(SeuratObject::Idents(pbmc)[colnames(ex)]), each = length(g)),
                      gene = rep(g, times = ncol(ex)), value = as.vector(ex))
  message("Using the built-in demo data: SeuratObject::pbmc_small (", length(g), " marker genes x ",
          ncol(ex), " cells)")
} else message("Reading data from ", normalizePath(DATA_FILE))

## ---- 5a. Read and summarise per cluster x gene (the only part that differs by MODE)
some_genes <- character()
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  col_check(DBI::dbListFields(con, "raw_data"))
  cnt <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n, COUNT(*) - COUNT(cell) AS cell, COUNT(*) - COUNT(cluster) AS cluster,
           COUNT(*) - COUNT(gene) AS gene, COUNT(*) - COUNT(value) AS value,
           COUNT(*) FILTER (WHERE cell IS NULL OR cluster IS NULL OR gene IS NULL OR value IS NULL) AS n_na
    FROM raw_data")
  n_in <- cnt$n; miss <- unlist(cnt[FIELDS]); n_na <- cnt$n_na
  genes_sql <- paste(sprintf("'%s'", gsub("'", "''", names(MARKERS))), collapse = ", ")
  summ <- DBI::dbGetQuery(con, sprintf("
    SELECT CAST(cluster AS VARCHAR) AS cluster, CAST(gene AS VARCHAR) AS gene,
           COUNT(*) AS n_cells,
           COUNT(*) FILTER (WHERE value > 0) AS n_expr,
           COUNT(*) FILTER (WHERE value < 0) AS n_neg,
           100 * CAST(COUNT(*) FILTER (WHERE value > 0) AS DOUBLE) / CAST(COUNT(*) AS DOUBLE) AS pct_expr,
           SUM(CAST(value AS DOUBLE)) / CAST(COUNT(*) AS DOUBLE) AS mean_expr
    FROM raw_data
    WHERE cell IS NOT NULL AND cluster IS NOT NULL AND gene IS NOT NULL AND value IS NOT NULL
      AND CAST(gene AS VARCHAR) IN (%s)
    GROUP BY 1, 2", genes_sql))
  if (!nrow(summ)) some_genes <- DBI::dbGetQuery(con, "
    SELECT DISTINCT CAST(gene AS VARCHAR) AS gene FROM raw_data WHERE gene IS NOT NULL ORDER BY 1 LIMIT 8")$gene
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  col_check(names(raw))
  n_in <- nrow(raw); miss <- colSums(is.na(raw[, FIELDS]))
  ok <- complete.cases(raw[, FIELDS]); n_na <- sum(!ok)
  k <- ok & as.character(raw$gene) %in% names(MARKERS)
  d <- data.frame(cluster = as.character(raw$cluster[k]), gene = as.character(raw$gene[k]),
                  value = as.numeric(raw$value[k]))
  summ <- do.call(rbind, lapply(split(d, list(d$cluster, d$gene), drop = TRUE), function(s)
    data.frame(cluster = s$cluster[1], gene = s$gene[1], n_cells = nrow(s), n_expr = sum(s$value > 0),
               n_neg = sum(s$value < 0), pct_expr = 100 * sum(s$value > 0) / nrow(s),
               mean_expr = sum(s$value) / nrow(s))))
  if (is.null(summ)) some_genes <- head(sort(unique(as.character(raw$gene[ok])), method = "radix"), 8)
}
if (is.null(summ) || !nrow(summ))
  stop("D2F-E1001: ", "None of the genes in MARKERS (", paste(names(MARKERS), collapse = ", "), ") is in the data. ",
       "Set MARKERS in the settings to genes in your file (it has, e.g., ", paste(some_genes, collapse = ", "), ").")
rownames(summ) <- NULL
summ$n_cells <- as.integer(summ$n_cells); summ$n_expr <- as.integer(summ$n_expr)
n_neg <- sum(summ$n_neg); summ$n_neg <- NULL
# Both modes compute the mean as sum / n. The two engines may add the values in a different
# order (last-bit differences), so percentages and means are rounded to 10 significant
# digits, which makes the R and SQL source data identical.
summ$pct_expr <- signif(summ$pct_expr, 10); summ$mean_expr <- signif(summ$mean_expr, 10)
n_used <- sum(summ$n_cells)
message(sprintf("[%s mode] rows read: %d; missing values: %s (%d rows excluded); rows of other genes: %d; used: %d",
                toupper(MODE), n_in, paste(sprintf("%s %d", FIELDS, miss), collapse = ", "), n_na,
                n_in - n_na - n_used, n_used))
if (n_neg > 0)
  stop("D2F-E2005: ", sprintf(paste0("%d values of the marker genes are below 0. Dot size counts %s with a value above 0, so ",
                      "value must be non-negative normalised expression (e.g. log-normalised counts), not ",
                      "log-ratios or centred values."), n_neg, cells))
if (!any(summ$n_expr > 0))
  stop("D2F-E2005: ", "No ", cells, " have a value above 0 for any gene in MARKERS: there is nothing to draw.")
miss_genes <- setdiff(names(MARKERS), summ$gene)
if (length(miss_genes)) message("Genes in MARKERS not in the data (skipped): ", paste(miss_genes, collapse = ", "))

## ---- 5b. Order clusters and genes (identical in both modes) ----------------
cl <- unique(summ$cluster)
cl <- if (all(grepl("^[0-9]+$", cl))) cl[order(as.numeric(cl))] else sort(cl, method = "radix")
genes <- names(MARKERS)[names(MARKERS) %in% summ$gene]
summ$group <- unname(MARKERS[summ$gene])
# Each marker group's peak cluster: the one in which its genes are detected most often (mean
# percentage); ties are broken by the higher mean expression. Groups are ordered by their
# peak cluster (a diagonal).
grp <- unique(unname(MARKERS[genes]))
peak <- sapply(grp, function(k) {
  s <- summ[summ$group == k, ]
  a <- tapply(s$pct_expr, s$cluster, mean)[cl]; a[is.na(a)] <- 0
  m <- tapply(s$mean_expr, s$cluster, mean)[cl]; m[is.na(m)] <- 0
  top <- which(a >= max(a) - 1e-9); j <- top[which.max(m[top])]
  c(j, a[j], length(top) > 1) })
tied <- any(peak[3, ] == 1)
if (all(summ$n_expr == summ$n_cells))
  message("Every ", sub("s$", "", cells), " has a value above 0 for every gene shown: all dots have the same size ",
          "and only colour differs. Dot plots suit sparse data such as single-cell counts.")
grp <- grp[order(peak[1, ], -peak[2, ])]
genes <- genes[order(match(MARKERS[genes], grp))]
summ <- summ[order(match(summ$cluster, cl), match(summ$gene, genes)), c("cluster", "gene", "group",
             "n_cells", "n_expr", "pct_expr", "mean_expr")]
rownames(summ) <- NULL
n_cl <- tapply(summ$n_cells, summ$cluster, max)[cl]          # cells per cluster

## ---- 5c. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]
pd <- summ[summ$n_expr > 0, ]                     # no dot where no cell expresses the gene
fac <- function(df) transform(df, gene = factor(gene, genes), cluster = factor(cluster, rev(cl)),
                              group = factor(group, grp))
pd <- fac(pd); allp <- fac(summ)
# Size key: steps of 25 % up to the largest dot, plus one small step for the small dots
top <- 25 * ceiling(max(pd$pct_expr) / 25)
size_br <- seq(25, top, by = 25)
if (min(pd$pct_expr) < 15) size_br <- c(if (min(pd$pct_expr) < 7.5) 5 else 10, size_br)
# Colour key from 0 (no expression) to the largest mean, with at most six labelled ticks
for (mo in c(0.1, 0.15, 0.2, 0.3, 0.5)) {
  ac <- nice_axis(summ$mean_expr, n = 4, max_over = mo, include_zero = TRUE)
  if (length(ac$breaks) <= 6) break
}
# key title: the unit in brackets on its own line(s), wrapped at 30 mm so the two keys fit the width
wrap_mm <- function(s, max_mm, pt = NATURE$text_pt) {
  lines <- character(); cur <- ""
  for (x in strsplit(s, " ", fixed = TRUE)[[1]]) {
    t <- if (nzchar(cur)) paste(cur, x) else x
    if (nzchar(cur) && text_width_mm(t, pt) > max_mm) { lines <- c(lines, cur); cur <- x } else cur <- t
  }
  paste(c(lines, cur), collapse = "\n")
}
col_title <- if (is.null(unit)) "Mean expression" else paste0("Mean expression\n", wrap_mm(paste0("(", unit, ")"), 30))
br_dat <- do.call(rbind, lapply(grp, function(k) data.frame(group = k, x = 0.62,
                                                            xend = sum(MARKERS[genes] == k) + 0.38)))
br_dat$group <- factor(br_dat$group, grp)
fig <- ggplot(allp, aes(gene, cluster)) +
  geom_blank() +
  geom_segment(data = br_dat, aes(x = x, xend = xend, y = length(cl) + 0.6, yend = length(cl) + 0.6),
               inherit.aes = FALSE, linewidth = pt_line(0.5), colour = ink) +
  geom_point(data = pd, aes(size = pct_expr, fill = mean_expr), shape = 21, colour = ink,
             stroke = pt_stroke(0.25)) +
  facet_grid(. ~ group, scales = "free_x", space = "free_x") +
  scale_size_area(max_size = 4.6, limits = c(0, top), breaks = size_br,
                  name = paste0(cap(cells), " expressing (%)"),
                  guide = guide_legend(title.position = "top", nrow = 1, order = 1,
                                       override.aes = list(fill = "white"))) +
  scale_fill_viridis_c(direction = -1, end = 0.85, limits = ac$limits, breaks = ac$breaks,
                       name = col_title,
                       guide = guide_colourbar(title.position = "top", order = 2, theme = theme(
                         legend.key.width = unit(22, "mm"), legend.key.height = unit(2, "mm"),
                         legend.ticks = element_blank()))) +   # white ticks would nick the bar ends
  scale_y_discrete(labels = setNames(sprintf("%s (*n* = %d)", cl, n_cl), cl),
                   expand = expansion(add = c(0.5, 0.8))) +
  scale_x_discrete(expand = expansion(add = 0.5)) +
  coord_cartesian(clip = "off") +
  labs(x = NULL, y = cap(cl_noun)) +
  theme_nature() +
  theme(axis.line = element_blank(), axis.ticks = element_blank(),
        axis.text.x = element_text(face = "italic", size = NATURE$small_pt, colour = ink,
                                   angle = 45, hjust = 1, vjust = 1),
        axis.text.y = ggtext::element_markdown(size = NATURE$small_pt, colour = ink),
        strip.text = element_text(size = NATURE$small_pt, face = "plain", colour = ink,
                                  margin = margin(0, 0, 0.3, 0, "mm")),
        strip.clip = "off", panel.spacing.x = unit(1.5, "mm"),
        legend.position = "bottom", legend.box = "horizontal", legend.justification = "centre",
        legend.spacing.x = unit(1, "mm"), legend.box.spacing = unit(1.5, "mm"),
        legend.margin = margin(0, 3, 0, 3, "mm"), legend.title = element_text(lineheight = 1),
        plot.margin = margin(1, 2, 1, 1, "mm"))

## ---- 5d. Check, save, source data, legend ---------------------------------
W <- 89; H <- 50
name <- paste0("fig_marker_dotplot_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_source(summ, file.path("nature_figures", paste0(name, "_source_data.csv")))
pc <- function(x) sprintf("%.0f", x)
and_list <- function(x) if (length(x) < 2) paste(x) else
  paste0(paste(x[-length(x)], collapse = ", "), " and ", x[length(x)])
# "T cell" -> "T-cell", "Monocyte" -> "monocyte"; abbreviations (e.g. "NK cell", "BL") keep their case
adj <- function(k) sub(" cell$", "-cell", ifelse(grepl("^.[a-z]", k), paste0(tolower(substr(k, 1, 1)), substring(k, 2)), k))
pk <- cl[peak[1, grp]]                                   # cluster of highest detection, per marker group
by_cl <- split(grp, factor(pk, unique(pk)))
title_txt <- paste0(paste(vapply(seq_along(by_cl), function(i)
  sprintf("%s markers%s %s %s", and_list(adj(by_cl[[i]])),
          if (i > 1) " in" else if (tied) " peak in" else " are detected most often in",
          cl_noun, names(by_cl)[i]), character(1)), collapse = "; "), ".")
grp_txt <- vapply(grp, function(k) {
  s <- summ[summ$group == k, ]; p <- cl[peak[1, k]]
  inn <- s$pct_expr[s$cluster == p]; out <- s$pct_expr[s$cluster != p]
  rng <- if (length(inn) > 1 && diff(range(inn)) > 0) paste0(pc(min(inn)), "\u2013", pc(max(inn))) else pc(inn[1])
  sprintf("%s markers (%s), %s%% in %s %s (at most %s%% elsewhere)", adj(k), paste(unique(s$gene), collapse = ", "),
          rng, cl_noun, p, if (length(out)) pc(max(out)) else "0")
}, character(1))
n_zero <- sum(summ$n_expr == 0)
legend_txt <- paste0("Fig. | ", cap(title_txt), " ",
  "Dot size, percentage of ", cells, " in the ", cl_noun, " with a value above 0 for the gene; colour, mean ",
  if (demo && is.null(EXPR_UNIT)) paste0("log-normalised expression (natural log of 1 + counts per 10,000, ",
                                         "library sizes from the 230 genes of the data set) ")
  else if (!is.null(unit)) paste0("expression (", unit, ") ")
  else "expression (values as given in the data file) ",
  "over all ", cells, " of the ", cl_noun, ", zeros included (colour scale from 0). ",
  if (n_zero) sprintf("No dot where no %s has a value above 0 (%d of %d %s\u2013gene pairs). ",
                      sub("s$", "", cells), n_zero, nrow(summ), cl_noun) else "",
  "Genes are grouped by the cell type they mark (labels above the dots); groups are ordered by the ",
  cl_noun, " in which they are detected most often",
  if (tied) " (ties broken by the higher mean expression)" else "", ". Detection of each group in that ",
  cl_noun, ": ",
  paste(grp_txt, collapse = "; "), ". ",
  "n = ", sum(n_cl), " ", cells, " (", paste(sprintf("%s %s, %d", cl_noun, cl, n_cl), collapse = "; "), ")",
  if (n_na > 0) sprintf("; %d rows with missing values excluded", n_na) else "", ". ",
  if (demo) paste0("Clusters are the identities stored with the data set (Seurat shared-nearest-neighbour ",
                   "clustering). Data: pbmc_small from the R package SeuratObject (80 cells and 230 genes ",
                   "subsampled from the 10x Genomics 3k PBMC data set).")
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend (", length(strsplit(legend_txt, "\\s+")[[1]]), " words): ", legend_txt)
if (interactive()) print(fig)
