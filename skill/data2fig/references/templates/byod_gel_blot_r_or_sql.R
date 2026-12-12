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

## =========================================================================
##  5. The figure: a, YOUR blot cropped to the bands you name, with sample,
##     group, band and size-marker labels; b (c, ...), each target band
##     divided by the loading control of the same lane, every lane a point,
##     group mean and s.e.m. beside the points (groups of 3 or more lanes).
##     (89 or 183 mm wide; the height follows the crop, max 170 mm)
##     Message: what your blot shows (LEGEND_TITLE); there is no demo data.
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
halt <- function(...) stop(..., call. = FALSE)
and_list <- function(x) if (length(x) <= 1) paste(x) else paste(paste(x[-length(x)], collapse = ", "), "and", x[length(x)])

## ---- 5a. Settings: stop before anything is drawn if an input is missing ----
need_set <- c(
  if (is.null(IMAGE_FILE)) paste0(
    "  IMAGE_FILE      <- \"blot.tif\"\n",
    "      your uncropped, unprocessed blot image, PNG or TIFF, greyscale. Several aligned\n",
    "      exposures or channels of the SAME membrane: c(\"blot_target.tif\", \"blot_actin.tif\")\n"),
  if (is.null(LANE_FILE)) paste0(
    "  LANE_FILE       <- \"lanes.csv\"\n",
    "      one row per lane to show, in the order shown, columns: lane (lane number on the\n",
    "      gel, 1 = leftmost), sample (label above the lane), group (condition in panel b)\n"),
  if (is.null(BAND_FILE)) paste0(
    "  BAND_FILE       <- \"bands.csv\"\n",
    "      one row per shown lane and band (the loading control too), columns: lane, band,\n",
    "      x_min, x_max, y_min, y_max (box around the band in pixels, as Fiji shows them;\n",
    "      or Fiji's bx, by, width, height); plus image (file name) when IMAGE_FILE has\n",
    "      several files\n"),
  if (is.null(MARKER_FILE)) paste0(
    "  MARKER_FILE     <- \"markers.csv\"\n",
    "      your size ladder, columns: size (or kda; unit in MARKER_UNIT), y (pixel row of\n",
    "      that ladder band in the image)\n"),
  if (is.null(LOADING_CONTROL)) paste0(
    "  LOADING_CONTROL <- \"GAPDH\"\n",
    "      the band name of the loading control, as written in BAND_FILE\n"),
  if (is.null(SAME_BLOT)) paste0(
    "  SAME_BLOT       <- TRUE\n",
    "      confirms that the targets and the loading control were detected on this one\n",
    "      membrane (Nature asks for the loading control from the same blot)\n"))
if (length(need_set)) {
  message("\nThis script draws a blot panel and its densitometry from YOUR files and contains no demo data.\n",
          "Set at the top of the script:\n", paste(need_set, collapse = ""),
          "Optional: DATA_FILE <- \"densitometry.csv\" (columns lane, band, intensity,\n",
          "  loading_control_intensity) to use your own densitometry; NULL = the script measures the boxes.")
  halt("D2F-E1001: ", "Nothing was drawn: set ", and_list(c("IMAGE_FILE", "LANE_FILE", "BAND_FILE", "MARKER_FILE", "LOADING_CONTROL",
       "SAME_BLOT")[c(is.null(IMAGE_FILE), is.null(LANE_FILE), is.null(BAND_FILE), is.null(MARKER_FILE),
       is.null(LOADING_CONTROL), is.null(SAME_BLOT))]), " at the top of the script (listed above), then press Source again.")
}
one_num <- function(x) is.numeric(x) && length(x) == 1 && is.finite(x)
one_txt <- function(x) is.character(x) && length(x) == 1 && !is.na(x) && nzchar(trimws(x))
opt_txt <- function(x) is.null(x) || one_txt(x)
quoted_flag <- function(x) is.character(x) && length(x) == 1 && !is.na(x) && toupper(trimws(x)) %in% c("TRUE", "FALSE", "T", "F")
if (quoted_flag(SAME_BLOT))
  halt("D2F-E1001: ", "SAME_BLOT is the text \"", SAME_BLOT, "\" in quotes, which R does not read as a yes: write SAME_BLOT <- TRUE ",
       "without quotes.")
if (!isTRUE(SAME_BLOT))
  halt("D2F-E1001: ", "SAME_BLOT is not TRUE. Nature asks that the loading control comes from the same blot as the target ",
       "bands, and this script normalises only within one membrane (or gel). If the loading control was run on another ",
       "gel, it is a sample-processing control: show that blot separately and do not divide by it.")
if (!one_txt(LOADING_CONTROL)) halt("D2F-E1001: ", "LOADING_CONTROL must be one band name in quotes, e.g. \"GAPDH\".")
if (!one_txt(ASSAY) || !ASSAY %in% c("immunoblot", "gel"))
  halt("D2F-E1001: ", "ASSAY must be \"immunoblot\" (western blot) or \"gel\" (bands detected in the gel itself: Coomassie, stain-free, ",
       "in-gel fluorescence, DNA or RNA gel).")
MU <- if (one_txt(MARKER_UNIT)) c(kda = "kDa", bp = "bp", kb = "kb")[tolower(trimws(MARKER_UNIT))] else NA
if (is.na(MU)) halt("D2F-E1001: ", "MARKER_UNIT must be \"kDa\" (protein ladder), \"bp\" or \"kb\" (DNA or RNA ladder).")
MU <- unname(MU)
if (!is.character(IMAGE_FILE) || !length(IMAGE_FILE) || anyNA(IMAGE_FILE))
  halt("D2F-E1001: ", "IMAGE_FILE must be the path to your blot image in quotes, e.g. \"blot.tif\" (or several: c(\"a.tif\", \"b.tif\")).")
for (s in c("LANE_FILE", "BAND_FILE", "MARKER_FILE", if (!is.null(DATA_FILE)) "DATA_FILE")) {
  v <- get(s)
  if (!one_txt(v)) halt("D2F-E1001: ", s, " must be the path to one CSV file in quotes.")
  if (grepl("\\.(png|tiff?|jpe?g)$", v, ignore.case = TRUE))
    halt("D2F-E2001: ", s, " is an image (", basename(v), "); it must be a CSV table (see the columns at the top of the script).")
}
for (f in c(IMAGE_FILE, LANE_FILE, BAND_FILE, MARKER_FILE, DATA_FILE))
  if (!file.exists(f)) halt("D2F-E2003: ", "File not found: ", f, " (the working directory is ", getwd(), "). Give the full path.")
if (!one_num(WIDTH_MM) || !WIDTH_MM %in% c(89, 183)) halt("D2F-E1001: ", "WIDTH_MM must be 89 (single column) or 183 (double column).")
if (!is.null(STRIP_PAD_PX) && (!one_num(STRIP_PAD_PX) || STRIP_PAD_PX < 0 || STRIP_PAD_PX != round(STRIP_PAD_PX)))
  halt("D2F-E3001: ", "STRIP_PAD_PX must be NULL (automatic) or a whole number of pixels, 0 or more.")
if (quoted_flag(BANDS_DARK)) halt("D2F-E1001: ", "BANDS_DARK is the text \"", BANDS_DARK, "\" in quotes: write BANDS_DARK <- TRUE or ",
                                  "BANDS_DARK <- FALSE without quotes.")
if (!isTRUE(BANDS_DARK) && !isFALSE(BANDS_DARK)) halt("D2F-E1001: ", "BANDS_DARK must be TRUE (dark bands on light) or FALSE (light bands on dark).")
if (!is.null(DISPLAY_RANGE) && (!is.numeric(DISPLAY_RANGE) || length(DISPLAY_RANGE) != 2 || anyNA(DISPLAY_RANGE) ||
                                DISPLAY_RANGE[2] <= DISPLAY_RANGE[1]))
  halt("D2F-E1001: ", "DISPLAY_RANGE must be NULL or two pixel values c(black, white) with black < white, e.g. c(0, 40000).")
if (!opt_txt(REFERENCE_GROUP) || !opt_txt(GROUP_TITLE) || !opt_txt(LEGEND_TITLE) || !opt_txt(REPRESENTATIVE_OF) ||
    !opt_txt(LANE_IS) || !opt_txt(QUANT_METHOD))
  halt("D2F-E1001: ", "REFERENCE_GROUP, GROUP_TITLE, LEGEND_TITLE, LANE_IS, QUANT_METHOD and REPRESENTATIVE_OF must be NULL or one ",
       "piece of text in quotes.")
if (!is.null(Y_TITLE) && (!is.character(Y_TITLE) || anyNA(Y_TITLE) || !length(Y_TITLE)))
  halt("D2F-E1001: ", "Y_TITLE must be NULL or text in quotes (one per target band, or one for all).")
need_pkg <- function(p)
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
need_pkg("patchwork")
LC <- trimws(LOADING_CONTROL); DARK <- isTRUE(BANDS_DARK); GEL <- ASSAY == "gel"

## ---- 5b. Read the tables (the first part that differs by MODE) -------------
if (MODE == "sql") {
  for (p in c("DBI", "duckdb")) need_pkg(p)
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
}
csv_lines <- function(path) { fc <- file(path, encoding = "UTF-8-BOM"); on.exit(close(fc)); readLines(fc, warn = FALSE) }
read_tab <- function(file) {
  path <- normalizePath(file)
  message("Reading ", path)
  # same checks in both modes: separator from the header line, and every line as many fields as the header
  txt <- csv_lines(path)
  if (!length(txt) || !nzchar(trimws(txt[1]))) halt("D2F-E2003: ", basename(file), " is empty or its first line (the header) is blank.")
  seps <- c(",", ";", "\t")
  n_hdr <- vapply(seps, function(s) { tc <- textConnection(txt[1]); on.exit(close(tc))
    as.numeric(utils::count.fields(tc, sep = s, quote = "\"", comment.char = "")[1]) }, 1)
  sep <- seps[which.max(n_hdr)]
  if (sep != ",") message("  ", basename(file), ": ", if (sep == ";") "semicolon" else "tab", "-separated")
  fc <- file(path, encoding = "UTF-8-BOM")
  nf <- utils::count.fields(fc, sep = sep, quote = "\"", blank.lines.skip = FALSE, comment.char = "")
  close(fc)
  if (length(nf) == length(txt)) {
    blank <- grepl("^[[:space:],;]*$", txt)
    bad <- which(!blank & !is.na(nf) & nf != nf[1])
    if (length(bad)) halt("D2F-E2003: ", basename(file), ": CSV line ", bad[1], " has ", nf[bad[1]], " fields but the header (line 1) has ",
                          nf[1], if (length(bad) > 1) paste0(" (also line(s) ", paste(utils::head(bad[-1], 8), collapse = ", "), ")") else "",
                          if (nf[bad[1]] > nf[1]) ". Remove the extra separator (often one at the end of the line)" else
                            ". Add the missing value(s) (leave a value empty between two separators if it is missing)",
                          " so that every row has the header's columns.")
  }
  x <- if (MODE == "sql") DBI::dbGetQuery(con, sprintf(paste0(
    "SELECT * FROM read_csv_auto('%s', header = true, all_varchar = true, delim = '%s', nullstr = ['NA', ''])"),
    gsub("'", "''", path), if (sep == "\t") "\\t" else sep))
  else utils::read.csv(path, sep = sep, colClasses = "character", na.strings = c("NA", ""), check.names = FALSE,
                       fileEncoding = "UTF-8-BOM", row.names = NULL)
  x <- as.data.frame(x, stringsAsFactors = FALSE)
  names(x) <- tolower(trimws(names(x)))
  x[] <- lapply(x, function(v) { v <- trimws(as.character(v)); v[!is.na(v) & v == ""] <- NA; v })
  line <- seq_len(nrow(x)) + 1                       # CSV line numbers (line 1 = header)
  empty <- if (ncol(x)) rowSums(!is.na(x)) == 0 else logical(nrow(x))
  x <- x[!empty, , drop = FALSE]; rownames(x) <- NULL
  attr(x, "line") <- line[!empty]; attr(x, "n_read") <- length(line); attr(x, "file") <- basename(file)
  x
}
tab_lane <- read_tab(LANE_FILE); tab_band <- read_tab(BAND_FILE); tab_mark <- read_tab(MARKER_FILE)
tab_dens <- if (!is.null(DATA_FILE)) read_tab(DATA_FILE) else NULL

