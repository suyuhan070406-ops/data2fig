## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's warpbreaks data)
## Your CSV: one row per observation, with at least these three columns
VALUE_COL  <- "breaks"   # the measured value: numbers, in the unit named in VALUE_LABEL
X_COL      <- "tension"  # grouping along the x axis: text or whole numbers, 2 to 8 groups
FILL_COL   <- "wool"     # second grouping, one bar each within an x group (bar fill): 2 to 4 groups
                         # every x group x fill group combination needs at least 2 rows
X_ORDER    <- NULL       # x groups left to right, as coded, e.g. c("L", "M", "H"); NULL = order of first appearance
FILL_ORDER <- NULL       # fill groups left to right within each x group; NULL = order of first appearance
SHOW_POINTS <- NA        # TRUE = draw every observation (stop if they do not fit), FALSE = bars only,
                         # NA = draw them when they fit side by side inside the bars
## Wording on the axes, key and legend (NULL = the demo wording, or names from your CSV)
X_NAMES     <- NULL      # display names of the x groups, e.g. c(L = "Low", M = "Medium"); NULL = the codes
FILL_NAMES  <- NULL      # display names of the fill groups, e.g. c(A = "Control"); NULL = the codes
VALUE_LABEL <- NULL      # y-axis title with its unit, e.g. "Highway fuel economy (miles per gallon)"
X_LABEL     <- NULL      # x-axis title, e.g. "Drive train"
FILL_LABEL  <- NULL      # key title, what the fill groups are, e.g. "Model year"
ROW_NOUN    <- NULL      # what one row is, plural, e.g. "cars"
UNIT_COL    <- NULL      # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent

