## ---- test settings: synthetic fixture in tests/byod/microscopy_plate (not data), invalid BIN ----
## BIN must be "auto" or a whole number: 2.5 must stop before anything is read or saved.
DATA_FILE    <- "test_list_three_channels.csv"
UM_PER_PIXEL <- 0.2
LEGEND_TITLE <- "Synthetic test fixture, not data"
BIN          <- 2.5
