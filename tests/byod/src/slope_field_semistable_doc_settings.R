## ---- test settings: dy/dt = (y - 1)^2 (y + 1): an unstable equilibrium at -1 and a
## semi-stable one at 1; solutions above 1 blow up and leave the panel (a model, not data);
## document mode ----
F_Y <- function(t, y) (y - 1)^2 * (y + 1)
T_RANGE <- c(0, 3)
Y_RANGE <- c(-2, 2)
STARTS  <- NULL
X_LABEL <- "Time, t (scaled units)"
Y_LABEL <- "Value, y (scaled units)"
EQUATION_OF <- "an autonomous equation with a semi-stable equilibrium (test settings)"
TARGET  <- "document"
