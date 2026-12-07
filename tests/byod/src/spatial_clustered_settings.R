## ---- test settings: synthetic fixture in tests/byod/spatial (not data): a clustered pattern in a
## known 500 x 400 um field; the template must report clustering ----
DATA_FILE <- "test_clustered.csv"
X_COL <- "x_um"
Y_COL <- "y_um"
WINDOW <- c(0, 500, 0, 400)
UNIT <- "\u00b5m"
N_SIM <- 39
