## ---- test settings: a linear centre (circles), named a centre, not "undecided"; V = x^2 + y^2
## is constant along trajectories, so dV/dt = 0 (a model, not data) ----
F_X <- function(x, y) y
F_Y <- function(x, y) -x
X_RANGE <- c(-1.5, 1.5)
Y_RANGE <- c(-1.5, 1.5)
STARTS  <- data.frame(x = c(0.4, 0.8, 1.2), y = 0)
LYAPUNOV <- function(x, y) x^2 + y^2
V_LEVELS <- c(0.16, 0.64, 1.44)
X_LABEL   <- "Position, x (scaled units)"
Y_LABEL   <- "Velocity, y (scaled units)"
SYSTEM_OF <- "the linear system dx/dt = y, dy/dt = -x (test settings)"
