## ---- test settings (review finding): dx/dt = mu - x^3 has no bifurcation; nothing may be called a fold ----
F_X <- function(x, mu) mu - x^3
MU_RANGE <- c(-1, 0.9)
X_RANGE <- c(-2, 2.1)
MU_LABEL <- "Parameter, mu (scaled units)"
X_LABEL <- "State, x (scaled units)"
SYSTEM_OF <- "dx/dt = mu - x^3 (test settings)"
