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

## =========================================================================
##  5. The figure: a microscopy plate from YOUR image files: one panel per
##     channel plus a merge, one scale bar drawn from the calibration, panel
##     letters; display = linear contrast applied to the whole image, nothing
##     else. (89 or 183 mm wide; the height follows the image shape, max 170 mm;
##     with TARGET <- "document" at most the page height / 1.5, e.g. 153.3 mm)
##     Message: what your images show (LEGEND_TITLE); there is no demo data.
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!exists("DISPLAY_RANGE")) DISPLAY_RANGE <- NULL
if (!exists("PRIOR_PROCESSING")) PRIOR_PROCESSING <- NULL
if (!exists("BIN")) BIN <- "auto"

## ---- 5a. Settings: stop before anything is drawn if an input is missing ----
need_set <- c(
  if (is.null(DATA_FILE)) paste0(
    "  DATA_FILE    <- \"path/to/images.csv\"\n",
    "      a CSV with one row per channel (1 to 4 channels) and the columns\n",
    "        file    - the image file (PNG, TIFF or JPEG), absolute or relative to the CSV's folder\n",
    "        channel - the channel name shown in the figure and the legend, e.g. DAPI\n",
    "      optional columns: plane (red, green or blue of a colour file), page (of a multi-page\n",
    "      TIFF), colour (merge colour: green, magenta, cyan, yellow, blue or grey). Example:\n",
    "        file,channel\n        dapi.tif,DAPI\n        phalloidin.tif,Phalloidin\n",
    "      (on Windows use forward slashes: \"C:/Users/me/images.csv\")\n"),
  if (is.null(UM_PER_PIXEL)) paste0(
    "  UM_PER_PIXEL <- 0.108\n",
    "      micrometres per pixel of these images, from the acquisition metadata\n",
    "      (Fiji: Image > Properties, \"Pixel width\"); it sets the scale bar\n"))
if (length(need_set))
  stop("D2F-E1001: ", "\nThis script draws a plate from YOUR microscopy images and contains no demo data.\n",
       "Set at the top of the script:\n", paste(need_set, collapse = ""),
       "then press Source again. Nothing was drawn.", call. = FALSE)
halt <- function(...) stop(..., call. = FALSE)
one_num <- function(x) is.numeric(x) && length(x) == 1 && is.finite(x)
one_txt <- function(x) is.null(x) || (is.character(x) && length(x) == 1 && !is.na(x))
if (!one_num(UM_PER_PIXEL) || UM_PER_PIXEL <= 0)
  halt("D2F-E1001: ", "UM_PER_PIXEL must be one positive number of micrometres per pixel, e.g. 0.108.")
if (!one_num(WIDTH_MM) || !WIDTH_MM %in% c(89, 183))
  halt("D2F-E1001: ", "WIDTH_MM must be 89 (single column) or 183 (double column).")
if (!one_num(SATURATED_PERCENT) || SATURATED_PERCENT < 0 || SATURATED_PERCENT > 5)
  halt("D2F-E1001: ", "SATURATED_PERCENT must be a number from 0 to 5 (per cent of each channel's pixels left beyond ",
       "each automatic display limit).")
if (!is.null(SCALE_BAR_UM) && (!one_num(SCALE_BAR_UM) || SCALE_BAR_UM <= 0))
  halt("D2F-E1001: ", "SCALE_BAR_UM must be NULL (automatic) or one positive number of micrometres, e.g. 10.")
if (!identical(BIN, "auto") && (!one_num(BIN) || BIN < 1 || BIN != round(BIN)))
  halt("D2F-E1001: ", "BIN must be \"auto\" or a whole number of pixels from 1 up (1 = show every pixel; 4 = show each 4 x 4 block ",
       "of pixels as its mean); nothing was saved.")
if (!isTRUE(SINGLE_CHANNEL_LUT %in% c("grey", "colour")))
  halt("D2F-E1001: ", "SINGLE_CHANNEL_LUT must be \"grey\" or \"colour\".")
if (!one_txt(LEGEND_TITLE) || !one_txt(REPRESENTATIVE_OF) || !one_txt(PRIOR_PROCESSING))
  halt("D2F-E1001: ", "LEGEND_TITLE, REPRESENTATIVE_OF and PRIOR_PROCESSING must be NULL or one piece of text in quotes.")
if (!is.null(DISPLAY_RANGE) && (!is.list(DISPLAY_RANGE) || is.null(names(DISPLAY_RANGE)) ||
                                any(is.na(names(DISPLAY_RANGE)) | !nzchar(names(DISPLAY_RANGE)))))
  halt("D2F-E1001: ", "DISPLAY_RANGE must be NULL or a list naming each channel, e.g. ",
       "list(DAPI = c(150, 18000), Phalloidin = c(300, 12000)) (black, full brightness).")
if (!is.character(DATA_FILE) || length(DATA_FILE) != 1 || is.na(DATA_FILE) || !file.exists(DATA_FILE))
  halt("D2F-E1001: ", "DATA_FILE not found: ", paste(DATA_FILE, collapse = " "), " (the working directory is ", getwd(),
       "). Give the full path to your CSV, with forward slashes on Windows (\"C:/Users/me/images.csv\").")
if (dir.exists(DATA_FILE)) halt("D2F-E1001: ", "DATA_FILE is a folder (", DATA_FILE, "); give the path of the CSV inside it.")
if (grepl("\\.(png|tiff?|jpe?g)$", DATA_FILE, ignore.case = TRUE))
  halt("D2F-E1001: ", "DATA_FILE is an image (", basename(DATA_FILE), "); it must be a CSV that LISTS the images, ",
       "one row per channel, e.g.\n    file,channel\n    ", basename(DATA_FILE), ",<channel name>\n",
       "For a colour (RGB) file add a plane column (red, green or blue), one row per channel.")
if (grepl("\\.(xlsx?|xlsm|ods|numbers)$", DATA_FILE, ignore.case = TRUE))
  halt("D2F-E1001: ", "DATA_FILE is a spreadsheet workbook (", basename(DATA_FILE), "): save it as a CSV ",
       "(Excel: File > Save As > CSV UTF-8 (Comma delimited)) and give that file.")
need_pkg <- function(p)
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())

## ---- 5b. Read the image list (the first part that differs by MODE) ---------
csv_path <- normalizePath(DATA_FILE)
message("Reading the image list from ", csv_path)
fields <- c("file", "channel", "plane", "page", "colour")
canon <- function(nm) { n <- tolower(trimws(gsub("^\"|\"$", "", trimws(nm)))); n[n == "color"] <- "colour"; n }
# The same checks of the raw text in both modes, before either reader sees the file:
# UTF-8 text, comma-separated, header on line 1, no row with more fields than the header.
bytes <- readBin(csv_path, "raw", n = file.info(csv_path)$size)
if (length(bytes) >= 3 && identical(bytes[1:3], as.raw(c(0xef, 0xbb, 0xbf)))) bytes <- bytes[-(1:3)]
fix_csv <- "In Excel use File > Save As > \"CSV UTF-8 (Comma delimited)\"; nothing was drawn."
if (any(bytes == as.raw(0)))
  halt("D2F-E2003: ", "The image list ", basename(csv_path), " is not plain text (it looks like UTF-16 or a binary file). ", fix_csv)
csv_txt <- rawToChar(bytes)
if (!validUTF8(csv_txt))
  halt("D2F-E2003: ", "The image list ", basename(csv_path), " is not UTF-8 text (Excel's plain \"CSV (Comma delimited)\" ",
       "writes another encoding, which would garble or drop names such as \u00b5 or \u2013). ", fix_csv)
Encoding(csv_txt) <- "UTF-8"
csv_lines <- strsplit(csv_txt, "\r\n|\r|\n")[[1]]
hdr_line <- if (length(csv_lines)) csv_lines[1] else ""
if (!all(c("file", "channel") %in% canon(strsplit(hdr_line, ",", fixed = TRUE)[[1]])))
  halt("D2F-E2001: ", "The image list ", basename(csv_path), " must be a comma-separated CSV whose FIRST line is the header ",
       "file,channel (optional: plane, page, colour). Its first line is: \"", hdr_line, "\". ",
       if (grepl(";", hdr_line)) "It uses semicolons between columns (European Excel): save it with commas. "
       else if (grepl("\t", hdr_line)) "It uses tabs between columns: save it with commas. "
       else if (any(grepl("file", utils::head(csv_lines[-1], 5), ignore.case = TRUE)))
         "Delete the line(s) above the header. "
       else "", fix_csv)
n_fields <- utils::count.fields(textConnection(csv_lines), sep = ",", quote = "\"", blank.lines.skip = FALSE,
                                comment.char = "")
long_row <- which(!is.na(n_fields) & n_fields > n_fields[1])
if (length(long_row))
  halt("D2F-E2001: ", "Line(s) ", paste(long_row, collapse = ", "), " of ", basename(csv_path), " have more fields than the ",
       "header (", n_fields[1], "): a comma inside a file or channel name needs quotes, e.g. ",
       "\"C1 dapi, 63x.tif\",DAPI; otherwise add the missing column name to the header.")
data_line <- which(nzchar(csv_lines))[-1]                 # line numbers of the data rows (blank lines skipped)
if (!length(data_line)) halt("D2F-E2003: ", "The image list ", basename(csv_path), " has no rows: add one row per channel.")
if (MODE == "sql") {
  for (p in c("DBI", "duckdb")) need_pkg(p)
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  DBI::dbExecute(con, sprintf(paste0("CREATE VIEW raw_data AS SELECT * FROM read_csv('%s', header = true, ",
                                     "delim = ',', quote = '\"', escape = '\"', comment = '', skip = 0, ",
                                     "null_padding = true, all_varchar = true, nullstr = ['NA', ''])"),
                              gsub("'", "''", csv_path)))
  have <- names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0"))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  sel <- vapply(fields, function(f) {
    hit <- have[canon(have) == f]
    if (length(hit)) sprintf("NULLIF(TRIM(%s), '') AS %s", qi(hit[1]), f)
    else sprintf("CAST(NULL AS VARCHAR) AS %s", f)
  }, character(1))
  lst <- DBI::dbGetQuery(con, paste("SELECT", paste(sel, collapse = ", "), "FROM raw_data"))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- withCallingHandlers(
    utils::read.csv(csv_path, colClasses = "character", na.strings = c("NA", ""), check.names = FALSE,
                    fileEncoding = "UTF-8-BOM", comment.char = ""),
    warning = function(w) halt("D2F-E2003: ", "Reading the image list ", basename(csv_path), " went wrong (", conditionMessage(w),
                               "): check it for an unbalanced quote (\"). ", fix_csv))
  have <- names(raw)
  lst <- as.data.frame(lapply(setNames(fields, fields), function(f) {
    hit <- have[canon(have) == f]
    v <- if (length(hit)) trimws(raw[[hit[1]]], whitespace = " ") else rep(NA_character_, nrow(raw))
    v[!is.na(v) & v == ""] <- NA
    v
  }), stringsAsFactors = FALSE)
}
miss_cols <- setdiff(c("file", "channel"), canon(have))
if (length(miss_cols))
  halt("D2F-E2001: ", "The image list ", basename(csv_path), " needs the column(s) ", paste(miss_cols, collapse = " and "),
       "; it has: ", paste(have, collapse = ", "), ". Expected header: file,channel ",
       "(optional: plane, page, colour).")
