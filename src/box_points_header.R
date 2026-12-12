## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's InsectSprays data)
## Your CSV: one row per observation (e.g. one field plot), with at least these two columns
VALUE_COL   <- "count"   # the measured value: numbers, in the unit named in VALUE_LABEL
GROUP_COL   <- "spray"   # the group of each row: text or whole numbers, 2 to 10 groups
GROUP_ORDER <- NULL      # order on the x axis, e.g. c("Low", "Medium", "High"); NULL = order of first appearance
## Wording on the axes and in the legend (NULL = the demo wording, or the column name for your CSV)
VALUE_LABEL <- NULL      # y-axis title with its unit, e.g. "Days absent (days)"
GROUP_LABEL <- NULL      # x-axis title, e.g. "Age group"
ROW_NOUN    <- NULL      # what one row is, plural, e.g. "children"
UNIT_COL    <- NULL      # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent

