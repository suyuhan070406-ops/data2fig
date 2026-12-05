## =========================================================================
##  Microscopy image plate from YOUR fluorescence image files (single channels
##  + merge), Nature standard, in R mode or SQL mode.
##  Paste the WHOLE script into RStudio, fill in the settings below, press Source.
##  There is NO demo data: with DATA_FILE or UM_PER_PIXEL left at NULL the script
##  stops before drawing and says exactly what it needs.
##  MODE "sql": DuckDB SQL reads the image list and computes each channel's
##  intensity range; MODE "r": base R does. Both give the same figure and files.
##  For fluorescence channels (dark background). Brightfield, H&E or IHC colour
##  images must be shown in true colour, which this template does not do.
##
##  DATA_FILE: a comma-separated CSV (saved as UTF-8: in Excel, "CSV UTF-8")
##  with one row per channel (1 to 4 channels; with 2 or more a merge panel is
##  added). Its FIRST line is the header; columns:
##    file    - image file: PNG, TIFF or JPEG (the CRAN packages png, tiff and jpeg
##              install on first use); absolute path, or relative to the CSV's
##              folder. All channels must have the same width and height in pixels.
##              Use the raw export (8- or 16-bit unsigned, or 32-bit floating
##              point; JPEG is lossy: avoid it if you can).
##    channel - channel name shown above its panel and in the legend, e.g. DAPI.
##    plane   - optional: for a colour (RGB) file, which plane holds this channel:
##              red, green or blue (several rows may name the same RGB file).
##              Leave empty for greyscale files.
##    page    - optional: for a multi-page TIFF (e.g. a Fiji channel stack), which
##              page (1, 2, ...) holds this channel. Leave empty for one-page files.
##    colour  - optional: colour of the channel in the merge: green, magenta, cyan,
##              yellow, blue or grey. Default: green + magenta for 2 channels;
##              cyan + magenta + yellow for 3; cyan + magenta + yellow + blue for 4.
##              Red is not offered (red-green merges are unreadable for colour-blind
##              readers); pairs they cannot tell apart (green with yellow, cyan with
##              grey) are refused, and so are sets in which two colours add up to a
##              third (green + magenta = grey, yellow + blue = grey, green + blue = cyan).
##    Example CSV:   file,channel
##                   dapi.tif,DAPI
##                   phalloidin.tif,Phalloidin
##  On Windows write paths with forward slashes, e.g. "C:/Users/me/images.csv"
##  (a backslash stops R), or use DATA_FILE <- file.choose() to pick the file.
##  UM_PER_PIXEL: micrometres per pixel of these images, from the acquisition
##    metadata (Fiji: Image > Properties, "Pixel width"). Required: it sets the
##    scale bar. All channels must share it. A TIFF that stores its own
##    calibration (Fiji/ImageJ or OME) must agree with it, or the script stops.
## =========================================================================
MODE         <- "r"     # "r" or "sql"
DATA_FILE    <- NULL    # path to your CSV listing the image files (columns above), with forward
                        #   slashes, also on Windows: "C:/Users/me/images.csv"
UM_PER_PIXEL <- NULL    # micrometres per pixel, e.g. 0.108 (required)

## Optional display settings (the defaults are safe)
WIDTH_MM           <- 89      # 89 (single column) or 183 (double column)
N_COL              <- NULL    # panels per row; NULL = automatic
SATURATED_PERCENT  <- 0       # 0 to 5: automatic limits leave at most this % of each channel's pixels
                              #   beyond each limit (0 = each channel's minimum and maximum). Pixels AT
                              #   a limit are also shown black or full, so ties can make the shown share
                              #   larger; the legend reports the real shares.
DISPLAY_RANGE      <- NULL    # fixed limits instead of automatic ones, per channel name, e.g.
                              #   list(DAPI = c(150, 18000), Phalloidin = c(300, 12000))  (black, full).
                              #   Plates that will be COMPARED (e.g. control and treated) MUST use the same
                              #   limits: run one plate, then paste the DISPLAY_RANGE line it prints here
                              #   (and its BIN line, if it prints one: compared plates must be binned alike).
BIN                <- "auto"  # large images: "auto" shows an image that has at least twice as many pixels
                              #   across as its printed panel holds at 600 dpi with each k x k block of
                              #   pixels averaged into one (k as large as possible while keeping at least
                              #   the 600 dpi pixel count); smaller images are shown pixel for pixel. Saves
                              #   memory and file size. 1 = never bin; a whole number k = always bin k x k.
                              #   The scale bar stays exact, and the legend states the binning. (With
                              #   TARGET <- "document" the printed panel is 1.5 x larger, so fewer images
                              #   are binned, and by a smaller k.)
SCALE_BAR_UM       <- NULL    # scale-bar length in micrometres; NULL = a round length (1, 2 or
                              #   5 x 10^k) of at most a fifth of the image width
SINGLE_CHANNEL_LUT <- "grey"  # single-channel panels in "grey" (recommended) or "colour"
LEGEND_TITLE       <- NULL    # first sentence of the legend (your message); NULL = neutral
REPRESENTATIVE_OF  <- NULL    # e.g. "Representative of 12 fields from 3 independent experiments"
PRIOR_PROCESSING   <- NULL    # what was done to the images BEFORE export, for the legend, e.g.
                              #   "Maximum-intensity projections of 15 z-slices; no other processing" or
                              #   "No processing before export"; NULL = a placeholder you must fill in