if (nrow(lst) != length(data_line))
  halt("D2F-E9001: ", "The image list ", basename(csv_path), " has ", length(data_line), " non-empty line(s) after the header, ",
       "but ", nrow(lst), " row(s) were read: check it for an unbalanced quote (\") or a line break inside a name.")

## ---- 5c. Check the list and read the images (identical in both modes) ------
n_read <- nrow(lst)
row_no <- data_line                                    # line numbers in the CSV (line 1 = header)
empty <- is.na(lst$file) & is.na(lst$channel)
lst <- lst[!empty, , drop = FALSE]; row_no <- row_no[!empty]; rownames(lst) <- NULL
message(sprintf("[%s mode] image list: %d rows read; %d empty rows skipped; file missing in %d, channel missing in %d",
                toupper(MODE), n_read, sum(empty), sum(is.na(lst$file)), sum(is.na(lst$channel))))
if (!nrow(lst)) halt("D2F-E2003: ", "The image list ", basename(csv_path), " has no rows: add one row per channel.")
part <- is.na(lst$file) | is.na(lst$channel)
if (any(part)) halt("D2F-E2004: ", "Every row needs both a file and a channel name; missing on CSV line(s) ",
                    paste(row_no[part], collapse = ", "), ".")
n_ch <- nrow(lst)
if (n_ch > 4) halt("D2F-E4003: ", n_ch, " channels listed: at most 4 can be told apart in a merge. ",
                   "Make one plate per group of channels.")
ch <- lst$channel
if (anyDuplicated(ch)) halt("D2F-E2005: ", "Channel names must differ; repeated: ", paste(unique(ch[duplicated(ch)]), collapse = ", "), ".")
plane <- tolower(lst$plane)
bad <- !is.na(plane) & !plane %in% c("red", "green", "blue")
if (any(bad)) halt("D2F-E1001: ", "plane must be red, green or blue (or empty); found '", paste(lst$plane[bad], collapse = "', '"),
                   "' on CSV line(s) ", paste(row_no[bad], collapse = ", "), ".")
page <- suppressWarnings(as.numeric(lst$page))
bad <- !is.na(lst$page) & (is.na(page) | page < 1 | page != round(page))
if (any(bad)) halt("D2F-E1001: ", "page must be a whole number 1, 2, ... (or empty); found '", paste(lst$page[bad], collapse = "', '"),
                   "' on CSV line(s) ", paste(row_no[bad], collapse = ", "), ".")
# merge colours: additive colour tables (red is not offered)
lut <- list(green = c(0, 1, 0), magenta = c(1, 0, 1), cyan = c(0, 1, 1), yellow = c(1, 1, 0),
            blue = c(0, 0, 1), grey = c(1, 1, 1))
lut_hex <- vapply(lut, function(v) grDevices::rgb(v[1], v[2], v[3]), character(1))
colour <- tolower(lst$colour); colour[!is.na(colour) & colour == "gray"] <- "grey"
bad <- !is.na(colour) & !colour %in% names(lut)
if (any(bad)) halt("D2F-E1001: ", "colour must be one of ", paste(names(lut), collapse = ", "), "; found '",
                   paste(lst$colour[bad], collapse = "', '"), "'",
                   if (any(colour[bad] == "red")) " (red is not offered: red-green merges are unreadable for colour-blind readers)",
                   ".")
default_col <- list("grey", c("green", "magenta"), c("cyan", "magenta", "yellow"),
                    c("cyan", "magenta", "yellow", "blue"))[[n_ch]]
free <- setdiff(c(default_col, names(lut)), colour)
colour[is.na(colour)] <- free[seq_len(sum(is.na(colour)))]
if (anyDuplicated(colour)) halt("D2F-E2001: ", "Two channels have the same colour (", paste(unique(colour[duplicated(colour)]), collapse = ", "),
                                "): give each channel its own colour, or leave the colour column empty.")
if (n_ch > 1) {
  d <- cvd_distance(lut_hex[colour], lut_hex[colour]); diag(d) <- Inf
  if (any(d < 12)) {
    k <- which(d == min(d), arr.ind = TRUE)[1, ]
    halt("D2F-E3001: ", "Merge colours ", colour[k[1]], " and ", colour[k[2]], " look almost the same to colour-blind readers ",
         sprintf("(distance %.0f; at least 12 needed). ", min(d)), "Choose another pair, e.g. green + magenta, ",
         "or leave the colour column empty for the defaults.")
  }
}
# two colours that add up to a third channel's colour make that overlap look like the third channel
if (n_ch > 2) for (i in 1:(n_ch - 1)) for (j in (i + 1):n_ch) for (k in setdiff(seq_len(n_ch), c(i, j))) {
  s <- lut[[colour[i]]] + lut[[colour[j]]]
  if (all(s / max(s) == lut[[colour[k]]]))
    halt("D2F-E2001: ", "Merge colours ", colour[i], " + ", colour[j], " add up to ", colour[k], ", the colour of channel ", ch[k],
         ": where ", ch[i], " and ", ch[j], " overlap the merge would look like ", ch[k], ". Choose other colours, ",
         "e.g. cyan, magenta, yellow (and blue), or leave the colour column empty for the defaults.")
}
is_abs <- grepl("^(/|~|[A-Za-z]:[\\\\/]|\\\\\\\\)", lst$file)
path <- ifelse(is_abs, path.expand(lst$file), file.path(dirname(csv_path), lst$file))
gone <- !file.exists(path)
if (any(gone)) halt("D2F-E2001: ", "Image file(s) not found: ", paste(path[gone], collapse = "; "), ". A relative path in the ",
                    "file column is read from the CSV's folder (", dirname(csv_path), ").")
