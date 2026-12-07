## ---- test settings (review finding): dy/dt = y sin(t) depends on t but has the constant solution
## y = 0 (a model, not data) ----
F_Y <- function(t, y) y * sin(t)
T_RANGE <- c(0, 10)
Y_RANGE <- c(-2, 2)
STARTS  <- NULL
X_LABEL <- "Time, t (scaled units)"
Y_LABEL <- "Value, y (scaled units)"
EQUATION_OF <- "a linear equation with a periodic coefficient (test settings)"
