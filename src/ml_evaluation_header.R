## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (MASS::Pima.tr and Pima.te)
## Your CSV: one row per case, with an outcome column holding exactly two values (read as
## text, e.g. Yes/No or 0/1), numeric predictor columns (any units) and a split column saying
## "train" or "test" in every row. Rows missing any of these fields are excluded and counted
## per field; the script stops with a message if a column is missing or not of this kind.
OUTCOME   <- "type"                          # outcome column (two values)
POSITIVE  <- "Yes"                           # value of OUTCOME that is the positive class
FEATURES  <- c("glu", "bmi", "ped", "age")   # numeric predictor columns of the logistic regression
SPLIT     <- "set"                           # column with "train" or "test"
THRESHOLD <- NULL    # a case is called positive when its predicted probability is at least this; NULL = the value that maximises Youden's J on the training set
## Wording (NULL = the demo's wording for the demo, neutral wording built from your columns)
CLASS_NAMES   <- NULL   # c(negative, positive) as shown in the figure, e.g. c("No diabetes", "Diabetes")
FEATURE_NAMES <- NULL   # one legend name per FEATURES column, e.g. c("plasma glucose", "body-mass index", ...)
CASES         <- NULL   # what one row is, plural, e.g. "patients"
OUTCOME_NAME  <- NULL   # what the classifier predicts, for the legend title, e.g. "diabetes"
PROB_LABEL    <- NULL   # x-axis title of panel c, e.g. "Predicted probability of diabetes"

