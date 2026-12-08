## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Both modes produce the same source data and the same figure.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (pls::gasoline NIR spectra)
## Your CSV: one row per sample, with a sample ID column, a number column used to order
## and colour the spectra, and one column per wavelength named BAND_PREFIX + wavelength
## (nm900, nm902, ...). Samples missing the number or any spectral value are excluded
## and counted.
SAMPLE_COL   <- "sample"  # sample ID: text or numbers, one row per sample (no repeats)
RESPONSE_COL <- "octane"  # number that orders and colours the spectra (e.g. a measured property)
BAND_PREFIX  <- "nm"      # spectral columns are named this prefix followed by the wavelength
N_SHOW       <- 8         # spectra shown, at evenly spaced ranks (lowest and highest included)
## Wording in the figure and the legend (NULL = the demo wording shown; for your CSV, the
## column names or neutral words: "samples", "Signal")
RESPONSE_LABEL <- NULL    # short key header above the numbers, e.g. "Fat (%)"; NULL = "Octane"
RESPONSE_NOUN  <- NULL    # the number in the legend, e.g. "fat content (%)"; NULL = "octane number"
SAMPLE_NOUN    <- NULL    # what one row is, plural, e.g. "meat samples"; NULL = "gasoline samples"
SIGNAL_NAME    <- NULL    # y quantity, e.g. "Absorbance, log(1/T)"; NULL = "Absorbance, log(1/R)"
X_LABEL        <- NULL    # x-axis title with unit, exponents with ^, e.g. "Wavenumber (cm^-1)";
                          # NULL = "Wavelength (nm)"
