## ---- test settings: the subcritical normal form, r' = mu r + r^3 - r^5: the cycle born at mu = 0 is large ----
F_X <- function(x, y, mu) mu * x - y + (x^2 + y^2) * x - (x^2 + y^2)^2 * x
F_Y <- function(x, y, mu) x + mu * y + (x^2 + y^2) * y - (x^2 + y^2)^2 * y
MU_RANGE <- c(-0.2, 0.2); MU_SHOW <- 0.1; X_RANGE <- c(-1.5, 1.5); Y_RANGE <- c(-1.5, 1.5); T_END <- 60
SYSTEM_OF <- "the subcritical Hopf normal form (test settings)"; MU_NAME <- "mu"
