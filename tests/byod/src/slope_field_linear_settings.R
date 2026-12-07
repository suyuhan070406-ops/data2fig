## ---- test settings: dy/dt = t - y, which depends on t (no phase line); negative axes
## (true minus signs); solutions only forwards from t = -2 (a model, not data) ----
F_Y <- function(t, y) t - y
T_RANGE <- c(-2, 3)
Y_RANGE <- c(-3, 3)
STARTS  <- data.frame(t = -2, y = c(-2.5, -1, 0, 1.5, 2.8))
SOL_TIME <- "forward"
X_LABEL <- "Time, t (scaled units)"
Y_LABEL <- "Value, y (scaled units)"
EQUATION_OF <- "a linear first-order equation (test settings)"
