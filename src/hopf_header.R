## =========================================================================
##  Nature-standard figure of a Hopf bifurcation in a two-variable system
##      dx/dt = F_X(x, y, mu),   dy/dt = F_Y(x, y, mu)
##  Paste the WHOLE script into RStudio and press Source. No data file is needed.
##  a, the equilibrium against the parameter mu (solid stable, dashed unstable) and,
##  where the equilibrium is unstable, the highest and lowest x on the stable limit
##  cycle that surrounds it; the Hopf points, where oscillation starts, are marked.
##  b, the phase plane at one value of mu: nullclines, a trajectory winding out onto
##  the limit cycle. c, x and y against time at that value: sustained oscillation.
##  Demo: Sel'kov's model of glycolysis (Strogatz, Nonlinear Dynamics and Chaos,
##  section 7.3) with a = 0.08: ADP x and F6P y oscillate for a middle range of the
##  input flux b, and are steady when it is low or high.
## =========================================================================
## Your system, as two R functions of x, y and the parameter mu (evaluated on whole vectors)
F_X <- function(x, y, mu) -x + 0.08 * y + x^2 * y     # dx/dt
F_Y <- function(x, y, mu) mu - 0.08 * y - x^2 * y     # dy/dt
MU_RANGE <- c(0.2, 1.2)   # the parameter axis of panel a: from, to
MU_SHOW  <- 0.6           # the parameter value shown in panels b and c
X_RANGE  <- c(0, 3)       # the region searched for equilibria and drawn in b: x from, to
Y_RANGE  <- c(0, 3)       #                                                  y from, to
T_END    <- 100           # the time span of panel c
## Wording (NULL = the demo wording, or plain mu, x and y)
MU_LABEL  <- NULL  # axis title of the parameter, unit in parentheses, e.g. "Input flux, b (scaled units)"
X_LABEL   <- NULL  # axis title of x, e.g. "ADP, x (scaled units)"
Y_LABEL   <- NULL  # axis title of y
T_LABEL   <- NULL  # axis title of time, e.g. "Time (min)"
MU_NAME   <- NULL  # the parameter's symbol in the legend, e.g. "b"
X_NAME    <- NULL  # short names of x and y for the key and legend, e.g. "ADP"
Y_NAME    <- NULL
SYSTEM_OF <- NULL  # what the system is, for the legend title, e.g. "Sel'kov's model of glycolysis"
EQUATION  <- NULL  # the equations as printed in the legend; NULL = written from F_X and F_Y
