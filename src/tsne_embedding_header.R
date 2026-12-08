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
