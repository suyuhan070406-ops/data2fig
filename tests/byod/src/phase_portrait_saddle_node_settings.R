## ---- test settings (review finding): a saddle-node, dx/dt = x^2: one degenerate equilibrium at the
## origin, "not decided", never a stable node (a model, not data) ----
F_X <- function(x, y) x^2
F_Y <- function(x, y) -y
X_RANGE <- c(-1, 1)
Y_RANGE <- c(-1, 1)
STARTS  <- NULL
X_LABEL <- "Position, x (scaled units)"
Y_LABEL <- "Position, y (scaled units)"
SYSTEM_OF <- "a saddle-node (test settings)"
