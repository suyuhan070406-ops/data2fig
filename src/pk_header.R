## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Pharmacokinetics: a, the one-compartment model with first-order absorption and its
##  fitted rates; b, concentration against time for every subject with the fitted curve and
##  its AUC shaded; c, the same on a log scale (the elimination phase is a straight line).
##  Non-compartmental summaries (AUC, Cmax, Tmax, half-life) per subject in the legend.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's Theoph: theophylline given by
                     # mouth to 12 subjects, Boeckmann, Sheiner and Beal, 1994)
## Your CSV: one row per sample, with these columns. The dose is given once, at time 0, by mouth.
SUBJECT_COL <- "Subject"  # subject identifier
TIME_COL    <- "Time"     # time since the dose, in TIME_UNIT
CONC_COL    <- "conc"     # concentration, in CONC_UNIT
DOSE_COL    <- "Dose"     # the subject's dose, in DOSE_UNIT (the same on every row of a subject)
TIME_UNIT   <- "h"
CONC_UNIT   <- "mg/L"
DOSE_UNIT   <- "mg/kg"
DRUG        <- NULL       # the drug's name for the legend; NULL = "the drug" (demo: theophylline)
