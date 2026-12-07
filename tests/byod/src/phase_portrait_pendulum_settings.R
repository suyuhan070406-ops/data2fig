## ---- test settings: a damped pendulum (a model, not data) ----
## Stable spiral at 0, saddles at -pi and pi, stable spirals at -2 pi and 2 pi; negative
## axes (true minus signs), Greek symbols, a nullcline (omega = 0) across the middle.
F_X <- function(x, y) y
F_Y <- function(x, y) -sin(x) - 0.25 * y
X_RANGE <- c(-7, 7)
Y_RANGE <- c(-3, 3)
STARTS  <- data.frame(x = c(-6.5, -6.5, -6.5, 0.5, 6.5, 6.5), y = c(1.2, 2.2, 2.9, 2.5, -2.2, -2.9))
X_LABEL   <- "Angle, \u03b8 (rad)"
Y_LABEL   <- "Angular velocity, \u03c9 (rad/s)"
X_NAME    <- "\u03b8"
Y_NAME    <- "\u03c9"
SYSTEM_OF <- "a damped pendulum (test settings)"
