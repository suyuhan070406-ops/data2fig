## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL reads and checks the data; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's DNase ELISA data)
## Your CSV: one row per well or measurement, with a concentration (or dose) column holding
## numbers greater than 0 (drawn on a log axis; rows at 0, e.g. blanks, are excluded and
## counted), a response column holding numbers, and optionally a run column (text; runs are
## counted and pooled in one fit). Rows missing any of these are excluded and counted per
## field; the script stops with a message if a column is missing or holds text.
CONC_COL <- "conc"      # concentration or dose column (numbers > 0, any unit)
RESP_COL <- "density"   # response column (numbers)
RUN_COL  <- "Run"       # assay run, animal or plate column; NULL if there is none
## Wording (NULL = the demo's wording for the demo, the column names for your CSV)
CONC_LABEL <- NULL   # x-axis quantity without its unit, e.g. "DNase concentration" or "Dose"
CONC_UNIT  <- NULL   # unit of CONC_COL; write ^-1 for a superscript, e.g. "ng ml^-1", "mg kg^-1", "\u00b5g"
RESP_LABEL <- NULL   # y-axis title with its unit, e.g. "Optical density", "Change in blood pressure (mmHg)"
MID_NAME   <- NULL   # name of the mid-point concentration, e.g. "EC50" or "IC50" (NULL = "EC50")
RUN_NOUN   <- NULL   # what one run is, plural, e.g. "assay runs", "rabbits"
OBS_NOUN   <- NULL   # what one row is, plural, e.g. "wells", "measurements"