## ---- 5c. Check the tables (identical in both modes) -------------------------
need_cols <- function(x, cols, header) {
  miss <- setdiff(cols, names(x))
  if (length(miss)) halt("D2F-E2001: ", attr(x, "file"), " needs the column(s) ", paste(miss, collapse = ", "), "; it has: ",
                         paste(names(x), collapse = ", "), ". Expected header: ", header)
  if (!nrow(x)) halt("D2F-E2003: ", attr(x, "file"), " has no rows.")
}
no_gaps <- function(x, cols) {
  m <- is.na(x[cols]); r <- which(rowSums(m) > 0)
  if (length(r)) halt("D2F-E2004: ", attr(x, "file"), ": every row needs ", paste(cols, collapse = ", "), "; a value is missing on CSV line(s) ",
                      paste(utils::head(attr(x, "line")[r], 10), collapse = ", "), ".")
}
fiji_hint <- paste0(" If these come from Fiji, remove the image's spatial scale (Analyze > Set Scale > Click to Remove ",
                    "Scale) and measure again, so that coordinates are in pixels.")
num_col <- function(x, col, whole = FALSE, lo = -Inf, hint = "") {
  v <- x[[col]]; n <- suppressWarnings(as.numeric(v))
  bad <- !is.na(v) & (is.na(n) | !is.finite(n) | n < lo | (whole & abs(n - round(n)) > 1e-9))
  if (any(bad)) halt("D2F-E2001: ", "Column ", col, " of ", attr(x, "file"), " must hold ", if (whole) "whole numbers" else "numbers",
                     if (lo > -Inf) paste0(" of at least ", lo) else "", "; found '",
                     paste(utils::head(v[bad], 5), collapse = "', '"), "' on CSV line(s) ",
                     paste(utils::head(attr(x, "line")[bad], 10), collapse = ", "), ".",
                     if (any(grepl("^-?[0-9]*,[0-9]+$", v[bad]))) " Use a full stop as the decimal mark (1.5, not 1,5)." else "",
                     if (whole && any(is.finite(n[bad]) & n[bad] >= lo)) hint else "")
  n
}
one_gel <- function(x) for (nm in intersect(c("gel", "blot", "membrane"), names(x))) {
  u <- unique(stats::na.omit(x[[nm]]))
  if (length(u) > 1) halt("D2F-E2001: ", attr(x, "file"), " lists ", length(u), " values in column ", nm, " (",
                          paste(utils::head(u, 5), collapse = ", "), "). This script draws and quantifies ONE blot: ",
                          "Nature does not accept quantitative comparison across gels. Make one figure per blot.")
}
for (x in Filter(Negate(is.null), list(tab_lane, tab_band, tab_dens))) one_gel(x)

# lanes: the design of panel a (no gaps allowed)
need_cols(tab_lane, c("lane", "sample", "group"), "lane,sample,group")
no_gaps(tab_lane, c("lane", "sample", "group"))
lanes <- data.frame(lane = num_col(tab_lane, "lane", whole = TRUE, lo = 1), sample = tab_lane$sample,
                    grp = tab_lane$group, stringsAsFactors = FALSE)
if (anyDuplicated(lanes$lane))
  halt("D2F-E2005: ", attr(tab_lane, "file"), " lists gel lane(s) ", paste(unique(lanes$lane[duplicated(lanes$lane)]), collapse = ", "),
       " twice: each lane can be shown once.")
lanes$ord <- seq_len(nrow(lanes))
groups <- unique(lanes$grp)
if (!is.null(REFERENCE_GROUP) && !REFERENCE_GROUP %in% groups)
  halt("D2F-E1001: ", "REFERENCE_GROUP \"", REFERENCE_GROUP, "\" is not a group in ", attr(tab_lane, "file"), "; groups: ",
       paste(groups, collapse = ", "), ".")
message(sprintf("[%s mode] %s: %d rows read, %d lanes shown in %d groups (%s)", toupper(MODE), attr(tab_lane, "file"),
                attr(tab_lane, "n_read"), nrow(lanes), length(groups), paste(groups, collapse = ", ")))

# images: read as supplied (integer pixel values of 8- and 16-bit files)
read_blot <- function(f) {
  ext <- tolower(tools::file_ext(f)); nm <- basename(f)
  if (ext == "png") {
    need_pkg("png"); x <- png::readPNG(f, info = TRUE)
    bits <- if (isTRUE(attr(x, "info")$bit.depth == 16)) 16 else 8
    x <- round(x * (2^bits - 1))
  } else if (ext %in% c("tif", "tiff")) {
    need_pkg("tiff"); info <- tiff::readTIFF(f, all = TRUE, info = TRUE, payload = FALSE)
    if (nrow(info) > 1) halt("D2F-E1001: ", nm, " has ", nrow(info), " pages: save each exposure or channel as its own file ",
                             "and list them all in IMAGE_FILE.")
    if (!is.null(info$sample.format) && grepl("float", info$sample.format[1], ignore.case = TRUE))
      halt("D2F-E1001: ", nm, " is a ", info$bits.per.sample[1], "-bit floating-point TIFF, i.e. a processed copy (such as Fiji's ",
           "32-bit type). Export the original 8- or 16-bit image from the imager or scanner software (Nature asks for ",
           "the unprocessed original) and set IMAGE_FILE to it.")
    x <- tiff::readTIFF(f, as.is = TRUE, info = TRUE); bits <- attr(x, "bits.per.sample")
    x <- array(as.numeric(x), dim(x))
  } else halt("D2F-E2003: ", "Image type '.", ext, "' is not supported (", nm, "): export the blot as PNG or TIFF ",
              "(not JPEG, which changes pixel values).")
  if (length(dim(x)) == 3) {
    k <- dim(x)[3]
    if (k == 2) x <- x[, , 1]
    else if (all(x[, , 1] == x[, , 2]) && all(x[, , 1] == x[, , 3])) x <- x[, , 1]
    else halt("D2F-E2001: ", nm, " is a colour image. Export each channel of the blot as its own greyscale file and list the ",
              "files in IMAGE_FILE (with an image column in BAND_FILE).")
  }
  if (anyNA(x)) halt("D2F-E2005: ", nm, " contains ", sum(is.na(x)), " missing (NaN) pixel values.")
  list(v = matrix(as.numeric(x), nrow(x), ncol(x)), vmax = 2^bits - 1, bits = bits, depth = paste0(bits, "-bit"), name = nm)
}
imgs <- lapply(normalizePath(IMAGE_FILE), read_blot)
img_names <- vapply(imgs, `[[`, "", "name")
if (anyDuplicated(img_names)) halt("D2F-E2001: ", "Two files in IMAGE_FILE have the same name (", img_names[duplicated(img_names)][1],
                                   "): rename one so the image column of BAND_FILE can tell them apart.")
dims <- t(vapply(imgs, function(im) dim(im$v), integer(2)))
if (nrow(unique(dims)) > 1)
  halt("D2F-E1001: ", "All images must be aligned exposures of the same membrane, with the same size; found ",
       paste(sprintf("%s %d x %d", img_names, dims[, 2], dims[, 1]), collapse = ", "), " (width x height in pixels).")
h_px <- dims[1, 1]; w_px <- dims[1, 2]
for (im in imgs) message(sprintf("  image %s: %d x %d pixels, %s greyscale, values %s to %s", im$name, w_px, h_px,
                                 im$depth, format(min(im$v)), format(max(im$v))))
# saturation: pixels at the file's limit (0 for dark bands, 2^bits - 1 for light bands), and at the image's own
# extreme value when that is a camera ceiling (2^k - 1 below the file's maximum) or a pile-up (clipping)
for (j in seq_along(imgs)) {
  im <- imgs[[j]]; v <- im$v
  lim <- if (DARK) 0 else im$vmax; ext <- if (DARK) min(v) else max(v)
  lev <- lim; why <- paste0(format(lim), ", the file's ", if (DARK) "minimum" else "maximum")
  if (ext != lim) {
    rest <- if (DARK) v[v > ext] else v[v < ext]
    n_ext <- sum(v == ext); n_next <- if (length(rest)) sum(v == (if (DARK) min(rest) else max(rest))) else 0
    k2 <- which(2^(8:15) - 1 == ext) + 7
    pow2 <- !DARK && length(k2) == 1
    pile <- n_ext >= 3 && n_ext >= 2 * n_next
    if (pow2) {
      lev <- c(ext, lev); why <- c(paste0(format(ext), ", the ceiling of a ", k2, "-bit camera"), why)
      message(sprintf("  image %s: its highest value, %s (2^%d - 1), is below the file's maximum (%s): the camera is probably %d-bit, so pixels at %s are counted as saturated. Check the camera's bit depth.",
                      im$name, format(ext), k2, format(im$vmax), k2, format(ext)))
    } else if (pile) {
      lev <- c(ext, lev); why <- c(paste0(format(ext), ", the image's own ", if (DARK) "minimum" else "maximum",
                                          ", where pixels pile up"), why)
      message(sprintf("  image %s: %d pixels share its %s value, %s, at least twice as many as the next value (a pile-up from clipping), so pixels at %s are counted as saturated.",
                      im$name, n_ext, if (DARK) "lowest" else "highest", format(ext), format(ext)))
    } else if (!DARK && im$bits > 8)
      message(sprintf("  image %s: highest value %s, below the file's maximum (%s). If the camera has fewer bits than the file (12 or 14), its maximum (4095 or 16383) is saturation: check the camera's bit depth.",
                      im$name, format(ext), format(im$vmax)))
  }
  imgs[[j]]$sat_lev <- lev; imgs[[j]]$sat_why <- why
}
if (is.null(DISPLAY_RANGE)) {
  v_lo <- min(vapply(imgs, function(im) min(im$v), 1)); v_hi <- max(vapply(imgs, function(im) max(im$v), 1))
  v_top <- max(vapply(imgs, `[[`, 1, "vmax"))
  if (v_hi - v_lo < 0.5 * v_top)
    message("  The image values run from ", format(v_lo), " to ", format(v_hi), " of the file's 0 to ", format(v_top),
            ": shown over the full range, the bands will look faint. To see them, set DISPLAY_RANGE <- c(", format(v_lo),
            ", ", format(v_hi), ") (one linear range for the whole image, stated in the legend).")
}

