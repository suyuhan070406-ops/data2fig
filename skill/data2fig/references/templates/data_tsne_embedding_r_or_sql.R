## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (SeuratObject::pbmc_small)
## Your CSV: one row per cell (or other item), with its two embedding coordinates (t-SNE,
## UMAP, ...; numbers), its group (cluster or class; text or numbers) and the numeric column
## GENE shown in panel b (a marker gene, or any measurement; 0 = not detected). Other
## columns are ignored. Rows missing any of these columns are excluded and counted per
## field; the script stops if a column is missing or a coordinate or GENE holds text.
ID_COL    <- "cell"       # column: item id
X_COL     <- "tsne_1"     # column: embedding coordinate 1
Y_COL     <- "tsne_2"     # column: embedding coordinate 2
GROUP_COL <- "cluster"    # column: cluster or class of each item
GENE      <- "MS4A1"      # column shown in panel b (demo: MS4A1, the B-cell marker CD20)
## Wording (NULL = the demo's wording)
EMBEDDING   <- "t-SNE"    # axis titles "<EMBEDDING> 1" and "<EMBEDDING> 2", e.g. "UMAP"
ITEM_NOUN   <- NULL       # one item, e.g. "cell" or "sample" (NULL = "cell")
ITEMS_NOUN  <- NULL       # plural (NULL = ITEM_NOUN + "s")
GROUP_NOUN  <- NULL       # e.g. "cluster" or "cell type" (NULL = "cluster"); labels read "Cluster 2"
GROUP_LABEL_PREFIX <- NULL  # text before each group label (NULL = "Cluster "; "" = the group name alone)
GENE_LABEL  <- NULL       # name of GENE in the figure and legend (NULL = the column name)
GENE_ITALIC <- TRUE       # gene symbols are set in italics; FALSE for other measurements
MEASURE     <- NULL       # what GENE measures, e.g. "content" (NULL = "expression")
GENE_UNIT   <- NULL       # unit of GENE under the colour-bar title, e.g. "log2 counts"
                          # (NULL = the demo's ln(1 + CP10k); for your CSV, MEASURE)


## =========================================================================
##  5. The figure: embedding of single cells (or other items) with a marker
##     overlay. a, items coloured by cluster, each label beside the largest
##     group of its own items; b, the same embedding coloured by the GENE
##     column, items where it is 0 (not detected) in grey. Message (demo):
##     the B-cell marker MS4A1 marks one cluster. 183 mm wide; height
##     follows the embedding (1:1 axes). (The demo object pbmc_small stores
##     a t-SNE, not a UMAP, embedding.)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("patchwork", "ggtext"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  if (!requireNamespace("SeuratObject", quietly = TRUE))
    install.packages("SeuratObject", repos = cran_repos())
  pbmc <- SeuratObject::pbmc_small
  emb <- SeuratObject::Embeddings(pbmc, "tsne")
  expr <- as.matrix(SeuratObject::LayerData(pbmc, layer = "data"))[, rownames(emb)]   # genes x cells
  input <- data.frame(cell = rownames(emb), tsne_1 = unname(emb[, 1]), tsne_2 = unname(emb[, 2]),
                      cluster = as.character(SeuratObject::Idents(pbmc))[match(rownames(emb), colnames(pbmc))],
                      t(expr), check.names = FALSE, row.names = NULL)
  ID_COL <- "cell"; X_COL <- "tsne_1"; Y_COL <- "tsne_2"; GROUP_COL <- "cluster"
  message("Using the built-in demo data: SeuratObject::pbmc_small")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(ITEM_NOUN))  ITEM_NOUN  <- "cell"
