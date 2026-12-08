## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (modeldata::ames, house sales in Ames, Iowa)
## Your CSV: one row per observation, with a response column and predictor columns, all
## numbers (names set below), and optionally a column used to select rows. Rows with a
## missing value in any of these columns (or, with LOG_RESPONSE, a response of 0 or less)
## are excluded and counted per field.
RESPONSE     <- "Sale_Price"            # column to predict
PREDICTORS   <- c("Gr_Liv_Area", "Year_Built", "Year_Remod_Add", "Total_Bsmt_SF", "Garage_Cars")
LOG_RESPONSE <- TRUE                    # TRUE: model log10(response) (positive, skewed values)
FILTER_COL   <- NULL                    # optional column that selects rows, e.g. "Sale_Condition"
FILTER_KEEP  <- NULL                    # values of FILTER_COL to keep, e.g. "Normal"
## Wording for your CSV (the demo uses its own)
UNIT_NAME      <- "observations"        # what one row is, plural (x-axis title), e.g. "houses"
RESPONSE_LABEL <- NULL                  # response in words, e.g. "sale price" (NULL = column name)
RESPONSE_UNIT  <- NULL                  # its unit, used when LOG_RESPONSE is FALSE, e.g. "MPa"
PREDICTOR_TEXT <- NULL                  # predictors in words for the legend (NULL = column names)
