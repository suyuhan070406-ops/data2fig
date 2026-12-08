## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's faithful data)
## Your CSV: one row per observation, with at least this column (other columns are ignored)
VALUE_COL   <- "eruptions"  # the measured value: numbers, in the unit named in VALUE_LABEL
## Wording and binning (NULL = the demo wording, or worked out from your data)
VALUE_LABEL <- NULL         # x-axis title with its unit, e.g. "Rooms per dwelling" or "Home value ($1,000)"
UNIT        <- NULL         # unit of the values for the legend, e.g. "min"; NULL = taken from the brackets in VALUE_LABEL
ROW_NOUN    <- NULL         # what one row is, plural, e.g. "census tracts"; used in the y-axis title and legend
BIN         <- NULL         # bin width in the unit of the values; NULL = Freedman-Diaconis width rounded to 1, 2, 2.5 or 5 x 10^k
