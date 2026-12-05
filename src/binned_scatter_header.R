## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV (see below); NULL = built-in demo data (ggplot2's diamonds data)
##  Your CSV: one row per observation, with two numeric columns (X_COL, Y_COL), in any
##  units. Both axes are logarithmic, so only values above zero can be drawn: rows with a
##  missing, zero or negative value in either column are excluded and counted per column.
##  Other columns are ignored. Meant for many rows (thousands or more).
X_COL      <- "carat"  # column on the x axis (demo: mass in carats)
Y_COL      <- "price"  # column on the y axis (demo: price in US dollars)
X_LABEL    <- NULL     # x-axis title with units, e.g. "Distance (miles)"; NULL = "Mass (carat)" (demo) or X_COL
Y_LABEL    <- NULL     # y-axis title with units, e.g. "Air time (min)"; NULL = "Price (US$)" (demo) or Y_COL
COUNT_NOUN <- NULL     # plural noun for one row, e.g. "flights"; NULL = "diamonds" (demo) or "rows"
