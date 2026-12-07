## ---- test settings: synthetic fixture in tests/byod/tda (not data): two loops in two features with
## a shared unit (no standardising), thinned to at most 200 points, 4 missing values ----
DATA_FILE <- "test_two_loops.csv"
FEATURES <- c("x_um", "y_um")
SCALE <- FALSE
UNIT <- "\u00b5m"
MAX_POINTS <- 200
POINTS_NOUN <- "points (synthetic test fixture, not data)"
