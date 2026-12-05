## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV (see below); NULL = built-in demo data (MASS::Pima.tr and Pima.te combined)
##  Your CSV: one row per case (patient, customer, sample), with
##    - an outcome column (OUTCOME_COL) with exactly two values; POSITIVE names the value
##      that counts as a positive case (compared as text, ignoring case);
##    - two or more numeric predictor columns, in any units (FEATURES, or every numeric
##      column other than the outcome). Text columns other than the outcome are ignored.
##  Rows with a missing value in the outcome or any predictor are excluded and counted
##  per column. Each class needs enough cases for 5-fold cross-validation.
OUTCOME_COL  <- "type"  # column holding the two classes
POSITIVE     <- "Yes"   # value of OUTCOME_COL that is a positive case
FEATURES     <- NULL    # predictor columns, e.g. c("age", "bmi"); NULL = every numeric column except the outcome
OUTCOME_NAME <- NULL    # what is predicted, for the legend, e.g. "churn"; NULL = "diabetes" (demo) or "<OUTCOME_COL> = <POSITIVE>"
CASE_NOUN    <- NULL    # plural noun for one row, e.g. "customers"; NULL = "women" (demo) or "cases"