# bands: crop boxes (and measuring boxes when DATA_FILE is NULL)
box_cols <- c("x_min", "x_max", "y_min", "y_max")
fiji_cols <- if (all(c("bx", "by", "width", "height") %in% names(tab_band))) c("bx", "by") else
  if (all(c("x", "y", "width", "height") %in% names(tab_band))) c("x", "y") else NULL
if (all(box_cols %in% names(tab_band)) || is.null(fiji_cols)) {
  need_cols(tab_band, c("lane", "band", box_cols), paste0("lane,band,x_min,x_max,y_min,y_max (or Fiji's rectangle ",
            "lane,band,bx,by,width,height, with x_max = bx + width - 1 and y_max = by + height - 1)"))
  no_gaps(tab_band, c("lane", "band", box_cols))
  xy <- list(x0 = num_col(tab_band, "x_min", TRUE, 0, fiji_hint), x1 = num_col(tab_band, "x_max", TRUE, 0, fiji_hint),
             y0 = num_col(tab_band, "y_min", TRUE, 0, fiji_hint), y1 = num_col(tab_band, "y_max", TRUE, 0, fiji_hint))
} else {
  need_cols(tab_band, c("lane", "band", fiji_cols, "width", "height"), "lane,band,bx,by,width,height")
  no_gaps(tab_band, c("lane", "band", fiji_cols, "width", "height"))
  fx <- num_col(tab_band, fiji_cols[1], TRUE, 0, fiji_hint); fy <- num_col(tab_band, fiji_cols[2], TRUE, 0, fiji_hint)
  xy <- list(x0 = fx, x1 = fx + num_col(tab_band, "width", TRUE, 1, fiji_hint) - 1,
             y0 = fy, y1 = fy + num_col(tab_band, "height", TRUE, 1, fiji_hint) - 1)
  message("  ", attr(tab_band, "file"), ": Fiji rectangles (", fiji_cols[1], ", ", fiji_cols[2], ", width, height) taken as ",
          "box edges x_min = ", fiji_cols[1], ", x_max = ", fiji_cols[1], " + width - 1, y_min = ", fiji_cols[2], ", y_max = ",
          fiji_cols[2], " + height - 1")
}
bx <- data.frame(lane = num_col(tab_band, "lane", whole = TRUE, lo = 1), band = tab_band$band,
                 x0 = xy$x0, x1 = xy$x1, y0 = xy$y0, y1 = xy$y1, line = attr(tab_band, "line"), stringsAsFactors = FALSE)
if (length(imgs) > 1) {
  if (!"image" %in% names(tab_band))
    halt("D2F-E1001: ", "IMAGE_FILE lists ", length(imgs), " files, so ", attr(tab_band, "file"), " needs an image column saying which ",
         "file each band is on (", paste(img_names, collapse = " or "), ").")
  no_gaps(tab_band, "image")
  bx$img <- match(basename(tab_band$image), img_names)
  if (anyNA(bx$img)) halt("D2F-E2001: ", "The image column of ", attr(tab_band, "file"), " names '", tab_band$image[is.na(bx$img)][1],
                          "', which is not in IMAGE_FILE (", paste(img_names, collapse = ", "), ").")
} else {
  bx$img <- 1L
  if ("image" %in% names(tab_band) && any(!is.na(tab_band$image) & basename(tab_band$image) != img_names[1]))
    halt("D2F-E2001: ", "The image column of ", attr(tab_band, "file"), " names a file that is not IMAGE_FILE (", img_names[1], ").")
}
bad <- bx$x1 < bx$x0 | bx$y1 < bx$y0 | bx$x1 > w_px - 1 | bx$y1 > h_px - 1
if (any(bad)) halt("D2F-E2005: ", attr(tab_band, "file"), ": each box needs x_min <= x_max <= ", w_px - 1, " and y_min <= y_max <= ", h_px - 1,
                   " (the image is ", w_px, " x ", h_px, " pixels, counted from 0); not so on CSV line(s) ",
                   paste(utils::head(bx$line[bad], 10), collapse = ", "), ".")
if (is.null(DATA_FILE) && any(bx$y1 - bx$y0 < 2))
  halt("D2F-E4003: ", "To measure a band the box must be at least 3 pixel rows tall (its top and bottom rows give the background); ",
       "too thin on CSV line(s) ", paste(utils::head(bx$line[bx$y1 - bx$y0 < 2], 10), collapse = ", "), " of ",
       attr(tab_band, "file"), ".")
n_band_read <- attr(tab_band, "n_read")
off_lane <- !bx$lane %in% lanes$lane
if (any(off_lane)) message(sprintf("  %s: %d rows for gel lane(s) not in %s (%s) are not used", attr(tab_band, "file"),
                                   sum(off_lane), attr(tab_lane, "file"), paste(sort(unique(bx$lane[off_lane])), collapse = ", ")))
bx <- bx[!off_lane, , drop = FALSE]
if (!nrow(bx)) halt("D2F-E2003: ", attr(tab_band, "file"), " has no rows for the lanes listed in ", attr(tab_lane, "file"), ".")
key <- paste(bx$lane, bx$band, sep = "\r")
if (anyDuplicated(key)) halt("D2F-E2005: ", attr(tab_band, "file"), " has two boxes for lane ", bx$lane[duplicated(key)][1], ", band ",
                             bx$band[duplicated(key)][1], ": give one box per lane and band.")
all_bands <- unique(bx$band)
if (!LC %in% all_bands) halt("D2F-E1001: ", "LOADING_CONTROL \"", LC, "\" is not a band in ", attr(tab_band, "file"), "; bands: ",
                             paste(all_bands, collapse = ", "), ".")
if (length(all_bands) < 2) halt("D2F-E2005: ", attr(tab_band, "file"), " has only the loading control; add the target band(s).")
img_of <- tapply(bx$img, bx$band, function(v) length(unique(v)))
if (any(img_of > 1)) halt("D2F-E9001: ", "Band ", names(img_of)[img_of > 1][1], " has boxes on more than one image: each band must ",
                          "come from one image.")
miss <- expand.grid(lane = lanes$lane, band = all_bands, stringsAsFactors = FALSE)
miss <- miss[!paste(miss$lane, miss$band, sep = "\r") %in% key, ]
if (nrow(miss)) halt("D2F-E2004: ", attr(tab_band, "file"), " needs a box for every shown lane and band; missing: ",
                     paste(utils::head(sprintf("lane %d %s", miss$lane, miss$band), 8), collapse = ", "),
                     if (nrow(miss) > 8) ", ..." else "", ".")
message(sprintf("  %s: %d rows read, %d boxes used (%d lanes x %d bands: %s)", attr(tab_band, "file"), n_band_read,
                nrow(bx), nrow(lanes), length(all_bands), paste(all_bands, collapse = ", ")))

# markers: the user's ladder positions (never estimated)
size_col <- intersect(c("size", "kda", "bp", "kb"), names(tab_mark))[1]
if (is.na(size_col)) halt("D2F-E2001: ", attr(tab_mark, "file"), " needs a column size (or kda) with the ladder sizes and a column y ",
                          "with their pixel rows; it has: ", paste(names(tab_mark), collapse = ", "), ". Expected header: size,y")
if (size_col != "size" && size_col != tolower(MU))
  halt("D2F-E2001: ", attr(tab_mark, "file"), " gives the sizes in a column '", size_col, "', but MARKER_UNIT is \"", MU, "\": set MARKER_UNIT <- \"",
       c(kda = "kDa", bp = "bp", kb = "kb")[[size_col]], "\" (or name the column size).")
need_cols(tab_mark, c(size_col, "y"), "size,y")
no_gaps(tab_mark, c(size_col, "y"))
mk <- data.frame(size = num_col(tab_mark, size_col, lo = 0), y = num_col(tab_mark, "y", TRUE, 0, fiji_hint))
if (any(mk$size <= 0)) halt("D2F-E2001: ", "Column ", size_col, " of ", attr(tab_mark, "file"), " must hold positive marker sizes.")
if (any(mk$y > h_px - 1)) halt("D2F-E2001: ", "Column y of ", attr(tab_mark, "file"), " must be a pixel row from 0 to ", h_px - 1, ".")
mk$label <- as.character(mk$size)
message(sprintf("  %s: %d markers (%s %s)", attr(tab_mark, "file"), nrow(mk), paste(mk$label, collapse = ", "), MU))

# order of bands: top to bottom as on the membrane (by image, then row)
binfo <- do.call(rbind, lapply(all_bands, function(b) {
  s <- bx[bx$band == b, ]
  data.frame(band = b, img = s$img[1], r0 = min(s$y0), r1 = max(s$y1), yc = mean((s$y0 + s$y1 + 1) / 2))
}))
binfo <- binfo[order(binfo$img, binfo$yc), ]; rownames(binfo) <- NULL
binfo$bord <- seq_len(nrow(binfo))
targets <- binfo$band[binfo$band != LC]
n_t <- length(targets)
absent_key <- character()

