## ---- test settings: synthetic fixture in tests/byod/band_overlay (not data), document mode ----
## Three curves from the same riders (no test), negative values (zero line, true minus),
## a band of +/- s.d., three missing values, 72 x values.
DATA_FILE    <- "test_pedal_force.csv"
X_COL        <- "crank_deg"
SERIES_COL   <- "component"
Y_COL        <- "force_N"
ID_COL       <- "rider"
BAND         <- "sd"
SERIES_NAMES <- c(total = "Total", effective = "Effective", ineffective = "Ineffective")
X_LABEL      <- "Crank angle (degrees)"
Y_LABEL      <- "Pedal force (N)"
SERIES_NOUN  <- "force components (synthetic test fixture, not data)"
IDS_NOUN     <- "riders"
TARGET       <- "document"
