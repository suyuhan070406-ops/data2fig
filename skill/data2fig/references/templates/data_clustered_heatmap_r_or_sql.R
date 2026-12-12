## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV (see below); NULL = built-in demo data (R's mtcars data)
##  Your CSV: one row per item, with
##    - a label column (NAME_COL below): text, one unique label per row;
##    - two or more numeric columns, in any units: each column is standardised to
##      mean 0 and s.d. 1, so units drop out. Every numeric column is used; other
##      text columns are ignored and listed in the console.
##  Rows with a missing value in any used column are excluded and counted per column.
NAME_COL   <- "name"  # column holding the row labels
ROW_TITLE  <- NULL    # what one row is, e.g. "Province"; NULL = "Car model" (demo) or NAME_COL
COL_TITLE  <- NULL    # what one column is, e.g. "Indicator"; NULL = "Characteristic" (demo) or "Variable"
ITEM_NOUN  <- NULL    # plural noun for the rows in the legend, e.g. "provinces"; NULL = "cars" (demo) or "rows"
COL_LABELS <- NULL    # optional names for the columns, e.g. c(Infant.Mortality = "Infant mortality"); NULL = column names
K_CLUSTERS <- NULL    # number of row clusters to mark; NULL = cut at the largest gap between merge heights (2 to 6)


## =========================================================================
##  5. The figure: clustered heatmap of column-standardised values, rows and
##     columns ordered by hierarchical clustering (complete linkage, Euclidean
##     distance), row clusters marked, dendrograms with distance axes.
##     89 mm wide; height grows with the number of rows (at most 170 mm).
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("patchwork", quietly = TRUE))
  install.packages("patchwork", repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)
DEMO_LABELS <- c(mpg = "Fuel economy", cyl = "Cylinders", disp = "Displacement", hp = "Power",
                 drat = "Axle ratio", wt = "Weight", qsec = "Quarter-mile time", vs = "Straight engine",
                 am = "Manual gearbox", gear = "Gears", carb = "Carburettors")
if (demo) {
  input <- data.frame(name = rownames(datasets::mtcars), datasets::mtcars, row.names = NULL)
  NAME_COL <- "name"
  message("Using the built-in demo data: datasets::mtcars")
} else message("Reading data from ", normalizePath(DATA_FILE))
first_up <- function(s) paste0(toupper(substr(s, 1, 1)), substring(s, 2))
row_title <- if (!is.null(ROW_TITLE)) ROW_TITLE else if (demo) "Car model" else first_up(gsub("[._]", " ", NAME_COL))
col_title <- if (!is.null(COL_TITLE)) COL_TITLE else if (demo) "Characteristic" else "Variable"
noun <- if (!is.null(ITEM_NOUN)) ITEM_NOUN else if (demo) "cars" else "rows"
# columns used: every numeric column except the label column
pick_columns <- function(fields, is_num) {
  if (!NAME_COL %in% fields)
    stop("D2F-E2001: ", sprintf("The label column '%s' (NAME_COL) is not in the data. Columns found: %s",
                 NAME_COL, paste(fields, collapse = ", ")))
  vars <- setdiff(fields[is_num], NAME_COL)
  ignored <- setdiff(fields[!is_num], NAME_COL)
  if (length(ignored)) message("Ignored non-numeric columns: ", paste(ignored, collapse = ", "))
  if (length(vars) < 2)
    stop("D2F-E3001: ", sprintf("Need at least two numeric columns besides '%s'; found %d (%s).", NAME_COL,
                 length(vars), paste(vars, collapse = ", ")))
  vars
}
q <- function(v) paste0('"', gsub('"', '""', v), '"')      # quote a column name for SQL

