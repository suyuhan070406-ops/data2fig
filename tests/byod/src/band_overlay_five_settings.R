## ---- test settings: synthetic fixture in tests/byod/band_overlay (not data) ----
## Five curves: more than four overlapping bands, so the template must stop.
DATA_FILE    <- "test_five_curves.csv"
X_COL        <- "crank_deg"
SERIES_COL   <- "component"
Y_COL        <- "force_N"
ID_COL       <- "rider"