if (is.null(ITEMS_NOUN)) ITEMS_NOUN <- paste0(ITEM_NOUN, "s")
if (is.null(GROUP_NOUN)) GROUP_NOUN <- "cluster"
GROUPS_NOUN <- paste0(GROUP_NOUN, "s")
if (is.null(GROUP_LABEL_PREFIX)) GROUP_LABEL_PREFIX <- paste0(cap1(GROUP_NOUN), " ")
if (is.null(MEASURE))    MEASURE    <- "expression"
if (is.null(GENE_LABEL)) GENE_LABEL <- GENE
FIELDS <- c(ID_COL, X_COL, Y_COL, GROUP_COL, GENE)
check_cols <- function(have) {
  if (!GENE %in% have) stop("D2F-E2001: ", "Column '", GENE, "' (GENE) is not in the data; set GENE at the top to the column ",
                            "to show in panel b.")
  miss <- setdiff(FIELDS, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(head(have, 12), collapse = ", "), if (length(have) > 12) ", ...",
                         ". Set ID_COL, X_COL, Y_COL and GROUP_COL at the top.")
}
need_numeric <- function(ok) if (!all(ok))
  stop("D2F-E2002: ", "Column(s) ", paste(c(X_COL, Y_COL, GENE)[!ok], collapse = ", "), " must hold numbers; they hold text.")

