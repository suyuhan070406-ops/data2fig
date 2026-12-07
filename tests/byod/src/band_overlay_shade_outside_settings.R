## ---- test settings: synthetic fixture in tests/byod/band_overlay (not data) ----
## SHADE_X entirely outside the data (crank angle 0-360): the template must stop.
DATA_FILE    <- "test_pedal_force.csv"
X_COL        <- "crank_deg"
SERIES_COL   <- "component"
Y_COL        <- "force_N"
ID_COL       <- "rider"
SHADE_X      <- c(400, 500)
