## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (metR's global air temperature field for one date, 9 July 2017)
# Your CSV: one row per point of a regular longitude-latitude grid, with columns
#   lon  longitude in degrees (0 to 360 or -180 to 180; a range across 180 deg only if the grid is global)
#   lat  latitude in degrees (-90 to 90); each lon-lat pair at most once at the level used
#   the value column named in VALUE_COL (numbers, in VAR_UNIT)
#   lev  optional: pressure level in hPa (when the file has several levels, LEV picks one)
# The map is cropped to the latitudes and longitudes in the data.
VALUE_COL <- "air"              # column with the gridded field
VAR_LABEL <- "air temperature"  # what the field is (key title and legend)
VAR_UNIT  <- "K"                # its unit
LEV       <- NULL               # level to map (hPa); NULL = the file's only level, or 500 hPa if it has several
