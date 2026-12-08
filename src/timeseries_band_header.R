## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's LakeHuron series)
## Your CSV: one row per time point (at least 10), with at least these two columns
TIME_COL  <- "year"   # time: numbers (e.g. year or decimal year), equally spaced; gaps allowed, no repeats
VALUE_COL <- "level"  # the value at that time: numbers, in the unit named in VALUE_LABEL
## Wording on the axes and in the legend (NULL = the demo wording, or names from your CSV)
TIME_LABEL  <- NULL   # x-axis title, e.g. "Year"
VALUE_LABEL <- NULL   # y-axis title with its unit, e.g. "Lynx trapped (animals per year)"
SERIES_NAME <- NULL   # what the series is, starting the legend title, e.g. "Canadian lynx trappings"
