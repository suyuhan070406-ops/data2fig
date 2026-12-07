## =========================================================================
##  Nature-standard phase portrait (phase-plane diagram) of a two-variable system
##      dx/dt = F_X(x, y),   dy/dt = F_Y(x, y)
##  Paste the WHOLE script into RStudio and press Source. No data file is needed:
##  the input is the two equations below. Demo: the Lotka-Volterra competition model
##  (rabbits x and sheep y; Strogatz, Nonlinear Dynamics and Chaos, section 6.4).
## =========================================================================
## Your system, as two R functions of x and y (use * for products, ^ for powers,
## sin(), exp() ... as in R). They are evaluated on whole vectors of x and y.
F_X <- function(x, y) x * (3 - x - 2 * y)    # dx/dt
F_Y <- function(x, y) y * (2 - x - y)        # dy/dt
X_RANGE <- c(0, 3.5)     # the x axis: from, to (the plotted region; equilibria are searched inside it)
Y_RANGE <- c(0, 2.5)     # the y axis: from, to
STARTS  <- data.frame(   # points the drawn trajectories pass through (each is followed forwards
  x = c(0.25, 0.8, 2.5, 3.4, 3.4, 0.5,  0.3),   # and backwards in time); NULL = a 4 x 3 grid
  y = c(2.4,  2.4, 2.4, 1.5, 0.6, 0.15, 0.9))
SEPARATRICES <- TRUE     # TRUE: also draw the curves running into and out of each saddle
TRAJ_TIME    <- "both"   # "both": each trajectory followed forwards and backwards in time through its
                         # point; "forward": only forwards from its point (an initial value problem)
HIGHLIGHT    <- NULL     # rows of STARTS drawn thicker in vermillion, e.g. 3; NULL = none
HIGHLIGHT_LABEL <- NULL  # their name in the key, e.g. "k = 1"; NULL = "Highlighted trajectory"
REF_LINES    <- NULL     # straight reference lines (dashed), e.g. data.frame(intercept = 0, slope = 1,
                         # label = "y = x"); slope Inf draws the vertical line x = intercept
LYAPUNOV     <- NULL     # a function V(x, y) whose level curves are drawn (dotted grey), e.g.
                         # function(x, y) x^2 + y^2; the legend reports the sign of dV/dt on a grid
V_LEVELS     <- NULL     # the values c of the level curves V = c; NULL = up to 5 chosen in the region
V_NAME       <- "V"      # the function's name in the key and legend
## Wording on the axes and in the legend (NULL = the demo wording, or plain x and y)
X_LABEL   <- NULL  # x-axis title, unit in parentheses, e.g. "Angle, theta (rad)"
Y_LABEL   <- NULL  # y-axis title, unit in parentheses, e.g. "Angular velocity, omega (rad s^-1)"
X_NAME    <- NULL  # the x variable's symbol in the key and legend, e.g. "theta"; NULL = "x"
Y_NAME    <- NULL  # the y variable's symbol, e.g. "omega"; NULL = "y"
SYSTEM_OF <- NULL  # what the system is, for the legend title, e.g. "a damped pendulum"
EQUATIONS <- NULL  # the equations as printed in the legend; NULL = written from F_X and F_Y
