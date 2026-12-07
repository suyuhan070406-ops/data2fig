## ---- test settings: forward-only trajectories, one highlighted, a reference line and level
## curves of V = x^2 + (y + x^2)^2, for which dV/dt = -2V (a model, not data), document mode ----
F_X <- function(x, y) -x
F_Y <- function(x, y) -y + x^2
X_RANGE <- c(-1.5, 1.5)
Y_RANGE <- c(-1.5, 1.5)
# points on the parabolas y = kx - x^2 (k = -2, -1, 0, 1, 2), then the two halves of the y axis;
# row 4 is k = 1, the parabola tangent to y = x at the origin
STARTS  <- data.frame(x = c(0.5, 0.6, 0.6, 1.2, 1.2, -1.2, 0, 0),
                      y = c(-1.25, -0.96, -0.36, -0.24, 0.96, -0.24, 1.4, -1.4))
TRAJ_TIME <- "forward"
HIGHLIGHT <- 4
HIGHLIGHT_LABEL <- "k = 1"
REF_LINES <- data.frame(intercept = 0, slope = 1, label = "y = x")
LYAPUNOV  <- function(x, y) x^2 + (y + x^2)^2
V_LEVELS  <- c(0.1, 0.4, 1)
SYSTEM_OF <- "an almost linear system with a proper node (test settings)"
X_LABEL   <- "Position, x (scaled units)"
Y_LABEL   <- "Position, y (scaled units)"
TARGET    <- "document"
