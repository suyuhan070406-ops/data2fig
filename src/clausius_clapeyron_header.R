## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's pressure data: vapour pressure of mercury)
## Your CSV: one row per measurement, with a temperature column and a vapour-pressure
## column, both numbers. Rows with a missing value, a pressure of 0 or less, or a
## temperature at or below absolute zero are excluded and counted per field.
TEMP_COL      <- "temperature"   # temperature column
TEMP_UNIT     <- "C"             # its unit: "C" (degrees Celsius) or "K" (kelvin)
PRESSURE_COL  <- "pressure"      # vapour-pressure column
PRESSURE_UNIT <- "mmHg"          # its unit: "mmHg", "Torr", "Pa", "kPa", "bar" or "atm"
## Wording in the legend (NULL = "mercury" for the demo, "the sample" for your CSV)
SUBSTANCE     <- NULL            # e.g. "water"

