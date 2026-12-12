## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Both modes produce the same source data and the same figure.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's Puromycin enzyme kinetics data)
## Your CSV: one row per rate measurement, with these three columns. A Michaelis-Menten
## curve, rate = Vmax * c / (Km + c), is fitted to each state. Rows missing any of the
## three are excluded and counted per column.
STATE_COL <- "state" # condition of each row: text or whole numbers, exactly 2 different values,
                     # each measured at 3 or more different concentrations
CONC_COL  <- "conc"  # substrate concentration: numbers >= 0, in the unit named in CONC_UNIT
RATE_COL  <- "rate"  # reaction rate: numbers, in the unit named in RATE_UNIT
UNIT_COL  <- NULL    # experimental unit (preparation, culture), e.g. "prep": replicate rows of one unit at one concentration are averaged; "none" = every row is independent
STATE_NAMES <- NULL  # names written beside the curves, e.g. c(ctrl = "Control", ko = "Knockout");
                     # NULL = the values of STATE_COL with a capital first letter
## Wording on the axes and in the legend (NULL = the demo wording; set the units for your CSV)
CONC_NAME  <- NULL   # x-axis quantity, e.g. "Glucose concentration"; NULL = "Substrate concentration"
CONC_UNIT  <- NULL   # its unit; write exponents with ^, e.g. "mmol L^-1"
RATE_NAME  <- NULL   # y-axis quantity, e.g. "Uptake rate"; NULL = "Reaction rate"
RATE_UNIT  <- NULL   # its unit, e.g. "nmol min^-1 mg^-1"
STATE_NOUN <- NULL   # how the legend names the rows of one state, %s = its name from STATE_NAMES,
                     # e.g. "plants from %s"; NULL = "the %s group"
