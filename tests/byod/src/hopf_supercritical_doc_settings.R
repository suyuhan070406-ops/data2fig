## ---- test settings: the supercritical normal form, r' = mu r - r^3 (cycle radius sqrt(mu)), document mode ----
F_X <- function(x, y, mu) mu * x - y - (x^2 + y^2) * x
F_Y <- function(x, y, mu) x + mu * y - (x^2 + y^2) * y
MU_RANGE <- c(-0.5, 1); MU_SHOW <- 0.5; X_RANGE <- c(-1.5, 1.5); Y_RANGE <- c(-1.5, 1.5); T_END <- 40
SYSTEM_OF <- "the supercritical Hopf normal form (test settings)"
TARGET <- "document"
