## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's sleep data)
## Your CSV: long format, one row per subject and condition (every subject measured under
## both conditions; a subject seen under one condition only is left out and counted)
ID_COL     <- "ID"     # subject identifier: text or whole numbers
COND_COL   <- "group"  # condition of the row: exactly two different values (e.g. 1/2, pre/post)
VALUE_COL  <- "extra"  # the measured value: numbers, in the unit named in VALUE_LABEL
COND_ORDER <- NULL     # the two conditions left to right, as coded, e.g. c("pre", "post");
                       # NULL = order of first appearance in the CSV
## Wording on the axes and in the legend (NULL = the demo wording, or names from your CSV)
COND_LABELS  <- NULL   # names under the two columns, e.g. c("Before", "After"); NULL = the codes
COND_TITLE   <- NULL   # x-axis title, e.g. "Year"; NULL = none
VALUE_LABEL  <- NULL   # y-axis title with its unit, e.g. "Systolic pressure (mmHg)"
SUBJECT_NOUN <- NULL   # what one ID is, plural, e.g. "patients"
REF_LINE     <- NULL   # y value of a grey reference line (e.g. 0 = no change); NULL = none

