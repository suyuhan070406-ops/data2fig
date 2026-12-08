## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Calibration of a clinical prediction model: a, observed event rate against predicted
##  risk in groups of patients, with a smoothed curve and the line of perfect calibration;
##  b, how the predicted risks are spread in patients with and without the event.
##  The legend gives the calibration intercept and slope, the C statistic and the Brier score.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo: a diabetes risk model fitted to the
                     # Pima women in MASS::Pima.tr (200) and checked on the other 332 (MASS::Pima.te)
## Your CSV: one row per patient, with these columns
PRED_COL    <- "predicted"  # the model's predicted probability of the event, 0 to 1
OUTCOME_COL <- "outcome"    # what happened: 1 = event, 0 = no event
GROUPS      <- 10           # number of risk groups (equal-sized by predicted risk), 5 to 20
EVENT_NAME  <- NULL         # the event, for axis titles and the legend, e.g. "30-day mortality"; NULL = "event"
MODEL_NAME  <- NULL         # the model and where it is checked, e.g. "the XYZ score in an external cohort"
