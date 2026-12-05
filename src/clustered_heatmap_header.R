## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV (see below); NULL = built-in demo data (R's mtcars data)
##  Your CSV: one row per item, with
##    - a label column (NAME_COL below): text, one unique label per row;
##    - two or more numeric columns, in any units: each column is standardised to
##      mean 0 and s.d. 1, so units drop out. Every numeric column is used; other
##      text columns are ignored and listed in the console.
##  Rows with a missing value in any used column are excluded and counted per column.
NAME_COL   <- "name"  # column holding the row labels
ROW_TITLE  <- NULL    # what one row is, e.g. "Province"; NULL = "Car model" (demo) or NAME_COL
COL_TITLE  <- NULL    # what one column is, e.g. "Indicator"; NULL = "Characteristic" (demo) or "Variable"
ITEM_NOUN  <- NULL    # plural noun for the rows in the legend, e.g. "provinces"; NULL = "cars" (demo) or "rows"
COL_LABELS <- NULL    # optional names for the columns, e.g. c(Infant.Mortality = "Infant mortality"); NULL = column names
K_CLUSTERS <- NULL    # number of row clusters to mark; NULL = cut at the largest gap between merge heights (2 to 6)

