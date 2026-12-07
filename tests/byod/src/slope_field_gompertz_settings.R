## ---- test settings (review finding): Gompertz growth, undefined at y = 0: still autonomous, with
## y = 0 unstable from above and y = 2 stable (a model, not data) ----
F_Y <- function(t, y) -y * log(y / 2)
T_RANGE <- c(0, 4)
Y_RANGE <- c(0, 3)
STARTS  <- NULL
X_LABEL <- "Time, t (scaled units)"
Y_LABEL <- "Size, y (scaled units)"
EQUATION_OF <- "Gompertz growth (test settings)"
