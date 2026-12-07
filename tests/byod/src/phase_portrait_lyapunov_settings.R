## ---- test settings: the damped pendulum with its energy as a Lyapunov function (a model, not data) ----
## dV/dt = -0.25 omega^2 <= 0: the legend must report "<= 0"; dotted level curves of V.
F_X <- function(x, y) y
F_Y <- function(x, y) -sin(x) - 0.25 * y
X_RANGE <- c(-4, 4)
Y_RANGE <- c(-2.5, 2.5)
STARTS  <- data.frame(x = c(-3.5, 2), y = c(2.2, 0))
LYAPUNOV <- function(x, y) 0.5 * y^2 + 1 - cos(x)
V_NAME    <- "E"
X_LABEL   <- "Angle, \u03b8 (rad)"
Y_LABEL   <- "Angular velocity, \u03c9 (rad/s)"
X_NAME    <- "\u03b8"
Y_NAME    <- "\u03c9"
SYSTEM_OF <- "a damped pendulum with its energy E (test settings)"
