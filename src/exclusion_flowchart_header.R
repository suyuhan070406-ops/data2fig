## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL counts the records inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's penguins data, R 4.5 or later)
## Your CSV: one row per record (one animal, patient, sample ...). A value is missing when
## its cell is empty or NA. Records are excluded in up to three steps, in this order, and
## each excluded record is counted once, at the first step it fails:
##   step 1: missing any of MEASURE_COLS; step 2: missing EXTRA_COL; step 3: missing GROUP_COL.
## The records left are analysed and counted per group. The values below describe the demo data.
MEASURE_COLS <- c("bill_len", "bill_dep", "flipper_len", "body_mass")  # the measurements analysed
                           # (numeric columns; text such as "n/a" stops the script)
EXTRA_COL    <- "sex"      # one more field the analysis needs (any type); NULL = no step 2
GROUP_COL    <- "species"  # the group of each record (text or whole numbers): one box per group
GROUP_ORDER  <- NULL       # order of the group boxes, left to right, e.g. c("Low", "High"); NULL = sorted
## Wording in the boxes and the legend (NULL = the demo wording, or the column names for your CSV)
FIELD_LABELS <- NULL       # names for the columns, e.g. c(Pulse = "pulse rate", Smoke = "smoking habit")
MEASURE_NOUN <- NULL       # the step-1 fields together, with an article, e.g. "a body measurement";
                           # NULL = the field name (one column) or "a measurement"
DATA_NOTE    <- NULL       # where your data come from, for the legend; NULL = the file name