path <- normalizePath(path)
# micrometres per pixel stored in an ImageJ/Fiji or OME TIFF (NULL when the file has none)
to_um <- function(u) {                                 # micron, um, the ImageJ escape, or the UTF-8 micro/mu sign
  u <- trimws(u)
  if (!validUTF8(u)) return(NA_real_)
  if (grepl("^(\xc2\xb5|\xce\xbc)m$", u, useBytes = TRUE)) return(1)
  u <- tolower(u)
  if (u %in% c("micron", "microns", "um", "\\u00b5m")) 1 else if (u == "nm") 1e-3 else if (u == "mm") 1e3 else NA_real_
}
tiff_calib <- function(inf) {
  d <- if ("description" %in% names(inf)) inf$description[1] else NA_character_
  if (is.na(d)) return(NULL)
  num <- function(n) if (n %in% names(inf)) suppressWarnings(as.numeric(inf[[n]][1])) else NA_real_
  if (grepl("^ImageJ=", d, useBytes = TRUE)) {
    u <- regmatches(d, regexpr("(^|\n)unit=[^\n]*", d, useBytes = TRUE))
    f <- if (length(u)) to_um(sub("^\n?unit=", "", u, useBytes = TRUE)) else NA_real_
    xr <- num("x.resolution"); yr <- num("y.resolution")
    if (is.na(f) || !isTRUE(xr > 0)) return(NULL)
    return(list(x = f / xr, y = f / (if (isTRUE(yr > 0)) yr else xr), src = "Fiji/ImageJ calibration"))
  }
  if (grepl("<OME", d, useBytes = TRUE)) {
    px <- regmatches(d, regexpr("<Pixels [^>]*>", d, useBytes = TRUE))
    if (!length(px)) return(NULL)
    att <- function(a) {
      m <- regmatches(px, regexpr(paste0(" ", a, "=\"[^\"]*\""), px, useBytes = TRUE))
      if (length(m)) sub("^[^\"]*\"([^\"]*)\"$", "\\1", m, useBytes = TRUE) else NA_character_
    }
    unit_f <- function(a) { u <- att(a); if (is.na(u)) 1 else to_um(u) }   # OME default unit: micrometre
    sx <- suppressWarnings(as.numeric(att("PhysicalSizeX"))) * unit_f("PhysicalSizeXUnit")
    sy <- suppressWarnings(as.numeric(att("PhysicalSizeY"))) * unit_f("PhysicalSizeYUnit")
    if (!isTRUE(sx > 0)) return(NULL)
    return(list(x = sx, y = if (isTRUE(sy > 0)) sy else sx, src = "OME metadata"))
  }
  NULL
}
resave <- "Open it in Fiji and save it again with File > Save As > Tiff."
img_info <- function(f) {                             # pages and type checks before any pixel is read
  ext <- tolower(tools::file_ext(f)); nm <- basename(f)
  if (ext %in% c("tif", "tiff")) {
    need_pkg("tiff")
    inf <- tryCatch(tiff::readTIFF(f, all = TRUE, payload = FALSE),
                    error = function(e) halt("D2F-E1001: ", nm, " could not be read as a TIFF (", conditionMessage(e), "). ", resave))
    list(ext = "tiff", n_pages = nrow(inf), inf = inf)
  } else if (ext %in% c("png", "jpg", "jpeg")) list(ext = ext, n_pages = 1)
  else halt("D2F-E2003: ", "Image type '.", ext, "' is not supported (", nm, "): export the image as TIFF or PNG.")
}
# Binning k x k: each shown pixel is the mean of a block of k x k stored values (an area average,
# a linear operation); where the width or height is not a multiple of k, the last column or row of
# blocks holds the remaining pixels and is their mean. The image is converted and summed a strip of
# columns at a time, so no full-size copy is made. Also kept, per plane, for the native pixels:
# size, count of non-finite values, minimum, maximum, pixels at the maximum and at the type maximum.
bin_img <- function(x, k, conv1, type_max) {
  d <- dim(x); h <- d[1]; w <- d[2]; n_pl <- if (length(d) == 3) d[3] else 1L
  hb <- ceiling(h / k); wb <- ceiling(w / k)
  g_row <- rep(seq_len(hb), each = k, length.out = h); g_col <- rep(seq_len(wb), each = k, length.out = w)
  n_blk <- outer(tabulate(g_row, hb), tabulate(g_col, wb))           # image pixels in each block
  step <- k * max(1, 4e6 %/% (h * k))                                 # whole blocks, about 4 million values
  out <- array(0, c(hb, wb, n_pl))
  nat <- matrix(0, n_pl, 7, dimnames = list(NULL, c("h", "w", "n_bad", "v_min", "v_max", "n_vmax", "n_type_max")))
  for (j in seq_len(n_pl)) {
    rs <- matrix(0, hb, w); n_bad <- 0; lo <- Inf; hi <- -Inf; n_hi <- 0; n_tm <- 0
    for (c0 in seq(1, w, by = step)) {
      cc <- c0:min(w, c0 + step - 1)
      v <- conv1(if (length(d) == 3) x[, cc, j, drop = FALSE] else x[, cc, drop = FALSE])
      dim(v) <- c(h, length(cc))
      n_bad <- n_bad + sum(!is.finite(v))
      if (n_bad == 0) {
        m <- max(v); lo <- min(lo, min(v))
        if (m > hi) { hi <- m; n_hi <- sum(v == m) } else if (m == hi) n_hi <- n_hi + sum(v == m)
        if (!is.na(type_max)) n_tm <- n_tm + sum(v == type_max)
      }
      rs[, cc] <- rowsum(v, g_row, reorder = FALSE)
    }
    out[, , j] <- t(rowsum(t(rs), g_col, reorder = FALSE)) / n_blk
    nat[j, ] <- c(h, w, n_bad, lo, hi, n_hi, n_tm)
  }
  if (length(d) == 2) dim(out) <- c(hb, wb)
  structure(out, native = nat)
}
read_pages <- function(f, info, pages) {              # pixel values exactly as stored, for the pages asked for
  nm <- basename(f)                                   # (binned when bin_of() says so, page by page)
  as_int <- function(x, m) array(as.integer(round(as.vector(x) * m)), dim(x))
  if (info$ext == "png") {
    need_pkg("png"); x <- png::readPNG(f, info = TRUE); pinf <- attr(x, "info")
    bits <- if (identical(pinf$color.type, "palette")) 8L else as.integer(pinf$bit.depth)
    if (length(bits) != 1 || is.na(bits)) bits <- 8L
    bk <- bin_of(dim(x)[2], dim(x)[1])
    return(list(pages = list(if (bk > 1) bin_img(x, bk, function(p) round(p * (2^bits - 1)), 2^bits - 1)
                             else as_int(x, 2^bits - 1)), depth = paste0(bits, "-bit"), max = 2^bits - 1,
                kind = "png", calib = NULL, bin = bk))
  }
  if (info$ext %in% c("jpg", "jpeg")) {
    need_pkg("jpeg"); x <- jpeg::readJPEG(f); bk <- bin_of(dim(x)[2], dim(x)[1])
    return(list(pages = list(if (bk > 1) bin_img(x, bk, function(p) round(p * 255), 255) else as_int(x, 255)),
                depth = "8-bit (JPEG)", max = 255, kind = "jpeg", calib = NULL, bin = bk))
  }
  inf <- info$inf
  tag <- function(n, def) { v <- if (n %in% names(inf)) inf[[n]][pages] else rep(def, length(pages)); v[is.na(v)] <- def; v }
  fmt <- tag("sample.format", "uint"); bits <- tag("bits.per.sample", 8); spp <- tag("samples.per.pixel", 1)
  pc <- tag("planar.config", "contiguous"); cs <- tag("color.space", "")
  if (length(unique(paste(fmt, bits, spp, cs))) > 1)
    halt("D2F-E1001: ", nm, ": the pages asked for differ in pixel type; save each channel as its own TIFF in Fiji.")
  fmt <- fmt[1]; bits <- bits[1]; spp <- spp[1]; pc <- pc[1]; cs <- cs[1]
  if (fmt == "int")
    halt("D2F-E2003: ", nm, " is a signed ", bits, "-bit TIFF (it can hold negative values), which this script cannot read ",
         "correctly. In Fiji use Image > Type > 32-bit (keeps negative values), then save it again.")
  if (!fmt %in% c("uint", "float"))
    halt("D2F-E2003: ", nm, " stores its pixels as '", fmt, "', which is not supported: save it as 8- or 16-bit, or 32-bit, in Fiji.")
  if (spp > 1 && pc == "separate")
    halt("D2F-E1001: ", nm, " stores its colour planes separately (planar configuration 'separate'), which this script cannot ",
         "read correctly: save it again as a standard RGB TIFF or as a PNG.")
  if (cs == "white is zero")
    halt("D2F-E1001: ", nm, " is stored with an inverted grey scale ('white is zero'): export the raw channel again as a ",
         "standard (black-is-zero) TIFF.")
  if ((fmt == "uint" && !bits %in% c(8, 16, 32)) || (fmt == "float" && bits != 32))
    halt("D2F-E3001: ", nm, " is a ", bits, "-bit ", if (fmt == "float") "floating-point " else "", "TIFF; only 8-, 16- and 32-bit ",
         "unsigned and 32-bit floating-point TIFFs are supported: save it as 16-bit in Fiji.")
  pal <- cs == "palette"
  # as.is = TRUE is experimental in the tiff package (it crashes R on tiled TIFFs and cannot read
  # floating point): read scaled to 0..1 and multiply back to the stored integers
  read <- function(pg) tryCatch(tiff::readTIFF(f, all = as.integer(pg), info = TRUE, indexed = pal),
                                error = function(e) halt("D2F-E2003: ", nm, " could not be decoded (", conditionMessage(e), "). ", resave))
  check_lut <- function(x1) if (pal) {
    cm <- attr(x1, "color.map")
    ramp <- is.matrix(cm) && all(apply(cm, 1, function(r) all(diff(r) >= 0))) && any(cm[, ncol(cm)] > cm[, 1])
    if (!ramp) halt("D2F-E9001: ", nm, " is an indexed-colour image whose colour table is not a single-colour ramp, so its ",
                    "values are not intensities: export the raw channel instead.")
    message(nm, " was saved with a colour lookup table (LUT): its raw ", bits, "-bit values are used and the LUT ",
            "is ignored.")
  }
  conv <- function(p) {
    if (pal) return(array(as.integer(p) - 1L, dim(p)))            # 1-based indices -> stored values
    if (fmt == "float") return(array(as.numeric(p), dim(p)))      # unscaled
    v <- round(as.vector(p) * (2^bits - 1))
    array(if (bits <= 16) as.integer(v) else v, dim(p))
  }
  conv1 <- function(p) if (pal) as.numeric(p) - 1 else if (fmt == "float") as.numeric(p) else round(p * (2^bits - 1))
  type_max <- if (fmt == "float") NA_real_ else 2^bits - 1
  wh <- suppressWarnings(as.numeric(c(inf$width[pages[1]], inf$length[pages[1]])))
  bk <- if (length(wh) == 2 && all(is.finite(wh) & wh > 0)) bin_of(wh[1], wh[2]) else NA
  if (is.na(bk) || bk == 1) {                          # all pages at once, as stored
    x <- read(pages); check_lut(x[[1]])
    if (is.na(bk)) bk <- bin_of(dim(x[[1]])[2], dim(x[[1]])[1])
    pg <- if (bk == 1) lapply(x, conv) else lapply(x, bin_img, k = bk, conv1 = conv1, type_max = type_max)
  } else pg <- lapply(seq_along(pages), function(j) {  # one page at a time, binned straight after reading
    x <- read(pages[j]); if (j == 1) check_lut(x[[1]])
    b <- bin_img(x[[1]], bk, conv1, type_max); rm(x); invisible(gc()); b
  })
  list(pages = pg, depth = if (fmt == "float") "32-bit floating point" else paste0(bits, "-bit"),
       max = type_max, kind = if (pal) "palette" else "tiff", calib = tiff_calib(inf), bin = bk)
}
upath <- unique(path)
info <- setNames(lapply(upath, img_info), upath)
page_use <- integer(n_ch)
for (i in seq_len(n_ch)) {
  np <- info[[path[i]]]$n_pages; nm <- basename(path[i])
  if (is.na(page[i]) && np > 1) halt("D2F-E2001: ", nm, " has ", np, " pages (a stack): add a page column saying ",
                                     "which page holds channel ", ch[i], ".")
  page_use[i] <- if (is.na(page[i])) 1L else as.integer(page[i])
  if (page_use[i] > np) halt("D2F-E2003: ", nm, " has ", np, " page(s); channel ", ch[i], " asks for page ", page_use[i], ".")
}
src_key <- paste(path, ifelse(is.na(plane), "", plane), page_use)
if (anyDuplicated(src_key)) {
  k <- which(src_key %in% src_key[duplicated(src_key)])
  halt("D2F-E2001: ", "Channels ", paste(ch[k], collapse = " and "), " name the same image (", basename(path[k[1]]),
       if (!is.na(plane[k[1]])) paste0(", ", plane[k[1]], " plane") else "",
       if (info[[path[k[1]]]]$n_pages > 1) paste0(", page ", page_use[k[1]]) else "",
       "): they would show a perfect overlap. Check the file, plane and page columns.")
}
# panel layout (it depends on the image shape only through width / height; needed now to decide
# the binning, and again in 5f)
merge <- n_ch > 1
n_pan <- n_ch + merge
W <- WIDTH_MM
if (!is.null(N_COL) && (!one_num(N_COL) || N_COL < 1 || N_COL != round(N_COL) || N_COL > n_pan))
  halt("D2F-E1001: ", "N_COL must be NULL or a whole number from 1 to ", n_pan, " (the number of panels).")
n_col <- if (!is.null(N_COL)) N_COL else if (n_pan <= 3) n_pan else if (n_pan == 4) (if (W < 120) 2 else 4) else
  (if (W < 120) 3 else 5)
