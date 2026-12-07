## ---- test settings: supercritical pitchfork, dx/dt = mu x - x^3 (a model, not data) ----
F_X <- function(x, mu) mu * x - x^3
MU_RANGE <- c(-1, 1)
X_RANGE <- c(-1.2, 1.2)
MU_LABEL <- "Parameter, mu (scaled units)"
X_LABEL <- "State, x (scaled units)"
SYSTEM_OF <- "the normal form of a supercritical pitchfork (test settings)"
