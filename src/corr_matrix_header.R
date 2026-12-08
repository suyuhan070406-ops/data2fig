## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Correlation matrix: every pair of numeric variables, coloured by the correlation
##  (blue negative, white none, vermillion positive) with its value; pairs that stay
##  significant after Holm's correction are outlined.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = built-in demo: 7 measurements of 332 Pima women (MASS::Pima.te)
## Your CSV: one row per subject, one column per variable
COLUMNS <- NULL            # the numeric columns to use (2 to 15); NULL = every numeric column
LABELS  <- NULL            # names to show for them, same order, e.g. c("Glucose", "BMI"); NULL = column names
METHOD  <- "spearman"      # "spearman" (ranks; robust) or "pearson" (linear)
ORDER   <- "cluster"       # "cluster": similar variables next to each other (hierarchical clustering); "as_is": as listed
ROW_NOUN <- NULL           # what one row is, plural, e.g. "women"