n_row <- ceiling(n_pan / n_col)
side <- 0.5; gap <- 1.5; lab_h <- 3.6; bottom <- 0.5; key_pt <- NATURE$small_pt; key_row <- 3
sw <- 2                                                       # key swatch size (mm)
key_items <- if (merge) data.frame(lab = ch, w = sw + 0.8 + text_width_mm(ch, key_pt)) else NULL
# key rows (merge colours), wrapped to the figure width
key_rows <- if (merge) {
  r <- integer(n_ch); cur <- 0; rr <- 1
  for (i in seq_len(n_ch)) {
    add <- key_items$w[i] + if (cur > 0) 2.5 else 0
    if (cur > 0 && cur + add > W - 2 * side) { rr <- rr + 1; cur <- key_items$w[i] } else cur <- cur + add
    r[i] <- rr
  }
  r
} else integer()
key_h <- if (merge) max(key_rows) * key_row + 0.5 else 0
fixed_h <- n_row * lab_h + (n_row - 1) * gap + key_h + bottom
# the target in force: Nature, or a document (TARGET <- "document"), where the design drawn here in
# mm prints zoom (1.5) x larger, so panel pixels and the height limit refer to the printed size
tgt <- fig_spec(); zoom <- tgt$zoom; doc <- tgt$target == "document"
max_h <- if (doc) floor(tgt$max_height_mm / zoom * 10) / 10 else NATURE$max_height_mm   # design mm
panel_mm <- function(w, h) {                                  # panel width and height (mm) for w x h pixels
  pw <- (W - 2 * side - (n_col - 1) * gap) / n_col; ph <- pw * h / w
  tall <- n_row * ph + fixed_h > max_h                          # tall images: shrink to the height limit
  if (tall) { ph <- (max_h - fixed_h) / n_row; pw <- ph * w / h }
  list(pw = pw, ph = ph, tall = tall)
}
px_at <- function(mm, dpi) floor(mm / 25.4 * dpi + 1e-6)       # pixels across mm at dpi
# BIN "auto": bin k x k only when the image has at least twice as many pixels across (and down) as
# the printed panel holds at 600 dpi, with k as large as possible while keeping at least that many
bin_auto <- function(w, h) {
  ps <- panel_mm(w, h)
  max(1L, as.integer(floor(min(w / max(1, px_at(ps$pw * zoom, 600)), h / max(1, px_at(ps$ph * zoom, 600))))))
}
bin_of <- function(w, h) {
  if (identical(BIN, "auto")) return(bin_auto(w, h))
  if (BIN > min(w, h) / 2)
    halt("D2F-E3001: ", "BIN <- ", format(BIN, scientific = FALSE), " would leave the ", w, " x ", h, "-pixel images fewer than 2 pixels on a side: ",
         "use a smaller BIN, or BIN <- \"auto\"; nothing was saved.")
  as.integer(BIN)
}
imgs <- list()
for (p in upath) {
  want <- sort(unique(page_use[path == p]))           # only the pages needed (a big stack is not loaded whole)
  imgs[[p]] <- c(read_pages(p, info[[p]], want), list(want = want))
}
vals <- vector("list", n_ch); depth <- character(n_ch); vmax_type <- numeric(n_ch); kind <- character(n_ch)
nat_px <- vector("list", n_ch); dims <- matrix(0L, n_ch, 2); bins <- integer(n_ch)
for (i in seq_len(n_ch)) {
  img <- imgs[[path[i]]]; nm <- basename(path[i])
  x <- img$pages[[match(page_use[i], img$want)]]
  nst <- attr(x, "native"); attr(x, "native") <- NULL; pl <- 1   # binned: native-pixel statistics, per plane
  colour_msg <- paste0(" A brightfield, H&E or IHC colour image must be shown in true colour, which this template ",
                       "(for fluorescence channels) does not do.")
  if (length(dim(x)) == 3) {
    k <- dim(x)[3]
    if (!is.na(plane[i]) && k >= 3) { pl <- match(plane[i], c("red", "green", "blue")); x <- x[, , pl, drop = FALSE] }
    else if (!is.na(plane[i])) halt("D2F-E2003: ", nm, " is greyscale, but plane '", plane[i], "' is set for channel ", ch[i],
                                    ": leave plane empty for greyscale files.")
    else if (k == 2) x <- x[, , 1, drop = FALSE]                     # grey + transparency
    else if (all(x[, , 1] == x[, , 2]) && all(x[, , 1] == x[, , 3])) x <- x[, , 1, drop = FALSE]   # grey saved as RGB
    else halt("D2F-E2001: ", nm, " is a colour (RGB) image. If it is a fluorescence image saved in colour, add a plane column ",
              "(red, green or blue) saying which plane holds channel ", ch[i], ", with one row per channel.", colour_msg)
  } else if (!is.na(plane[i])) halt("D2F-E2003: ", nm, " is greyscale", if (img$kind == "palette") " (saved with a colour lookup table)",
                                    ", but plane '", plane[i], "' is set for channel ", ch[i],
                                    ": leave plane empty for greyscale files.")
  n_bad <- if (is.null(nst)) sum(!is.finite(x)) else as.integer(nst[pl, "n_bad"])
  if (n_bad > 0) halt("D2F-E2005: ", nm, " (channel ", ch[i], ") contains ", n_bad, " missing (NaN) or ",
                      "infinite pixel values, e.g. from a division by zero: fix them in Fiji first.")
  vals[[i]] <- if (length(dim(x)) == 2) x else matrix(x, dim(x)[1], dim(x)[2])
  dims[i, ] <- if (is.null(nst)) dim(vals[[i]]) else as.integer(nst[pl, c("h", "w")])
  if (!is.null(nst)) nat_px[[i]] <- nst[pl, ]
  depth[i] <- img$depth; vmax_type[i] <- img$max; kind[i] <- img$kind; bins[i] <- img$bin
}
calib <- lapply(imgs, `[[`, "calib")
rm(imgs, x)
if (nrow(unique(dims)) > 1)
  halt("D2F-E2003: ", "All channels must have the same size in pixels; found ",
       paste(sprintf("%s %d x %d", ch, dims[, 2], dims[, 1]), collapse = ", "), " (width x height).")
h_px <- dims[1, 1]; w_px <- dims[1, 2]; n_px <- as.numeric(h_px) * w_px      # the images' own pixels
bin_k <- bins[1]                                                             # shown pixels (binned when bin_k > 1):
h_s <- nrow(vals[[1]]); w_s <- ncol(vals[[1]]); n_show <- as.numeric(h_s) * w_s
edge_c <- w_px - (w_s - 1) * bin_k; edge_r <- h_px - (h_s - 1) * bin_k      # image columns / rows in the last blocks
# the calibration stored in a TIFF must agree with UM_PER_PIXEL (a wrong pixel size gives a wrong scale bar)
for (p in names(calib)) {
  cb <- calib[[p]]
  if (is.null(cb)) next
  if (abs(cb$x / UM_PER_PIXEL - 1) > 0.01)
    halt("D2F-E1001: ", sprintf(paste0("UM_PER_PIXEL is %s \u00b5m, but %s is calibrated at %s \u00b5m per pixel (%s), so the scale bar ",
                        "would be wrong by a factor of %.3g. Set UM_PER_PIXEL <- %s if that is right; if the file's calibration is ",
                        "wrong, correct it in Fiji (Image > Properties) and save the file again."),
                 format(UM_PER_PIXEL), basename(p), format(signif(cb$x, 6)), cb$src, max(UM_PER_PIXEL / cb$x, cb$x / UM_PER_PIXEL),
                 format(signif(cb$x, 6))))
  if (abs(cb$y / cb$x - 1) > 0.01)
    message(sprintf("Warning: %s has pixels %s \u00b5m wide but %s \u00b5m tall (%s); this plate draws square pixels, ",
                    basename(p), format(signif(cb$x, 4)), format(signif(cb$y, 4)), cb$src),
            "so the image is stretched and the scale bar holds only across. Resample to square pixels first.")
}
n_of <- function(n, unit) paste(n, if (n == 1) sub("s$", "", unit) else unit)   # 1 column, 4 columns
edge_txt <- function(unit_c, unit_r)                            # the partial last column / row of blocks, if any
  paste0(if (edge_c < bin_k && edge_r < bin_k) {
    paste0("the last column of blocks holds only the remaining ", n_of(edge_c, unit_c),
           " and the last row only the remaining ", n_of(edge_r, unit_r))
  } else if (edge_c < bin_k) paste("the last column of blocks holds only the remaining", n_of(edge_c, unit_c)) else
    paste("the last row of blocks holds only the remaining", n_of(edge_r, unit_r)),
  "; these edge blocks are the means of the pixels they hold and are drawn at their true size, so no pixel is left out")
if (bin_k > 1) {
  ps <- panel_mm(w_px, h_px)
  message(sprintf(paste0("Binning %d x %d (BIN %s; the images are %d x %d pixels, and a panel is %.1f mm wide%s, %d pixels ",
                         "at 600 dpi): each %d x %d block of pixels is shown as its mean, giving %d x %d shown pixels of %s ",
                         "\u00b5m. "),
                  bin_k, bin_k, if (identical(BIN, "auto")) "\"auto\"" else paste("<-", BIN), w_px, h_px, ps$pw * zoom,
                  if (doc) " as printed" else "", px_at(ps$pw * zoom, 600), bin_k, bin_k, w_s, h_s,
                  format(signif(bin_k * UM_PER_PIXEL, 4))),
          if (edge_c < bin_k || edge_r < bin_k) paste0("The image size is not a multiple of ", bin_k, ": ",
                                                       edge_txt("columns", "rows"), ". ") else "",
          "The scale bar stays exact and the legend states the binning. Spots smaller than a block are averaged ",
          "with their surroundings, so identical spots can differ in shown peak brightness (by where they fall on ",
          "the block grid; their summed signal is kept)",
          if (identical(BIN, "auto")) "; BIN <- 1 keeps every pixel." else ".")
  if (w_s < px_at(ps$pw * zoom, 300))
    message(sprintf("Warning: with BIN <- %d a panel shows only %d pixels across, fewer than it holds at 300 dpi (%d): ",
                    bin_k, w_s, px_at(ps$pw * zoom, 300)), "fine detail is lost. Use a smaller BIN, or BIN <- \"auto\".")
}
# the same image listed twice (copy-paste slip, or a grey image saved as RGB) would show as a perfect overlap
px_word <- if (bin_k > 1) "binned pixel" else "pixel"
if (n_ch > 1) for (i in 1:(n_ch - 1)) for (j in (i + 1):n_ch) {
  if (all(vals[[i]] == vals[[j]]))
    halt("D2F-E2001: ", "Channels ", ch[i], " and ", ch[j], " are the same image (every ", px_word, " is equal): check the file, ",
         "plane and page columns.")
  cc <- suppressWarnings(stats::cor(as.vector(vals[[i]]), as.vector(vals[[j]])))
  if (isTRUE(cc > 0.999))
    message(sprintf("Warning: channels %s and %s are almost the same image (correlation %.4f%s): check that the file, ",
                    ch[i], ch[j], cc, if (bin_k > 1) " of the binned pixels" else ""),
            "plane and page columns point to different channels.")
}

