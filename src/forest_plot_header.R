## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (survival::colon, a colon-cancer trial)
## Your CSV: one row per patient (time to an event, censored or not), with these columns.
## The values below describe the demo data; change them to match your CSV.
TIME_COL    <- "time"     # follow-up time: numbers >= 0, any unit (hazard ratios do not depend on it)
EVENT_COL   <- "status"   # event indicator
EVENT_VALUE <- 1          # value of EVENT_COL that marks the event (demo: 1 = died); any other value = censored
ARM_COL     <- "rx"       # treatment arm of each patient
ARM_TREAT   <- "Lev+5FU"  # value of ARM_COL for the treated arm ...
ARM_CONTROL <- "Obs"      # ... and for the comparison arm; rows in any other arm are left out and counted
KEEP_COL    <- "etype"    # use only rows where KEEP_COL equals KEEP_VALUE; NULL = every row
KEEP_VALUE  <- 2          #   (the demo has two rows per patient: etype 1 = recurrence, 2 = death)
## Subgroups, in the order drawn. Each is a column with codes (codes = c("value" = "label", ...);
## other values are left out of that subgroup and counted) or a numeric column split at `cut`
## (below cut = first label, cut or above = second label). title = the heading in the figure.
SUBGROUPS <- list(
  list(col = "sex",      title = "Sex",                  codes = c("0" = "Female", "1" = "Male")),
  list(col = "age",      title = "Age (years)",          cut = 65, labels = c("Under 65", "65 or over")),
  list(col = "nodes",    title = "Positive lymph nodes", cut = 5,  labels = c("4 or fewer", "5 or more")),
  list(col = "obstruct", title = "Bowel obstruction",    codes = c("0" = "No", "1" = "Yes")))
## Wording in the figure and legend (NULL = the demo wording, or the values above for your CSV)
TREAT_LABEL   <- NULL     # name of the treated arm, e.g. "D-penicillamine"
CONTROL_LABEL <- NULL     # name of the comparison arm, e.g. "placebo"
EVENT_LABEL   <- NULL     # the event, singular, e.g. "death" (NULL for your CSV = "the event")
EVENTS_LABEL  <- NULL     # column title for the event counts, e.g. "Deaths"
ROW_NOUN      <- NULL     # what one row is, plural, e.g. "patients"
