## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's ChickWeight data)
## Your CSV: one row per individual per time point (long format), with at least these four
## columns. Rows missing any of the four are excluded and counted per column.
ID_COL    <- "Chick"    # individual measured repeatedly: text or whole numbers
GROUP_COL <- "Diet"     # group of each individual: text or whole numbers; 1 to 9 groups
TIME_COL  <- "Time"     # time of the measurement: numbers, in the unit named in TIME_NOUN
Y_COL     <- "weight"   # measured value: numbers, in the unit named in Y_LABEL
REF_GROUP <- NULL       # group drawn as a grey reference line in every other panel;
                        # NULL = the first group in sorted order, "" = no reference line
## Wording on the axes and in the legend (NULL = the demo wording, or your column names)
X_LABEL     <- NULL   # x-axis title, unit in parentheses, e.g. "Age (days)" or "Year"
Y_LABEL     <- NULL   # y-axis title, unit in parentheses, e.g. "Body weight (g)"
GROUP_LABEL <- NULL   # panel title before each group name, e.g. "Diet" gives "Diet 1"; "" = name only
GROUPS_NOUN <- NULL   # the groups, plural, for the legend, e.g. "diets"
IDS_NOUN    <- NULL   # the individuals, plural, e.g. "chicks"
TIME_NOUN   <- NULL   # one time unit, singular, e.g. "day" (the legend writes "day 21", "days 0, 2")
Y_FROM_ZERO <- NULL   # TRUE: y axis starts at 0 (amounts such as weights); FALSE: fitted to the
                      # data (log values, indices); NULL: TRUE when the data lie close to 0
