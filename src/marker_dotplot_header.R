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