## ---- 5a. Read, count missing values, standardise (the only part that differs by MODE) ----
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  info <- DBI::dbGetQuery(con, "DESCRIBE raw_data")
  vars <- pick_columns(info$column_name, grepl(
    "^(TINYINT|SMALLINT|INTEGER|BIGINT|HUGEINT|UTINYINT|USMALLINT|UINTEGER|UBIGINT|FLOAT|REAL|DOUBLE|DECIMAL)",
    info$column_type))
  used <- c(NAME_COL, vars)
  na_q <- DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n_in, %s FROM raw_data",
    paste(sprintf("COUNT(*) - COUNT(%s) AS %s", q(used), q(paste0("na_", used))), collapse = ", ")))
  n_in <- na_q$n_in; na_n <- setNames(as.numeric(na_q[1, paste0("na_", used)]), used)
  DBI::dbExecute(con, sprintf("CREATE VIEW clean AS SELECT CAST(%s AS VARCHAR) AS name, %s FROM raw_data WHERE %s",
    q(NAME_COL), paste(sprintf("CAST(%s AS DOUBLE) AS %s", q(vars), q(vars)), collapse = ", "),
    paste(sprintf("%s IS NOT NULL", q(used)), collapse = " AND ")))
  sdv <- unlist(DBI::dbGetQuery(con, sprintf("SELECT %s FROM clean",
    paste(sprintf("STDDEV_SAMP(%s) AS %s", q(vars), q(vars)), collapse = ", ")))[1, ])
  keep_v <- vars[!is.na(sdv[vars]) & sdv[vars] > 1e-12]
  zd <- DBI::dbGetQuery(con, sprintf("SELECT name, %s FROM clean ORDER BY name",
    paste(sprintf("(%1$s - AVG(%1$s) OVER ()) / STDDEV_SAMP(%1$s) OVER () AS %1$s", q(keep_v)), collapse = ", ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  n_in <- nrow(raw)
  vars <- pick_columns(names(raw), vapply(raw, is.numeric, logical(1)))
  used <- c(NAME_COL, vars)
  na_n <- vapply(used, function(v) sum(is.na(raw[[v]])), numeric(1))
  k <- complete.cases(raw[, used])
  clean <- data.frame(name = as.character(raw[[NAME_COL]][k]))
  for (v in vars) clean[[v]] <- as.numeric(raw[[v]][k])
  sdv <- vapply(vars, function(v) if (nrow(clean) > 1) sd(clean[[v]]) else NA_real_, numeric(1))
  keep_v <- vars[!is.na(sdv[vars]) & sdv[vars] > 1e-12]
  zd <- clean["name"]
  for (v in keep_v) { x <- clean[[v]]; zd[[v]] <- (x - mean(x)) / sd(x) }
  zd <- zd[order(zd$name, method = "radix"), , drop = FALSE]       # byte order, as SQL ORDER BY
}
rownames(zd) <- NULL
const_v <- setdiff(vars, keep_v)
if (length(const_v)) message("Excluded columns with no variation (cannot be standardised): ",
                             paste(const_v, collapse = ", "))
vars <- keep_v
if (length(vars) < 2) stop("D2F-E3001: ", "Fewer than two numeric columns vary across the complete rows: nothing to cluster.")
if (nrow(zd) < 3) stop("D2F-E3001: ", sprintf("Only %d complete rows: at least 3 are needed to cluster.", nrow(zd)))
dup <- unique(zd$name[duplicated(zd$name)])
if (length(dup)) stop("D2F-E1001: ", sprintf("Row labels in '%s' must be unique; repeated: %s", NAME_COL,
                              paste(head(dup, 10), collapse = ", ")))
zd[vars] <- lapply(zd[vars], function(v) signif(v, 12))   # R and SQL sum in different orders
n_ex <- n_in - nrow(zd)
na_txt <- if (any(na_n > 0)) {
  paste(sprintf("%s %d", names(na_n)[na_n > 0], as.integer(na_n[na_n > 0])), collapse = ", ")
} else "none"
message(sprintf("[%s mode] rows read: %d, used: %d, excluded for missing values: %d (missing per column: %s)",
                toupper(MODE), n_in, nrow(zd), n_ex, na_txt))

## ---- 5b. Cluster rows and columns, cut the row tree (identical in both modes) -----
M <- as.matrix(zd[, vars]); rownames(M) <- zd$name
n <- nrow(M); p <- ncol(M)
lab_col <- setNames(if (demo) unname(DEMO_LABELS[vars]) else gsub("[._]+", " ", vars), vars)
if (!is.null(COL_LABELS)) { hit <- intersect(names(COL_LABELS), vars); lab_col[hit] <- COL_LABELS[hit] }
hr <- hclust(dist(M), "complete"); hc <- hclust(dist(t(M)), "complete")
ro <- hr$labels[hr$order]; co <- hc$labels[hc$order]          # ro bottom to top, co left to right
coph_r <- cor(cophenetic(hr), dist(M)); coph_c <- cor(cophenetic(hc), dist(t(M)))
h <- hr$height
if (is.null(K_CLUSTERS)) {
  ks <- 2:min(6, n - 1); gaps <- h[n - ks + 1] - h[n - ks]
  k_cl <- ks[which.max(gaps)]; k_how <- "at the largest gap between successive merge heights (2 to 6 clusters considered)"
} else {
  k_cl <- as.integer(K_CLUSTERS)
  if (k_cl < 2 || k_cl > n - 1) stop("D2F-E1001: ", sprintf("K_CLUSTERS must be between 2 and %d.", n - 1))
  k_how <- "as set in K_CLUSTERS"
}
cut_h <- (h[n - k_cl] + h[n - k_cl + 1]) / 2
cl <- cutree(hr, k_cl)[rev(ro)]                                # top to bottom
cluster <- setNames(match(cl, unique(cl)), rev(ro))            # numbered from the top
sizes <- as.vector(table(factor(cluster, seq_len(k_cl))))
cl_bottom <- cluster[ro]
bounds <- which(cl_bottom[-1] != cl_bottom[-n]) + 0.5          # separators between clusters
eta <- vapply(vars, function(v) {                              # share of column variance between clusters
  z <- M[, v]; m <- tapply(z, cluster[rownames(M)], mean); nn <- tapply(z, cluster[rownames(M)], length)
  sum(nn * m^2) / sum(z^2) }, numeric(1))
top_v <- names(sort(eta, decreasing = TRUE))[seq_len(min(3, p))]
dendro_segments <- function(h) {                 # coordinates of a dendrogram, leaves at 1..n
  n <- length(h$order); pos <- numeric(n); pos[h$order] <- seq_len(n)
  x <- numeric(n - 1); y <- h$height; seg <- list()
  at <- function(i) if (i < 0) pos[-i] else x[i]
  ht <- function(i) if (i < 0) 0 else y[i]
  for (k in seq_len(n - 1)) {
    a <- h$merge[k, 1]; b <- h$merge[k, 2]; x[k] <- (at(a) + at(b)) / 2
    seg[[k]] <- data.frame(x = c(at(a), at(b), at(a)), xend = c(at(a), at(b), at(b)),
                           y = c(ht(a), ht(b), y[k]), yend = c(y[k], y[k], y[k]))
  }
  do.call(rbind, seg)
}
long <- data.frame(row = rep(rownames(M), p), column = rep(colnames(M), each = n), z = as.vector(M))
long$row <- factor(long$row, ro); long$column <- factor(long$column, co)
lim <- max(abs(long$z)); zs <- pretty(c(0, lim), n = 2); zs <- max(zs[zs <= lim])
zb <- c(-zs, 0, zs)                                            # three key labels, symmetric about 0

## ---- 5c. Size the figure from the data: cell height from the number of rows ----------
W <- 89; TOP_MM <- 16; DEND_MM <- 16; ink <- nature_pal[["ink"]]
dist_title <- "Distance (s.d.)"
heat_plot <- function(row_pt, col_pt) {
  ggplot(long, aes(column, row, fill = z)) +
    geom_tile(colour = "white", linewidth = pt_line(0.25)) +
    geom_hline(yintercept = bounds, colour = ink, linewidth = pt_line(0.5)) +
    scale_fill_gradient2(low = nature_pal[["blue"]], mid = "white", high = nature_pal[["vermillion"]],
                         limits = c(-lim, lim), breaks = zb, name = "z-score",
                         labels = scales::label_number(style_negative = "minus"),
                         guide = guide_colourbar(direction = "horizontal", title.position = "top",
                                                 barwidth = unit(11, "mm"), barheight = unit(1.6, "mm"))) +
    scale_x_discrete(labels = lab_col[co], expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
    labs(x = paste0(col_title, " (clustering order)"), y = paste0(row_title, " (clustering order)")) +
    theme_nature() +
    theme(axis.text.x = if (col_pt > 0) element_text(angle = 90, hjust = 1, vjust = 0.5, size = col_pt) else element_blank(),
          axis.text.y = if (row_pt > 0) element_text(size = row_pt) else element_blank(),
          axis.line = element_blank(), axis.ticks = element_blank(),
          legend.title = element_text(size = NATURE$small_pt), legend.text = element_text(size = 5.5),
          legend.margin = margin(0, 0, 0, 0))
}
fit_pt <- function(pitch) if (pitch >= 2.8) 6 else if (pitch >= 2.4) 5.5 else if (pitch >= 2.1) 5 else 0
# horizontal: column pitch from the width left after labels and the row dendrogram
H0 <- 120
probe <- heat_plot(5.5, 6) + theme(legend.position = "none")
ps <- panel_size_mm(probe, W, H0)
col_pitch <- (ps$width_mm[1] - DEND_MM - 2) / p
col_pt <- fit_pt(col_pitch)
# vertical: everything but the heatmap panel is fixed; the panel gets n rows of cells
fixed_v <- H0 - panel_size_mm(heat_plot(5.5, col_pt) + theme(legend.position = "none"), W, H0)$height_mm[1]
avail <- NATURE$max_height_mm - TOP_MM - 2 - fixed_v
pitch <- min(3.2, avail / n)
row_pt <- fit_pt(pitch)
H <- ceiling(TOP_MM + 2 + n * pitch + fixed_v)
if (row_pt == 0) message(sprintf("%d rows do not fit with readable labels: row labels omitted (see the source data).", n))
if (col_pt == 0) message(sprintf("%d columns do not fit with readable labels: column labels omitted (see the source data).", p))

## ---- 5d. Draw: column dendrogram on top, row dendrogram on the right, key top right ----
p_heat <- heat_plot(row_pt, col_pt)
dc <- dendro_segments(hc); dr <- dendro_segments(hr)
dend_axis <- function(top) {     # 3-5 ticks from 0; the axis ends at a labelled tick within 10 % of the root
  for (mult in list(c(1, 2, 2.5, 5), c(3, 4))) {   # 1-2-5 steps first, then 3 and 4
    best <- NULL; gap <- Inf
    for (s in sort(outer(mult, 10^(floor(log10(top)) - 1:0)), decreasing = TRUE))
      for (end in c(floor(top / s + 1e-9), ceiling(top / s - 1e-9)) * s) {
        b <- seq(0, end, by = s)
        if (length(b) >= 3 && length(b) <= 5 && abs(end - top) <= 0.1 * top && abs(end - top) < gap - 1e-9) {
          best <- b; gap <- abs(end - top) }
      }
    if (!is.null(best)) return(list(breaks = best, limits = c(0, max(max(best), top * 1.02))))
  }
  nice_axis(c(0, top), n = 3, include_zero = TRUE)
}
ax_c <- dend_axis(max(hc$height)); ax_r <- dend_axis(max(hr$height))
p_top <- ggplot(dc) + geom_segment(aes(x = x, xend = xend, y = y, yend = yend), linewidth = pt_line(0.5), colour = ink) +
  scale_x_continuous(limits = c(0.5, p + 0.5), expand = c(0, 0), breaks = NULL) +
  scale_y_continuous(limits = c(0, ax_c$limits[2]), breaks = ax_c$breaks, expand = c(0, 0)) +
  labs(x = NULL, y = dist_title) + theme_nature() +
  theme(axis.line.x = element_blank(), axis.ticks.x = element_blank(), axis.text.x = element_blank(),
        axis.title.y = element_text(size = NATURE$small_pt))
p_right <- ggplot(dr) +
  geom_vline(xintercept = cut_h, colour = ink, linewidth = pt_line(0.5), linetype = "22") +
  geom_segment(aes(x = y, xend = yend, y = x, yend = xend), linewidth = pt_line(0.5), colour = ink) +
  scale_y_continuous(limits = c(0.5, n + 0.5), expand = c(0, 0), breaks = NULL) +
  scale_x_continuous(limits = c(0, ax_r$limits[2]), breaks = ax_r$breaks, expand = c(0, 0)) +
  labs(x = dist_title, y = NULL) + theme_nature() +
  theme(axis.line.y = element_blank(), axis.ticks.y = element_blank(), axis.text.y = element_blank(),
        axis.title.x = element_text(size = NATURE$small_pt, hjust = 0))
fig <- p_top + guide_area() + p_heat + p_right +
  plot_layout(ncol = 2, widths = unit(c(1, DEND_MM), c("null", "mm")),
              heights = unit(c(TOP_MM, 1), c("mm", "null")), guides = "collect")

## ---- 5e. Check, save, source data, legend ---------------------------------
name <- paste0("fig_clustered_heatmap_", MODE)
nature_check(list(p_heat, p_top, p_right), W, H)
save_nature(fig, name, W, H)
src <- long; src$cluster <- cluster[as.character(src$row)]
src$row_position <- match(as.character(src$row), ro); src$column_position <- match(as.character(src$column), co)
src$row <- as.character(src$row); src$column <- as.character(src$column)
write_source(src[order(src$row_position, src$column_position), ],
             file.path("nature_figures", paste0(name, "_source_data.csv")))
tree_table <- function(h, what) {                 # one row per merge: what joined, at which height
  nm <- function(i) vapply(i, function(j) if (j < 0) h$labels[-j] else paste0("merge ", j), "")
  data.frame(tree = what, merge = seq_along(h$height), joins = nm(h$merge[, 1]), with = nm(h$merge[, 2]),
             height = h$height)
}
write_source(rbind(tree_table(hr, "rows"), tree_table(hc, "columns")),
             file.path("nature_figures", paste0(name, "_source_data_trees.csv")))
write_source(data.frame(cluster = seq_len(k_cl), n = sizes, cut_height = cut_h,
                        members = vapply(seq_len(k_cl), function(i) paste(names(cluster)[cluster == i], collapse = "; "), "")),
             file.path("nature_figures", paste0(name, "_source_data_clusters.csv")))
en <- "\u2013"
and_list <- function(x) if (length(x) == 1) x else paste(paste(head(x, -1), collapse = ", "), "and", tail(x, 1))
two_val <- vars[vapply(vars, function(v) length(unique(M[, v])) == 2, logical(1))]
legend_txt <- paste0(
  "Fig. | Hierarchical clustering splits the ", n, " ", noun, " into ", k_cl, " clusters (",
  and_list(sizes), " ", noun, ", from the top), which differ most in ", and_list(lab_col[top_v]), ". ",
  "Each tile is one value standardised within its column (z-score: mean 0, s.d. 1 across the ", n, " ", noun,
  "; blue below and vermillion above the column mean, key at top right). ",
  "Rows and columns are ordered by hierarchical clustering of the z-scores (complete linkage, Euclidean distance). ",
  "Dendrogram axes give the merge height: the largest Euclidean distance between members of the two merged groups, ",
  "in column s.d. units. Cophenetic correlation ", sprintf("%.2f", coph_r), " for rows and ", sprintf("%.2f", coph_c),
  " for columns. The dashed line cuts the row tree at height ", sprintf("%.2f", cut_h), ", ", k_how,
  "; black lines separate the clusters in the heatmap. Share of column variance between clusters: ",
  paste(sprintf("%s %.2f", lab_col[top_v], eta[top_v]), collapse = ", "), ". ",
  if (length(two_val)) paste0(and_list(lab_col[two_val]), if (length(two_val) == 1) " takes" else " take",
                              " two values and", if (length(two_val) == 1) " is" else " are",
                              " standardised and clustered like the other columns. ") else "",
  if (row_pt == 0) "Row labels are omitted for space; the source data list the rows in drawn order. " else "",
  if (col_pt == 0) "Column labels are omitted for space; the source data list them in drawn order. " else "",
  if (n_ex > 0) paste0(n_ex, " of ", n_in, " rows had missing values and were excluded. ") else "",
  if (length(const_v)) paste0("Columns without variation were excluded: ", paste(const_v, collapse = ", "), ". ") else "",
  if (demo) paste0("Data: R dataset mtcars (Henderson and Velleman, Biometrics 37, 391", en, "411; 1981; 1973", en,
                   "74 models); Cylinders, Gears and Carburettors are counts.")
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
