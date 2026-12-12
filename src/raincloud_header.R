## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Distributions by group as a raincloud plot (half violin, box, every point) or a violin
##  plot with points: the shape of each distribution, its median and quartiles, and the raw data.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = built-in demo: weight of 71 chicks on six feeds (R's chickwts)
## Your CSV: one row per observation
VALUE_COL   <- "weight"   # the measured value
GROUP_COL   <- "feed"     # the group, 2 to 10 groups
GROUP_ORDER <- NULL       # order of the groups, e.g. c("Low", "High"); NULL = by median, lowest first
STYLE       <- "raincloud"   # "raincloud" (half violin, box, points) or "violin" (full violin with box and points)
VALUE_LABEL <- NULL       # axis title with unit, e.g. "Weight at 6 weeks (g)"
GROUP_LABEL <- NULL       # axis title for the groups, e.g. "Feed"
ROW_NOUN    <- NULL       # what one row is, plural, e.g. "chicks"
UNIT_COL    <- NULL      # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent
