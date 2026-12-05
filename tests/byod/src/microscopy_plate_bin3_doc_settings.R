## ---- test settings: synthetic fixture in tests/byod/microscopy_plate (not data), binned 3 x 3, ----
## ---- document mode (printed 1.5 x larger: 133.5 mm wide; no TIFF is written) ----
## 512 x 384 pixels -> 171 x 128 shown pixels; the last column of blocks holds only 2 image columns.
DATA_FILE    <- "test_list_three_channels.csv"
UM_PER_PIXEL <- 0.2
LEGEND_TITLE <- "Synthetic test fixture, not data"
BIN          <- 3
TARGET       <- "document"
