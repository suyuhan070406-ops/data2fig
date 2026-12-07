## ---- test settings: synthetic fixture in tests/byod/mapper (not data): a noisy circle (features in one unit,
## not standardised); with the PC1
## lens Mapper must show one loop; coloured by a column, 3 missing values ----
DATA_FILE <- "test_circle.csv"
FEATURES <- c("g1", "g2", "g3")
SCALE <- FALSE
COLOUR_BY <- "angle"
LENS <- "pc1"
COLOUR_NAME <- "Angle (rad)"
POINTS_NOUN <- "points"