## ---- 5d. Intensity range per channel (the second part that differs by MODE) -
# Automatic limits are exact order statistics: with k = floor(n * SATURATED_PERCENT / 100),
# lo is the (k + 1)-th smallest value and hi the (n - k)-th smallest (k = 0: min and max).
# DISPLAY_RANGE replaces them with fixed limits. Counts: pixels shown black (<= lo) and at
# full brightness (>= hi), pixels clipped beyond the limits (< lo, > hi), pixels at the
# largest value the file type can hold, and pixels at the image's own maximum.
fix_lo <- fix_hi <- rep(NA_real_, n_ch)
if (!is.null(DISPLAY_RANGE)) {
  unknown <- setdiff(names(DISPLAY_RANGE), ch)
  if (length(unknown)) halt("D2F-E1001: ", "DISPLAY_RANGE names channel(s) that are not in the image list: ",
                            paste(unknown, collapse = ", "), ". The channels are: ", paste(ch, collapse = ", "), ".")
  if (anyDuplicated(names(DISPLAY_RANGE))) halt("D2F-E1001: ", "DISPLAY_RANGE names a channel twice.")
  for (nm in names(DISPLAY_RANGE)) {
    v <- DISPLAY_RANGE[[nm]]
    if (!is.numeric(v) || length(v) != 2 || any(!is.finite(v)) || v[1] >= v[2])
      halt("D2F-E1001: ", "DISPLAY_RANGE for ", nm, " must be two numbers c(black, full brightness) with black below full; found ",
           paste(deparse(v), collapse = ""), ".")
    fix_lo[match(nm, ch)] <- v[1]; fix_hi[match(nm, ch)] <- v[2]
  }
  if (anyNA(fix_lo))
    message("Warning: DISPLAY_RANGE does not name ", paste(ch[is.na(fix_lo)], collapse = ", "), ": automatic limits ",
            "are used there, so ", if (sum(is.na(fix_lo)) > 1) "those channels" else "that channel",
            " cannot be compared with another plate.")
}
p_sat <- SATURATED_PERCENT
lim <- data.frame(ch = seq_len(n_ch), fix_lo = fix_lo, fix_hi = fix_hi, type_max = vmax_type)
if (MODE == "sql") {
  px <- data.frame(ch = rep(seq_len(n_ch), each = n_show), v = unlist(lapply(vals, as.vector), use.names = FALSE))
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  duckdb::duckdb_register(con, "px", px)
  duckdb::duckdb_register(con, "lim", lim)
  rng <- DBI::dbGetQuery(con, sprintf("
    WITH h AS (SELECT ch, v, COUNT(*) AS n FROM px GROUP BY ch, v),
    c AS (SELECT ch, v, n,
            SUM(n) OVER (PARTITION BY ch ORDER BY v ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cum,
            SUM(n) OVER (PARTITION BY ch) AS tot FROM h),
    k AS (SELECT *, FLOOR(CAST(tot AS DOUBLE) * %s / 100) AS kk FROM c),
    a AS (SELECT ch, MAX(tot) AS n_px, MIN(v) AS v_min, MAX(v) AS v_max,
            MIN(CASE WHEN cum >= kk + 1 THEN v END) AS lo_auto,
            MIN(CASE WHEN cum >= tot - kk THEN v END) AS hi_auto
          FROM k GROUP BY ch),
    r AS (SELECT a.*, COALESCE(lim.fix_lo, CAST(a.lo_auto AS DOUBLE)) AS lo,
                 COALESCE(lim.fix_hi, CAST(a.hi_auto AS DOUBLE)) AS hi, lim.type_max
          FROM a JOIN lim ON lim.ch = a.ch)
    SELECT CAST(r.ch AS DOUBLE) AS ch, CAST(r.n_px AS DOUBLE) AS n_px, CAST(r.v_min AS DOUBLE) AS v_min,
           CAST(r.v_max AS DOUBLE) AS v_max, CAST(r.lo_auto AS DOUBLE) AS lo_auto,
           CAST(r.hi_auto AS DOUBLE) AS hi_auto, r.lo, r.hi,
           CAST(SUM(CASE WHEN h.v <= r.lo THEN h.n ELSE 0 END) AS DOUBLE) AS n_black,
           CAST(SUM(CASE WHEN h.v >= r.hi THEN h.n ELSE 0 END) AS DOUBLE) AS n_full,
           CAST(SUM(CASE WHEN h.v < r.lo THEN h.n ELSE 0 END) AS DOUBLE) AS n_below,
           CAST(SUM(CASE WHEN h.v > r.hi THEN h.n ELSE 0 END) AS DOUBLE) AS n_above,
           CAST(SUM(CASE WHEN h.v = r.type_max THEN h.n ELSE 0 END) AS DOUBLE) AS n_type_max,
           CAST(SUM(CASE WHEN h.v = r.v_max THEN h.n ELSE 0 END) AS DOUBLE) AS n_vmax
    FROM r JOIN h ON h.ch = r.ch
    GROUP BY r.ch, r.n_px, r.v_min, r.v_max, r.lo_auto, r.hi_auto, r.lo, r.hi, r.type_max
    ORDER BY r.ch", sprintf("%.17g", p_sat)))
  duckdb::duckdb_unregister(con, "px"); duckdb::duckdb_unregister(con, "lim"); rm(px)
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  rng <- do.call(rbind, lapply(seq_len(n_ch), function(i) {
    s <- sort.int(as.vector(vals[[i]]), method = "radix"); n <- length(s); k <- floor(n * p_sat / 100)
    lo_a <- as.numeric(s[k + 1]); hi_a <- as.numeric(s[n - k])
    lo <- if (is.na(fix_lo[i])) lo_a else fix_lo[i]; hi <- if (is.na(fix_hi[i])) hi_a else fix_hi[i]
    data.frame(ch = as.numeric(i), n_px = as.numeric(n), v_min = as.numeric(s[1]), v_max = as.numeric(s[n]),
               lo_auto = lo_a, hi_auto = hi_a, lo = lo, hi = hi,
               n_black = as.numeric(sum(s <= lo)), n_full = as.numeric(sum(s >= hi)),
               n_below = as.numeric(sum(s < lo)), n_above = as.numeric(sum(s > hi)),
               n_type_max = if (is.na(vmax_type[i])) 0 else as.numeric(sum(s == vmax_type[i])),
               n_vmax = as.numeric(sum(s == s[n])))
  }))
}
# rng describes the shown pixels; nat the images' own pixels (the same when nothing is binned). Binned
# images: the native minimum, maximum and the counts at them were taken while binning, by the same R
# code in both modes (the native pixels are not kept), and limits and shares refer to binned pixels.
nat <- if (bin_k == 1) rng[c("v_min", "v_max", "n_type_max", "n_vmax")] else
  as.data.frame(do.call(rbind, nat_px)[, c("v_min", "v_max", "n_type_max", "n_vmax"), drop = FALSE])

## ---- 5e. Display images: linear contrast only (identical in both modes) -----
fixed <- !is.na(fix_lo)
flat <- !fixed & rng$hi <= rng$lo
if (any(flat)) halt("D2F-E1001: ", "Channel(s) ", paste(ch[flat], collapse = ", "), " show a single value between the display ",
                    "limits (nothing to see): check the file", if (p_sat > 0) " or lower SATURATED_PERCENT", ".")
dead <- fixed & (rng$n_black == rng$n_px | rng$n_full == rng$n_px)
if (any(dead)) halt("D2F-E1001: ", "With the DISPLAY_RANGE limits, every pixel of ", paste(ch[dead], collapse = ", "),
                    " would be shown black or every pixel at full brightness (nothing to see): check the limits.")
fmt_v <- function(v) {                                  # 18,645; 0.1234; negative values with a minus sign
  s <- ifelse(v == round(v), formatC(abs(v), format = "f", digits = 0, big.mark = ","),
              trimws(formatC(signif(abs(v), 4), format = "fg", digits = 4, big.mark = ",")))
  ifelse(v < 0, paste0("\u2212", s), s)
}
fmt_b <- if (bin_k == 1) fmt_v else function(v) {     # binned means (shown values): 6,547.2; 230.5; 0.1234
  s <- vapply(seq_along(v), function(j) {
    a <- abs(v[j]); nd <- max(4, floor(log10(max(a, 1e-300))) + 2)
    if (v[j] == round(v[j])) formatC(a, format = "f", digits = 0, big.mark = ",")
    else trimws(formatC(signif(a, nd), format = "fg", digits = nd, big.mark = ","))
  }, character(1))
  ifelse(v < 0, paste0("\u2212", s), s)
}
en <- "\u2013"
fmt_rng <- function(a, b, f = fmt_v) ifelse(a < 0, paste(f(a), "to", f(b)), paste0(f(a), en, f(b)))
pct <- function(n) formatC(100 * n / n_show, format = "f", digits = 2)     # share of the shown pixels
pct_n <- function(n) formatC(100 * n / n_px, format = "f", digits = 2)     # share of the images' own pixels
px_pl <- if (bin_k > 1) "binned pixels" else "pixels"
# Binned means are not whole numbers, so their limits are printed in full. dec_txt(): the shortest
# decimal (15 to 20 significant digits, correctly rounded from x, so readers that round correctly get
# x back) that R also reads back as exactly x; NA when there is none: R's reading of long decimals is
# not correctly rounded and cannot produce some values from any of them.
dec_txt <- function(x) {
  for (d in 15:20) { s <- trimws(formatC(x, digits = d, format = "g")); if (as.numeric(s) == x) return(s) }
  NA_character_
}
# num_txt(): text to paste into R that gives exactly the limit used here. Where no decimal reads back,
# a sum a + b that R evaluates exactly (a: x to 6 digits; b = x - a is exact, and the error in reading
# b is far below half a unit in the last place of x, so a + b rounds to x).
num_txt <- if (bin_k == 1) as.character else function(v) vapply(v, function(x) {
  s <- dec_txt(x)
  if (!is.na(s)) return(s)
  a_txt <- trimws(formatC(signif(x, 6), digits = 6, format = "g")); b <- x - as.numeric(a_txt)
  s <- paste(a_txt, if (b < 0) "-" else "+", trimws(formatC(abs(b), digits = 17, format = "g")))
  if (isTRUE(eval(str2lang(s), baseenv()) == x)) s else trimws(formatC(x, digits = 17, format = "g"))
}, character(1))
for (i in seq_len(n_ch))
  message(sprintf("  %s: %s%s, %d x %d pixels, %s, values %s to %s%s; shown from %s (black) to %s (full brightness)%s",
                  ch[i], lst$file[i], if (!is.na(plane[i])) paste0(" (", plane[i], " plane)")
                  else if (!is.na(page[i])) paste0(" (page ", page[i], ")") else "",
                  w_px, h_px, depth[i], fmt_v(nat$v_min[i]), fmt_v(nat$v_max[i]),
                  if (bin_k > 1) sprintf("; binned %d x %d to %d x %d pixels, values %s to %s", bin_k, bin_k, w_s, h_s,
                                         fmt_b(rng$v_min[i]), fmt_b(rng$v_max[i])) else "",
                  fmt_b(rng$lo[i]), fmt_b(rng$hi[i]), if (fixed[i]) ", fixed by DISPLAY_RANGE" else ""))
# more than SATURATED_PERCENT shown black (or full) because pixels share the limit value: the limit
# pixel itself is always shown black (full), so only more than k + 1 pixels at or beyond it, with a
# share that reads larger than SATURATED_PERCENT as printed, mean ties
k_sat <- floor(n_show * p_sat / 100)
over <- !fixed & p_sat > 0 & ((rng$n_black > k_sat + 1 & as.numeric(pct(rng$n_black)) > p_sat) |
                                (rng$n_full > k_sat + 1 & as.numeric(pct(rng$n_full)) > p_sat))
for (i in which(over))
  message(sprintf("Note: %s%% of %s %s are shown black and %s%% at full brightness, more than SATURATED_PERCENT ",
                  pct(rng$n_black[i]), ch[i], px_pl, pct(rng$n_full[i])), "(", p_sat, "%), because many pixels share the ",
          "limit value; the legend says so.")
message("To show other plates on exactly the same display scale (needed to compare them), paste into their settings:\n",
        "  DISPLAY_RANGE <- list(", paste0(vapply(ch, deparse, character(1)), " = c(", num_txt(rng$lo), ", ",
                                          num_txt(rng$hi), ")", collapse = ", "), ")",
        if (bin_k > 1) paste0("\n  BIN <- ", bin_k, "    # the limits apply to ", bin_k, " x ", bin_k,
                              " binned pixels: compared plates must be binned alike") else "")
if (bin_k > 1 && any(fixed) && identical(BIN, "auto"))
  message("Note: BIN \"auto\" binned these images ", bin_k, " x ", bin_k, ", and the DISPLAY_RANGE limits apply to the ",
          "binned pixels. Plates compared with the same limits must be binned alike: set BIN <- ", bin_k,
          " here and in the other plates (BIN <- 1 where they were not binned).")
# pixels at the largest value the file can hold, or many pixels sharing the image maximum (a camera
# limit such as 4,095 in a 16-bit file), may be saturated at acquisition (native pixels, before any binning)
sat_type <- !is.na(vmax_type) & vmax_type >= 255 & nat$n_type_max / n_px >= 1e-4     # not for 1- to 4-bit masks
sat_plat <- !sat_type & (is.na(vmax_type) | vmax_type >= 255) & nat$v_max > nat$v_min & nat$n_vmax / n_px >= 1e-3
for (i in which(sat_type | sat_plat))
  message(sprintf("Warning: %s%% of %s %s are at %s (%s), so they may be saturated at acquisition; the legend says so.",
                  pct_n(if (sat_type[i]) nat$n_type_max[i] else nat$n_vmax[i]), ch[i],
                  if (bin_k > 1) "image pixels (before binning)" else "pixels", fmt_v(nat$v_max[i]),
                  if (sat_type[i]) "the largest value the file can hold" else "the image maximum, shared by many pixels"))
# signs that the files were processed before export (the legend asks for PRIOR_PROCESSING)
tell <- c(
  if (any(grepl("floating", depth))) paste0(paste(ch[grepl("floating", depth)], collapse = ", "),
                                            ": floating-point data usually come from processing (background ",
                                            "subtraction, ratios, deconvolution)"),
  if (any(nat$v_min < 0)) paste0(paste(ch[nat$v_min < 0], collapse = ", "), ": negative values usually come from ",
                                 "background subtraction"),
  if (any(st <- !is.na(plane) & !is.na(vmax_type) & vmax_type == 255 & nat$v_min == 0 & nat$v_max == 255))
    paste0(paste(ch[st], collapse = ", "), ": an RGB plane spanning exactly 0 to 255 is usually a contrast-stretched ",
           "8-bit rendering, not raw data (export the raw channels if you can)"),
  if (any(kind == "jpeg")) paste0(paste(ch[kind == "jpeg"], collapse = ", "), ": JPEG compression changes pixel values"))
if (length(tell))
  message("Warning: these images may have been processed before export; say how in PRIOR_PROCESSING:\n  ",
          paste(tell, collapse = "\n  "))
# the same linear map over the whole image: lo -> 0 (black), hi -> 1 (full brightness)
disp <- lapply(seq_len(n_ch), function(i) {
  s <- (vals[[i]] - rng$lo[i]) / (rng$hi[i] - rng$lo[i]); s[s < 0] <- 0; s[s > 1] <- 1; s
})
rm(vals)
med <- vapply(disp, stats::median, numeric(1))
if (all(med > 0.5)) {
  one_rgb <- n_ch > 1 && all(!is.na(plane)) && length(unique(path)) == 1
  if (one_rgb) halt("D2F-E1001: ", "The planes of ", basename(path[1]), " all have a bright background (median display value ",
                    paste(round(med, 2), collapse = ", "), "): this looks like a brightfield, H&E or IHC colour image, ",
                    "which must be shown in true colour, not split into planes. This template is for fluorescence ",
                    "channels (dark background).")
  message("Warning: every channel has a bright background (median display value ", paste(round(med, 2), collapse = ", "),
          "): this template is meant for fluorescence channels on a dark background.")
}
q8 <- function(m) round(t(m) * 255)                    # h x w in [0, 1] -> w x h of 0..255 (row-major order)
pack <- function(r, g, b) structure(as.integer(r + 256 * g + 65536 * b - 16777216),   # alpha 255
                                    dim = c(h_s, w_s), class = "nativeRaster", channels = 4L)
pan_nat <- vector("list", n_pan)
for (i in seq_len(n_ch)) {
  if (SINGLE_CHANNEL_LUT == "grey") { q <- q8(disp[[i]]); q <- list(q, q, q) }
  else q <- lapply(1:3, function(j) q8(disp[[i]] * lut[[colour[i]]][j]))
  pan_nat[[i]] <- pack(q[[1]], q[[2]], q[[3]])
}
if (merge) {                                           # colours add; clipped at full brightness
  q <- lapply(1:3, function(j)
    q8(pmin(Reduce(`+`, lapply(seq_len(n_ch), function(i) disp[[i]] * lut[[colour[i]]][j])), 1)))
  pan_nat[[n_pan]] <- pack(q[[1]], q[[2]], q[[3]])
}
last_q <- q                                            # the last panel (w x h, 0..255), for the scale-bar colour
rm(disp)
pan_lab <- c(ch, if (merge) "Merge")
tag <- if (n_pan > 1) letters[seq_len(n_pan)] else ""
# Each image is drawn by a grob that sends every shown pixel to vector files (PDF, SVG) and, on a
# raster device (the 300 dpi TIFF, the 600 dpi PNG, a screen) with fewer pixels than the image,
# the area average of the pixels each device pixel covers (plain sampling would drop small
# bright structures at random).
# L: the rows' extent in rows (below nrow(m) when the last row is a partial block that covers only
# that fraction of a row, so it weighs by its true size)
area_rows <- function(m, n_out, L = nrow(m)) {         # area-average the rows of m down to n_out rows
  n <- nrow(m)
  if (n_out >= n) return(m)
  cs <- rbind(0, apply(m, 2, cumsum))
  b <- seq(0, L, length.out = n_out + 1); i <- pmin(floor(b), n - 1); f <- b - i
  s <- cs[i + 1, , drop = FALSE] + f * m[i + 1, , drop = FALSE]
  (s[-1, , drop = FALSE] - s[-(n_out + 1), , drop = FALSE]) * (n_out / L)
}
area_native <- function(nr, oh, ow, eh = dim(nr)[1], ew = dim(nr)[2]) {
  h <- dim(nr)[1]; w <- dim(nr)[2]
  v <- as.numeric(unclass(nr)) + 16777216               # drop the alpha byte (always 255)
  q <- lapply(list(v %% 256, (v %/% 256) %% 256, v %/% 65536), function(p)
    round(t(area_rows(t(area_rows(matrix(p, nrow = w), ow, ew)), oh, eh))))
  structure(as.integer(q[[1]] + 256 * q[[2]] + 65536 * q[[3]] - 16777216), dim = c(oh, ow),
            class = "nativeRaster", channels = 4L)
}
# fw, fh > 1: a binned image whose width or height is not a multiple of the bin. Its last column
# or row of blocks holds fewer image pixels; it is drawn at full block size from the top-left corner
# and clipped at the image's true edge, so every block keeps its true size and position.
pixels_grob <- function(nr, fw, fh) {
  if (fw == 1 && fh == 1)
    return(grid::rasterGrob(nr, width = grid::unit(1, "npc"), height = grid::unit(1, "npc"), interpolate = FALSE,
                            name = "pixels"))
  grid::gTree(name = "pixels", vp = grid::viewport(clip = "on"), children = grid::gList(grid::rasterGrob(
    nr, x = 0, y = 1, just = c("left", "top"), width = grid::unit(fw, "npc"), height = grid::unit(fh, "npc"),
    interpolate = FALSE, name = "raster")))
}
plate_raster <- function(nr, fw = 1, fh = 1)
  grid::gTree(nr = nr, fw = fw, fh = fh, cl = "plate_raster", children = grid::gList(pixels_grob(nr, fw, fh)))
makeContent.plate_raster <- function(x) {
  dv <- names(grDevices::dev.cur())
  raster_dev <- grepl("^agg_", dv) || dv %in% c("png", "tiff", "jpeg", "bmp", "RStudioGD", "windows", "X11",
                                                "X11cairo", "quartz")
  px <- if (length(x$children)) x$children[[1]] else NULL
  drawn <- inherits(px, "rastergrob") || (inherits(px, "gTree") && length(px$children) &&
                                            inherits(px$children[[1]], "rastergrob"))
  if (!raster_dev || !drawn) return(x)
  res <- grDevices::dev.size("px")[1] / grDevices::dev.size("in")[1]
  ow <- floor(grid::convertWidth(grid::unit(1, "npc"), "in", valueOnly = TRUE) * res + 1e-6)    # the panel
  oh <- floor(grid::convertHeight(grid::unit(1, "npc"), "in", valueOnly = TRUE) * res + 1e-6)
  h <- dim(x$nr)[1]; w <- dim(x$nr)[2]
  if (ow >= w && oh >= h) return(x)
  # averaged onto the device pixels over the image's true extent (w / fw shown pixels across: a partial
  # edge block weighs by its true size); a direction not averaged keeps its edge block drawn and clipped
  grid::setChildren(x, grid::gList(pixels_grob(
    area_native(x$nr, max(1, min(oh, h)), max(1, min(ow, w)), h / x$fh, w / x$fw),
    if (ow < w) 1 else x$fw, if (oh < h) 1 else x$fh)))
}
registerS3method("makeContent", "plate_raster", makeContent.plate_raster, envir = asNamespace("grid"))

## ---- 5f. Layout in mm, scale bar, draw ---------------------------------------
# (columns, rows and key rows were set before the images were read; the panel size follows the
# images' own width / height, binned or not)
ps <- panel_mm(w_px, h_px); pw <- ps$pw; ph <- ps$ph
if (ps$tall) message(if (doc) sprintf(paste0("Tall images: panels shrunk to fit the %g mm page height (DOC_HEIGHT_MM; ",
                                             "drawn at most %g mm tall, printed x %g); panels print %s mm wide."),
                                      tgt$max_height_mm, max_h, zoom, round(pw * zoom, 1))
                     else paste0("Tall images: panels shrunk to fit the 170 mm height limit (", round(pw, 1), " mm wide)."))
# (rounded to 6 decimals first, so that a height of exactly the limit is not rounded up by float noise)
H <- ceiling(round((n_row * ph + fixed_h) * 10, 6)) / 10
x0 <- (W - (n_col * pw + (n_col - 1) * gap)) / 2              # centred grid
pos <- data.frame(j = seq_len(n_pan), r = (seq_len(n_pan) - 1) %/% n_col, c = (seq_len(n_pan) - 1) %% n_col)
n_last <- n_pan - (n_row - 1) * n_col                          # a short last row is centred
pos$xl <- x0 + pos$c * (pw + gap) + ifelse(pos$r == n_row - 1, (n_col - n_last) * (pw + gap) / 2, 0)
pos$ytop <- H - pos$r * (lab_h + ph + gap)
pos$yb <- pos$ytop - lab_h - ph
# labels above the images: letter at the left, channel name centred (or after the letter)
tag_w <- if (n_pan > 1) max(text_width_mm(tag, NATURE$tag_pt, bold = TRUE)) + 0.8 else 0
lab_pt <- NATURE$text_pt
fits_c <- function(pt) all(text_width_mm(pan_lab, pt) / 2 <= pw / 2 - tag_w)
fits_l <- function(pt) all(text_width_mm(pan_lab, pt) <= pw - tag_w)
lab_mode <- if (fits_c(7)) c(7, 0.5) else if (fits_l(7)) c(7, 0) else if (fits_c(6)) c(6, 0.5) else
  if (fits_l(6)) c(6, 0) else NULL
wider_ok <- W < 183 && !doc                                    # a document page has no room for 183 mm (x 1.5)
as_pr <- if (doc) " as printed" else ""                        # sizes in messages: as printed (x zoom)
if (is.null(lab_mode)) halt("D2F-E2001: ", "Channel names too long for panels ", round(pw * zoom, 1), " mm wide", as_pr, ": shorten them in the ",
                            "channel column, ", if (wider_ok) "set WIDTH_MM <- 183 " else "", if (wider_ok) "or ",
                            "use fewer panels per row (N_COL).")
bigger <- paste0(if (n_col > 1) "set N_COL <- 1 (one panel per row)" else "",
                 if (n_col > 1 && wider_ok) " or " else "", if (wider_ok) "set WIDTH_MM <- 183" else "",
                 if (n_col == 1 && !wider_ok) "crop the image to a less elongated field" else "")
# scale bar: a round length, at most a fifth of the image width, at least 2 mm long if possible
img_um <- c(w_px, h_px) * UM_PER_PIXEL
mm_per_px <- pw / w_px; inset <- 1; bar_h <- 0.6
if (ph < bar_h + 0.4)
  halt("D2F-E4003: ", sprintf("The panels are only %.2f mm tall%s, too thin to hold a scale bar inside the image: ", ph * zoom, as_pr),
       bigger, ".")
inset_y <- min(inset, (ph - bar_h) / 2)                        # thin panels: the bar stays inside the image
if (ph < 5) message(sprintf("Warning: the panels are only %.1f mm tall%s, so detail will be hard to see; ", ph * zoom, as_pr),
                    "to make them larger, ", bigger, ".")
cand <- sort(as.vector(outer(c(1, 2, 5), 10^(-3:6))))
if (is.null(SCALE_BAR_UM)) {
  bar_um <- max(c(cand[1], cand[cand <= img_um[1] / 5]))
  if (bar_um / UM_PER_PIXEL * mm_per_px < 2 && any(cand > bar_um & cand <= img_um[1] / 3))
    bar_um <- min(cand[cand > bar_um & cand <= img_um[1] / 3])
} else bar_um <- SCALE_BAR_UM
bar_mm <- bar_um / UM_PER_PIXEL * mm_per_px
if (bar_mm > pw - 2 * inset)
  halt("D2F-E4003: ", sprintf("A %g \u00b5m scale bar does not fit inside the image (%.4g \u00b5m wide): set SCALE_BAR_UM smaller.",
               bar_um, img_um[1]))
if (bar_mm < 1) {
  ok_um <- cand[cand / UM_PER_PIXEL * mm_per_px >= 2 & cand / UM_PER_PIXEL * mm_per_px <= pw - 2 * inset]
  halt("D2F-E1001: ", sprintf("A %g \u00b5m scale bar would be only %.2f mm long%s, too short to see (at least %g mm): ", bar_um,
               bar_mm * zoom, as_pr, zoom),
       if (length(ok_um)) sprintf("set SCALE_BAR_UM <- %g (%.1f mm).", ok_um[1], ok_um[1] / UM_PER_PIXEL * mm_per_px * zoom)
       else paste0("the panels are too small; ", bigger, "."))
}
sb <- pos[n_pan, ]                                             # on the last panel (the merge)
bx <- c(sb$xl + pw - inset - bar_mm, sb$xl + pw - inset); by <- c(sb$yb + inset_y, sb$yb + inset_y + bar_h)
# bar colour: white on a dark area, ink on a light one (mean luminance under and around the bar)
# (in shown pixels, each bin_k image pixels wide, counted from the top-left corner)
mm_s <- mm_per_px * bin_k
cols_px <- max(1, floor((bx[1] - sb$xl) / mm_s - bar_h / mm_s)):min(w_s, ceiling((bx[2] - sb$xl) / mm_s + bar_h / mm_s))
rows_px <- max(1, floor((sb$yb + ph - by[2]) / mm_s - bar_h / mm_s)):min(h_s, ceiling((sb$yb + ph - by[1]) / mm_s + bar_h / mm_s))
lum <- mean(0.2126 * last_q[[1]][cols_px, rows_px] + 0.7152 * last_q[[2]][cols_px, rows_px] +
              0.0722 * last_q[[3]][cols_px, rows_px]) / 255
rm(last_q, q)
bar_col <- if (lum > 0.5) nature_pal[["ink"]] else "white"
fig <- nature_canvas(W, H)
for (j in seq_len(n_pan)) {
  p <- pos[j, ]
  fig <- fig + annotation_custom(plate_raster(pan_nat[[j]], w_s * bin_k / w_px, h_s * bin_k / h_px),
                                 xmin = p$xl, xmax = p$xl + pw, ymin = p$yb, ymax = p$yb + ph)
  y_lab <- p$yb + ph + lab_h / 2
  if (n_pan > 1) fig <- fig + mm_text(p$xl, y_lab, tag[j], pt = NATURE$tag_pt, fontface = "bold", hjust = 0)
  fig <- fig + if (lab_mode[2] == 0.5) mm_text(p$xl + pw / 2, y_lab, pan_lab[j], pt = lab_mode[1])
               else mm_text(p$xl + tag_w, y_lab, pan_lab[j], pt = lab_mode[1], hjust = 0)
}
rm(pan_nat)
fig <- fig + annotate("rect", xmin = bx[1], xmax = bx[2], ymin = by[1], ymax = by[2], fill = bar_col, colour = NA)
if (merge) {
  # key to the merge colours under the merge panel; each swatch is a sample of the image colour
  # table, drawn as a raster like the images it explains
  mp <- pos[n_pan, ]
  for (rr in unique(key_rows)) {
    it <- which(key_rows == rr)
    row_w <- sum(key_items$w[it]) + 2.5 * (length(it) - 1)
    xs <- min(max(mp$xl + pw / 2 - row_w / 2, side), W - side - row_w)
    yk <- mp$yb - (rr - 0.5) * key_row - 0.3
    for (i in it) {
      v <- lut[[colour[i]]]
      fig <- fig +
        annotation_raster(structure(as.integer(round(v[1] * 255) + 256 * round(v[2] * 255) + 65536 * round(v[3] * 255) - 16777216),
                                    dim = c(1L, 1L), class = "nativeRaster", channels = 4L),
                          xmin = xs, xmax = xs + sw, ymin = yk - sw / 2, ymax = yk + sw / 2) +
        annotate("rect", xmin = xs, xmax = xs + sw, ymin = yk - sw / 2, ymax = yk + sw / 2, fill = NA,
                 colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.25)) +
        mm_text(xs + sw + 0.8, yk, ch[i], pt = key_pt, hjust = 0)
      xs <- xs + key_items$w[i] + 2.5
    }
  }
}
# the 300 dpi TIFF and 600 dpi PNG show fewer pixels than the (binned) image has when it is large;
# in document mode the files are written at the printed size (x zoom) and there is no TIFF
dev_px <- function(dpi) floor(pw * zoom / 25.4 * dpi + 1e-6)
down_tiff <- !doc && w_s > dev_px(300); down_png <- w_s > dev_px(600)
img_px <- if (bin_k > 1) "binned" else "image"
if (down_tiff || down_png)
  message(sprintf("The %s are %d pixels wide; a panel is ", if (bin_k > 1) "binned images" else "images", w_s),
          if (down_tiff) sprintf("%d pixels wide in the 300 dpi TIFF", dev_px(300)), if (down_tiff && down_png) " and ",
          if (down_png) sprintf("%d%s in the 600 dpi PNG", dev_px(600), if (down_tiff) "" else " pixels wide"), ": ",
          if (down_tiff && down_png) "those copies show" else "that copy shows",
          " each panel area-averaged (each output pixel is the mean of the ", img_px,
          " pixels it covers). The PDF and SVG keep every ", img_px, " pixel.")
if (n_show * n_pan > 4e7) {                                    # still very large (BIN 1, or a small fixed BIN)
  k_auto <- bin_auto(w_px, h_px); k_next <- bin_k + 1
  while (ceiling(w_px / k_next) * ceiling(h_px / k_next) * n_pan > 4e7) k_next <- k_next + 1
  k_sug <- if (bin_k == 1 && k_auto > 1) k_auto else k_next
  message(sprintf(paste0("Warning: very large images (%d x %d %s, %d panels): the PDF and SVG hold every %s ",
                         "(about %.0f MB before compression) and drawing needs several GB of memory. If that is too much, ",
                         "set BIN <- %s (each %d x %d block of pixels shown as its mean; the legend says so)."),
                  w_s, h_s, if (bin_k > 1) "binned pixels" else "pixels", n_pan, if (bin_k > 1) "binned pixel" else "pixel",
                  n_show * n_pan * 3 / 1e6, if (k_sug == k_auto && bin_k == 1) "\"auto\"" else as.character(k_sug),
                  k_sug, k_sug))
}

## ---- 5g. Check, save, source data, legend ---------------------------------
name <- paste0("fig_microscopy_plate_", MODE)
nature_check(fig, W, H)
message("The check table does not inspect image pixels: merge colours are limited to green, magenta, cyan, yellow, ",
        "blue and grey, and colour pairs that colour-blind readers confuse are refused.")
save_nature(fig, name, W, H)
src_id <- data.frame(panel = tag[seq_len(n_ch)], channel = ch, file = lst$file,
                     plane = ifelse(is.na(plane), "", plane), page = ifelse(is.na(page), "", as.character(page)),
                     merge_colour = if (merge) colour else "", merge_panel = if (merge) tag[n_pan] else "",
                     width_px = w_px, height_px = h_px, bit_depth = depth, um_per_pixel = UM_PER_PIXEL)
disp_lim <- ifelse(fixed, "fixed (DISPLAY_RANGE)", paste0("automatic (SATURATED_PERCENT ", p_sat, ")"))
src <- if (bin_k == 1) {
  data.frame(src_id, value_min = rng$v_min, value_max = rng$v_max, display_limits = disp_lim,
             display_black = rng$lo, display_full = rng$hi,
             pixels_shown_black = rng$n_black, pixels_shown_full = rng$n_full,
             pixels_below_black = rng$n_below, pixels_above_full = rng$n_above,
             pixels_at_type_max = ifelse(is.na(vmax_type), NA, rng$n_type_max), pixels_at_value_max = rng$n_vmax,
             pixels = rng$n_px)
} else {                                     # binned: the images' own pixels first, then the shown (binned) pixels
  # binned means and limits written in full (dec_txt, as text; 17 digits where R reads no decimal back),
  # not rounded to 12 digits, so the limits re-applied to the binned values give the counts written here
  # (both modes hold the same binned values, computed by the same R code)
  full_txt <- function(v) vapply(v, function(x) { s <- dec_txt(x); if (is.na(s)) trimws(formatC(x, digits = 17, format = "g")) else s },
                                 character(1))
  rt <- lapply(rng[c("v_min", "v_max", "lo", "hi")], full_txt)
  data.frame(src_id, value_min = nat$v_min, value_max = nat$v_max,
             pixels_at_type_max = ifelse(is.na(vmax_type), NA, nat$n_type_max), pixels_at_value_max = nat$n_vmax,
             pixels = n_px,
             binning = if (identical(BIN, "auto")) "automatic (BIN auto)" else paste0("fixed (BIN ", bin_k, ")"),
             bin_px = bin_k, shown_width_px = w_s, shown_height_px = h_s, um_per_shown_pixel = bin_k * UM_PER_PIXEL,
             last_block_columns = edge_c, last_block_rows = edge_r,
             shown_value_min = rt$v_min, shown_value_max = rt$v_max, display_limits = disp_lim,
             display_black = rt$lo, display_full = rt$hi,
             shown_pixels_black = rng$n_black, shown_pixels_full = rng$n_full,
             shown_pixels_below_black = rng$n_below, shown_pixels_above_full = rng$n_above, shown_pixels = rng$n_px)
}
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
# lengths at the size of the saved files (in document mode the printed size, x zoom); no TIFF in document mode
bar_src <- data.frame(panel = tag[n_pan], scale_bar_um = bar_um, scale_bar_px = bar_um / UM_PER_PIXEL,
                      scale_bar_mm_at_final_size = bar_mm * zoom, bar_colour = if (bar_col == "white") "white" else "black",
                      um_per_pixel = UM_PER_PIXEL)
bk_txt <- paste0("binned ", bin_k, " x ", bin_k)
tiff_px <- if (doc) NA else dev_px(300)
write_source(if (bin_k == 1) {
  data.frame(bar_src, image_width_um = img_um[1], image_height_um = img_um[2],
             figure_width_mm = W * zoom, figure_height_mm = H * zoom,
             tiff_panel_px = tiff_px, png_panel_px = dev_px(600),
             raster_copies = if (down_png && down_tiff) "TIFF and PNG area-averaged" else if (down_png)
               "PNG area-averaged" else if (down_tiff) "TIFF area-averaged" else "every pixel shown")
} else {
  data.frame(bar_src, bin_px = bin_k, um_per_shown_pixel = bin_k * UM_PER_PIXEL,
             scale_bar_shown_px = bar_um / (bin_k * UM_PER_PIXEL), image_width_um = img_um[1],
             image_height_um = img_um[2], shown_width_px = w_s, shown_height_px = h_s,
             figure_width_mm = W * zoom, figure_height_mm = H * zoom,
             tiff_panel_px = tiff_px, png_panel_px = dev_px(600),
             raster_copies = if (down_png && down_tiff) paste0("PDF and SVG ", bk_txt, "; TIFF and PNG area-averaged from the binned pixels")
               else if (down_png) paste0("PDF and SVG ", bk_txt, "; PNG area-averaged from the binned pixels")
               else if (down_tiff) paste0("PDF, SVG and PNG ", bk_txt, "; TIFF area-averaged from the binned pixels")
               else paste0("every file ", bk_txt))
}, file.path("nature_figures", paste0(name, "_source_data_scale_bar.csv")))
um <- "\u00b5m"
fmt_g <- function(v) trimws(formatC(signif(v, 4), format = "fg", digits = 4, big.mark = ","))
strip_stop <- function(s) sub("[. ]+$", "", s)
and_list <- function(x) if (length(x) <= 1) x else paste0(paste(x[-length(x)], collapse = ", "), " and ", x[length(x)])
title <- if (!is.null(LEGEND_TITLE)) strip_stop(LEGEND_TITLE) else if (merge)
  paste0("Single-channel and merged images (", paste(ch, collapse = ", "), ")") else paste(ch, "image")
grey_txt <- if (SINGLE_CHANNEL_LUT == "grey") "greyscale" else "their merge colours"
tag_span <- if (n_ch == 2) paste0(tag[1], ",", tag[2]) else paste0(tag[1], en, tag[n_ch])
# overlap colours: the sum of two merge colours at half brightness (white where bright, if they cover R, G and B)
mix_name <- c("cyan+green" = "green-cyan", "green+magenta" = "white", "blue+green" = "cyan", "green+grey" = "light green",
              "green+yellow" = "yellow-green", "cyan+magenta" = "light blue", "magenta+yellow" = "salmon",
              "blue+magenta" = "violet", "grey+magenta" = "pink", "cyan+yellow" = "light green", "blue+cyan" = "azure",
              "cyan+grey" = "light cyan", "blue+yellow" = "white", "grey+yellow" = "pale yellow",
              "blue+grey" = "light blue")
mix_txt <- if (merge) {
  pr <- utils::combn(n_ch, 2)
  nm2 <- apply(pr, 2, function(k) mix_name[[paste(sort(colour[k]), collapse = "+")]])
  to_white <- apply(pr, 2, function(k) all(lut[[colour[k[1]]]] + lut[[colour[k[2]]]] >= 1))
  if (n_ch == 2) {
    if (nm2 == "white") "Where both channels are bright the merge is white (grey where both are dim). "
    else paste0("Where the channels overlap the merge is ", nm2, if (to_white) " (white where both are bright)", ". ")
  } else {
    pairs <- paste0(colour[pr[1, ]], " + ", colour[pr[2, ]], c(" appear ", rep(" ", ncol(pr) - 1)),
                    ifelse(nm2 == "white", "grey (white where both are bright)", nm2))
    paste0("Overlaps: ", and_list(pairs),
           if (all(Reduce(`+`, lut[colour]) >= 1)) paste0(", and all ", n_ch, " together white") else "",
           if (all(to_white) && any(nm2 != "white")) "; any overlap of bright signals turns white" else "", ". ")
  }
} else ""
panels_txt <- if (merge) {
  paste0(tag_span, ", single channels shown in ", grey_txt, ": ",
         paste0(tag[seq_len(n_ch)], ", ", ch, collapse = "; "), ". ", tag[n_pan], ", merge: ",
         paste0(ch, " in ", colour, collapse = ", "), " (colours added, clipped at full brightness). ", mix_txt)
} else paste0(ch, ", shown in ", if (SINGLE_CHANNEL_LUT == "grey") "greyscale" else colour, ". ")
bar_txt <- paste0("Scale bar", if (merge) paste0(" (in ", tag[n_pan], ")") else "", ", ", bar_um, " ", um,
                  if (merge) "; all panels show the same field at the same scale" else "",
                  " (pixel size ", fmt_g(UM_PER_PIXEL), " ", um, "; ", w_px, " \u00d7 ", h_px, " pixels, ",
                  fmt_g(img_um[1]), " \u00d7 ", fmt_g(img_um[2]), " ", um,
                  if (bin_k > 1) paste0("; shown binned ", bin_k, " \u00d7 ", bin_k, " as ", w_s, " \u00d7 ", h_s,
                                        " pixels of ", fmt_g(bin_k * UM_PER_PIXEL), " ", um) else "", "). ")
one_depth <- length(unique(depth)) == 1
range_txt <- paste0(if (merge) paste0(ch, " ") else "", fmt_rng(rng$lo, rng$hi, fmt_b),
                    ifelse(is.na(vmax_type), "", paste0(" of 0", en, fmt_v(vmax_type))),
                    if (!one_depth) paste0(", ", depth) else "", collapse = "; ")
range_txt <- paste0(range_txt, if (one_depth) paste0("; ", depth[1], if (merge) " images" else " image") else "")
who <- function(k) if (merge) paste0(" for ", and_list(ch[k])) else ""
b_after <- if (bin_k > 1) " after binning" else ""
auto_txt <- if (p_sat == 0) paste0("each channel's minimum and maximum", b_after) else
  paste0("automatic, leaving at most ", p_sat, "% of the ", px_pl, " beyond each limit")
limits_txt <- if (!any(fixed) && p_sat == 0) {
  paste0("the limits are ", if (merge) "each channel's" else "the image's", " minimum and maximum", b_after,
         ", so the display clips no ", if (bin_k > 1) "binned pixel" else "pixels")
} else {
  shares <- paste0(if (merge) paste0(ch, " ") else "", pct(rng$n_black), "% black and ", pct(rng$n_full), "% full",
                   collapse = "; ")
  # the script knows only that the limits were fixed in advance, not which other plates share them
  fix_txt <- "set in advance, not taken from the image [state which other plates are shown with the same limits]"
  paste0("the limits are ", if (all(fixed)) paste("fixed values", fix_txt) else if (any(fixed))
           paste0("fixed values", who(which(fixed)), " ", fix_txt, ", and ", auto_txt, who(which(!fixed)))
         else auto_txt,
         "; ", px_pl, " at or beyond a limit are shown black or at full brightness (", shares, ")",
         if (any(over)) paste0(", more than ", p_sat, "%", if (merge) paste0(" for ", and_list(ch[over]), ",") else "",
                               " where many pixels share the limit value") else "")
}
sat_txt <- if (any(sat_type | sat_plat)) paste0(and_list(vapply(which(sat_type | sat_plat), function(i)
  paste0(pct_n(if (sat_type[i]) nat$n_type_max[i] else nat$n_vmax[i]), "% of ", ch[i],
         if (bin_k > 1) " image pixels (before binning) are at " else " pixels are at ",
         fmt_v(nat$v_max[i]), if (sat_type[i]) ", the largest value the file can hold," else
           ", a maximum shared by many pixels (possibly a detector limit),"), character(1))),
  " so they may be saturated. ") else ""
raster_txt <- if (down_png && !down_tiff) {           # document mode: PDF, SVG and the 600-dpi PNG only
  paste0("; the PDF and SVG files contain every ", img_px, " pixel, and the 600-dpi PNG copy shows each panel ",
         "area-averaged", if (bin_k > 1) " from the binned pixels", " onto its pixel grid")
} else if (bin_k > 1) {
  if (down_png) paste0("; the PDF and SVG files contain every binned pixel, and the 300-dpi TIFF and 600-dpi PNG copies ",
                       "show each panel area-averaged from the binned pixels onto their pixel grids")
  else if (down_tiff) paste0("; the PDF, SVG and 600-dpi PNG files show every binned pixel, and the 300-dpi TIFF copy ",
                             "shows each panel area-averaged from the binned pixels onto its pixel grid")
  else "; every file shows every binned pixel"
} else if (down_png) paste0("; the PDF and SVG files contain every image pixel, and the 300-dpi TIFF and 600-dpi ",
                                   "PNG copies show each panel area-averaged onto their pixel grids") else if (down_tiff) paste0("; the PDF, SVG and 600-dpi PNG files show every image pixel, and the 300-dpi TIFF copy ",
                             "shows each panel area-averaged onto its pixel grid") else ""
bin_txt <- if (bin_k > 1) paste0(
  "Binning: every shown pixel is the mean of a block of ", bin_k, " \u00d7 ", bin_k, " image pixels (an area average over ",
  fmt_g(bin_k * UM_PER_PIXEL), " \u00d7 ", fmt_g(bin_k * UM_PER_PIXEL), " ", um, ")",
  if (edge_c < bin_k || edge_r < bin_k) paste0("; ", edge_txt("image columns", "image rows")) else "",
  "; structures smaller than a block are averaged with their surroundings, so their shown brightness is reduced ",
  "and depends on where they fall on the block grid (their summed signal is kept). ") else ""
disp_txt <- paste0(bin_txt, "Display: linear contrast only", if (bin_k > 1) ", applied to the binned pixels" else "", ". ",
                   if (merge) paste0("For each channel, values from the lower to the upper limit were mapped ",
                                     "linearly onto black to full brightness, over the whole image and identically ",
                                     "in every panel showing that channel (")
                   else "Values from the lower to the upper limit were mapped linearly onto black to full brightness over the whole image (",
                   range_txt, "); ", limits_txt, ". ", sat_txt,
                   if (bin_k > 1) "Apart from the binning, this script applied no processing (no gamma change, other filtering, "
                   else "This script applied no other processing (no gamma change, filtering, ",
                   "background subtraction, deconvolution or cropping)", raster_txt, ". ")
prior_txt <- if (!is.null(PRIOR_PROCESSING)) paste0(strip_stop(PRIOR_PROCESSING), ". ") else
  paste0("[State any processing before export, e.g. maximum-intensity projection of n z-slices, deconvolution, ",
         "background subtraction, or none.] ")
rep_txt <- if (!is.null(REPRESENTATIVE_OF)) paste0(strip_stop(REPRESENTATIVE_OF), ". ") else
  "[State how many times the experiment was repeated independently with similar results.] "
legend_txt <- paste0("Fig. | ", title, ". ", panels_txt, bar_txt, disp_txt, prior_txt, rep_txt,
                     "Images: ", paste(unique(basename(lst$file)), collapse = ", "), ".")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (is.null(PRIOR_PROCESSING))
  message("Nature asks that all image processing be described: set PRIOR_PROCESSING (what was done before export, or none).")
if (is.null(REPRESENTATIVE_OF))
  message("Nature asks how often each experiment was repeated with similar results: set REPRESENTATIVE_OF.")
if (any(fixed))
  message("The legend says the DISPLAY_RANGE limits were fixed in advance: fill in its bracket with the plates ",
          "shown with the same limits.")
message("Source data for an image figure are the original image files: keep them with the submission.")
if (interactive()) print(fig)
