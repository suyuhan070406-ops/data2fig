## =========================================================================
##  Nature-standard figure from YOUR data, in R mode or SQL mode
##  Powder X-ray diffraction (XRD) pattern with a reference stick pattern:
##  your measured pattern (line) above, the reference reflections (sticks,
##  labelled hkl) below, on one shared 2theta axis.
##  There is NO demo data: diffraction patterns cannot be made up, so the
##  script draws nothing until DATA_FILE and a reference are set below.
##  Paste the WHOLE script into RStudio and press Source.
##  Both modes read the text of your files by the same rule; MODE "sql": DuckDB
##  SQL turns it into numbers, counts what is missing and excludes it (and
##  enumerates the reflections of a cubic structure); MODE "r": base R does.
##  Both modes give the same source data and the same figure.
##  File names go in quotes: "scan.xy" for a file in the working directory, or
##  the full path with forward slashes, e.g. "C:/Users/me/data/scan.xy".
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # REQUIRED: your measured pattern, e.g. "scan.xy", either
                     #   .xy, .txt, .dat, .xye, .ras: one point per line, 2theta (degrees) then intensity
                     #     (a third number, e.g. an e.s.d., is allowed and not used), separated by spaces,
                     #     tabs, commas or semicolons; numbers with a decimal POINT and no thousands
                     #     separators. Header and comment lines are skipped and counted. Counts-only files
                     #     (e.g. Rigaku .asc) are refused: export 2theta and intensity as two columns; or
                     #   .csv with a header row: one row per point (columns TTH_COL and INT_COL), separated
                     #     by commas, semicolons or tabs; lines above the header (instrument settings) are
                     #     skipped and counted.
                     #   One scan per file. NULL = the script stops and says what it needs.
TTH_COL   <- NULL    # .csv only: name of the 2theta column (degrees); NULL = the first column
INT_COL   <- NULL    # .csv only: name of the intensity column (counts or any linear unit; background-
                     #   subtracted values below zero are fine); NULL = the second column
TTH_RANGE <- NULL    # optional c(from, to) in degrees: draw only this part of the pattern; NULL = all of it

## REQUIRED: a reference, EITHER a peak list (REF_FILE) OR a cubic crystal (LATTICE_A,
## STRUCTURE and WAVELENGTH), from which the script computes the allowed reflections.
REF_FILE     <- NULL          # peak list with a header row, one row per reflection (e.g. exported from
                              #   ICDD PDF, COD, VESTA or Mercury): a .csv (commas, semicolons or tabs) or a
                              #   text table with spaces, with the columns below, e.g. "si_peaks.csv"
REF_POS_COL  <- "two_theta"   #   reflection position: 2theta in degrees (REF_POS_KIND "2theta"), or the
REF_POS_KIND <- "2theta"      #   d-spacing in angstrom (REF_POS_KIND "d"; then WAVELENGTH is required).
                              #   2theta positions must be for the wavelength you measured with (ICDD lists
                              #   default to Cu K-alpha1, 1.5406 A); if unsure, use the d-spacings.
REF_INT_COL  <- "intensity"   #   relative intensity, zero or more, any scale (rescaled: strongest = 100);
                              #   rows with zero intensity are not drawn
REF_HKL_COL  <- "hkl"         #   Miller indices: one column as text, e.g. 111, "1 1 1", "(220)" or "1 -1 0"
                              #   (shown with a minus sign, no overbar), or three columns, e.g.
                              #   c("h", "k", "l"); NULL = no labels; an empty cell = no label for that row
LATTICE_A    <- NULL          # cubic lattice constant a in angstrom, e.g. 5.431 (silicon)
STRUCTURE    <- NULL          # "simple" (primitive), "bcc", "fcc" or "diamond" (diamond cubic)
WAVELENGTH   <- NULL          # X-ray wavelength in angstrom, e.g. 1.5406 (Cu K-alpha1), 0.7093 (Mo K-alpha1),
                              #   1.7890 (Co K-alpha1); with a 2theta peak list, the wavelength you measured
                              #   with, named in the legend (NULL = the legend asks you to state it)

## Wording in the figure and the legend (NULL = neutral wording)
SAMPLE_NAME    <- NULL   # what was measured, for the legend, e.g. "the annealed ZnO film"; NULL = "the sample"
REF_LABEL      <- NULL   # short name beside the sticks, e.g. "Si"; NULL = "Reference"
REF_SOURCE     <- NULL   # where the peak list comes from, for the legend, e.g. "ICDD PDF 00-027-1402";
                         #   NULL = the file name (peak list) or the crystal settings (computed)
INTENSITY_UNIT <- NULL   # unit of the measured intensity, shown on the scale bar, e.g. "counts" or
                         #   "counts s^-1" (^ makes an exponent); NULL = arbitrary units ("a.u.")
PROCESSING     <- NULL   # how the intensities were processed, for the legend, e.g. "background subtracted
                         #   (Sonneveld-Visser), K-alpha2 stripped"; NULL = not stated (the legend asks
                         #   you to state it when intensities go below zero)
WIDTH_MM  <- 89          # 89 (single column) or 183 (double column)
HEIGHT_MM <- 70          # total height in mm, at most 170 (the script stops if the panels do not fit)
