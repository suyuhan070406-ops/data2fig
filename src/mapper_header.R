## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Topological data analysis: the Mapper graph of a point cloud (cells, patients ...).
##  a, the points on their first two principal components; b, the Mapper graph: each node is
##  a cluster of similar points, edges join clusters that share points, so branches, loops
##  and separate groups in the data show as branches, loops and pieces of the graph.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (SIMULATED: 600 cells differentiating
                     # from one stem state into two lineages, five marker genes; not real data)
## Your CSV: one row per point, two or more numeric feature columns and, optionally, a column
## to colour by. Rows missing a feature (or the colour column) are excluded and counted.
FEATURES   <- NULL   # numeric columns used as coordinates; NULL = every numeric column except COLOUR_BY
COLOUR_BY  <- NULL   # numeric column whose mean colours each node, e.g. "pseudotime"; NULL = the lens
LENS       <- "eccentricity"  # the filter that slices the data: "eccentricity" (mean distance to all other points:
                     # high at the tips of branches, low at the centre), "pc1" (first principal component), or a
                     # numeric column, e.g. "pseudotime"
INTERVALS  <- 10     # number of overlapping intervals the lens is cut into
OVERLAP    <- 0.3    # overlap between neighbouring intervals (0.1 to 0.6)
SCALE      <- TRUE   # TRUE: standardise each feature before distances; FALSE: use the values as they are
MAX_POINTS <- 1000   # with more complete rows, every k-th row is used
## Wording (NULL = the demo wording, or neutral words)
POINTS_NOUN <- NULL  # what one row is, plural, e.g. "cells"
COLOUR_NAME <- NULL  # the colour variable's name in the key and legend, e.g. "Pseudotime"
