## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (MASS::Animals: body and brain mass of 28 species)
## Your CSV: one row per item (species, sample, machine, ...) with the three columns below.
## X and Y must be numbers above 0 (log axes). Rows with a missing name, a missing value or a
## value of 0 or less are counted per field and left out; text in a number column stops the script.
ID_COL    <- "species"   # column: name of each item (text), used to label and to exclude items
X_COL     <- "body"      # column: the x quantity, > 0 (demo: body mass, kg)
Y_COL     <- "brain"     # column: the y quantity, > 0 (demo: brain mass, g)
## Items shown as open circles but left out of the fit. Decide this BEFORE looking at the fit
## and give the reason. NULL = the demo's three dinosaurs for the demo data, none for your CSV.
EXCLUDE     <- NULL      # e.g. c("Brachiosaurus", "Triceratops"); character(0) = fit every row
EXCLUDE_WHY <- NULL      # reason for the legend, e.g. "not mammals; brain masses estimated from fossils"
LABEL_IDS   <- NULL      # items to name in the plot; NULL = "Human" for the demo, none for your CSV
## Wording. NULL = the demo's wording for the demo data; for your CSV, the column names.
X_TITLE   <- NULL        # x-axis title with unit, e.g. "Body mass (kg)"
Y_TITLE   <- NULL        # y-axis title with unit, e.g. "Brain mass (g)"
ITEMS     <- NULL        # plural noun for the rows in the legend, e.g. "species"; CSV default "items"
FIT_KEY   <- NULL        # group name of the fitted points, e.g. "Mammals" (key: "Mammals (fitted)")
EXCL_KEY  <- NULL        # group name of the EXCLUDE points, e.g. "Dinosaurs" (key: "... (not fitted)")
