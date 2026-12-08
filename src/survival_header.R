## =========================================================================
##  Nature-standard survival figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  SQL mode: DuckDB SQL reads the CSV, counts missing values and keeps the
##            complete rows; R fits and draws.
##  R mode:   base R does the same; R fits and draws.
##  Both modes produce the same survival table and the same figure.
## =========================================================================
MODE      <- "sql"   # "sql" or "r"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (NCCTG lung cancer
                     # cohort from the survival package)
## Your CSV: one row per individual, with these three columns
TIME_COL   <- "time"    # follow-up time from the start to the event or to censoring
                        # (numbers >= 0, in TIME_UNIT_IN)
STATUS_COL <- "status"  # what happened at that time: EVENT_VALUE or CENSOR_VALUE
GROUP_COL  <- "sex"     # group (text or whole numbers): 1 to 4 groups, one curve each
EVENT_VALUE  <- 1       # value of STATUS_COL for an event (e.g. died); the demo uses 2
CENSOR_VALUE <- 0       # value of STATUS_COL for censored (event-free when last seen);
                        # the demo uses 1. Any other value stops the script.
GROUP_NAMES <- NULL     # names for the groups, in key order, e.g. c("1" = "Male", "2" = "Female");
                        # NULL = the values of GROUP_COL, sorted
TIME_UNIT_IN  <- "days"    # unit of TIME_COL: "days", "weeks", "months" or "years"
TIME_UNIT_OUT <- "months"  # unit on the x axis: "days", "weeks", "months" or "years"
## Wording on the axes and in the legend (NULL = the demo wording, or neutral wording)
TIME_LABEL   <- NULL  # x-axis title without its unit, e.g. "Time since diagnosis"
SURV_LABEL   <- NULL  # y-axis title, e.g. "Overall survival probability"
SUBJECT_NOUN <- NULL  # what one row is, plural, e.g. "patients"
EVENT_NOUN   <- NULL  # what an event is, plural, e.g. "deaths"
