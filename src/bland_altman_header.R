## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Agreement between two measurement methods (Bland-Altman): a, one method against the
##  other with the line of equality; b, the difference against the mean of the two, with
##  the mean difference (bias), the 95% limits of agreement and their confidence intervals.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = built-in demo: peak expiratory flow of 17 adults
                     # measured with a Wright and a mini Wright meter (Bland and Altman, Lancet 1986; ISwR::wright)
## Your CSV: one row per subject, one column per method (each subject measured once by each)
METHOD_A_COL  <- "std.wright"    # the reference or first method
METHOD_B_COL  <- "mini.wright"   # the second method; the difference is B minus A
METHOD_A_NAME <- NULL            # names for the axes and legend, e.g. "Wright meter"; NULL = column names
METHOD_B_NAME <- NULL
UNIT          <- NULL            # unit of the measurement, e.g. "l/min"
PERCENT       <- FALSE           # TRUE: show the difference as a percentage of the mean (when it grows with the size)
