## =========================================================================
##  Nature-standard bifurcation diagram of a one-dimensional system
##      dx/dt = F(x, mu)
##  Paste the WHOLE script into RStudio and press Source. No data file is needed: the
##  input is the equation below. The equilibria are traced over mu, stable ones drawn
##  solid and unstable ones dashed; the bifurcation points (saddle-node, transcritical,
##  pitchfork) are found and named. Demo: a gene that activates its own transcription,
##  driven by a signal s (Strogatz, Nonlinear Dynamics and Chaos, exercise 3.7.4):
##  above a threshold signal the gene switches on, and stays on when the signal is removed.
## =========================================================================
F_X <- function(x, mu) mu + x^2 / (1 + x^2) - 0.4 * x   # dx/dt, a function of x and the parameter mu
MU_RANGE <- c(0, 0.08)     # the parameter axis (horizontal): from, to
X_RANGE  <- c(0, 3)        # the state axis (vertical): from, to (equilibria are searched inside it)
SHOW_FLOW <- TRUE          # TRUE: grey arrows show whether x rises or falls at each point of a grid
## Wording (NULL = the demo wording, or plain mu and x)
MU_LABEL  <- NULL  # horizontal axis title, unit in parentheses, e.g. "Signal, s (scaled units)"
X_LABEL   <- NULL  # vertical axis title, unit in parentheses, e.g. "Protein, x (scaled units)"
MU_NAME   <- NULL  # the parameter's symbol in the legend, e.g. "s"; NULL = "mu" written as the Greek letter
X_NAME    <- NULL  # the state's symbol, e.g. "x"
SYSTEM_OF <- NULL  # what the system is, for the legend title, e.g. "a self-activating gene"
EQUATION  <- NULL  # the equation as printed in the legend; NULL = written from F_X
