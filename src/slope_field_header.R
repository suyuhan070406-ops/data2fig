## =========================================================================
##  Nature-standard slope field (direction field) of a first-order differential equation
##      dy/dt = F_Y(t, y)
##  with solution curves, and for an autonomous equation (F_Y depends on y only) its
##  equilibrium solutions and phase line. Paste the WHOLE script into RStudio and press
##  Source. No data file is needed: the input is the equation below. Demo: logistic growth
##  with a threshold (Boyce, DiPrima and Meade, Elementary Differential Equations, section 2.5).
## =========================================================================
## Your equation, as an R function of t and y (use * for products, ^ for powers, exp() ... as
## in R). It is evaluated on whole vectors of t and y.
F_Y <- function(t, y) -y * (1 - y) * (1 - y / 3)    # dy/dt
T_RANGE <- c(0, 4)       # the horizontal axis: from, to
Y_RANGE <- c(0, 4)       # the vertical axis: from, to (equilibria are searched inside it)
STARTS  <- data.frame(   # initial values (t0, y0) of the drawn solutions
  t = 0, y = c(0.3, 0.8, 0.95, 1.05, 1.3, 2, 3.9))   # NULL = 7 values of y at the left edge
SOL_TIME <- "forward"    # "forward": each solution followed forwards in t from its initial value
                         # (t >= t0); "both": also backwards (for initial values inside the panel)
PHASE_LINE <- TRUE       # for an autonomous equation: draw its phase line beside the panel
## Wording on the axes and in the legend (NULL = the demo wording, or plain t and y)
X_LABEL     <- NULL  # horizontal axis title, unit in parentheses, e.g. "Time, t (years)"
Y_LABEL     <- NULL  # vertical axis title, unit in parentheses, e.g. "Population, y (thousands)"
T_NAME      <- NULL  # the independent variable's symbol in the key and legend; NULL = "t"
Y_NAME      <- NULL  # the unknown function's symbol; NULL = "y"
EQUATION_OF <- NULL  # what the equation describes, for the legend title, e.g. "Newton's law of cooling"
EQUATION    <- NULL  # the equation as printed in the legend; NULL = written from F
