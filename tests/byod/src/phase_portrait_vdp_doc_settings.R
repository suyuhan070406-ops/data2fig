## ---- test settings: the Van der Pol oscillator (a model, not data), document mode ----
## One unstable spiral at the origin, a stable limit cycle, no saddle, automatic starts.
F_X <- function(x, y) y
F_Y <- function(x, y) (1 - x^2) * y - x
X_RANGE <- c(-3, 3)
Y_RANGE <- c(-4, 4)
STARTS  <- NULL
X_LABEL   <- "Position, x (scaled units)"
Y_LABEL   <- "Velocity, y (scaled units)"
SYSTEM_OF <- "the Van der Pol oscillator with damping parameter 1 (test settings)"
TARGET    <- "document"
