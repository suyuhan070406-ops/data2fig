## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Spatial point pattern (cells in a tissue section, plants in a plot ...): a, the points
##  with their Voronoi tessellation; b, Ripley's L function against complete spatial
##  randomness; c (with two or more types), the cross-type L function against independence.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (Hughes' amacrine cells in a rabbit retina,
                     # from the R package spatstat.data)
## Your CSV: one row per point with its x and y position (in one unit) and, optionally, its type.
## Rows missing a position (or the type) are excluded and counted.
X_COL    <- "x"      # column: horizontal position
Y_COL    <- "y"      # column: vertical position
TYPE_COL <- NULL     # optional column: the point's type (2 or 3 types), e.g. "cell_type"
WINDOW   <- NULL     # the observed rectangle c(xmin, xmax, ymin, ymax); NULL = the smallest rectangle
                     # holding the points (use the real field of view if you know it)
UNIT     <- NULL     # the unit of x and y, e.g. "\u00b5m"
N_SIM    <- 99       # simulations for the envelopes (99 gives a test at the 0.01 level per distance)
CROSS_NULL <- "shift" # panel c's null model: "shift" (are the two types placed independently? one type is shifted
                     # at random on a torus) or "labels" (are the types assigned at random to fixed positions?)
R_MAX    <- NULL     # the largest distance analysed; NULL = a quarter of the shorter side of the window
POINTS_NOUN <- NULL  # what a point is, plural, e.g. "cells"
