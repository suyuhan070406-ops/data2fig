## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's volcano elevation grid)
## Your CSV: one row per grid cell (long format) on a REGULAR grid: the x positions are
## equally spaced, the y positions are equally spaced (cells may be missing); the three
## columns below are numeric. Rows with a missing value are counted and left out.
X_COL     <- "x"          # column: horizontal position of the cell centre (e.g. metres east, longitude)
Y_COL     <- "y"          # column: vertical position of the cell centre (e.g. metres north, latitude)
Z_COL     <- "elevation"  # column: the mapped value (any numeric quantity)
ASPECT    <- 1            # drawn length of 1 y unit / drawn length of 1 x unit (1 = same scale, as on a map)
## Wording. NULL = the demo's wording for the demo data; for your CSV, the column name
## with the unit below in parentheses (set the units, or the check warns "no unit").
X_TITLE   <- NULL    # x-axis title with unit, e.g. "Longitude (degrees east)"
Y_TITLE   <- NULL    # y-axis title with unit, e.g. "Latitude (degrees north)"
Z_TITLE   <- NULL    # colour-key title with unit, e.g. "Height (m)"
XY_UNIT   <- NULL    # unit of x and y (axis titles and legend text), e.g. "m" or "degrees"
Z_UNIT    <- NULL    # unit of the mapped value (key title and legend text), e.g. "m"
MAP_OF    <- NULL    # first sentence of the legend: what the map shows, e.g. "700 hPa geopotential height, 1 January 1990"
