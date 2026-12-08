## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (nlme::Machines: 6 workers x 3 machines x 3 scores)
## Your CSV: one row per measurement, with the three columns below. Each subject (worker,
## mouse, donor, field block: the biological replicate) is measured, usually several times,
## under every condition; the test uses one mean per subject and condition. 2 to 6 subjects
## (one colour each) and 2 or more conditions. Rows missing any of the three columns are
## excluded and counted per field; the script stops if a column is missing or VALUE_COL
## holds text.
SUBJECT_COL     <- "Worker"   # column: subject id (text or numbers)
CONDITION_COL   <- "Machine"  # column: condition (text), e.g. machine, treatment, variety
VALUE_COL       <- "score"    # column: the measured value (numbers, in the unit of VALUE_LABEL)
CONDITION_ORDER <- NULL       # conditions left to right, e.g. c("Control", "Drug"); NULL = alphabetical
## Wording (NULL = the demo's wording for the demo data; for your CSV, the column names)
VALUE_LABEL     <- NULL       # y-axis title with its unit, e.g. "Grain yield (lb per plot)"
SUBJECT_NOUN    <- NULL       # one subject, e.g. "mouse" (key title, legend)
SUBJECTS_NOUN   <- NULL       # plural, e.g. "mice" (NULL = SUBJECT_NOUN + "s")
CONDITION_NOUN  <- NULL       # one condition, e.g. "variety" (x-axis title, legend)
CONDITIONS_NOUN <- NULL       # plural, e.g. "varieties" (NULL = CONDITION_NOUN + "s")

