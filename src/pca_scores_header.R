## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's penguins data, needs R 4.5 or later)
## Your CSV: one row per case (a bird, a sample, a car), a group column (read as text; up to 7
## groups) and two or more numeric trait columns in any units (each trait is standardised to
## mean 0 and s.d. 1 before the PCA). Rows missing the group or any trait are excluded and
## counted per field; the script stops with a message if a column is missing, a trait is not
## numeric or a trait has the same value in every row.
GROUP  <- "species"                                               # group column (colours)
TRAITS <- c("bill_len", "bill_dep", "flipper_len", "body_mass")   # numeric trait columns
## Wording (NULL = the demo's wording for the demo, neutral wording built from your columns)
TRAIT_NAMES <- NULL   # one plain name per TRAITS column, e.g. c("bill length", "bill depth", ...)
GROUP_NOUN  <- NULL   # what GROUP is, for the key title and legend, e.g. "species"
CASES       <- NULL   # what one row is, plural, e.g. "birds"
