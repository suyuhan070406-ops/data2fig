## ---- test settings (review finding): dx/dt = 1/x - y has a pole on x = 0: no nullcline there,
## and curves stop at the pole (a model, not data) ----
F_X <- function(x, y) 1 / x - y
F_Y <- function(x, y) x - 0.5
X_RANGE <- c(-2, 2)
Y_RANGE <- c(-2, 2)
STARTS  <- NULL
X_LABEL <- "Position, x (scaled units)"
Y_LABEL <- "Position, y (scaled units)"
SYSTEM_OF <- "a system with a pole (test settings)"
