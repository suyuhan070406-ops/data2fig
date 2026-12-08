## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Treatment response per patient: a, waterfall plot of the best change in tumour size
##  (one bar per patient, sorted, RECIST lines at +20% and -30%); b, swimmer plot of the
##  time on treatment (one bar per patient, arrow = still on treatment), coloured alike.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = a SIMULATED demo trial of 30 patients (not data)
## Your CSV: one row per patient
PATIENT_COL  <- "patient"        # patient identifier
CHANGE_COL   <- "best_change"    # best change in the sum of target lesions from baseline, in % (-100 to ...)
TIME_COL     <- "months"         # time on treatment
ONGOING_COL  <- "ongoing"        # 1 = still on treatment at data cut-off (arrow), 0 = stopped; NULL = none
RESPONSE_COL <- NULL             # best overall response (CR, PR, SD, PD); NULL = from CHANGE_COL by RECIST size rules
TIME_UNIT    <- "months"
TRIAL_NAME   <- NULL             # what the patients received, for the legend, e.g. "drug X in a phase 2 trial"