# your densitometry (optional): checked here, normalised in 5d
if (!is.null(DATA_FILE)) {
  need_cols(tab_dens, c("lane", "band", "intensity", "loading_control_intensity"),
            "lane,band,intensity,loading_control_intensity")
  no_gaps(tab_dens, c("lane", "band"))
  dn <- data.frame(lane = num_col(tab_dens, "lane", TRUE, 1), band = tab_dens$band,
                   intensity = num_col(tab_dens, "intensity"), lc = num_col(tab_dens, "loading_control_intensity"),
                   stringsAsFactors = FALSE)
  n_dens_read <- attr(tab_dens, "n_read")
  unknown <- setdiff(unique(dn$band), c(all_bands))
  if (length(unknown)) halt("D2F-E1001: ", attr(tab_dens, "file"), " quantifies band(s) ", paste(unknown, collapse = ", "), " that are not in ",
                            attr(tab_band, "file"), ": every quantified band must be shown in panel a.")
  is_lc <- dn$band == LC
  if (any(is_lc)) message(sprintf("  %s: %d rows for the loading control itself are not used (its value belongs in ",
                                  attr(tab_dens, "file"), sum(is_lc)), "the loading_control_intensity column)")
  off <- !dn$lane %in% lanes$lane & !is_lc
  if (any(off)) message(sprintf("  %s: %d rows for gel lane(s) not shown (%s) are not used", attr(tab_dens, "file"),
                                sum(off), paste(sort(unique(dn$lane[off])), collapse = ", ")))
  dn <- dn[!is_lc & !off, , drop = FALSE]
  k2 <- paste(dn$lane, dn$band, sep = "\r")
  if (anyDuplicated(k2)) halt("D2F-E2005: ", attr(tab_dens, "file"), " has two rows for lane ", dn$lane[duplicated(k2)][1], ", band ",
                              dn$band[duplicated(k2)][1], ".")
  lc_var <- tapply(dn$lc, dn$lane, function(v) length(unique(stats::na.omit(v))) > 1)
  if (any(lc_var)) message("  note: loading_control_intensity differs between targets in lane(s) ",
                           paste(names(lc_var)[lc_var], collapse = ", "), "; each target is divided by the value on its own row")
  q_bands <- intersect(targets, unique(dn$band))
  if (!length(q_bands)) halt("D2F-E2003: ", attr(tab_dens, "file"), " has no rows for a target band of the shown lanes.")
  if (length(setdiff(targets, q_bands)))
    message("  shown in panel a but not quantified (no rows in ", attr(tab_dens, "file"), "): ",
            paste(setdiff(targets, q_bands), collapse = ", "))
  targets <- q_bands; n_t <- length(targets)
  # every shown lane x quantified target: a pair with no row counts as a missing value (named in the legend)
  grid <- expand.grid(band = targets, lane = lanes$lane, stringsAsFactors = FALSE)
  absent <- grid[!paste(grid$lane, grid$band, sep = "\r") %in% k2, , drop = FALSE]
  if (nrow(absent)) {
    message(sprintf("  %s has no row for %d shown lane/target pair(s), counted as missing: %s", attr(tab_dens, "file"),
                    nrow(absent), paste(sprintf("lane %d %s", absent$lane, absent$band), collapse = ", ")))
    dn <- rbind(dn, data.frame(lane = absent$lane, band = absent$band, intensity = NA_real_, lc = NA_real_,
                               stringsAsFactors = FALSE))
    absent_key <- paste(absent$lane, absent$band, sep = "\r")
  }
  dens_in <- dn
  src_txt <- attr(tab_dens, "file")
} else {
  if (!is.null(QUANT_METHOD)) message("  QUANT_METHOD is used only with DATA_FILE; the script measures the boxes itself here.")
  # pixels inside every box, as supplied; the top and bottom rows of a box give its background
  boxes <- bx[order(match(bx$band, binfo$band), match(bx$lane, lanes$lane)), ]
  boxes$box <- seq_len(nrow(boxes)); boxes$is_lc <- boxes$band == LC
  box_px <- lapply(seq_len(nrow(boxes)), function(i) {
    b <- boxes[i, ]; im <- imgs[[b$img]]
    v <- im$v[(b$y0:b$y1) + 1, (b$x0:b$x1) + 1, drop = FALSE]
    sat <- if (DARK) as.vector(v) <= max(im$sat_lev) else as.vector(v) >= min(im$sat_lev)
    list(v = as.vector(v), edge = as.vector(row(v) == 1 | row(v) == nrow(v)), sat = sat)
  })
  src_txt <- NULL
}
if (n_t > 8) halt("D2F-E4003: ", n_t, " target bands to quantify: at most 8 densitometry panels fit; make one figure per set of targets.")

