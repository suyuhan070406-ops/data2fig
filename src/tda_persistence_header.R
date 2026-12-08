## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Topological data analysis: persistent homology of a point cloud (cells, samples,
##  atoms ...): a, the points; b, the persistence barcode; c, the persistence diagram.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (SIMULATED: 240 cells on a noisy
                     # cell-cycle loop in three marker genes; not real data)
## Your CSV: one row per point (a cell, a sample, a patient, an atom), with two or more numeric
## feature columns (the coordinates) and, optionally, a group column. Rows missing a feature (or
## the group) are excluded and counted.
FEATURES   <- NULL   # numeric columns used as coordinates, e.g. c("CCNE2", "CCNB1", "MKI67");
                     # NULL = every numeric column except GROUP
GROUP      <- NULL   # optional column that colours the points in panel a (up to 6 groups)
SCALE      <- TRUE   # TRUE: standardise each feature (mean 0, s.d. 1) before distances are taken;
                     # FALSE: use the values as they are (only if all features share one unit)
MAX_POINTS <- 400    # with more complete rows, every k-th row is used (k = rows / MAX_POINTS, rounded up)
MAX_DIM    <- 1      # 1: components (H0) and loops (H1); 2: also voids (H2), much slower
## Wording (NULL = the demo wording, or neutral words built from your columns)
POINTS_NOUN <- NULL  # what one row is, plural, e.g. "cells"
UNIT        <- NULL  # the unit of the features when SCALE is FALSE, e.g. "angstrom"
