## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  SQL mode: DuckDB SQL reads and summarises the CSV, then R draws the figure.
##  R mode:   base R reads and summarises the CSV, then R draws the figure.
##  Both modes produce the same summary table and the same figure.
## =========================================================================
MODE      <- "sql"   # "sql" or "r"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's ToothGrowth data)
## Your CSV: one row per animal or sample, with these three columns
GROUP_COL <- "supp"  # treatment group (text or whole numbers): 1 to 6 groups, one colour each
DOSE_COL  <- "dose"  # dose (numbers): 2 to 12 distinct doses, drawn as equally spaced categories
VALUE_COL <- "len"   # measured response (numbers, in the unit named in VALUE_LABEL)
GROUP_NAMES <- NULL  # names for the key, in key order, e.g. c(A = "Drug A", B = "Placebo");
                     # NULL = the values of GROUP_COL, sorted
## Wording on the axes and in the legend (NULL = the demo wording, or the column name for your CSV)
DOSE_LABEL  <- NULL  # x-axis title with its unit, e.g. "Dose (mg per kg)"
VALUE_LABEL <- NULL  # y-axis title with its unit, e.g. "Tumour diameter (mm)"
ROW_NOUN    <- NULL  # what one row is, plural, e.g. "mice"
UNIT_COL    <- NULL      # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent

