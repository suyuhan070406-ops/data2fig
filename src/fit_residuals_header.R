## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's Indometh data: indometacin in plasma)
## Your CSV: one row per sample, with three columns (names set below): a subject column
## (who or what was sampled, text or number), an x column (e.g. time of the sample, a
## number) and a y column (the measured value, a number above 0: it is fitted and drawn on
## a log scale). Rows with a missing value or a y value of 0 or less are excluded and
## counted per field.
SUBJECT_COL <- "Subject"   # subject column
X_COL       <- "time"      # x column
Y_COL       <- "conc"      # y column (measured value)
## Wording for your CSV (the demo uses its own). NULL = the column name, without a unit.
X_NAME    <- NULL    # x quantity, e.g. "Time after dose"
X_UNIT    <- NULL    # x unit, e.g. "h" (also the unit of the half-lives)
Y_NAME    <- NULL    # measured quantity, e.g. "Plasma concentration"
Y_UNIT    <- NULL    # its unit, e.g. "mg l^-1" (exponents after ^ are set as superscripts)
UNIT_WORD <- NULL    # one sampled unit, e.g. "patient" (NULL = "subject")
HALF_WORD <- NULL    # name for ln 2/k (NULL = "half-life"; e.g. "halving distance")
