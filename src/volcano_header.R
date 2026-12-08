## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (prostate microarrays singh2002, package sda)
## Your CSV: long format, one row per feature (gene, protein, ...) and sample, with the four
## columns below. Each sample belongs to one class; two classes are compared feature by
## feature (Welch t-test). Values must be numbers on the scale you want to compare (for
## expression, usually log2). Rows missing any of the four columns are excluded and counted
## per field; the script stops if a column is missing, VALUE_COL holds text, or a class
## below has fewer than 2 samples.
FEATURE_COL <- "gene"     # column: feature id (text or numbers)
SAMPLE_COL  <- "sample"   # column: sample id
CLASS_COL   <- "class"    # column: the class of the sample (text)
VALUE_COL   <- "value"    # column: the measured value (numbers)
GROUP_TEST  <- NULL       # class compared ... (NULL: demo "cancer"; your CSV with exactly two
GROUP_REF   <- NULL       # ... against this one   classes: the second against the first, alphabetically)
FDR         <- 0.05       # Benjamini-Hochberg adjusted P threshold
EFFECT      <- 0          # optional minimum |difference in means| (units of the values); 0 = none
N_LABEL     <- 3          # features labelled per direction (smallest P first)
## Wording (NULL = the demo's wording: gene, expression; for your CSV, the column names)
FEATURE_NOUN  <- NULL     # one feature, e.g. "protein" (legend, key)
FEATURES_NOUN <- NULL     # plural, e.g. "proteins" (NULL = FEATURE_NOUN + "s")
VALUE_NAME    <- NULL     # what the values measure, e.g. "abundance" (x-axis title, legend)
VALUE_UNIT    <- NULL     # unit of a difference, e.g. "log2 units"; NULL = "sample s.d." when every
                          # sample is standardised (mean 0, s.d. 1), otherwise none (please set it)
