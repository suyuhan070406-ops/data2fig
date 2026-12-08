## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (did package's mpdta: 500 US counties, 2003-2007)
## Your CSV: a panel, one row per unit and period, with four number columns (names set below):
##   unit id, period (whole numbers, e.g. years), outcome (in the unit of OUTCOME_NAME), and
##   the first period in which the unit is treated (0 = never treated; the never-treated units
##   are the control group, so the data need some). Treatment, once started, stays on.
##   The pre-trend test needs at least two periods before a group's first treatment; with
##   only one it is skipped and the legend says so. Rows missing any of the four fields are
##   excluded and counted per field; text in a number column stops the script.
ID_COL    <- "countyreal"    # column: unit id
TIME_COL  <- "year"          # column: period
Y_COL     <- "lemp"          # column: outcome
GROUP_COL <- "first.treat"   # column: first treated period, 0 = never treated
## Wording (NULL = the demo's wording for the demo data; generic wording for your CSV)
OUTCOME_NAME   <- NULL   # the outcome in words, e.g. "log mean speed"; NULL = the column name
TREATMENT_NAME <- NULL   # the treatment as a noun phrase, e.g. "the warning sign"; NULL = "treatment"
UNITS_NOUN     <- NULL   # the units, plural, e.g. "road sites"; NULL = "units"
PERIODS_NOUN   <- NULL   # the periods, plural, e.g. "years"; NULL = "periods"
LOG_OUTCOME    <- NULL   # TRUE if the outcome is a natural log (the legend then gives the effect in %); NULL = TRUE for the demo, FALSE otherwise

