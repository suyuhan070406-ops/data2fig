## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's swiss: 47 Swiss provinces, 1888)
## Your CSV: one row per unit (province, patient, tract, ...) with a numeric outcome column and
## numeric predictor columns. Rows missing any of them are counted per field and left out;
## text in a number column stops the script. Each predictor is standardised (mean 0, s.d. 1),
## so every coefficient is the change in the outcome per s.d. of that predictor.
OUTCOME     <- "Fertility"                         # column: the outcome
PREDICTORS  <- c("Agriculture", "Examination", "Education", "Catholic", "Infant.Mortality")  # columns
ID_COL      <- NULL         # column naming each row (copied to the source data); NULL = none
                            # (the demo uses its province names)
## Wording. NULL = the demo's wording for the demo data; for your CSV, the column names.
PRED_LABELS  <- NULL   # row labels, same order as PREDICTORS, e.g. c("Men in agriculture (%)", ...)
OUTCOME_NAME <- NULL   # the outcome in words, for the axis title and legend, e.g. "fertility"
OUTCOME_UNIT <- NULL   # unit of the outcome, e.g. "index points" (the check warns if none is given)
UNITS        <- NULL   # plural noun for the rows, e.g. "provinces"; CSV default "rows"
