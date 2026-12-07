## ---- test settings (review finding): dy/dt = 1/y has a pole at y = 0, which is not an equilibrium
## (a model, not data) ----
F_Y <- function(t, y) 1 / y
T_RANGE <- c(0, 2)
Y_RANGE <- c(-1, 2)
STARTS  <- NULL
X_LABEL <- "Time, t (scaled units)"
Y_LABEL <- "Value, y (scaled units)"
EQUATION_OF <- "an equation with a pole (test settings)"
