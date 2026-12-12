## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Both modes produce the same source data and the same figure.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's penguins data, R 4.5 or later)
## Your CSV: one row per individual, with these four columns. Rows missing any of them are
## excluded and counted per column.
GROUP_COL <- "species"   # group (colour): text or whole numbers, 1 to 7 groups
PAIR_COL  <- "sex"       # the two levels compared within each group (open vs filled symbols)
PAIR_LEVELS <- c("female", "male")  # its two values (any letter case): first = open symbols,
                         # second = filled; differences are second minus first
X_COL     <- "bill_len"  # x variable: numbers, in the unit named in X_LABEL
Y_COL     <- "bill_dep"  # y variable: numbers, in the unit named in Y_LABEL
GROUP_ORDER <- NULL      # order of the groups in the key and colours, e.g. c("None", "Some", "Freq");
                         # NULL = sorted
## Wording on the axes and in the legend (NULL = the demo wording, or neutral words for your CSV)
X_LABEL    <- NULL   # x-axis title, unit in parentheses, e.g. "Height (cm)"; NULL = column name
Y_LABEL    <- NULL   # y-axis title, unit in parentheses, e.g. "Hand span (cm)"; NULL = column name
GROUP_NOUN <- NULL   # what one group is, singular, e.g. "exercise level"; NULL = "group"
ROW_NOUN   <- NULL   # what one row is, plural, e.g. "students"; NULL = "individuals"
UNIT_COL   <- NULL   # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent
