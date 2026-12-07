## ---- test settings: subcritical pitchfork with folds, dx/dt = mu x + x^3 - x^5: hysteresis
## (a model, not data), document mode ----
F_X <- function(x, mu) mu * x + x^3 - x^5
MU_RANGE <- c(-0.4, 0.3)
X_RANGE <- c(-1.3, 1.3)
MU_LABEL <- "Parameter, mu (scaled units)"
X_LABEL <- "State, x (scaled units)"
SYSTEM_OF <- "a subcritical pitchfork stabilised by a quintic term (test settings)"
TARGET <- "document"
