## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's penguins data, R 4.5 or later)
## Your CSV: one row per observation, with at least these three columns. Rows missing any
## of the three are excluded and counted per column.
X_COL     <- "flipper_len"   # predictor on the x axis: numbers, in the unit named in X_LABEL
Y_COL     <- "body_mass"     # response on the y axis: numbers, in the unit named in Y_LABEL
GROUP_COL <- "species"       # group of each row: text or whole numbers; 1 to 7 groups
## The fitted line(s) and the y axis
FIT       <- "auto"   # "overall": one least-squares line for all rows, points coloured by group
                      # (the message is one trend); "per_group": one line per group (the message
                      # compares groups; each group needs at least 3 complete rows with 2
                      # different x values); "auto": overall with more than 3 groups, else per group
CURVE     <- "line"   # shape of the fit: "line" = least-squares straight line; "log_y" = straight
                      # line on a logarithmic y axis (a response that changes by a constant factor;
                      # every value must be above 0); "quadratic" = least-squares curve
                      # y = a + b x + c x^2 (at least 4 rows with 3 different x values per fit).
                      # Whatever CURVE is, the legend reports whether the relationship curves (a
                      # quadratic term added to the fit, with its P value); the script never
                      # changes CURVE by itself
Y_FLOOR   <- "auto"   # lowest value the response can take, e.g. 0 for a concentration, count or
                      # mass: the y axis is not extended below it, and a fitted line or band that
                      # goes lower is cut at the axis (the legend says so); "auto" = 0 when no
                      # value is negative; NA = no floor; not used with CURVE = "log_y"
## Wording on the axes and in the legend (NULL = the demo wording, or your column names)
X_LABEL    <- NULL   # x-axis title, unit in parentheses, e.g. "Engine displacement (L)"
Y_LABEL    <- NULL   # y-axis title, unit in parentheses, e.g. "Highway fuel economy (mpg)"
GROUP_NOUN <- NULL   # what one group is, singular, e.g. "drive train"
ROW_NOUN   <- NULL   # what one row is, plural, e.g. "cars"
UNIT_COL   <- NULL   # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent
