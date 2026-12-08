## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (Lee et al. 2020 qPCR data from the rtpcr package)
## Your CSV: one row per well (column names set below; the demo uses its own):
##   condition   text, e.g. protocol or treatment; 1 to 3 conditions. The first condition in
##               the file at the first sampling point is the calibrator (fold change 1).
##   point       sampling point, text such as D7 or t1 (ordered by the number in the label)
##   replicate   biological replicate number; at least 2 per condition and point. Rows with
##               the same condition, point and replicate are technical replicates (averaged).
##   Ct_<TARGET_GENE>, Ct_<REF>  Ct values (cycles) of the target and the reference gene
##   <TARGET_GENE>, <REF>        optional per-well amplification factors (2 = 100 % efficiency)
## Rows missing a value in a required column are excluded and counted per column.
CONDITION_COL <- "factor1"   # column: condition
POINT_COL     <- "DS"        # column: sampling point
REP_COL       <- "biolRep"   # column: biological replicate number
TARGET_GENE        <- "APOE"      # target gene: Ct column "Ct_APOE", optional efficiency column "APOE"
REF           <- "GAPDH"     # reference gene: Ct column "Ct_GAPDH", optional efficiency column "GAPDH"
REPEATED      <- FALSE       # TRUE: replicate k of a condition is the same culture or individual sampled at every point (linear mixed model); FALSE: a new one at each point (two-way ANOVA; the demo data are documented as independent)
## Wording (NULL = the demo's wording for the demo data; generic wording for your CSV)
POINT_LABEL     <- NULL      # x-axis title, e.g. "Hours after treatment"; NULL = "Sampling point"
CONDITION_LABEL <- NULL      # key title, e.g. "Treatment"; NULL = "Condition"

