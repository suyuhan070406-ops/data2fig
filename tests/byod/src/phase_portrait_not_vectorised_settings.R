## ---- test settings (review finding): equations written with if() are evaluated point by point,
## and min() inside a sum is caught by the spot check (a model, not data) ----
F_X <- function(x, y) if (x > 0) -x else -2 * x
F_Y <- function(x, y) -y
X_RANGE <- c(-2, 2)
Y_RANGE <- c(-2, 2)
STARTS  <- NULL
X_LABEL <- "Position, x (scaled units)"
Y_LABEL <- "Position, y (scaled units)"
SYSTEM_OF <- "a piecewise linear system (test settings)"
