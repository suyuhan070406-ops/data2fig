## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's ChickWeight data)
## Your CSV: one row per measurement (long format), with these columns. Rows missing any
## of them are excluded and counted per column.
X_COL      <- "Time"    # x value: numbers (time, angle, distance ...), in the unit named in X_LABEL
SERIES_COL <- "Diet"    # which curve the row belongs to: text or whole numbers; 1 to 4 curves
Y_COL      <- "weight"  # measured value: numbers, in the unit named in Y_LABEL
ID_COL     <- "Chick"   # individual measured (animal, person, run): text or whole numbers;
                        # NULL = no such column (then no between-curve test is given)
BAND       <- "ci95"    # the shaded band: "ci95" (95 % confidence interval of the mean),
                        # "sd" (mean +/- standard deviation) or "sem" (mean +/- standard error)
SERIES_NAMES <- NULL    # names written at the end of each curve, in drawing order, e.g.
                        # c(eff = "Effective", ineff = "Ineffective", total = "Total");
                        # NULL = the values of SERIES_COL, sorted
## Wording on the axes and in the legend (NULL = the demo wording, or your column names)
X_LABEL      <- NULL  # x-axis title, unit in parentheses, e.g. "Crank angle (degrees)"
Y_LABEL      <- NULL  # y-axis title, unit in parentheses, e.g. "Pedal force (N)"
X_NOUN       <- NULL  # the x quantity in a sentence, e.g. "crank angle" (the legend writes
                      # "crank angle 180"); NULL = the x-axis title without its unit
SERIES_NOUN  <- NULL  # the curves, plural, for the legend, e.g. "force components"
IDS_NOUN     <- NULL  # the individuals, plural, e.g. "riders"
Y_FROM_ZERO  <- NULL  # TRUE: y axis starts at 0 (amounts such as weights); FALSE: fitted to the
                      # data; NULL: TRUE when every value is positive and close to 0
SHADE_X      <- NULL  # an x range shaded pale grey behind the curves, to point at the part the
                      # message is about, e.g. c(180, 360) for the upstroke; NULL = no shading
SHADE_LABEL  <- NULL  # the shaded range's name, written above the panel, e.g. "Upstroke";
                      # NULL = no name (the legend still gives the range)
