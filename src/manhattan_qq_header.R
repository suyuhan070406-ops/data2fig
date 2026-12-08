## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (qqman::gwasResults, simulated)
# Your CSV: one row per tested marker, with columns
#   SNP  marker name (text, kept exactly as written, e.g. leading zeros)
#   CHR  chromosome as a whole number (e.g. X = 23, Y = 24, MT = 25)
#   BP   position on the chromosome (base pairs)
#   P    P value of the association test, 0 < P <= 1 (rows with P = 0 are listed in the legend, not drawn)
UNIT_NAME  <- "SNP"           # what one row is (legend)
GROUP_NAME <- "chromosome"    # what CHR numbers (x-axis title "Chromosome number" and legend)
GWS  <- 5e-8                  # genome-wide significance threshold
SUGG <- 1e-5                  # suggestive threshold
LOCUS_HALF_WIDTH <- 500000    # in BP units: markers this close to a lead SNP form its locus (legend, panel b)
