## =========================================================================
##  Gel or western blot panel with densitometry, from YOUR files
##  (R mode or SQL mode). Paste the WHOLE script into RStudio, fill in the
##  settings below and press Source.
##  There is NO demo data: a blot cannot be made up. While any REQUIRED setting
##  is NULL the script stops before drawing and says exactly what it needs.
##
##  Panel a: your blot or gel, cropped to the bands you name; sample names above
##  the lanes (group names above them), size markers (kDa, or bp/kb for DNA) on
##  the left at the pixel rows YOU give, band names on the right. Panel b (c, d,
##  ... for more targets): each target band divided by the loading control of the
##  same lane; every lane is a point, with the group mean and s.e.m. beside the
##  points (points only for groups of fewer than 3 lanes).
##  MODE "sql": DuckDB SQL reads the tables, measures the bands (when DATA_FILE is
##  NULL), normalises and summarises; MODE "r": base R does. Same numbers.
##
##  Nature's image-integrity rules this script follows (and states in the legend):
##  * Keep the uncropped, unprocessed original image(s): Nature asks for them in
##    the Supplementary Information. The crop coordinates are saved next to the
##    figure so the cropped regions can be marked on the originals.
##  * The loading control comes from the same blot (SAME_BLOT must be TRUE).
##  * Lanes that were not adjacent on the gel are separated by a white gap and
##    named in the legend (the script finds them from the lane numbers).
##  * One blot per figure: no quantitative comparison across gels.
##  * Pixels are shown as supplied: one linear display range for the whole image
##    (DISPLAY_RANGE), nothing else; crops keep the image's aspect ratio.
##  * Every shown lane is accounted for: a missing value, or a loading control at
##    or below background (no ratio), is named in the legend; a target at or
##    below background is kept and plotted at its value (0 or below).
##
##  Pixel coordinates as ImageJ/Fiji shows them (image without a spatial scale:
##  Analyze > Set Scale > Click to Remove Scale): 0 at the top-left corner of the
##  uncropped image, x to the right, y down; box edges are included.
##
##  Your files (CSV with a header row; comma-, semicolon- or tab-separated; these
##  column names, in any order):
##  LANE_FILE    one row per lane to show, in the order to show them:
##                 lane   - lane number on the gel (1 = leftmost lane), whole number
##                 sample - label printed above the lane, e.g. V1
##                 group  - condition compared in panel b, e.g. Vehicle
##  BAND_FILE    one row per shown lane and band (every lane needs every band,
##               the loading control included):
##                 lane, band (protein as printed, e.g. p-ERK, GAPDH),
##                 x_min, x_max, y_min, y_max (box around that band, pixels; at
##                 least 3 rows tall: its top and bottom rows give the background)
##                 or Fiji's rectangle bx, by, width, height (Measure with
##                 "Bounding rectangle"; or x, y, width, height from
##                 Edit > Selection > Specify): x_max = bx + width - 1,
##                 y_max = by + height - 1
##                 image - only when IMAGE_FILE has several files: its file name
##  MARKER_FILE  your size ladder: size (or kda), y (pixel row of that ladder band).
##               Markers are drawn where their row lies inside a cropped strip;
##               strips without one are named in the legend.
##  DATA_FILE    optional, your own densitometry: lane, band (target), intensity,
##               loading_control_intensity (same lane, same blot). A shown lane
##               with no row counts as missing and is named in the legend.
## =========================================================================
MODE            <- "r"    # "r" or "sql"
IMAGE_FILE      <- NULL   # REQUIRED: your uncropped blot image, PNG or TIFF (8- or 16-bit), greyscale (e.g. "blot.tif"); several aligned exposures or channels of the SAME membrane, same size: c("blot_target.tif", "blot_actin.tif")
LANE_FILE       <- NULL   # REQUIRED: CSV lane, sample, group (see above)
BAND_FILE       <- NULL   # REQUIRED: CSV lane, band, x_min, x_max, y_min, y_max [, image] (or bx, by, width, height)
MARKER_FILE     <- NULL   # REQUIRED: CSV size (or kda), y (your ladder)
LOADING_CONTROL <- NULL   # REQUIRED: band name of the loading control as written in BAND_FILE, e.g. "GAPDH"
SAME_BLOT       <- NULL   # REQUIRED: TRUE (no quotes) confirms the targets and the loading control were detected on this one membrane (for ASSAY "gel": in this one gel), Nature's rule; anything else stops
DATA_FILE       <- NULL   # optional: your densitometry CSV (lane, band, intensity, loading_control_intensity); NULL = the script measures the BAND_FILE boxes on the image

## Optional settings
ASSAY             <- "immunoblot"   # "immunoblot" (western blot: bands detected on a membrane) or "gel" (bands detected in the gel itself: Coomassie, stain-free, in-gel fluorescence, DNA or RNA gel); sets the legend wording
MARKER_UNIT       <- "kDa"  # unit of the ladder sizes in MARKER_FILE: "kDa" (protein), "bp" or "kb" (DNA, RNA)
BANDS_DARK        <- TRUE   # TRUE: dark bands on a light background (film, Coomassie, inverted export); FALSE: light bands on dark (fluorescence, digital chemiluminescence, raw imager TIFF)
REFERENCE_GROUP   <- NULL   # a group whose mean ratio is set to 1 (e.g. "Vehicle"); NULL = plain target / loading-control ratio
STRIP_PAD_PX      <- NULL   # pixel rows shown above and below each band's boxes in panel a; NULL = one box height, extended by up to two more box heights to reach the nearest marker row (strips that then overlap are shown as one crop)
DISPLAY_RANGE     <- NULL   # c(black, white) pixel values, applied linearly to the whole image; NULL = the file's full range (0-255 or 0-65535), i.e. as supplied
WIDTH_MM          <- 89     # 89 (single column) or 183 (double column)
Y_TITLE           <- NULL   # y-axis title(s) for the densitometry panels, one per target or one for all; NULL = "Ratio of <target> to <loading control>"
GROUP_TITLE       <- NULL   # x-axis title of the densitometry panels; NULL = none (the group names say it)
LEGEND_TITLE      <- NULL   # first sentence of the legend (your message); NULL = a neutral description
LANE_IS           <- NULL   # what one lane is, for the legend, e.g. "lysate from an independent culture" or "a technical replicate of one lysate"
QUANT_METHOD      <- NULL   # with DATA_FILE: how the intensities were measured, for the legend, e.g. "Image Studio 5.2, median background of a border around each band"
REPRESENTATIVE_OF <- NULL   # e.g. "Representative of 3 independent experiments"