## ---- 5d. Measure, normalise, summarise (the second part that differs by MODE) -
##  background of a box: interquartile mean of its top and bottom pixel rows;
##  intensity = n_pixels x background - sum of pixels (dark bands; the reverse for light
##  bands), so a target at or below background gives 0 or less and is kept.
##  No ratio (excluded): a missing value, or a loading control not above 0.
ref <- REFERENCE_GROUP
bord_df <- data.frame(band = binfo$band, bord = binfo$bord, stringsAsFactors = FALSE)
if (MODE == "sql") {
  duckdb::duckdb_register(con, "lanes", lanes)
  duckdb::duckdb_register(con, "bord", bord_df)
  if (is.null(DATA_FILE)) {
    px <- data.frame(box = rep(boxes$box, vapply(box_px, function(p) length(p$v), 1L)),
                     v = unlist(lapply(box_px, `[[`, "v")), edge = unlist(lapply(box_px, `[[`, "edge")),
                     sat = unlist(lapply(box_px, `[[`, "sat")))
    duckdb::duckdb_register(con, "px", px)
    duckdb::duckdb_register(con, "boxes", boxes[, c("box", "lane", "band", "is_lc")])
    DBI::dbExecute(con, sprintf("
      CREATE TABLE meas AS
      WITH e AS (SELECT box, v, ROW_NUMBER() OVER (PARTITION BY box ORDER BY v) AS rk,
                        COUNT(*) OVER (PARTITION BY box) AS ne FROM px WHERE edge),
      bg AS (SELECT box, SUM(v) / COUNT(*) AS background FROM e
             WHERE rk > FLOOR(ne / 4) AND rk <= ne - FLOOR(ne / 4) GROUP BY box),
      s AS (SELECT box, CAST(COUNT(*) AS DOUBLE) AS n_px, SUM(v) AS sum_v,
                   SUM(CASE WHEN sat THEN 1 ELSE 0 END) AS n_sat FROM px GROUP BY box)
      SELECT b.box, CAST(b.lane AS DOUBLE) AS lane, b.band, b.is_lc, s.n_px, bg.background,
             %s AS intensity, CAST(s.n_sat AS DOUBLE) AS n_saturated
      FROM boxes b JOIN s ON b.box = s.box JOIN bg ON b.box = bg.box ORDER BY b.box",
      if (DARK) "s.n_px * bg.background - s.sum_v" else "s.sum_v - s.n_px * bg.background"))
    meas <- DBI::dbGetQuery(con, "SELECT * FROM meas ORDER BY box")
    DBI::dbExecute(con, "CREATE TABLE dens_all AS SELECT t.lane, t.band, t.intensity, c.intensity AS lc
                         FROM meas t JOIN meas c ON c.lane = t.lane AND c.is_lc AND NOT t.is_lc")
  } else {
    duckdb::duckdb_register(con, "dens_in", dens_in)
    DBI::dbExecute(con, "CREATE TABLE dens_all AS SELECT CAST(lane AS DOUBLE) AS lane, band,
                         CAST(intensity AS DOUBLE) AS intensity, CAST(lc AS DOUBLE) AS lc FROM dens_in")
  }
  out_rows <- DBI::dbGetQuery(con, "
    SELECT CAST(d.lane AS DOUBLE) AS lane, d.band, d.intensity, d.lc FROM dens_all d JOIN lanes l ON d.lane = l.lane
    JOIN bord b ON d.band = b.band
    WHERE d.intensity IS NULL OR d.lc IS NULL OR d.lc <= 0 ORDER BY b.bord, l.ord")
  DBI::dbExecute(con, sprintf("
    CREATE TABLE q AS
    WITH ok AS (SELECT d.band, d.lane, l.sample, l.grp, l.ord, b.bord, d.intensity, d.lc, d.intensity / d.lc AS ratio
                FROM dens_all d JOIN lanes l ON d.lane = l.lane JOIN bord b ON d.band = b.band
                WHERE d.intensity IS NOT NULL AND d.lc > 0),
    r AS (SELECT band, AVG(ratio) AS ref_mean FROM ok WHERE %s GROUP BY band)
    SELECT ok.band, CAST(ok.lane AS DOUBLE) AS lane, ok.sample, ok.grp, ok.intensity, ok.lc, ok.ratio,
           %s AS value, ok.bord, ok.ord
    FROM ok LEFT JOIN r ON ok.band = r.band",
    if (is.null(ref)) "FALSE" else paste("grp =", DBI::dbQuoteString(con, ref)),
    if (is.null(ref)) "ok.ratio" else "ok.ratio / r.ref_mean"))
  q <- DBI::dbGetQuery(con, "SELECT * FROM q ORDER BY bord, ord")
  summ <- DBI::dbGetQuery(con, "
    SELECT band, grp, MIN(bord) AS bord, MIN(ord) AS gord, CAST(COUNT(*) AS DOUBLE) AS n, AVG(value) AS mean,
           STDDEV_SAMP(value) AS sd
    FROM q WHERE value IS NOT NULL GROUP BY band, grp ORDER BY bord, gord")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  if (is.null(DATA_FILE)) {
    iqm <- function(v) { v <- sort(v); k <- floor(length(v) / 4); v <- v[(k + 1):(length(v) - k)]; sum(v) / length(v) }
    meas <- data.frame(box = boxes$box, lane = as.numeric(boxes$lane), band = boxes$band, is_lc = boxes$is_lc,
                       n_px = vapply(box_px, function(p) as.numeric(length(p$v)), 1),
                       background = vapply(box_px, function(p) iqm(p$v[p$edge]), 1),
                       stringsAsFactors = FALSE)
    sum_v <- vapply(box_px, function(p) sum(p$v), 1)
    meas$intensity <- if (DARK) meas$n_px * meas$background - sum_v else sum_v - meas$n_px * meas$background
    meas$n_saturated <- vapply(box_px, function(p) as.numeric(sum(p$sat)), 1)
    tt <- meas[!meas$is_lc, ]; cc <- meas[meas$is_lc, ]
    dens_all <- data.frame(lane = tt$lane, band = tt$band, intensity = tt$intensity,
                           lc = cc$intensity[match(tt$lane, cc$lane)], stringsAsFactors = FALSE)
  } else dens_all <- data.frame(lane = as.numeric(dens_in$lane), band = dens_in$band, intensity = dens_in$intensity,
                                lc = dens_in$lc, stringsAsFactors = FALSE)
  d <- merge(dens_all, lanes, by = "lane"); d <- merge(d, bord_df, by = "band")
  bad <- is.na(d$intensity) | is.na(d$lc) | d$lc <= 0
  out_rows <- d[bad, ]; out_rows <- out_rows[order(out_rows$bord, out_rows$ord), c("lane", "band", "intensity", "lc")]
  d <- d[!bad, ]
  d$ratio <- d$intensity / d$lc
  ref_mean <- if (is.null(ref)) NULL else tapply(d$ratio[d$grp == ref], d$band[d$grp == ref], mean)
  d$value <- if (is.null(ref)) d$ratio else d$ratio / unname(ref_mean[d$band])
  q <- d[order(d$bord, d$ord), c("band", "lane", "sample", "grp", "intensity", "lc", "ratio", "value", "bord", "ord")]
  qq <- q[!is.na(q$value), ]
  sp <- split(qq, list(qq$band, qq$grp), drop = TRUE)
  summ <- if (length(sp)) do.call(rbind, lapply(sp, function(s)
    data.frame(band = s$band[1], grp = s$grp[1], bord = min(s$bord), gord = min(s$ord), n = as.numeric(nrow(s)),
               mean = mean(s$value), sd = if (nrow(s) > 1) stats::sd(s$value) else NA_real_, stringsAsFactors = FALSE))) else
    data.frame(band = character(), grp = character(), bord = numeric(), gord = numeric(), n = numeric(), mean = numeric(),
               sd = numeric(), stringsAsFactors = FALSE)
  summ <- summ[order(summ$bord, summ$gord), ]
}
# the bands look inverted when most loading-control boxes are not above their own background
if (is.null(DATA_FILE)) {
  lc_m <- meas[meas$is_lc, ]
  if (sum(lc_m$intensity > 0) <= nrow(lc_m) / 2)
    halt("D2F-E1001: ", "The ", LC, " boxes measure at or below their local background in ", sum(lc_m$intensity <= 0), " of ", nrow(lc_m),
         " lanes, so the bands look ", if (DARK) "LIGHTER" else "DARKER", " than the background. ", if (DARK)
           "If your blot has light bands on a dark background (fluorescence, digital chemiluminescence, raw imager TIFF), set BANDS_DARK <- FALSE. " else
           "If your blot has dark bands on a light background (film, Coomassie, inverted export), set BANDS_DARK <- TRUE. ",
         "Otherwise check the boxes in ", attr(tab_band, "file"), ": each box should hold its band, with background in ",
         "its top and bottom rows.")
}
q <- q[q$band %in% targets, ]; rownames(q) <- NULL
summ <- summ[summ$band %in% targets, ]; rownames(summ) <- NULL
summ$sem <- summ$sd / sqrt(summ$n)
n_out <- nrow(out_rows)
out_rows$why <- if (!n_out) character() else
  ifelse(paste(out_rows$lane, out_rows$band, sep = "\r") %in% absent_key, "no row",
         ifelse(is.na(out_rows$intensity), "target missing", ifelse(is.na(out_rows$lc), "loading control missing", "loading control not above 0")))
why_txt <- c("no row" = paste("no row in", src_txt), "target missing" = "target value missing",
             "loading control missing" = "loading-control value missing",
             "loading control not above 0" = if (is.null(DATA_FILE)) "loading control not above background" else
               "loading-control value not above 0")
n_why <- table(factor(out_rows$why, levels = names(why_txt)))
le0 <- q[q$ratio <= 0, ]
message(sprintf("[%s mode] densitometry (%s): %d target values (%d lanes x %d target%s); %d excluded (no ratio%s); %d used, %d of them at or below background (kept, plotted at their value)",
                toupper(MODE), if (is.null(DATA_FILE)) "measured in the boxes" else src_txt, nrow(q) + n_out, nrow(lanes), n_t, if (n_t == 1) "" else "s",
                n_out, if (n_out) paste0(": ", paste(sprintf("%s %d", why_txt[n_why > 0], n_why[n_why > 0]), collapse = ", ")) else "",
                nrow(q), nrow(le0)))
if (n_out) message("  excluded (no ratio can be formed): ",
                   paste(sprintf("lane %d %s (%s)", out_rows$lane, out_rows$band, why_txt[out_rows$why]), collapse = ", "))
if (nrow(le0)) message("  at or below background, kept at their value: ",
                       paste(sprintf("lane %d %s (%s)", le0$lane, le0$band, as.character(signif(le0$intensity, 4))), collapse = ", "))
if (!is.null(ref) && anyNA(q$value))
  halt("D2F-E1001: ", "REFERENCE_GROUP \"", ref, "\" has no usable value for ", paste(unique(q$band[is.na(q$value)]), collapse = ", "),
       ", so nothing can be set relative to it. Choose another group or set REFERENCE_GROUP <- NULL.")
if (!is.null(ref) && nrow(q)) {
  ref_m <- tapply(q$ratio[q$grp == ref], q$band[q$grp == ref], mean)
  if (any(ref_m <= 0))
    halt("D2F-E3001: ", "The mean ratio of REFERENCE_GROUP \"", ref, "\" is not above 0 for ", paste(names(ref_m)[ref_m <= 0], collapse = ", "),
         ": the target is not above background in that group, so nothing can be set relative to it. Choose another ",
         "group or set REFERENCE_GROUP <- NULL.")
}
if (!nrow(q)) halt("D2F-E2005: ", "No ratio could be formed: every target value is missing, or the loading control is missing or not above 0 ",
                   "in every lane.")
gone <- setdiff(targets, unique(q$band))
if (length(gone)) {
  message("  no usable value in any lane for ", and_list(gone), ": no densitometry panel (the lanes are listed as not plotted)")
  targets <- intersect(targets, unique(q$band)); n_t <- length(targets)
}
if (is.null(DATA_FILE)) {
  sat_box <- meas[meas$n_saturated > 0, ]
  if (nrow(sat_box)) message("  WARNING: ", nrow(sat_box), " box(es) contain saturated pixels (",
                             paste(sprintf("lane %d %s", sat_box$lane, sat_box$band), collapse = ", "),
                             "): their intensity is underestimated", if (any(sat_box$is_lc))
                               paste0(", and a saturated loading control affects every ratio of its lane") else "",
                             ". Use a shorter exposure for quantification.")
}

## ---- 5e. Densitometry panels b, c, ... (identical in both modes) -------------
##      Laid out first: their rows decide the height left for the blot. Panel sizes
##      are measured as patchwork aligns them, with the final group labels and titles.
W <- WIDTH_MM; ink <- nature_pal[["ink"]]
wrap_mm <- function(s, max_mm, pt) {
  w <- strsplit(s, " ", fixed = TRUE)[[1]]; out <- character(); cur <- ""
  for (x in w) {
    t2 <- if (nzchar(cur)) paste(cur, x) else x
    if (!nzchar(cur) || text_width_mm(t2, pt) <= max_mm) cur <- t2 else { out <- c(out, cur); cur <- x }
  }
  c(out, cur)
}
k_g <- length(groups); pt_size <- 1.4; dia <- 1.7; gap_g <- 1.0; err_min <- 3
Hrow <- if (W < 120) 42 else 46
xlim_b <- c(0.4, k_g + 0.6)
tags_b <- letters[1 + seq_len(n_t)]
y_titles <- if (is.null(Y_TITLE)) {
  if (is.null(ref)) paste0("Ratio of ", targets, " to ", LC) else paste0("Relative ", targets, "/", LC)
} else if (length(Y_TITLE) == 1) rep(Y_TITLE, n_t) else if (length(Y_TITLE) == n_t) Y_TITLE else
  halt("D2F-E1001: ", "Y_TITLE has ", length(Y_TITLE), " entries; give one for all panels or one per target (", n_t, ": ",
       paste(targets, collapse = ", "), ").")
minus_lab <- function(b) sub("^-", "\u2212", scales::transform_identity()$format(b))
swarm_mm <- function(y, dia) {                              # compact beeswarm: offsets (mm) along the category only
  x <- numeric(length(y)); done <- integer()
  for (i in order(y, seq_along(y))) {
    near <- done[abs(y[done] - y[i]) < dia]
    cand <- 0
    if (length(near)) { dx <- sqrt(pmax(dia^2 - (y[near] - y[i])^2, 0)); cand <- c(0, x[near] + dx, x[near] - dx) }
    ok <- vapply(cand, function(cx) all((cx - x[near])^2 + (y[near] - y[i])^2 >= dia^2 - 1e-9), TRUE)
    cand <- cand[ok]; x[i] <- cand[which.min(abs(cand))]; done <- c(done, i)
  }
  x
}
b_theme <- function(margin_lr, xlab_el) theme_nature() +
  theme(plot.margin = margin(1, 1 + margin_lr, 1, 1 + margin_lr, "mm"), axis.text.x = xlab_el,
        plot.tag = element_text(size = NATURE$tag_pt, face = "bold"))
# y axis from 0 (or below) to a labelled tick just past the data; values a little below 0 (bands at
# background) do not get a tick of their own: the axis runs on past 0 to include them
axis_b <- function(x) {
  ax <- nice_axis(x, include_zero = TRUE)
  if (min(x) >= 0 || (min(ax$breaks) <= min(x) && max(ax$breaks) >= max(x))) return(ax)
  a0 <- nice_axis(pmax(x, 0), include_zero = TRUE)
  if (max(a0$breaks) >= max(x) && -min(x) <= 0.1 * diff(range(a0$breaks))) {
    a0$limits[1] <- min(a0$limits[1], min(x)); return(a0)
  }
  ax
}
# per target: the lanes, the groups that get a mean and s.e.m. (n >= 3), and the y axis
pan <- lapply(seq_len(n_t), function(i) {
  dq <- q[q$band == targets[i], ]; ds <- summ[summ$band == targets[i] & summ$n >= err_min, ]
  dq$gx <- match(dq$grp, groups); ds$gx <- match(ds$grp, groups)
  list(dq = dq, ds = ds, ax = axis_b(c(dq$value, ds$mean + ds$sem, ds$mean - ds$sem)))
})
b_plot <- function(i, xlabels, xel, ytitle, pad, ylim = pan[[i]]$ax$limits) ggplot() +
  scale_x_continuous(breaks = seq_len(k_g), labels = xlabels, limits = xlim_b, expand = c(0, 0)) +
  scale_y_continuous(breaks = pan[[i]]$ax$breaks, labels = minus_lab, limits = ylim, expand = c(0, 0)) +
  labs(x = GROUP_TITLE, y = ytitle, tag = tags_b[i]) + b_theme(pad, xel)
# sizes of the panels as patchwork lays them out: equal panels, each column as wide as its widest
# axis, each row as tall as its tallest labels; group labels wrap to the room between ticks and a
# y title wraps when it is longer than the panel is tall (it would reach the panel letter)
layout_b <- function(pr, cw) {
  cell <- W / pr; pad <- (cell - cw) / 2; rows <- ceiling(n_t / pr)
  col <- (seq_len(n_t) - 1) %% pr + 1; row <- (seq_len(n_t) - 1) %/% pr + 1
  xl <- as.list(groups); rot <- FALSE; yts <- y_titles
  for (pass in 1:5) {
    xel <- if (rot) element_text(size = NATURE$small_pt, angle = 45, hjust = 1, vjust = 1) else
      element_text(size = NATURE$small_pt, lineheight = 0.95)
    xlabels <- if (rot) groups else vapply(xl, paste, "", collapse = "\n")
    sz <- lapply(seq_len(n_t), function(i) panel_size_mm(b_plot(i, xlabels, xel, yts[i], pad) +
                   geom_blank(aes(x = gx, y = value), data = pan[[i]]$dq), cell, Hrow))
    fw <- cell - vapply(sz, function(z) z$width_mm[1], 1); fh <- Hrow - vapply(sz, function(z) z$height_mm[1], 1)
    pw <- (W - sum(tapply(fw, col, max))) / pr
    ph <- (rows * Hrow - sum(tapply(fh, row, max))) / rows
    ux <- diff(xlim_b) / pw; slot <- 1 / ux - 0.8
    xl2 <- lapply(groups, wrap_mm, max_mm = slot, pt = NATURE$small_pt)
    rot2 <- !all(vapply(xl2, function(l) max(text_width_mm(l, NATURE$small_pt)) <= slot, TRUE))
    yts2 <- vapply(y_titles, function(t) if (text_width_mm(t, NATURE$text_pt) > ph - 1.5)
      paste(wrap_mm(t, ph - 1.5, NATURE$text_pt), collapse = "\n") else t, "", USE.NAMES = FALSE)
    same <- identical(rot2, rot) && (rot || identical(xl2, xl)) && identical(yts2, yts)
    if (same) break
    xl <- xl2; rot <- rot2; yts <- yts2
  }
  list(pr = pr, pad = pad, rows = rows, xlabels = xlabels, xel = xel, yts = yts, pw = pw, ph = ph, ux = ux)
}
# points: a swarm (offsets along the category only), mean and s.e.m. to its right; the whole group
# kept inside its own slot, gap_g mm from the next group; short = mm the widest group lacks
place_b <- function(L) lapply(seq_len(n_t), function(i) {
  dq <- pan[[i]]$dq; ds <- pan[[i]]$ds; ax <- pan[[i]]$ax; ux <- L$ux
  uy <- diff(ax$limits) / L$ph
  for (it in 1:2) {                                          # whole points inside the panel
    r_u <- (pt_size / 2 + 0.3) * uy
    ax$limits <- c(min(ax$limits[1], min(dq$value) - r_u), max(ax$limits[2], max(dq$value) + r_u))
    uy <- diff(ax$limits) / L$ph
  }
  dq$x <- NA_real_; ds$sx <- rep(NA_real_, nrow(ds)); short <- 0
  for (g in unique(dq$gx)) {
    k <- which(dq$gx == g); has_m <- any(ds$gx == g)
    x <- g - (if (has_m) 0.1 else 0) + swarm_mm(dq$value[k] / uy, dia) * ux
    lo <- min(x) - dia / 2 * ux; hi <- max(x) + dia / 2 * ux; sx <- NA_real_
    if (has_m) { sx <- max(g + 0.2, max(x) + (dia / 2 + 0.5) * ux + 0.1); hi <- sx + 0.1 }
    room <- c(g - 0.5, g + 0.5) + c(1, -1) * gap_g / 2 * ux
    sh <- if (hi > room[2]) room[2] - hi else 0
    if (lo + sh < room[1]) sh <- room[1] - lo
    short <- max(short, ((hi - lo) - diff(room)) / ux)
    dq$x[k] <- x + sh
    if (has_m) ds$sx[ds$gx == g] <- sx + sh
  }
  list(dq = dq, ds = ds, ax = ax, short = short)
})
# panels per row: as many as fit; wider panels (then fewer per row) when a group's points need the room
pr0 <- min(n_t, if (W < 120) 2 else 4); pr <- pr0; fit <- NULL
repeat {
  cell <- W / pr; cw <- min(cell, 22 + 16 * k_g)
  for (it in 1:4) {
    L <- layout_b(pr, cw); P <- place_b(L)
    short <- max(vapply(P, `[[`, 1, "short"))
    if (short <= 1e-6) { fit <- list(L = L, P = P); break }
    if (cw >= cell - 1e-6) break
    cw <- min(cell, cw + 1.25 * short * diff(xlim_b) + 0.5)
  }
  if (!is.null(fit) || pr == 1) break
  pr <- pr - 1
}
if (is.null(fit))
  halt("D2F-E3001: ", "The points of the densitometry panels do not fit side by side at ", W, " mm: a group has many lanes of nearly ",
       "equal value, which are spread sideways so that each can be seen. ",
       if (W < 183) "Set WIDTH_MM <- 183." else "Show fewer groups in one figure.")
L <- fit$L; P <- fit$P; per_row <- L$pr; rows_b <- L$rows
if (per_row < pr0) message("  Densitometry panels: ", per_row, " per row, so that every group's points fit beside its mean.")
p_b <- lapply(seq_len(n_t), function(i) {
  dq <- P[[i]]$dq; ds <- P[[i]]$ds
  p <- b_plot(i, L$xlabels, L$xel, L$yts[i], L$pad, P[[i]]$ax$limits)
  if (nrow(ds)) p <- p +
    geom_errorbar(aes(x = sx, ymin = mean - sem, ymax = mean + sem), data = ds, width = 0.1,
                  linewidth = pt_line(0.5), colour = ink) +
    geom_segment(aes(x = sx - 0.1, xend = sx + 0.1, y = mean, yend = mean), data = ds, linewidth = pt_line(0.5),
                 colour = ink)
  p + geom_point(aes(x = x, y = value), data = dq, shape = 21, size = pt_size, fill = nature_pal[["blue"]],
                 colour = ink, stroke = pt_stroke(0.25))
})

## ---- 5f. Panel a: crops, lanes and labels in mm (identical in both modes) ----
side <- 0.5
gap_run <- 1.2; gap_strip <- 1.0; tick <- 0.8; lab_gap <- 0.5
# strips: rows of each band (padded), overlapping rows on one image shown as one crop
if (is.null(STRIP_PAD_PX)) {                                # one box height, more to reach the nearest marker
  hb <- binfo$r1 - binfo$r0 + 1
  binfo$p0 <- binfo$r0 - hb; binfo$p1 <- binfo$r1 + hb
  for (i in seq_len(nrow(binfo))) if (!any(mk$y >= binfo$p0[i] & mk$y <= binfo$p1[i])) {
    d_up <- suppressWarnings(min(binfo$p0[i] - mk$y[mk$y < binfo$p0[i]]))
    d_dn <- suppressWarnings(min(mk$y[mk$y > binfo$p1[i]] - binfo$p1[i]))
    if (min(d_up, d_dn) <= 2 * hb[i]) {
      if (d_up <= d_dn) binfo$p0[i] <- binfo$p0[i] - d_up - 2 else binfo$p1[i] <- binfo$p1[i] + d_dn + 2
    }
  }
  binfo$p0 <- pmax(0, binfo$p0); binfo$p1 <- pmin(h_px - 1, binfo$p1)
} else { binfo$p0 <- pmax(0, binfo$r0 - STRIP_PAD_PX); binfo$p1 <- pmin(h_px - 1, binfo$r1 + STRIP_PAD_PX) }
strips <- list()
for (i in seq_len(nrow(binfo))) {
  b <- binfo[i, ]; k <- length(strips)
  if (k && strips[[k]]$img == b$img && b$p0 <= strips[[k]]$r1 + 1) {
    strips[[k]]$r1 <- max(strips[[k]]$r1, b$p1); strips[[k]]$bands <- c(strips[[k]]$bands, b$band)
  } else strips[[k + 1]] <- list(img = b$img, r0 = b$p0, r1 = b$p1, bands = b$band)
}
n_strip <- length(strips)
# runs: lanes adjacent on the gel are one contiguous crop; a break is a visible white gap
L_ln <- lanes$lane
run_id <- cumsum(c(TRUE, diff(L_ln) != 1))
lane_x0 <- vapply(L_ln, function(l) min(bx$x0[bx$lane == l]), 1); lane_x1 <- vapply(L_ln, function(l) max(bx$x1[bx$lane == l]), 1)
lane_xc <- vapply(L_ln, function(l) mean((bx$x0[bx$lane == l] + bx$x1[bx$lane == l] + 1) / 2), 1)
runs <- do.call(rbind, lapply(unique(run_id), function(r) {
  k <- run_id == r
  data.frame(run = r, c0 = min(lane_x0[k]), c1 = max(lane_x1[k]), first = L_ln[which(k)[1]], last = L_ln[max(which(k))])
}))
runs$px <- runs$c1 - runs$c0 + 1
n_run <- nrow(runs)
if (n_run > 1) for (i in 1:(n_run - 1)) for (j in (i + 1):n_run)
  if (runs$c0[i] <= runs$c1[j] && runs$c0[j] <= runs$c1[i])
    halt("D2F-E2005: ", "The boxes of lanes ", runs$first[i], "-", runs$last[i], " and ", runs$first[j], "-", runs$last[j],
         " overlap in x, so the same pixels would be shown twice at non-adjacent positions: narrow the boxes.")
# markers inside each strip (exact rows), and label widths
mk_in <- do.call(rbind, lapply(seq_len(n_strip), function(k) {
  m <- mk[mk$y >= strips[[k]]$r0 & mk$y <= strips[[k]]$r1, ]
  if (nrow(m)) data.frame(strip = k, m) else NULL
}))
if (is.null(mk_in)) halt("D2F-E1001: ", "None of the markers in ", attr(tab_mark, "file"), " lies inside a cropped strip (rows ",
                         paste(vapply(strips, function(s) paste0(s$r0, "-", s$r1), ""), collapse = ", "),
                         "). Nature asks for size markers beside every cropped blot: raise STRIP_PAD_PX ",
                         "until each strip includes at least one marker row.")
no_mk <- setdiff(seq_len(n_strip), mk_in$strip)
mk_pt <- NATURE$small_pt; band_pt <- NATURE$text_pt; samp_pt <- NATURE$small_pt; grp_pt <- NATURE$text_pt
tag_w <- text_width_mm("a", NATURE$tag_pt, bold = TRUE) + 0.6
lc_w <- max(text_width_mm(MU, mk_pt), max(text_width_mm(mk_in$label, mk_pt)) + lab_gap + tick)
bw <- 0.8 + max(text_width_mm(binfo$band, band_pt))
tot_px <- sum(runs$px)
strip_px <- vapply(strips, function(s) s$r1 - s$r0 + 1, 1)
lane_px <- stats::median(lane_x1 - lane_x0 + 1)
s_w <- (W - 2 * side - tag_w - lc_w - bw - gap_run * (n_run - 1)) / tot_px
if (s_w <= 0) halt("D2F-E1001: ", "Band names and marker labels leave no room for the blot at ", W, " mm: shorten the band names or ",
                   "set WIDTH_MM <- 183.")
s_lane <- 7 / lane_px                                       # at most 7 mm per lane at final size
lane_mm_at <- function(s) {                                 # lane centres and edges in mm from the image's left edge
  off <- c(0, cumsum(runs$px * s + gap_run))[seq_len(n_run)]
  r <- match(run_id, runs$run)
  list(c = off[r] + (lane_xc - runs$c0[r]) * s, l = off[r] + (lane_x0 - runs$c0[r]) * s,
       r = off[r] + (lane_x1 + 1 - runs$c0[r]) * s, run_off = off)
}
# sample labels: horizontal when they fit between neighbouring lanes, otherwise vertical
samp_w <- text_width_mm(lanes$sample, samp_pt)
samp_layout <- function(s) {
  lm <- lane_mm_at(s); cx <- lm$c
  room <- vapply(seq_along(cx), function(i) min(abs(cx[i] - cx[-i]), Inf), 1)
  horiz <- all(samp_w <= pmin(room, 2 * (lm$r - lm$l)) - 0.6)
  list(horiz = horiz, h = if (horiz) samp_pt * 0.3528 * 1.15 else max(samp_w) + 0.3)
}
# group headers: one per run of neighbouring lanes with the same group
gspan <- rle(lanes$grp); g_end <- cumsum(gspan$lengths); g_start <- g_end - gspan$lengths + 1
show_groups <- length(groups) > 1 || length(gspan$values) > 1
group_layout <- function(s) {
  if (!show_groups) return(NULL)
  lm <- lane_mm_at(s); x0 <- lm$l[g_start] + 0.3; x1 <- lm$r[g_end] - 0.3
  for (try in list(c(grp_pt, 1), c(NATURE$small_pt, 1), c(NATURE$small_pt, 2))) {
    labs <- lapply(gspan$values, function(g) if (try[2] == 1) g else wrap_mm(g, Inf, try[1]))
    if (try[2] == 2) labs <- lapply(seq_along(gspan$values), function(i) wrap_mm(gspan$values[i], x1[i] - x0[i] + 0.4, try[1]))
    if (any(lengths(labs) > try[2])) next
    wid <- vapply(labs, function(l) max(text_width_mm(l, try[1])), 1)
    if (all(wid <= x1 - x0 + 0.4))
      return(list(pt = try[1], lines = max(lengths(labs)), lab = vapply(labs, paste, "", collapse = "\n"),
                  x0 = x0, x1 = x1))
  }
  NULL
}
v_fixed <- function(s) {                                    # height of everything but the strips
  gl <- group_layout(s); sl <- samp_layout(s)
  top <- 0.4 + (if (!is.null(gl)) gl$lines * gl$pt * 0.3528 * 1.15 + 0.5 + 0.7 else 0)
  top + sl$h + 1.2 + gap_strip * (n_strip - 1) + 1.4
}
s <- min(s_w, s_lane)
for (it in 1:3) {
  s_h <- (NATURE$max_height_mm - rows_b * Hrow - v_fixed(s)) / sum(strip_px)
  if (s_h <= 0) halt("D2F-E1001: ", "The strips do not fit in Nature's 170 mm height above ", rows_b, " row(s) of densitometry panels: ",
                     "crop fewer rows (STRIP_PAD_PX), show fewer bands or targets",
                     if (W < 183) ", or set WIDTH_MM <- 183" else "", ".")
  s <- min(s_w, s_lane, s_h)
}
ppi <- 25.4 / s
if (ppi < 300) message(sprintf("  The blot is shown at %d pixels per inch at final size; Nature asks for at least 300 for photographic images. Use a higher-resolution scan or export of the original if there is one (pixels are not interpolated here).",
                               as.integer(round(ppi))))
gl <- group_layout(s); sl <- samp_layout(s); lm <- lane_mm_at(s)
if (show_groups && is.null(gl)) message("Group names do not fit above their lanes at this size: they are left out of ",
                                        "panel a (the densitometry panels name the groups).")
# horizontal placement: tag at the left; marker column, blot and band names centred in the rest
block_w <- lc_w + tot_px * s + gap_run * (n_run - 1) + bw
x_left <- side + tag_w + max(0, (W - 2 * side - tag_w - block_w) / 2)
img_left <- x_left + lc_w; img_right <- img_left + tot_px * s + gap_run * (n_run - 1)
# vertical placement (depth from the top, mm)
d <- 0.4
if (!is.null(gl)) { d_gtxt <- d + gl$lines * gl$pt * 0.3528 * 1.15; d_gline <- d_gtxt + 0.5; d <- d_gline + 0.7 }
d_samp <- d + sl$h; d <- d_samp + 1.2
st_top <- numeric(n_strip); st_h <- strip_px * s
for (k in seq_len(n_strip)) { st_top[k] <- d; d <- d + st_h[k] + gap_strip }
Ha <- ceiling((d - gap_strip + 1.4) * 10) / 10
Y <- function(depth) Ha - depth
strip_r0 <- vapply(strips, function(x) x$r0, 1)
row_mm <- function(k, r) st_top[k] + (r - strip_r0[k] + 0.5) * s           # depth of a pixel row's centre
# markers: tick at the exact row; labels kept at least 2.3 mm apart (closer ones are left unlabelled)
mk_in$depth <- row_mm(mk_in$strip, mk_in$y)
mk_in <- mk_in[order(mk_in$depth), ]
mk_in$labelled <- FALSE; last <- -Inf
for (i in seq_len(nrow(mk_in))) if (mk_in$depth[i] - last >= 2.3) { mk_in$labelled[i] <- TRUE; last <- mk_in$depth[i] }
if (any(!mk_in$labelled)) message("Marker(s) ", paste(mk_in$label[!mk_in$labelled], collapse = ", "), " ", MU, ": tick drawn, ",
                                  "label left out (closer than 2.3 mm to the next marker at this size; named in the legend).")
no_mk_names <- vapply(strips[no_mk], function(s) paste(s$bands, collapse = " and "), "")
if (length(no_mk)) message("No marker row inside the strip(s) of ", paste(no_mk_names, collapse = "; "), ": Nature asks for ",
                           "size markers beside every cropped blot; raise STRIP_PAD_PX to include one, or show the ",
                           "markers on the uncropped image (the legend says so).")
# band names: at their rows on the right, spread to at least one line apart
bl <- data.frame(band = binfo$band, strip = vapply(binfo$band, function(b) which(vapply(strips, function(s) b %in% s$bands, TRUE)), 1))
bl$depth <- st_top[bl$strip] + (binfo$yc - strip_r0[bl$strip]) * s
bl <- bl[order(bl$depth), ]; sp_b <- band_pt * 0.3528 * 1.1
for (i in seq_len(nrow(bl))[-1]) if (bl$depth[i] - bl$depth[i - 1] < sp_b) bl$depth[i] <- bl$depth[i - 1] + sp_b
# display: one linear range for the whole image
vmax_all <- vapply(imgs, `[[`, 1, "vmax")
disp_lo <- if (is.null(DISPLAY_RANGE)) rep(0, length(imgs)) else rep(DISPLAY_RANGE[1], length(imgs))
disp_hi <- if (is.null(DISPLAY_RANGE)) vmax_all else rep(DISPLAY_RANGE[2], length(imgs))
native_grey <- function(m) {                               # h x w matrix in [0, 1] -> nativeRaster (row-major)
  g <- round(t(m) * 255)
  structure(as.integer(g * 65793 - 16777216), dim = dim(m), class = "nativeRaster", channels = 4L)
}
fig_a <- nature_canvas(W, Ha) + mm_text(side, Y(1.6), "a", pt = NATURE$tag_pt, fontface = "bold", hjust = 0)
crops <- list(); n_clip <- 0; n_shown <- 0
for (k in seq_len(n_strip)) {
  st <- strips[[k]]; im <- imgs[[st$img]]
  for (r in seq_len(n_run)) {
    v <- im$v[(st$r0:st$r1) + 1, (runs$c0[r]:runs$c1[r]) + 1, drop = FALSE]
    n_shown <- n_shown + length(v)
    sv <- (v - disp_lo[st$img]) / (disp_hi[st$img] - disp_lo[st$img])
    n_clip <- n_clip + sum(sv < 0 | sv > 1); sv[sv < 0] <- 0; sv[sv > 1] <- 1
    xl <- img_left + lm$run_off[r]
    fig_a <- fig_a + annotation_raster(native_grey(sv), xmin = xl, xmax = xl + runs$px[r] * s,
                                       ymin = Y(st_top[k] + st_h[k]), ymax = Y(st_top[k]), interpolate = FALSE)
    crops[[length(crops) + 1]] <- data.frame(
      strip = k, bands = paste(st$bands, collapse = "; "), image = im$name,
      gel_lanes = paste(unique(c(runs$first[r], runs$last[r])), collapse = "-"), x_min = runs$c0[r], x_max = runs$c1[r],
      y_min = st$r0, y_max = st$r1, fig_x_mm = xl, fig_y_top_mm = st_top[k], width_mm = runs$px[r] * s,
      height_mm = st_h[k], stringsAsFactors = FALSE)
  }
}
crops <- do.call(rbind, crops)
# sample labels
ys <- Y(d_samp)
fig_a <- fig_a + if (sl$horiz)
  annotate("text", x = img_left + lm$c, y = ys, label = lanes$sample, size = pt_text(samp_pt), family = FONT,
           colour = ink, hjust = 0.5, vjust = 0) else
  annotate("text", x = img_left + lm$c, y = ys, label = lanes$sample, size = pt_text(samp_pt), family = FONT,
           colour = ink, hjust = 0, vjust = 0.5, angle = 90)
# group headers
if (!is.null(gl))
  fig_a <- fig_a +
    annotate("segment", x = img_left + gl$x0, xend = img_left + gl$x1, y = Y(d_gline), yend = Y(d_gline),
             linewidth = pt_line(0.5), colour = ink) +
    annotate("text", x = img_left + (gl$x0 + gl$x1) / 2, y = Y(d_gtxt), label = gl$lab, size = pt_text(gl$pt),
             family = FONT, colour = ink, hjust = 0.5, vjust = 0, lineheight = 0.95)
# size markers and the unit header
fig_a <- fig_a +
  annotate("segment", x = img_left - tick, xend = img_left, y = Y(mk_in$depth), yend = Y(mk_in$depth),
           linewidth = pt_line(0.5), colour = ink) +
  mm_text(img_left - tick - lab_gap, Y(mk_in$depth[mk_in$labelled]), mk_in$label[mk_in$labelled], pt = mk_pt, hjust = 1) +
  mm_text(img_left - tick - lab_gap, Y(st_top[1] - 1.2), MU, pt = mk_pt, hjust = 1, vjust = 0) +
  mm_text(img_right + 0.8, Y(bl$depth), bl$band, pt = band_pt, hjust = 0)

## ---- 5g. Assemble (identical in both modes) --------------------------------
nomargin <- theme(plot.margin = margin(0, 0, 0, 0))
row_b <- patchwork::wrap_plots(p_b, ncol = per_row) + patchwork::plot_annotation(theme = nomargin)
Hb <- rows_b * Hrow
H <- Ha + Hb
fig <- patchwork::wrap_plots(patchwork::wrap_elements(full = fig_a) + nomargin,
                             patchwork::wrap_elements(full = row_b) + nomargin, ncol = 1, heights = c(Ha, Hb)) +
  patchwork::plot_annotation(theme = nomargin)

## ---- 5h. Check, save, source data, legend ---------------------------------
name <- paste0("fig_gel_blot_", MODE)
nature_check(c(list(fig_a), p_b), W, H)
save_nature(fig, name, W, H)
dir_out <- "nature_figures"
val_name <- if (is.null(ref)) "ratio_to_loading_control" else paste0("relative_to_", gsub("[^A-Za-z0-9]+", "_", ref))
# every shown lane x quantified target: plotted values, and the excluded ones with the reason
src_all <- rbind(
  data.frame(band = q$band, lane = q$lane, intensity = q$intensity, lc = q$lc, ratio = q$ratio, value = q$value,
             plotted = q$band %in% targets, note = ifelse(q$ratio <= 0, "target at or below background, plotted at its value", ""),
             stringsAsFactors = FALSE),
  data.frame(band = out_rows$band, lane = out_rows$lane, intensity = out_rows$intensity, lc = out_rows$lc,
             ratio = rep(NA_real_, n_out), value = rep(NA_real_, n_out), plotted = rep(FALSE, n_out),
             note = if (n_out) paste("not plotted:", why_txt[out_rows$why]) else character(), stringsAsFactors = FALSE))
src_all$note[!src_all$plotted & src_all$note == ""] <- "not plotted: no value in any lane of this target"
src_all <- src_all[order(match(src_all$band, binfo$band), match(src_all$lane, lanes$lane)), ]
li <- match(src_all$lane, lanes$lane)
src <- data.frame(panel = ifelse(is.na(match(src_all$band, targets)), "", tags_b[match(src_all$band, targets)]),
                  band = src_all$band, lane = src_all$lane, sample = lanes$sample[li], group = lanes$grp[li],
                  intensity = src_all$intensity, loading_control = LC, loading_control_intensity = src_all$lc,
                  ratio = src_all$ratio, stringsAsFactors = FALSE)
if (!is.null(ref)) src[[val_name]] <- src_all$value
src$plotted <- src_all$plotted; src$note <- src_all$note
write_source(src, file.path(dir_out, paste0(name, "_source_data.csv")))
summ_out <- summ[summ$band %in% targets, ]
write_source(data.frame(panel = tags_b[match(summ_out$band, targets)], band = summ_out$band, group = summ_out$grp,
                        n = summ_out$n, mean = summ_out$mean, sd = summ_out$sd, sem = summ_out$sem,
                        value = if (is.null(ref)) "ratio" else val_name, mean_and_sem_drawn = summ_out$n >= err_min,
                        stringsAsFactors = FALSE),
             file.path(dir_out, paste0(name, "_source_data_summary.csv")))
write_source(crops, file.path(dir_out, paste0(name, "_source_data_crops.csv")))
write_source(data.frame(strip = mk_in$strip, size = mk_in$size, unit = MU, y_px = mk_in$y, labelled = mk_in$labelled),
             file.path(dir_out, paste0(name, "_source_data_markers.csv")))
if (is.null(DATA_FILE)) {
  mb <- merge(meas[, c("box", "lane", "band", "n_px", "background", "intensity", "n_saturated")],
              boxes[, c("box", "x0", "x1", "y0", "y1", "img")], by = "box")
  mb <- mb[order(mb$box), ]
  write_source(data.frame(band = mb$band, lane = mb$lane, image = img_names[mb$img], x_min = mb$x0, x_max = mb$x1,
                          y_min = mb$y0, y_max = mb$y1, pixels = mb$n_px, background = mb$background,
                          integrated_intensity = mb$intensity, saturated_pixels = mb$n_saturated,
                          saturation_tested_at = vapply(mb$img, function(j) paste(format(imgs[[j]]$sat_lev, trim = TRUE), collapse = " or "), ""),
                          stringsAsFactors = FALSE),
               file.path(dir_out, paste0(name, "_source_data_boxes.csv")))
}
# legend, built from what was drawn and computed
en <- "\u2013"; pm <- "\u00b1"
strip_stop <- function(s) sub("[. ]+$", "", s)
span <- function(tg) if (length(tg) == 1) tg else if (length(tg) == 2) paste0(tg[1], ",", tg[2]) else paste0(tg[1], en, tg[length(tg)])
lane_list <- function(v) {                                  # 8 -> "lane 8"; 3:6 -> "lanes 3-6" (en dash)
  r <- split(v, cumsum(c(TRUE, diff(v) != 1)))
  paste0(if (length(v) == 1) "lane " else "lanes ",
         and_list(vapply(r, function(x) if (length(x) == 1) paste(x) else paste0(x[1], en, x[length(x)]), "")))
}
blot_word <- if (GEL) "gel" else "blot"
title <- if (!is.null(LEGEND_TITLE)) strip_stop(LEGEND_TITLE) else if (GEL)
  paste0("Gel showing ", and_list(targets), " with ", LC, " as loading control, and densitometry") else
  paste0(and_list(targets), " immunoblot with ", LC, " as loading control, and densitometry")
a_txt <- paste0("a, Cropped ", blot_word, " (", and_list(binfo$band), "); sample names above the lanes",
                if (!is.null(gl)) ", groups above them" else "", "; ", if (MU == "kDa") "molecular-weight" else "size",
                " markers (", MU, ") at the left, at the pixel rows of the ladder bands",
                if (any(!mk_in$labelled)) paste0(" (unlabelled tick", if (sum(!mk_in$labelled) > 1) "s" else "", ": ",
                                                 and_list(mk_in$label[!mk_in$labelled]), " ", MU, ")") else "",
                if (length(no_mk)) paste0("; no ladder band lies within the rows shown for ", and_list(no_mk_names),
                                          " (markers on the uncropped ", blot_word, ")") else "", ". ")
not_shown <- setdiff(seq(min(L_ln), max(L_ln)), L_ln)
in_order <- all(diff(L_ln) > 0)
bd_txt <- if (n_run == 1) "All lanes shown were adjacent on the gel. " else if (in_order && n_run <= 3)
  paste0(vapply(2:n_run, function(r) {
    a <- runs$last[r - 1]; b <- runs$first[r]
    paste0("The white gap between ", lanes$sample[L_ln == a], " and ", lanes$sample[L_ln == b], " separates lanes that ",
           "were not adjacent on the gel (gel lanes ", a, " and ", b, "; ", lane_list((a + 1):(b - 1)), " not shown). ")
  }, ""), collapse = "") else {
  seq_txt <- paste(vapply(seq_len(n_run), function(r) if (runs$first[r] == runs$last[r]) paste(runs$first[r]) else
    paste0(runs$first[r], en, runs$last[r]), ""), collapse = " | ")
  paste0(if (in_order) "White gaps separate lanes that were not adjacent on the gel (gel lanes shown: " else
    paste0("Lanes are shown out of gel order; white gaps separate neighbouring lanes that were not neighbours in ",
           "this order on the gel (gel lanes as shown: "),
    seq_txt, if (length(not_shown)) paste0("; ", lane_list(not_shown), " not shown") else "", "). ")
}
img_txt <- if (length(imgs) > 1) paste0("Strips come from aligned images of the same ", if (GEL) "gel" else "membrane", ": ",
  paste(vapply(seq_along(imgs), function(j) paste0(and_list(binfo$band[binfo$img == j]), " from ", img_names[j]), ""),
        collapse = "; "), ". ") else ""
lc_txt <- paste0(LC, " was detected ", if (GEL) "in the same gel" else "on the same membrane", " as the target",
                 if (n_t > 1) "s" else "", ". ")
depths <- unique(vapply(imgs, `[[`, "", "depth"))
disp_txt <- if (is.null(DISPLAY_RANGE))
  paste0("Pixels are shown as supplied (", paste(depths, collapse = " and "), " greyscale, displayed linearly over the ",
         "file's full range; no other processing). ") else
  paste0("Display: one linear range, ", DISPLAY_RANGE[1], en, DISPLAY_RANGE[2], ", applied to the whole image (",
         formatC(100 * n_clip / n_shown, format = "f", digits = 2), "% of the shown pixels clipped); no other processing. ")
unc_txt <- "Uncropped, unprocessed images: Supplementary Fig. [X] (crop regions in the Source Data). "
ns <- lapply(targets, function(t) { s <- summ[summ$band == t, ]; s[order(s$gord), ] })
same_n <- length(unique(vapply(ns, function(s) paste(s$grp, s$n, collapse = "|"), ""))) == 1
n_phrase <- function(s) if (length(unique(s$n)) == 1 && nrow(s) == k_g) paste0("n = ", s$n[1], " lanes per group") else
  paste0("n = ", and_list(s$n), " lanes for ", and_list(s$grp))
n_txt <- if (same_n) n_phrase(ns[[1]]) else paste(vapply(seq_len(n_t), function(i) paste0(tags_b[i], ", ", n_phrase(ns[[i]])), ""),
                                                  collapse = "; ")
lane_txt <- if (!is.null(LANE_IS)) paste0("; each lane is ", strip_stop(LANE_IS)) else
  "; [state what a lane is: biological or technical replicate]"
any_m <- any(summ$n >= err_min)
b_txt <- paste0(span(tags_b), ", Densitometry: ", if (is.null(DATA_FILE)) "integrated intensity" else "intensity (as supplied)",
                " of ", if (n_t == 1) targets else "each target band", " divided by that of ", LC, " in the same lane",
                if (!is.null(ref)) paste0(", relative to the mean ratio of ", ref) else "",
                ". Points, individual lanes (", n_txt, lane_txt, ")",
                if (any_m) paste0("; lines and error bars beside the points, mean ", pm, " s.e.m.",
                                  if (any(summ$n < err_min)) paste0(" (groups with n < ", err_min, ": points only). ") else " ") else
                  paste0("; no mean or s.e.m. is drawn (fewer than ", err_min, " lanes per group). "))
zero_txt <- if (nrow(le0)) paste0("Values at or below 0 (target band not above ", if (is.null(DATA_FILE)) "the local " else "",
                                  "background", if (is.null(DATA_FILE)) "" else ", as supplied", "): ",
                                  paste(sprintf("%s %s", lanes$sample[match(le0$lane, lanes$lane)], le0$band), collapse = ", "),
                                  ". ") else ""
leg_why <- c("no row" = "no value", "target missing" = "no value", "loading control missing" = "no loading-control value",
             "loading control not above 0" = if (is.null(DATA_FILE)) "loading control not above background" else
               "loading-control value not above 0")
ex_txt <- if (n_out) {
  r <- leg_why[out_rows$why]; u <- unique(r)
  paste0(paste(vapply(u, function(w) paste0("Not plotted (", w, "): ", paste(sprintf("%s %s",
    lanes$sample[match(out_rows$lane[r == w], lanes$lane)], out_rows$band[r == w]), collapse = ", ")), ""), collapse = ". "), ". ")
} else ""
sat_txt <- if (is.null(DATA_FILE)) {
  tested <- paste(unique(unlist(lapply(imgs, `[[`, "sat_why"))), collapse = "; ")
  if (nrow(sat_box)) paste0(nrow(sat_box), " of ", nrow(meas), " boxes contain pixels at a saturation value tested (", tested,
                            if (any(sat_box$is_lc)) "), including loading-control boxes; " else "); ",
                            "their intensities are underestimated. ") else
    paste0("No pixel in a measured box is at a saturation value tested (", tested, "). ")
} else ""
m_txt <- if (is.null(DATA_FILE)) paste0("Intensities were integrated over the boxes in the Source Data, minus a local ",
  "background (interquartile mean of each box's top and bottom pixel rows). ", sat_txt) else
  paste0("Intensities as supplied (", if (!is.null(QUANT_METHOD)) strip_stop(QUANT_METHOD) else
    "[state the software and background subtraction used]", "; values in the Source Data). ")
gel_txt <- "All lanes are from one gel; no quantitative comparison is made across gels. "
rep_txt <- if (!is.null(REPRESENTATIVE_OF)) paste0(strip_stop(REPRESENTATIVE_OF), ".") else
  "[State how many times the experiment was repeated independently with similar results.]"
legend_txt <- paste0("Fig. | ", title, ". ", a_txt, bd_txt, img_txt, lc_txt, disp_txt, unc_txt, b_txt, zero_txt, ex_txt,
                     m_txt, gel_txt, rep_txt)
write_text(legend_txt, file.path(dir_out, paste0(name, "_legend.txt")))
n_words <- length(strsplit(legend_txt, "\\s+")[[1]])
message("Figure legend (", n_words, " words): ", legend_txt)
if (n_words >= 250) message("The legend has ", n_words, " words (Nature: under 250 for the figure legend): shorten it ",
                            "where you can, e.g. move the method sentences to the Methods.")
message("Keep the uncropped, unprocessed image files: Nature asks for them as Supplementary Information, with the ",
        "cropped regions marked (coordinates in ", name, "_source_data_crops.csv).")
if (is.null(LANE_IS)) message("Nature asks what n counts: set LANE_IS (e.g. \"lysate from an independent culture\").")
if (!is.null(DATA_FILE) && is.null(QUANT_METHOD))
  message("Say how the intensities in ", src_txt, " were measured: set QUANT_METHOD (software, background method).")
if (is.null(REPRESENTATIVE_OF))
  message("Nature asks how often each experiment was repeated with similar results: set REPRESENTATIVE_OF.")
if (interactive()) print(fig)