## ---- 5a. Read and select (the only part that differs by MODE) -------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT %s AS cell, %s AS tsne1, %s AS tsne2, %s AS cluster,
    %s AS expression FROM raw_data", qi(ID_COL), qi(X_COL), qi(Y_COL), qi(GROUP_COL), qi(GENE)))
  need_numeric(vapply(DBI::dbGetQuery(con, "SELECT tsne1, tsne2, expression FROM obs LIMIT 0"), is.numeric, logical(1)))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  miss <- unlist(DBI::dbGetQuery(con, "
    SELECT CAST(COUNT(*) - COUNT(cell) AS DOUBLE) AS a, CAST(COUNT(*) - COUNT(tsne1) AS DOUBLE) AS b,
           CAST(COUNT(*) - COUNT(tsne2) AS DOUBLE) AS c, CAST(COUNT(*) - COUNT(cluster) AS DOUBLE) AS d,
           CAST(COUNT(*) - COUNT(expression) AS DOUBLE) AS e FROM obs"))
  d <- DBI::dbGetQuery(con, "
    SELECT CAST(cell AS VARCHAR) AS cell, CAST(tsne1 AS DOUBLE) AS tsne1, CAST(tsne2 AS DOUBLE) AS tsne2,
           CAST(cluster AS VARCHAR) AS cluster, CAST(expression AS DOUBLE) AS expression
    FROM obs
    WHERE cell IS NOT NULL AND tsne1 IS NOT NULL AND tsne2 IS NOT NULL AND cluster IS NOT NULL
      AND expression IS NOT NULL
    ORDER BY 1")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  # keep the column names exactly as in the file (read.csv would turn "HLA-DRA" into "HLA.DRA")
  if (!demo) names(raw) <- scan(DATA_FILE, what = "", sep = ",", nlines = 1, quiet = TRUE)
  check_cols(names(raw))
  need_numeric(vapply(raw[c(X_COL, Y_COL, GENE)], function(v) is.numeric(v) || all(is.na(v)), logical(1)))
  n_in <- nrow(raw)
  miss <- vapply(FIELDS, function(f) as.numeric(sum(is.na(raw[[f]]))), numeric(1))
  k <- complete.cases(raw[, FIELDS])
  d <- data.frame(cell = as.character(raw[[ID_COL]][k]), tsne1 = as.numeric(raw[[X_COL]][k]),
                  tsne2 = as.numeric(raw[[Y_COL]][k]), cluster = as.character(raw[[GROUP_COL]][k]),
                  expression = as.numeric(raw[[GENE]][k]))
  d <- d[order(d$cell, method = "radix"), ]                 # byte order, as DuckDB sorts
}
names(miss) <- FIELDS; rownames(d) <- NULL
message(sprintf("[%s mode] rows read: %d, used: %d, excluded: %d (missing: %s)", toupper(MODE), n_in,
                nrow(d), n_in - nrow(d), paste(names(miss), miss, collapse = ", ")))
if (nrow(d) < 3) stop("D2F-E3001: ", "Fewer than 3 rows have all of ", paste(FIELDS, collapse = ", "), "; nothing to draw.")

## ---- 5b. Cluster summaries and test (identical in both modes) --------------
cl <- unique(d$cluster); cl_num <- suppressWarnings(as.numeric(cl))
cl <- if (!anyNA(cl_num)) cl[order(cl_num)] else sort(cl, method = "radix")   # 2 before 10
if (length(cl) < 2) stop("D2F-E2001: ", "Column '", GROUP_COL, "' holds one group only; the figure compares groups.")
summ <- do.call(rbind, lapply(cl, function(g) { v <- d$expression[d$cluster == g]
  data.frame(cluster = g, n = length(v), n_detected = sum(v > 0), pct_detected = 100 * mean(v > 0),
             mean_expression = mean(v)) }))
top <- summ$cluster[which.max(summ$mean_expression)]       # cluster with the highest mean
inn <- d$expression[d$cluster == top]; out <- d$expression[d$cluster != top]
wt <- wilcox.test(inn, out, alternative = "two.sided", exact = FALSE, correct = TRUE)
test_df <- data.frame(gene = GENE, cluster = top, n_cluster = length(inn), n_other = length(out),
  W = unname(wt$statistic), P = wt$p.value,
  test = "two-sided Wilcoxon rank-sum, normal approximation with tie and continuity correction",
  cluster_choice = "highest mean, chosen after looking at the data",
  unit = paste(ITEM_NOUN, "(P value descriptive)"), correction = "none (one test)")

# Methods stored in the demo object (used in the colour-bar title and the legend)
meth <- if (demo) {
  cm <- pbmc@commands
  dims <- cm$RunTSNE.pca@params$dims; fc <- cm$FindClusters@params; nz <- cm$NormalizeData.RNA@params
  pca_genes <- cm$RunPCA.RNA@params$features
  alg <- c("Louvain", "Louvain with multilevel refinement", "SLM", "Leiden")[fc$algorithm]
  sf <- nz$scale.factor; cp <- if (sf == 10000) "CP10k" else paste0("CP", format(sf, scientific = FALSE))
  list(emb = sprintf(" (computed from principal components %d\u2013%d)", min(dims), max(dims)),
       clus = sprintf(" (shared-nearest-neighbour graph, %s algorithm, resolution %g)", alg, fc$resolution),
       how = "graph-based ",
       bar = if (is.null(GENE_UNIT)) sprintf("ln(1 + %s)", cp) else GENE_UNIT,
       expr = sprintf(", ln(1 + %s; counts per %s UMIs of the cell)", cp, format(sf, big.mark = ",")),
       pca = if (length(pca_genes) && !(GENE %in% pca_genes))
         sprintf("%s was not among the %d genes used for the principal components. ",
                 GENE, length(pca_genes)) else "",
       donor = " from one donor")
} else list(emb = "", clus = "", how = "", bar = if (is.null(GENE_UNIT)) MEASURE else GENE_UNIT,
            expr = if (is.null(GENE_UNIT)) "" else paste0(" (", GENE_UNIT, ")"), pca = "", donor = "")

## ---- 5c. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]; PT_SIZE <- 1.05; PT_STROKE <- pt_stroke(0.35)   # light outlined points
ND_STROKE <- pt_stroke(0.25)                                                # not-detected: thinner, grey
ax1 <- nice_axis(d$tsne1, n = 4); ax2 <- nice_axis(d$tsne2, n = 4)
num <- scales::label_number(style_negative = "minus")
emb_axes <- list(
  scale_x_continuous(breaks = ax1$breaks, limits = ax1$limits, expand = c(0, 0), labels = num),
  scale_y_continuous(breaks = ax2$breaks, limits = ax2$limits, expand = c(0, 0), labels = num),
  labs(x = paste(EMBEDDING, "1"), y = paste(EMBEDDING, "2")),
  theme_nature(), theme(plot.margin = margin(1, 2, 1, 1, "mm")))
# Colours: Okabe-Ito has seven colour-blind-safe hues. With more than seven clusters the
# seven largest keep them and the rest are drawn in greys, told apart by their labels.
by_size <- cl[order(-summ$n, seq_along(cl))]
coloured <- cl %in% head(by_size, 7)
grey_cl <- cl[!coloured]
cols <- setNames(character(length(cl)), cl)
cols[coloured] <- nature_series[seq_len(sum(coloured))]
cols[!coloured] <- rep_len(unname(nature_pal[c("grey_mid", "grey_light", "grey_dark")]), length(grey_cl))
# Panel b: items where GENE is 0 in light grey with a thin grey outline, the others on a
# viridis scale, highest on top
ND <- "0 (not detected)"
zero <- d[d$expression == 0, ]
pos <- d[d$expression != 0, ]; pos <- pos[order(pos$expression, pos$cell, method = "radix"), ]
ex <- nice_axis(if (nrow(pos)) pos$expression else 0, n = 4)   # colour scale for detected items only
md_esc <- function(s) gsub("([\\\\`*_{}<>#])", "\\\\\\1", s)  # literal text inside a markdown title
bar_title <- paste0(if (GENE_ITALIC) "*", md_esc(GENE_LABEL), if (GENE_ITALIC) "*", "<br>", md_esc(meth$bar))
p_b <- ggplot(mapping = aes(tsne1, tsne2)) +
  geom_point(data = zero, aes(shape = ND), fill = nature_pal[["grey_light"]], size = PT_SIZE,
             stroke = ND_STROKE, colour = nature_pal[["grey_mid"]]) +
  geom_point(data = pos, aes(fill = expression), shape = 21, size = PT_SIZE, stroke = PT_STROKE, colour = ink) +
  scale_shape_manual(values = setNames(21, ND), name = NULL, guide = guide_legend(order = 2,
    override.aes = list(fill = nature_pal[["grey_light"]], colour = nature_pal[["grey_mid"]], size = PT_SIZE,
                        stroke = ND_STROKE))) +
  scale_fill_viridis_c(direction = -1, end = 0.85, limits = ex$limits,
                       breaks = function(l) { b <- pretty(l, 3); b[b >= l[1] & b <= l[2]] },
                       name = bar_title,
                       guide = guide_colourbar(order = 1, barwidth = unit(1.6, "mm"), barheight = unit(18, "mm"),
                                               ticks.colour = "white", draw.ulim = FALSE, draw.llim = FALSE)) +
  emb_axes + theme(legend.title = ggtext::element_markdown(size = NATURE$small_pt, colour = ink, lineheight = 1.1),
                   legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(2, "mm"),
                   legend.spacing.y = unit(1.5, "mm"),
                   axis.title.y = element_blank(), axis.text.y = element_blank())   # y axis as in a
draw_a <- function(labs_df) {
  p <- ggplot(d, aes(tsne1, tsne2, fill = cluster)) +
    geom_point(shape = 21, size = PT_SIZE, stroke = PT_STROKE, colour = ink) +
    scale_fill_manual(values = cols, guide = "none") + emb_axes
  if (is.null(labs_df)) return(p)
  bx <- labs_df[labs_df$boxed, ]
  if (nrow(bx)) p <- p + annotate("rect", xmin = bx$xmin, xmax = bx$xmax, ymin = bx$ymin, ymax = bx$ymax,
                                  fill = "white", colour = NA)
  p + annotate("text", x = labs_df$x, y = labs_df$y, label = labs_df$label,
    hjust = labs_df$hjust, vjust = 0.5, size = pt_text(NATURE$text_pt), family = FONT, colour = ink)
}
compose <- function(pa) pa + p_b + plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

# Height: one data unit the same length on both axes. The fixed parts are measured at the
# final size and a fine resolution (text heights round to whole pixels), then re-solved.
W <- 183
fixed_mm <- function(fig, h) {
  ragg::agg_png(tempfile(fileext = ".png"), width = W, height = h, units = "mm", res = 300)
  on.exit(grDevices::dev.off())
  g <- patchwork::patchworkGrob(fig)
  nw <- grid::unitType(g$widths) == "null"; nh <- grid::unitType(g$heights) == "null"
  list(w = sum(grid::convertWidth(g$widths[!nw], "mm", valueOnly = TRUE)), n_panels = sum(nw),
       h = sum(grid::convertHeight(g$heights[!nh], "mm", valueOnly = TRUE)))
}
H <- 80
for (it in 1:3) {
  fx <- fixed_mm(compose(draw_a(NULL)), H)
  mm_x <- (W - fx$w) / fx$n_panels / diff(ax1$limits)        # panels share the width equally
  H <- round(fx$h + mm_x * diff(ax2$limits), 1)
}
if (H > NATURE$max_height_mm) stop("D2F-E4003: ", "The embedding is too tall for 1:1 axes at 183 mm wide (", H, " mm); ",
                                   "its height range is more than about twice its width range.")
mm_y <- (H - fx$h) / diff(ax2$limits)                         # equals mm_x up to the 0.1 mm rounding

# Cluster labels, largest cluster first. Each cluster's cells are split into groups (cells
# closer than LINK mm, single linkage); its label goes beside (left, right, above or below)
# a cell in or at the edge of its largest group, clear of every point and 1 mm from other
# labels, at a spot with more of its own cells than of other clusters within `reach`. Where no such spot exists, the label sits on a white box
# near that group's medoid, placed to hide few cells and to stay out of other clusters' cells.
P <- cbind((d$tsne1 - ax1$limits[1]) * mm_x, (d$tsne2 - ax2$limits[1]) * mm_y)
pw <- diff(ax1$limits) * mm_x; ph <- diff(ax2$limits) * mm_y
r_pt <- 0.75 * (PT_SIZE * .pt + PT_STROKE * .stroke / 2) * 25.4 / 72 / 2 + 0.5 * 25.4 / 72 / 2
gap <- 1; th <- NATURE$text_pt * 25.4 / 72; reach <- 6; pad <- 0.4
nn <- apply(as.matrix(stats::dist(P)) + diag(Inf, nrow(P)), 1, min)
LINK <- max(2, 2.5 * stats::median(nn))                      # mm; about 2.5 typical neighbour distances
main_group <- function(idx) {                                 # cells of the largest group of a cluster
  if (length(idx) < 3) return(list(cells = idx, n_groups = 1L))
  grp <- stats::cutree(stats::hclust(stats::dist(P[idx, , drop = FALSE]), method = "single"), h = LINK)
  tab <- table(grp)
  list(cells = idx[grp == as.integer(names(tab)[which.max(tab)])], n_groups = length(tab))
}
box_dist <- function(b, q) sqrt(pmax(b[1] - q[, 1], 0, q[, 1] - b[2])^2 + pmax(b[3] - q[, 2], 0, q[, 2] - b[4])^2)
hits_label <- function(b) any(vapply(placed, function(o)
  !(b[2] + 1 < o[1] || o[2] + 1 < b[1] || b[4] + 1 < o[3] || o[4] + 1 < b[3]), logical(1)))
placed <- list(); lab_df <- NULL
for (g in by_size) {
  lab <- paste0(GROUP_LABEL_PREFIX, g); tw <- text_width_mm(lab, NATURE$text_pt)
  own <- which(d$cluster == g); mg <- main_group(own); best <- NULL
  # anchors: own cells in or within `reach` of the largest group (its edge cells included)
  near <- own[vapply(own, function(i) min(sqrt((P[mg$cells, 1] - P[i, 1])^2 + (P[mg$cells, 2] - P[i, 2])^2)), 0) <= reach]
  for (i in near) for (side in c("right", "left", "above", "below")) {
    x0 <- switch(side, right = P[i, 1] + r_pt + gap, left = P[i, 1] - r_pt - gap - tw, P[i, 1] - tw / 2)
    y0 <- switch(side, above = P[i, 2] + r_pt + gap, below = P[i, 2] - r_pt - gap - th, P[i, 2] - th / 2)
    b <- c(x0, x0 + tw, y0, y0 + th)                                # x0, x1, y0, y1 in mm
    if (b[1] < 0.5 || b[2] > pw - 0.5 || b[3] < 0.5 || b[4] > ph - 0.5) next
    dd <- box_dist(b, P)
    if (min(dd) < r_pt + gap - 1e-9 || hits_label(b)) next
    n_own <- sum(dd[own] < reach); n_other <- sum(dd[-own] < reach)
    if (n_own <= n_other) next                                     # would point at another cluster
    score <- sum(dd[mg$cells] < reach) - 3 * n_other - sum(dd < r_pt + 2.5) - 0.01 * sum(dd[mg$cells])
    if (is.null(best) || score > best$score)
      best <- list(score = score, b = b, x = switch(side, right = b[1], left = b[2], mean(b[1:2])),
                   hjust = switch(side, right = 0, left = 1, 0.5))
  }
  boxed <- is.null(best)
  if (boxed) {
    cm <- mg$cells; med <- cm[which.min(colSums(as.matrix(stats::dist(P[cm, , drop = FALSE]))))]
    hw <- tw / 2 + pad; hh <- th / 2 + pad
    cand <- expand.grid(x = seq(min(hw + 0.5, pw / 2), max(pw - hw - 0.5, pw / 2), by = 0.5),
                        y = seq(min(hh + 0.5, ph / 2), max(ph - hh - 0.5, ph / 2), by = 0.5))
    cost <- sqrt((cand$x - P[med, 1])^2 + (cand$y - P[med, 2])^2)        # mm from the medoid
    for (j in seq_len(nrow(P))) {      # + 3 per own and 6 per other cell hidden; + 1 per other cell nearby
      dj <- sqrt(pmax(abs(cand$x - P[j, 1]) - hw, 0)^2 + pmax(abs(cand$y - P[j, 2]) - hh, 0)^2)
      cost <- cost + (dj < r_pt) * (if (d$cluster[j] == g) 3 else 6) + (d$cluster[j] != g & dj < reach / 2)
    }
    for (o in placed) cost <- cost + 1e6 * !(cand$x + hw + 1 < o[1] | o[2] + 1 < cand$x - hw |
                                             cand$y + hh + 1 < o[3] | o[4] + 1 < cand$y - hh)
    k <- which.min(cost)
    best <- list(b = c(cand$x[k] - hw, cand$x[k] + hw, cand$y[k] - hh, cand$y[k] + hh), x = cand$x[k], hjust = 0.5)
  }
  placed[[g]] <- best$b
  lab_df <- rbind(lab_df, data.frame(label = lab, cluster = g, boxed = boxed, n_groups = mg$n_groups,
    n_main_group = length(mg$cells), hjust = best$hjust,
    x = ax1$limits[1] + best$x / mm_x, y = ax2$limits[1] + mean(best$b[3:4]) / mm_y,
    xmin = ax1$limits[1] + best$b[1] / mm_x, xmax = ax1$limits[1] + best$b[2] / mm_x,
    ymin = ax2$limits[1] + best$b[3] / mm_y, ymax = ax2$limits[1] + best$b[4] / mm_y))
}
p_a <- draw_a(lab_df)
fig <- compose(p_a)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_tsne_embedding_", MODE)
nature_check(list(p_a, p_b), W, H)
save_nature(fig, name, W, H)
src <- d; names(src) <- c(ID_COL, X_COL, Y_COL, GROUP_COL, GENE)
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(summ, file.path("nature_figures", paste0(name, "_source_data_clusters.csv")))
write_source(test_df, file.path("nature_figures", paste0(name, "_source_data_test.csv")))
write_source(lab_df[, c("label", "cluster", "boxed", "n_groups", "n_main_group", "x", "y")],
             file.path("nature_figures", paste0(name, "_source_data_labels.csv")))
st <- summ[summ$cluster == top, ]; so <- summ[summ$cluster != top, ]
n_txt <- paste(sprintf("%s, n = %d", paste0(GROUP_LABEL_PREFIX, summ$cluster), summ$n), collapse = "; ")
what <- if (demo) "peripheral blood mononuclear cells" else ITEMS_NOUN
listed <- function(x) paste0(GROUP_LABEL_PREFIX, if (length(x) > 1)
  paste(paste(head(x, -1), collapse = ", "), "and", tail(x, 1)) else x)
bx_cl <- lab_df$cluster[lab_df$boxed]
split_cl <- lab_df$cluster[lab_df$n_groups > 1]
gl <- paste(GENE_LABEL, MEASURE); top_txt <- paste0(GROUP_LABEL_PREFIX, top)
start <- function(s) if (GENE_ITALIC) s else cap1(s)        # sentence start; gene symbols keep their case
legend_txt <- paste0("Fig. | ",
  if (wt$p.value < 0.05) sprintf("%s is concentrated in %s (%d %s, %d %s). ", start(gl), top_txt, nrow(d), what,
                                 length(cl), GROUPS_NOUN)
  else sprintf("%s does not differ between %s and the other %s (%d %s, %d %s). ", start(gl), top_txt, ITEMS_NOUN,
               nrow(d), what, length(cl), GROUPS_NOUN),
  "a, ", EMBEDDING, " embedding", meth$emb, " of ", nrow(d), " ", what, meth$donor, ", each point one ", ITEM_NOUN,
  ", coloured by ", meth$how, GROUP_NOUN, meth$clus, ": ", n_txt, "; each label sits beside the largest group of its ",
  GROUP_NOUN, "'s ", ITEMS_NOUN,
  if (length(bx_cl)) paste0(", except ", listed(bx_cl), ", labelled on a white box near ",
                            if (length(bx_cl) > 1) "their" else "its", " largest group, as no clear spot was free beside ", if (length(bx_cl) > 1) "them" else "it"),
  if (length(split_cl)) paste0("; ", listed(split_cl), if (length(split_cl) > 1) " lie" else " lies",
                               " in several separate groups, identified by colour"),
  ". ",
  if (length(grey_cl)) paste0(listed(grey_cl), if (length(grey_cl) > 1) " are" else " is",
    " drawn in grey, as only seven colour-blind-safe colours exist; the labels identify them. "),
  "Close ", ITEMS_NOUN, " partly overlap. ",
  "b, The same embedding coloured by ", gl, meth$expr,
  if (nrow(zero)) paste0("; ", ITEMS_NOUN, " where it is 0 (not detected) are grey"),
  "; higher values are drawn on top. ",
  if (nrow(zero)) paste0(start(GENE_LABEL), " was detected (> 0) in ",
    sprintf("%d of %d %s (%.0f%%) in %s and in %d of %d other %s (%.0f%%)", st$n_detected, st$n, ITEMS_NOUN,
            st$pct_detected, top_txt, sum(so$n_detected), sum(so$n), ITEMS_NOUN, 100 * sum(so$n_detected) / sum(so$n)))
  else sprintf("Mean %s %s in %s and %s in the other %s", gl, format(signif(st$mean_expression, 3)), top_txt,
               format(signif(mean(out), 3)), ITEMS_NOUN),
  sprintf("; two-sided Wilcoxon rank-sum test, %s versus all other %s, W = %s, P = %s ", top_txt, ITEMS_NOUN,
          format(unname(wt$statistic)), fmt_p(wt$p.value)),
  "(normal approximation, tie- and continuity-corrected). ",
  sprintf("%s was chosen after looking at the data (highest mean) and %s are treated as independent, so P is descriptive. ",
          cap1(top_txt), ITEMS_NOUN),
  meth$pca,
  n_in - nrow(d), " of ", n_in, " rows were excluded for missing values. ",
  if (demo) "Data: SeuratObject::pbmc_small (80 cells sampled from the 10x Genomics PBMC 3k dataset; embedding, clusters and normalised expression as stored in the object)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
