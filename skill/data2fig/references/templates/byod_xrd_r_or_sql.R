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

## =========================================================================
##  5. The figure: your powder XRD pattern (line; no tick values, a scale bar
##     gives the intensity) above the reference reflections (sticks, hkl
##     labels moved apart so they never collide, at most 3 mm from their
##     stick), on one shared 2theta axis.  (WIDTH_MM x HEIGHT_MM, default 89 x 70 mm)
##     Message: where the measured reflections sit against the reference
##     positions (the figure claims no phase match; you judge it).
##     No demo: without your files the script stops here, before drawing.
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("ggtext", "patchwork"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)

## ---- 5a. What is needed (stops before anything is read or drawn) -----------
is_set <- function(v) !is.null(v) && length(v) > 0 && !all(is.na(v)) && !identical(v, "")
crystal <- c(LATTICE_A = is_set(LATTICE_A), STRUCTURE = is_set(STRUCTURE), WAVELENGTH = is_set(WAVELENGTH))
what <- c(
  DATA_FILE  = paste("your measured pattern, in quotes (e.g. \"scan.xy\"): a .xy, .txt or .dat file with",
                     "2theta (degrees) and intensity on each line, or a .csv file with a header row (2theta and",
                     "intensity columns, named in TTH_COL and INT_COL; default the first two columns)"),
  REF_FILE   = paste("a peak list (.csv or a text table) with a header row and one row per reflection: position",
                     "(column REF_POS_COL, default two_theta, in degrees; or d in angstrom with REF_POS_KIND = \"d\"),",
                     "relative intensity (REF_INT_COL, default intensity) and Miller indices (REF_HKL_COL,",
                     "default hkl, e.g. 111; or three columns, c(\"h\", \"k\", \"l\"))"),
  LATTICE_A  = "the cubic lattice constant a in angstrom, e.g. 5.431",
  STRUCTURE  = "\"simple\", \"bcc\", \"fcc\" or \"diamond\"",
  WAVELENGTH = "the X-ray wavelength in angstrom, e.g. 1.5406 for Cu K-alpha1")
item <- function(k) sprintf("  %-11s %s", k, what[[k]])
need <- character()
if (!is_set(DATA_FILE)) need <- c(need, item("DATA_FILE"))
if (!is_set(REF_FILE)) {
  if (!any(crystal))
    need <- c(need, "  and a reference, EITHER", item("REF_FILE"), "  OR all three of",
              item("LATTICE_A"), item("STRUCTURE"), item("WAVELENGTH"))
  else if (!all(crystal))
    need <- c(need, "  and, to compute the reference reflections (LATTICE_A, STRUCTURE and WAVELENGTH go together),",
              vapply(names(crystal)[!crystal], item, ""))
}
if (length(need))
  stop("D2F-E1001: ", "Input missing: this script draws YOUR powder XRD pattern and contains no demo data, ",
       "so nothing was drawn.\nSet these at the top of the script, then press Source again:\n",
       paste(need, collapse = "\n"), call. = FALSE)
use_list <- is_set(REF_FILE)
if (use_list && (crystal[["LATTICE_A"]] || crystal[["STRUCTURE"]]))
  stop("D2F-E1001: ", "Set EITHER REF_FILE (a peak list) OR LATTICE_A and STRUCTURE (a computed cubic reference), not both.",
       call. = FALSE)
for (k in c("DATA_FILE", "REF_FILE")) {
  f <- base::get(k)
  if (!is_set(f)) next
  if (!(is.character(f) && length(f) == 1))
    stop("D2F-E1001: ", k, " must be one file name in quotes, e.g. \"scan.xy\" or \"C:/Users/me/data/scan.xy\".", call. = FALSE)
  if (!file.exists(f) || dir.exists(f))
    stop("D2F-E1001: ", k, " not found: ", f, " (the working directory is ", getwd(), "). Write the full path in quotes with ",
         "forward slashes, e.g. \"C:/Users/me/data/scan.xy\", or put the file in the working directory ",
         "(RStudio: Session > Set Working Directory > Choose Directory).", call. = FALSE)
}
for (k in c("SAMPLE_NAME", "REF_LABEL", "REF_SOURCE", "INTENSITY_UNIT", "PROCESSING"))
  if (!is.null(base::get(k)) && !(is.character(base::get(k)) && length(base::get(k)) == 1))
    stop("D2F-E1001: ", k, " must be NULL or one piece of text in quotes.", call. = FALSE)
if (crystal[["WAVELENGTH"]] && !(is.numeric(WAVELENGTH) && length(WAVELENGTH) == 1 &&
                                 WAVELENGTH > 0.1 && WAVELENGTH < 5))
  stop("D2F-E1001: ", "WAVELENGTH must be one number in angstrom between 0.1 and 5, e.g. 1.5406 for Cu K-alpha1.", call. = FALSE)
if (use_list) {
  REF_POS_KIND <- tolower(REF_POS_KIND)
  if (!identical(REF_POS_KIND, "2theta") && !identical(REF_POS_KIND, "d"))
    stop("D2F-E1001: ", "REF_POS_KIND must be \"2theta\" (degrees) or \"d\" (d-spacing in angstrom).", call. = FALSE)
  if (REF_POS_KIND == "d" && !crystal[["WAVELENGTH"]])
    stop("D2F-E1001: ", "REF_POS_KIND = \"d\" needs WAVELENGTH (angstrom) to turn the d-spacings into 2theta.", call. = FALSE)
  if (!(is.null(REF_HKL_COL) || (is.character(REF_HKL_COL) && length(REF_HKL_COL) %in% c(1, 3))))
    stop("D2F-E1001: ", "REF_HKL_COL must be NULL (no labels), one column name (e.g. \"hkl\") or three (c(\"h\", \"k\", \"l\")).",
         call. = FALSE)
  if (REF_POS_KIND == "2theta" && !crystal[["WAVELENGTH"]])
    message("WAVELENGTH is not set: the legend asks you to state it. The 2theta positions in REF_FILE must be ",
            "for the wavelength you measured with.")
} else {
  if (!(is.numeric(LATTICE_A) && length(LATTICE_A) == 1 && LATTICE_A > 0))
    stop("D2F-E1001: ", "LATTICE_A must be one positive number in angstrom, e.g. 5.431.", call. = FALSE)
  keys <- c(simple = "simple", sc = "simple", primitive = "simple", simplecubic = "simple", bcc = "bcc",
            bodycentredcubic = "bcc", bodycenteredcubic = "bcc", fcc = "fcc", facecentredcubic = "fcc",
            facecenteredcubic = "fcc", diamond = "diamond", diamondcubic = "diamond")
  STRUCT <- unname(keys[tolower(gsub("[^A-Za-z]", "", as.character(STRUCTURE)[1]))])
  if (is.na(STRUCT))
    stop("D2F-E1001: ", "STRUCTURE must be \"simple\", \"bcc\", \"fcc\" or \"diamond\"; found \"", STRUCTURE, "\".", call. = FALSE)
}
if (!is.null(TTH_RANGE) && !(is.numeric(TTH_RANGE) && length(TTH_RANGE) == 2 && TTH_RANGE[1] < TTH_RANGE[2]))
  stop("D2F-E1001: ", "TTH_RANGE must be NULL or c(from, to) in degrees, with from < to.", call. = FALSE)
message("Reading the measured pattern from ", normalizePath(DATA_FILE))
if (use_list) message("Reading the reference peak list from ", normalizePath(REF_FILE))

## ---- 5b. Read the files ----------------------------------------------------
# Both modes read the text by one rule: the bytes become lines (a UTF-8 or UTF-16
# byte-order mark is honoured; text that is not UTF-8 is read as Windows-1252), and
# each line is split into text fields. A .csv pattern and a peak list are tables: the
# header row is the line just above the first rows that hold numbers (lines above it
# are skipped and counted); the separator is ; or a tab if the data rows hold one,
# else a comma (else spaces). Any other pattern file is read line by line, taking the
# first two fields of each line. A number is digits with an optional decimal point
# and exponent (num_rx); a comma inside a number (decimal comma, thousands separator)
# and a counts-only file stop the script. Only turning fields into numbers, counting
# what is missing and enumerating cubic reflections differ by MODE.
num_rx <- "^[+-]?([0-9]+[.]?[0-9]*|[.][0-9]+)([eE][+-]?[0-9]+)?$"
comma_rx <- "^[+-]?[0-9][0-9.]*,[0-9][0-9.,]*$"           # 10,02 or 9,860: a comma inside a number
x_trim <- function(s) gsub("^\\s+|\\s+$", "", s, perl = TRUE)
x_miss <- function(s) is.na(s) | x_trim(s) == ""
x_num <- function(s) {
  s <- x_trim(s); ok <- !is.na(s) & grepl(num_rx, s)
  v <- rep(NA_real_, length(s)); v[ok] <- as.numeric(s[ok]); v
}
show_line <- function(s) {
  s <- gsub("\t", "  ", s, fixed = TRUE)
  sprintf("'%s'", if (nchar(s) > 70) paste0(substr(s, 1, 67), "...") else s)
}
sep_name <- c("," = "commas", ";" = "semicolons", "\t" = "tabs", " " = "spaces")
comma_stop <- function(k, i, s)
  stop("D2F-E1001: ", k, " has numbers with a comma in them (line ", i, ": ", show_line(s), "): a decimal comma or a ",
       "thousands separator. Save the file with a decimal point and no thousands separators: replace a ",
       "decimal comma by a point (10,02 -> 10.02) and delete a thousands separator (9,860 -> 9860).", call. = FALSE)
file_lines <- function(f, k) {                         # non-blank lines with their line numbers
  b <- readBin(f, "raw", file.info(f)$size)
  utf16 <- if (length(b) >= 2 && b[1] == as.raw(0xff) && b[2] == as.raw(0xfe)) "UTF-16LE" else
    if (length(b) >= 2 && b[1] == as.raw(0xfe) && b[2] == as.raw(0xff)) "UTF-16BE" else
    if (length(b) >= 2 && any(b == as.raw(0))) (if (b[2] == as.raw(0)) "UTF-16LE" else "UTF-16BE") else ""
  if (nzchar(utf16)) {
    txt <- iconv(list(b), utf16, "UTF-8")
    if (is.na(txt)) stop("D2F-E1001: ", k, " holds bytes that are not text: save it as plain text (UTF-8).", call. = FALSE)
    message(k, " is saved as Unicode (", utf16, "): read as such.")
  } else {
    if (length(b) >= 3 && all(b[1:3] == as.raw(c(0xef, 0xbb, 0xbf)))) b <- b[-(1:3)]
    txt <- rawToChar(b)
    if (!validUTF8(txt)) {
      txt2 <- iconv(txt, "CP1252", "UTF-8")
      txt <- if (is.na(txt2)) iconv(txt, "latin1", "UTF-8") else txt2
      message(k, " is not UTF-8 text: read as Windows-1252 (Latin-1), e.g. for a degree sign.")
    }
  }
  Encoding(txt) <- "UTF-8"
  ln <- strsplit(sub("^\ufeff", "", txt), "\r\n|\r|\n", perl = TRUE)[[1]]
  keep <- !is.na(ln) & x_trim(ln) != ""
  data.frame(i = which(keep), line = ln[keep], stringsAsFactors = FALSE)
}
table_sep <- function(s) {                             # ; or tab if the data rows hold one, else , else spaces
  d <- s[grepl("^\\s*\"?[-+.0-9]", s)]
  if (!length(d)) d <- s
  if (any(grepl(";", d, fixed = TRUE))) ";" else if (any(grepl("\t", d, fixed = TRUE))) "\t" else
    if (any(grepl(",", d, fixed = TRUE))) "," else " "
}
split_fields <- function(s, sep) {                     # quotes "..." may hold the separator
  if (sep == " ") return(strsplit(x_trim(s), "\\s+", perl = TRUE))
  rx <- sprintf("(^|%s)(\"([^\"]|\"\")*\"|[^%s]*)", sep, sep)
  lapply(regmatches(s, gregexpr(rx, s, perl = TRUE)), function(m) {
    m <- x_trim(sub(paste0("^", sep), "", m))
    q <- grepl("^\".*\"$", m)
    m[q] <- gsub("\"\"", "\"", substr(m[q], 2, nchar(m[q]) - 1), fixed = TRUE)
    x_trim(m)
  })
}
read_table <- function(L, k) {                         # header row, data rows, lines above the header
  sep <- table_sep(L$line)
  fl <- split_fields(L$line, sep)
  isn <- lapply(fl, function(v) grepl(num_rx, v))
  n_num <- vapply(isn, sum, 0L)
  first <- NA
  for (j in which(n_num >= 2)) if (all(n_num[j:min(length(fl), j + 2)] >= 2)) { first <- j; break }
  if (is.na(first)) {
    isc <- lapply(fl, function(v) grepl(comma_rx, v))
    cm <- which(vapply(seq_along(fl), function(j) any(isc[[j]]) && sum(isn[[j]] | isc[[j]]) >= 2, NA))
    if (length(cm)) comma_stop(k, L$i[cm[1]], L$line[cm[1]])
    stop("D2F-E2003: ", k, " has no rows that hold two numbers separated by ", sep_name[[sep]], ". Numbers need a decimal ",
         "point and no thousands separators.", call. = FALSE)
  }
  hdr <- NULL; top <- first - 1
  if (first > 1 && length(fl[[first - 1]]) >= 2) { hdr <- fl[[first - 1]]; top <- first - 2 }
  if (!is.null(hdr) && sep == " ")                     # "d (A)": a unit in brackets belongs to the name before
    hdr <- Reduce(function(a, t) if (length(a) && grepl("^[(\\[]", t)) c(a[-length(a)], paste(a[length(a)], t))
                  else c(a, t), hdr, character())
  rows <- first:length(fl)
  width <- if (is.null(hdr)) length(fl[[first]]) else length(hdr)
  ex <- rows[vapply(fl[rows], function(v) length(v) > width && any(nzchar(v[-seq_len(width)])), NA)]
  if (length(ex))
    stop("D2F-E2003: ", k, " line ", L$i[ex[1]], " holds more values than ", if (is.null(hdr)) "the first data row" else
         "the header row has names", " (", show_line(L$line[ex[1]]), "): a comma inside a number (thousands ",
         "separator or decimal comma)? Use a decimal point and no thousands separators.", call. = FALSE)
  list(sep = sep, hdr = hdr, i = L$i[rows], lines = L$line[rows], fields = fl[rows], n_top = top,
       top_lines = L$line[seq_len(top)], hdr_i = if (is.null(hdr)) NA else L$i[first - 1], first_line = L$line[first])
}
field <- function(tb, j) vapply(tb$fields, function(v)    # column j as text; "" and NA are missing
  if (length(v) >= j && !(v[j] %in% c("", "NA"))) v[j] else NA_character_, "")
num_field <- function(tb, j, k) {
  v <- field(tb, j); bad <- which(grepl(comma_rx, v))
  if (length(bad)) comma_stop(k, tb$i[bad[1]], tb$lines[bad[1]])
  v
}

# measured pattern -> meas_txt: line number i, 2theta text a, intensity text b
ml <- file_lines(DATA_FILE, "DATA_FILE")
meas_csv <- tolower(tools::file_ext(DATA_FILE)) == "csv"
if (meas_csv && table_sep(ml$line) == " ") {
  meas_csv <- FALSE
  message("DATA_FILE (.csv) has spaces, not commas, semicolons or tabs, between its values: read line by line.")
}
if (meas_csv) {
  tb <- read_table(ml, "DATA_FILE")
  if (is.null(tb$hdr)) {
    if (!is.null(TTH_COL) || !is.null(INT_COL))
      stop("D2F-E2003: ", "DATA_FILE has no header row (its first line is data: ", show_line(tb$first_line), "), so TTH_COL ",
           "and INT_COL cannot be found by name: set both to NULL (2theta and intensity are then the first two ",
           "columns) or add a header row.", call. = FALSE)
    message("DATA_FILE has no header row: its first two columns are read as 2theta and intensity.")
    cc <- c(1L, 2L); cc_names <- c("column 1", "column 2")
  } else {
    want <- x_trim(c(if (is.null(TTH_COL)) tb$hdr[1] else TTH_COL, if (is.null(INT_COL)) tb$hdr[2] else INT_COL))
    miss <- setdiff(want, tb$hdr)
    if (length(miss))
      stop("D2F-E2003: ", "DATA_FILE (.csv) needs a 2theta column and an intensity column. Not found: ",
           paste(miss, collapse = ", "), ". Its header row (line ", tb$hdr_i, ", columns separated by ",
           sep_name[[tb$sep]], ") has: ", paste(tb$hdr, collapse = ", "),
           ". Set TTH_COL and INT_COL at the top of the script to two of these names.", call. = FALSE)
    cc <- match(want, tb$hdr); cc_names <- want
  }
  if (tb$n_top > 0)
    message(sprintf("%d line%s above the column header of DATA_FILE skipped (instrument settings or comments), e.g. %s",
                    tb$n_top, if (tb$n_top == 1) "" else "s", show_line(tb$top_lines[1])))
  meas_txt <- data.frame(i = tb$i, a = num_field(tb, cc[1], "DATA_FILE"), b = num_field(tb, cc[2], "DATA_FILE"),
                         stringsAsFactors = FALSE)
} else {
  s <- x_trim(ml$line)
  f1 <- strsplit(s, "[\\s;]+", perl = TRUE)            # fields when a comma is not a separator
  cm <- which(grepl("^[+-]?[0-9.]", s) &
                vapply(f1, function(v) length(v) >= 2 && any(grepl("[0-9],[0-9]", v[1:2])), NA))
  if (length(cm)) comma_stop("DATA_FILE", ml$i[cm[1]], ml$line[cm[1]])
  fl <- strsplit(s, "[\\s,;]+", perl = TRUE)
  n_lead <- vapply(fl, function(v) {                   # how many numbers the line starts with
    ok <- grepl(num_rx, v); if (!length(v) || !ok[1]) 0L else if (all(ok)) length(v) else which(!ok)[1] - 1L
  }, 0L)
  dl <- which(n_lead >= 2)
  if (length(dl)) {
    tab <- table(n_lead[dl]); n_val <- as.integer(names(tab)[which.max(tab)])
    if (n_val >= 4) {
      j <- dl[n_lead[dl] == n_val][1]
      stop("D2F-E1001: ", "DATA_FILE looks like a counts-only file: its lines hold ", n_val, " numbers each (line ", ml$i[j],
           ": ", show_line(ml$line[j]), "), as in a Rigaku .asc or GSAS/DBWS .dat file, which lists counts ",
           "only and gives 2theta in its header. Export 2theta and intensity as two columns (e.g. a .xy file) ",
           "and set DATA_FILE to that file.", call. = FALSE)
    }
    if (length(tab) > 1) {
      j <- dl[n_lead[dl] != n_val][1]
      stop("D2F-E2001: ", "Lines of DATA_FILE hold different numbers of values (",
           paste(sprintf("%d line%s with %s", tab, ifelse(tab == 1, "", "s"), names(tab)), collapse = ", "),
           "), e.g. line ", ml$i[j], ": ", show_line(ml$line[j]), ". A comma inside a number (thousands ",
           "separator or decimal comma), or an extra column on some lines? Each data line must hold 2theta and ",
           "intensity (and at most one more number, e.g. an e.s.d.), the same on every line.", call. = FALSE)
    }
    if (n_val == 3)
      message("Each data line of DATA_FILE holds 3 numbers: the first two (2theta, intensity) are drawn; the ",
              "third (e.g. an e.s.d.) is not used.")
  }
  meas_txt <- data.frame(i = ml$i, a = vapply(fl, function(v) if (length(v)) v[1] else NA_character_, ""),
                         b = vapply(fl, function(v) if (length(v) >= 2) v[2] else NA_character_, ""),
                         stringsAsFactors = FALSE)
}

# peak list -> ref_txt: line number i, position text a, intensity text b, Miller indices text c
if (use_list) {
  rt <- read_table(file_lines(REF_FILE, "REF_FILE"), "REF_FILE")
  if (is.null(rt$hdr))
    stop("D2F-E2003: ", "REF_FILE needs a header row naming its columns (its first line is data: ", show_line(rt$first_line),
         ").", call. = FALSE)
  want <- c(REF_POS_COL, REF_INT_COL, REF_HKL_COL); miss <- setdiff(want, rt$hdr)
  if (length(miss)) {
    hk <- rt$hdr[tolower(rt$hdr) %in% c("h", "k", "l")]
    stop("D2F-E1001: ", "REF_FILE needs the columns ", paste(want, collapse = ", "), "; not found: ", paste(miss, collapse = ", "),
         ". The file has: ", paste(rt$hdr, collapse = ", "), " (separated by ", sep_name[[rt$sep]],
         "). Set REF_POS_COL, REF_INT_COL and REF_HKL_COL at the top of the script",
         if (length(hk) == 3 && any(miss %in% REF_HKL_COL))
           paste0("; the Miller indices are in three columns: REF_HKL_COL <- c(\"", paste(hk, collapse = "\", \""),
                  "\")") else "", ".", call. = FALSE)
  }
  hkl_txt <- if (is.null(REF_HKL_COL)) rep(NA_character_, length(rt$i)) else {
    h3 <- lapply(match(REF_HKL_COL, rt$hdr), function(j) field(rt, j))
    none <- Reduce(`&`, lapply(h3, is.na))
    ifelse(none, NA_character_, do.call(paste, lapply(h3, function(v) ifelse(is.na(v), "?", v))))
  }
  ref_txt <- data.frame(i = rt$i, a = num_field(rt, match(REF_POS_COL, rt$hdr), "REF_FILE"),
                        b = num_field(rt, match(REF_INT_COL, rt$hdr), "REF_FILE"), c = hkl_txt, stringsAsFactors = FALSE)
}
if (!use_list) {                                       # largest index that can diffract: d = a / sqrt(N) >= lambda / 2
  n_max <- floor((2 * LATTICE_A / WAVELENGTH)^2 + 1e-9); h_max <- floor(sqrt(n_max))
}

# The part that differs by MODE: text fields -> numbers, counts of what is missing.
# n_head / n_tail: lines that are not two numbers above the first / below the last data line.
if (MODE == "sql") {
  for (p in c("DBI", "duckdb"))
    if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  run <- function(sql) invisible(DBI::dbExecute(con, sql))
  sql_get <- function(sql) DBI::dbGetQuery(con, sql)
  run("CREATE MACRO x_trim(s) AS regexp_replace(s, '^\\s+|\\s+$', '', 'g')")
  run("CREATE MACRO x_miss(s) AS (s IS NULL OR x_trim(s) = '')")
  run(sprintf("CREATE MACRO x_num(s) AS CASE WHEN regexp_full_match(x_trim(s), '%s') THEN CAST(x_trim(s) AS DOUBLE) END",
              num_rx))
  count_sql <- function(tab) sql_get(sprintf("
    WITH v AS (SELECT *, x_num(a) IS NOT NULL AND x_num(b) IS NOT NULL AS ok FROM %s),
         e AS (SELECT MIN(i) FILTER (WHERE ok) AS i0, MAX(i) FILTER (WHERE ok) AS i1 FROM v)
    SELECT COUNT(*) AS n_in,
           COUNT(*) FILTER (WHERE x_miss(a)) AS na_a, COUNT(*) FILTER (WHERE NOT x_miss(a) AND x_num(a) IS NULL) AS bad_a,
           COUNT(*) FILTER (WHERE x_miss(b)) AS na_b, COUNT(*) FILTER (WHERE NOT x_miss(b) AND x_num(b) IS NULL) AS bad_b,
           COUNT(*) FILTER (WHERE NOT ok) AS n_out,
           COUNT(*) FILTER (WHERE NOT ok AND (e.i0 IS NULL OR v.i < e.i0)) AS n_head,
           COUNT(*) FILTER (WHERE NOT ok AND v.i > e.i1) AS n_tail
    FROM v, e", tab))
  duckdb::duckdb_register(con, "meas_txt", meas_txt)
  mc <- count_sql("meas_txt")
  pts <- sql_get("SELECT i, x_num(a) AS two_theta, x_num(b) AS intensity FROM meas_txt
                  WHERE x_num(a) IS NOT NULL AND x_num(b) IS NOT NULL ORDER BY i")
  if (use_list) {
    duckdb::duckdb_register(con, "ref_txt", ref_txt)
    rc <- count_sql("ref_txt")
    ref <- sql_get("SELECT i, x_num(a) AS pos, x_num(b) AS rel, x_trim(c) AS hkl FROM ref_txt
                    WHERE x_num(a) IS NOT NULL AND x_num(b) IS NOT NULL ORDER BY i")
  } else {                                             # cubic crystal: allowed hkl, one row per d-spacing
    rule <- c(simple = "TRUE", bcc = "(h + k + l) % 2 = 0",
              fcc = "(h % 2 = k % 2 AND k % 2 = l % 2)",
              diamond = "((h % 2 = 1 AND k % 2 = 1 AND l % 2 = 1) OR (h % 2 = 0 AND k % 2 = 0 AND l % 2 = 0 AND (h + k + l) % 4 = 0))")
    ref <- sql_get(sprintf("
      WITH idx AS (
        SELECT h, k, l, h * h + k * k + l * l AS n FROM range(0, %d) a(h), range(0, %d) b(k), range(0, %d) c(l)
        WHERE h >= k AND k >= l AND h + k + l > 0 AND h * h + k * k + l * l <= %d AND %s),
      fam AS (
        SELECT *, CASE WHEN h < 10 THEN concat(h, k, l) ELSE concat_ws(' ', h, k, l) END AS lab,
               CASE WHEN k = 0 AND l = 0 THEN 6 WHEN l = 0 AND h = k THEN 12 WHEN l = 0 THEN 24
                    WHEN h = k AND k = l THEN 8 WHEN h = k OR k = l THEN 24 ELSE 48 END AS mult
        FROM idx)
      SELECT CAST(n AS INTEGER) AS n, string_agg(lab, '/' ORDER BY h DESC, k DESC) AS hkl,
             CAST(COUNT(*) AS INTEGER) AS n_forms, CAST(SUM(mult) AS INTEGER) AS multiplicity
      FROM fam GROUP BY n", h_max + 1, h_max + 1, h_max + 1, n_max, rule[[STRUCT]]))
  }
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  count_r <- function(d) {
    ok <- !is.na(x_num(d$a)) & !is.na(x_num(d$b))
    i0 <- if (any(ok)) min(d$i[ok]) else Inf; i1 <- if (any(ok)) max(d$i[ok]) else Inf
    data.frame(n_in = nrow(d), na_a = sum(x_miss(d$a)), bad_a = sum(!x_miss(d$a) & is.na(x_num(d$a))),
               na_b = sum(x_miss(d$b)), bad_b = sum(!x_miss(d$b) & is.na(x_num(d$b))), n_out = sum(!ok),
               n_head = sum(!ok & d$i < i0), n_tail = sum(!ok & d$i > i1))
  }
  mc <- count_r(meas_txt)
  ok <- !is.na(x_num(meas_txt$a)) & !is.na(x_num(meas_txt$b))
  pts <- data.frame(i = meas_txt$i[ok], two_theta = x_num(meas_txt$a)[ok], intensity = x_num(meas_txt$b)[ok])
  if (use_list) {
    rc <- count_r(ref_txt)
    ok <- !is.na(x_num(ref_txt$a)) & !is.na(x_num(ref_txt$b))
    ref <- data.frame(i = ref_txt$i[ok], pos = x_num(ref_txt$a)[ok], rel = x_num(ref_txt$b)[ok],
                      hkl = x_trim(ref_txt$c)[ok], stringsAsFactors = FALSE)
  } else {
    g <- expand.grid(h = 0:h_max, k = 0:h_max, l = 0:h_max)
    g$n <- g$h^2 + g$k^2 + g$l^2
    g <- g[g$h >= g$k & g$k >= g$l & g$h + g$k + g$l > 0 & g$n <= n_max, ]
    odd <- function(v) v %% 2 == 1
    allowed <- switch(STRUCT, simple = rep(TRUE, nrow(g)), bcc = (g$h + g$k + g$l) %% 2 == 0,
      fcc = odd(g$h) == odd(g$k) & odd(g$k) == odd(g$l),
      diamond = (odd(g$h) & odd(g$k) & odd(g$l)) |
        (!odd(g$h) & !odd(g$k) & !odd(g$l) & (g$h + g$k + g$l) %% 4 == 0))
    g <- g[allowed, ]
    g$lab <- ifelse(g$h < 10, paste0(g$h, g$k, g$l), paste(g$h, g$k, g$l))
    g$mult <- with(g, ifelse(k == 0 & l == 0, 6, ifelse(l == 0 & h == k, 12, ifelse(l == 0, 24,
                   ifelse(h == k & k == l, 8, ifelse(h == k | k == l, 24, 48))))))
    g <- g[order(g$n, -g$h, -g$k, method = "radix"), ]
    ref <- do.call(rbind, lapply(split(g, g$n), function(d)
      data.frame(n = as.integer(d$n[1]), hkl = paste(d$lab, collapse = "/"), n_forms = nrow(d),
                 multiplicity = as.integer(sum(d$mult)))))
  }
}

## ---- 5c. Check the data and place the reflections (identical in both modes) --
nn <- function(n, one, many = paste0(one, "s")) paste(n, if (n == 1) one else many)
was <- function(n) if (n == 1) "was" else "were"
num <- function(v, d = 4) sub("\\.?0+$", "", formatC(v, format = "f", digits = d))
n_mid <- mc$n_out - mc$n_head - mc$n_tail             # lines among the data that are not two numbers
if (meas_csv) {
  message(sprintf(paste0("[%s mode] pattern rows read: %d; 2theta missing in %d, not a number in %d; intensity ",
                         "missing in %d, not a number in %d; %d rows excluded (some may fail both); %d points used"),
                  toupper(MODE), mc$n_in, mc$na_a, mc$bad_a, mc$na_b, mc$bad_b, mc$n_out, nrow(pts)))
} else {
  message(sprintf("[%s mode] pattern lines read (non-blank): %d; %d points used; not two numbers, so skipped: %s above the data, %s among the data, %s below it",
                  toupper(MODE), mc$n_in, nrow(pts), nn(mc$n_head, "header line"), nn(n_mid, "line"), nn(mc$n_tail, "line")))
  if (mc$n_head > 0) {
    hl <- ml$line[ml$i < (if (nrow(pts)) min(pts$i) else Inf)]
    message("Header lines skipped (first ", min(3, length(hl)), " of ", length(hl), "): ",
            paste(vapply(head(hl, 3), show_line, ""), collapse = " | "))
  }
}
if (nrow(pts) < 10)
  stop("D2F-E3001: ", "Fewer than 10 usable points in DATA_FILE (", nrow(pts), "). ", if (meas_csv)
    "Check TTH_COL and INT_COL, and that the columns hold plain numbers with a decimal point."
    else "Each data line must hold 2theta and intensity as plain numbers with a decimal point.", call. = FALSE)
# a column header naming q, d or chi: the pattern is not against 2theta
x_head <- if (meas_csv) cc_names[1] else {
  hl <- ml$line[ml$i < min(pts$i)]; if (length(hl)) hl[length(hl)] else "" }
x_tok <- strsplit(x_trim(sub("^[#'!%;*[:space:]]+", "", x_head)), "[[:space:],;]+")[[1]]
x_word <- if (length(x_tok)) x_tok[1] else ""
looks_hdr <- meas_csv || (length(x_tok) %in% 2:4 && !any(grepl(num_rx, x_tok)) && !grepl("[=:]", x_head))
if (looks_hdr && grepl("^([qQ]|[dD]|chi|Chi|CHI)([_ (\\[]|$)|^[dD]-?spacing", x_word) ||
    looks_hdr && grepl("nm\\^?-1|nm\\^?\\{-1\\}|1/nm|(A|\u00c5)\\^?-1|1/(A|\u00c5)([^A-Za-z]|$)", x_head))
  stop("D2F-E2001: ", "The column header of DATA_FILE (", show_line(x_head), ") says the first column is ", x_word,
       ", not 2theta. This script draws intensity against 2theta in degrees: export the pattern against ",
       "2theta, or ", if (meas_csv) "set TTH_COL to the 2theta column." else "convert it first.", call. = FALSE)
if (min(pts$two_theta) <= 0 || max(pts$two_theta) >= 180)
  stop("D2F-E2003: ", sprintf("2theta must lie between 0 and 180 degrees; DATA_FILE has %g to %g. %s", min(pts$two_theta),
               max(pts$two_theta), if (meas_csv) paste0("Is TTH_COL the 2theta column? The header row has: ",
               paste(tb$hdr, collapse = ", "), ".") else "Is the first number on each line 2theta?"), call. = FALSE)
# One scan per file: in file order 2theta runs one way; parts that run back over the
# same angles are a second scan, which drawn as one line would zigzag.
d <- diff(pts$two_theta)
dirn <- if (sum(d < 0) > sum(d > 0)) -1 else 1
part <- cumsum(c(1, d * dirn < 0))
if (max(part) > 1) {
  lo <- tapply(pts$two_theta, part, min); hi <- tapply(pts$two_theta, part, max)
  o <- order(lo); rng <- ifelse(lo[o] == hi[o], sprintf("%g", lo[o]), sprintf("%g-%g", lo[o], hi[o]))
  if (any(lo[o][-1] < cummax(hi[o])[-length(o)])) {
    j <- which(d * dirn < 0)[1]
    short <- which(tabulate(part) < 3)                 # a stray line or two out of 2theta order
    if (length(short) && max(part) <= 3) {
      k <- which(part %in% short)[1]
      stop("D2F-E1001: ", sprintf(paste0("Line %d of DATA_FILE (%s) breaks the 2theta order of the scan: a header line read as ",
                          "data? Delete it or put # in front of it."), pts$i[k],
                   show_line(ml$line[match(pts$i[k], ml$i)])), call. = FALSE)
    }
    stop("D2F-E1001: ", sprintf(paste0("DATA_FILE looks like more than one scan: 2theta goes %s from %g (line %d) to %g (line %d), ",
                        "and the parts cover the same angles (%s degrees). Drawn as one line they would zigzag. ",
                        "Keep one scan per file."), if (dirn > 0) "back" else "up", pts$two_theta[j], pts$i[j],
                 pts$two_theta[j + 1], pts$i[j + 1],
                 if (length(rng) <= 4) paste(rng, collapse = ", ") else paste(length(rng), "parts")), call. = FALSE)
  }
  message("DATA_FILE holds ", max(part), " parts that cover different 2theta ranges (", paste(head(rng, 6),
          collapse = ", "), " degrees): drawn as one pattern.")
}
pts <- pts[order(pts$two_theta, pts$i, method = "radix"), ]; rownames(pts) <- NULL
n_dup <- sum(diff(pts$two_theta) == 0)
if (n_dup > 0.01 * nrow(pts))
  stop("D2F-E1001: ", sprintf(paste0("DATA_FILE has %d repeated 2theta values among %d points: is it more than one scan, or ",
                      "several detectors? Keep one scan per file."), n_dup, nrow(pts)), call. = FALSE)
if (n_dup > 0)
  message(nn(n_dup, "2theta value"), if (n_dup == 1) " occurs" else " occur", " more than once in DATA_FILE; ",
          "the line passes through each of their points in file order.")
# A gap: a step more than 5 times the typical step on both sides of it (the median of
# the 10 steps before and of the 10 after), so a coarser part of a scan is no gap.
gaps_at <- function(x) {
  s <- diff(x); n <- length(s); pos <- s[s > 0]
  if (!length(pos)) return(integer())
  med <- function(v) { v <- v[v > 0]; if (length(v)) stats::median(v) else NA }
  cand <- which(s > 5 * stats::median(pos))
  cand[vapply(cand, function(j) {
    m <- c(if (j > 1) med(s[max(1, j - 10):(j - 1)]), if (j < n) med(s[(j + 1):min(n, j + 10)]))
    m <- m[!is.na(m)]
    !length(m) || s[j] > 5 * max(m)
  }, NA)]
}
seg_of <- function(x) cumsum(c(1, seq_len(length(x) - 1) %in% gaps_at(x)))
# Isolated points: fewer than 3 points cut off from all others by gaps (e.g. a header
# line holding two numbers). Not drawn, and reported.
sg <- seg_of(pts$two_theta)
iso <- sg %in% which(tabulate(sg) < 3)
iso_txt <- ""
if (any(iso) && !all(iso)) {
  iso_lines <- paste0("line ", pts$i[iso], " ", vapply(ml$line[match(pts$i[iso], ml$i)], show_line, ""))
  message(sprintf("%s far from all the others %s not drawn (a header line read as data?): %s",
                  nn(sum(iso), "isolated point"), was(sum(iso)), paste(head(iso_lines, 5), collapse = "; ")))
  iso_txt <- sprintf("%s far from all others (%s %s of the file, 2\u03b8 = %s\u00b0) %s not drawn. ",
                     nn(sum(iso), "isolated point"), if (sum(iso) == 1) "line" else "lines",
                     paste(head(pts$i[iso], 5), collapse = ", "),
                     paste(head(signif(pts$two_theta[iso], 4), 5), collapse = ", "), was(sum(iso)))
  pts <- pts[!iso, ]; rownames(pts) <- NULL
  if (nrow(pts) < 10) stop("D2F-E3001: ", "Fewer than 10 points left in DATA_FILE after the isolated points.", call. = FALSE)
}
n_range_out <- 0
if (!is.null(TTH_RANGE)) {
  inr <- pts$two_theta >= TTH_RANGE[1] & pts$two_theta <= TTH_RANGE[2]
  n_range_out <- sum(!inr); pts <- pts[inr, ]; rownames(pts) <- NULL
  message(sprintf("TTH_RANGE %g-%g degrees: %d points outside it are not drawn; %d drawn",
                  TTH_RANGE[1], TTH_RANGE[2], n_range_out, nrow(pts)))
  if (nrow(pts) < 10) stop("D2F-E3001: ", "Fewer than 10 points inside TTH_RANGE.", call. = FALSE)
}
if (diff(range(pts$intensity)) <= 0) stop("D2F-E2005: ", "The intensity is the same at every point: nothing to draw.", call. = FALSE)
xr <- range(pts$two_theta)
steps <- diff(pts$two_theta)
step <- stats::median(steps[steps > 0])
# Gaps: the line is broken there, never bridged.
gap_at <- gaps_at(pts$two_theta)
pts$seg <- seg_of(pts$two_theta)
gap_txt <- if (length(gap_at)) paste(sprintf("%s%s%s", num(pts$two_theta[gap_at], 2), "\u2013",
                                             num(pts$two_theta[gap_at + 1], 2)), collapse = ", ") else ""
if (length(gap_at))
  message("No data between ", paste(sprintf("%g and %g", pts$two_theta[gap_at], pts$two_theta[gap_at + 1]),
          collapse = ", "), " degrees: the line is broken there.")

# Miller indices as shown: brackets dropped; single-digit indices run together (111),
# otherwise separated by spaces; a minus sign stands for the overbar. hkl_ok: each
# part (parts joined by /) is 3 or 4 whole numbers.
hkl_part <- function(x) {
  x <- gsub("^[(\\[{]\\s*|\\s*[)\\]}]$", "", x_trim(x), perl = TRUE)
  if (grepl("^-?[0-9]+([ ,;]+-?[0-9]+){2,3}$", x)) {
    v <- strsplit(x, "[ ,;]+")[[1]]
    return(list(s = if (all(grepl("^[0-9]$", v))) paste(v, collapse = "") else paste(v, collapse = " "),
                ok = grepl("[1-9]", x)))                # 000 is not a reflection
  }
  list(s = x, ok = grepl("^(-?[0-9]){3,4}$", x) && grepl("[1-9]", x))
}
hkl_parse <- function(s) lapply(ifelse(is.na(s), "", s), function(x) {
  if (x_trim(x) == "") return(list(s = "", ok = TRUE))
  p <- lapply(strsplit(x_trim(x), "\\s*/\\s*")[[1]], hkl_part)
  list(s = gsub("-", "\u2212", paste(vapply(p, `[[`, "", "s"), collapse = "/"), fixed = TRUE),
       ok = all(vapply(p, `[[`, NA, "ok")))
})

n_zero <- 0
if (use_list) {
  ref <- ref[order(ref$pos, -ref$rel, ifelse(is.na(ref$hkl), "", ref$hkl), ref$i, method = "radix"), ]
  rownames(ref) <- NULL
  message(sprintf(paste0("[%s mode] peak list rows read: %d; position missing in %d, not a number in %d; ",
                         "intensity missing in %d, not a number in %d; %d rows excluded; %d reflections used"),
                  toupper(MODE), rc$n_in, rc$na_a, rc$bad_a, rc$na_b, rc$bad_b, rc$n_out, nrow(ref)))
  if (!nrow(ref)) stop("D2F-E1001: ", "No usable rows in REF_FILE: ", REF_POS_COL, " and ", REF_INT_COL,
                       " must hold plain numbers.", call. = FALSE)
  if (any(ref$rel < 0)) stop("D2F-E2005: ", REF_INT_COL, " holds negative values: relative intensities must be zero or more.", call. = FALSE)
  if (max(ref$rel) <= 0) stop("D2F-E1001: ", "Every relative intensity in REF_FILE is zero.", call. = FALSE)
  if (REF_POS_KIND == "d") {
    if (any(ref$pos <= 0)) stop("D2F-E2005: ", "d-spacings in ", REF_POS_COL, " must be positive (angstrom).", call. = FALSE)
    ref$d <- ref$pos; reach <- WAVELENGTH / (2 * ref$d) <= 1
    ref$two_theta <- NA_real_
    ref$two_theta[reach] <- 2 * asin(WAVELENGTH / (2 * ref$d[reach])) * 180 / pi
  } else {
    if (any(ref$pos <= 0 | ref$pos >= 180))
      stop("D2F-E1001: ", REF_POS_COL, " must hold 2theta in degrees (0 to 180). For d-spacings set REF_POS_KIND = \"d\".", call. = FALSE)
    ref$two_theta <- ref$pos
    ref$d <- if (crystal[["WAVELENGTH"]]) WAVELENGTH / (2 * sin(ref$pos * pi / 360)) else NA_real_
  }
  ref$height <- 100 * ref$rel / max(ref$rel)          # strongest reflection in the list = 100
  hp <- hkl_parse(ref$hkl)
  bad <- which(!vapply(hp, `[[`, NA, "ok"))
  if (length(bad))
    stop("D2F-E1001: ", "REF_HKL_COL (", paste(REF_HKL_COL, collapse = ", "), ") must hold Miller indices: 3 or 4 whole numbers, not all zero, ",
         "e.g. 111, 1 1 1, (2 2 0) or 1 -1 0. Not Miller indices: ",
         paste(sprintf("'%s' (line %d)", ref$hkl[head(bad, 3)], ref$i[head(bad, 3)]), collapse = ", "),
         ". For h, k and l in three columns set REF_HKL_COL <- c(\"h\", \"k\", \"l\"); for no labels, NULL.",
         call. = FALSE)
  ref$label <- vapply(hp, `[[`, "", "s")
  ref <- ref[order(ref$two_theta, -ref$height, ref$label, ref$i, method = "radix"), ]; rownames(ref) <- NULL
} else {
  ref <- ref[order(ref$n, method = "radix"), ]; rownames(ref) <- NULL
  ref$d <- LATTICE_A / sqrt(ref$n)
  ref$two_theta <- 2 * asin(pmin(1, WAVELENGTH / (2 * ref$d))) * 180 / pi
  ref$height <- 100                                    # positions only: no intensities are computed
  ref$label <- ref$hkl
}
in_range <- !is.na(ref$two_theta) & ref$two_theta >= xr[1] & ref$two_theta <= xr[2]
ref$drawn <- in_range & ref$height > 0                 # zero intensity: listed, not drawn
n_zero <- sum(in_range & ref$height == 0)
n_drawn <- sum(ref$drawn)
range_name <- if (is.null(TTH_RANGE)) "measured range" else "drawn range (TTH_RANGE)"
message(sprintf("Reference reflections inside the %s (%.2f-%.2f degrees): %d of %d%s", range_name, xr[1], xr[2],
                sum(in_range), nrow(ref), if (n_zero) sprintf("; %d with zero intensity not drawn", n_zero) else ""))
if (n_drawn == 0)
  stop("D2F-E2005: ", sprintf("None of the %d reference reflections %s inside the %s %.2f-%.2f degrees. %s%s", nrow(ref),
               if (n_zero) "with an intensity above zero lies" else "lies", range_name, xr[1], xr[2],
               if (use_list) "Check REF_POS_COL, REF_POS_KIND and WAVELENGTH" else "Check LATTICE_A, STRUCTURE and WAVELENGTH",
               if (!is.null(TTH_RANGE)) ", and TTH_RANGE." else "."), call. = FALSE)
bad_chr <- local({
  ch <- unique(strsplit(paste(ref$label[ref$drawn], collapse = ""), "")[[1]])
  if (length(ch)) ch[!has_glyph(ch)] else character()
})
if (length(bad_chr)) stop("D2F-E1001: ", "The hkl labels contain characters ", FONT, " cannot draw: ",
                          paste(bad_chr, collapse = " "), ". Write the indices with digits and minus signs.", call. = FALSE)
neg <- min(pts$intensity) < 0
if (neg && is.null(PROCESSING))
  message("Some intensities are below zero, so the data were processed (e.g. background subtracted): ",
          "state how in PROCESSING; the legend asks for it.")

## ---- 5d. Draw (identical in both modes) -------------------------------------
W <- WIDTH_MM; H <- HEIGHT_MM
ink <- nature_pal[["ink"]]; stick_col <- nature_pal[["blue"]]; lead_col <- nature_pal[["grey_mid"]]
ax <- nice_axis(pts$two_theta)
if (max(ax$breaks) < xr[2] || min(ax$breaks) > xr[1]) ax <- nice_axis(pts$two_theta, max_over = 0.2)
x_title <- "2*\u03b8* (\u00b0)"
sup_chr <- c("-" = "\u207b", "0" = "\u2070", "1" = "\u00b9", "2" = "\u00b2", "3" = "\u00b3", "4" = "\u2074",
             "5" = "\u2075", "6" = "\u2076", "7" = "\u2077", "8" = "\u2078", "9" = "\u2079")
unit_txt <- function(u) {                              # "^-1" becomes a Unicode superscript (legend)
  while (grepl("\\^-?[0-9]+", u)) {
    e <- regmatches(u, regexpr("\\^-?[0-9]+", u))
    u <- sub(e, paste(sup_chr[strsplit(substring(e, 2), "")[[1]]], collapse = ""), u, fixed = TRUE)
  }
  u
}
unit_md <- function(u) {                               # "^-1" becomes a 5-pt superscript (figure)
  while (grepl("\\^-?[0-9]+", u)) {
    e <- regmatches(u, regexpr("\\^-?[0-9]+", u))
    u <- sub(e, md_sup(sub("-", "\u2212", substring(e, 2), fixed = TRUE)), u, fixed = TRUE)
  }
  u
}
# Panel sizes (mm) of the two-row figure: width of the shared panel column, height of the top panel
pw_panels <- function(fig, w, h) {
  ragg::agg_png(tempfile(fileext = ".png"), width = w, height = h, units = "mm", res = 72)
  on.exit(grDevices::dev.off())
  g <- patchwork::patchworkGrob(fig)
  free <- function(u, total, conv) {
    nul <- grid::unitType(u) == "null"
    (total - sum(conv(u[!nul], "mm", valueOnly = TRUE))) * as.numeric(u)[nul] / sum(as.numeric(u)[nul])
  }
  list(width_mm = free(g$widths, w, grid::convertWidth)[1], top_mm = free(g$heights, h, grid::convertHeight)[1])
}
make_top <- function(ylim, extra = list())
  ggplot(pts, aes(two_theta, intensity, group = seg)) + geom_line(linewidth = pt_line(0.5), colour = ink) + extra +
  scale_x_continuous(breaks = ax$breaks) + scale_y_continuous(breaks = NULL) +
  coord_cartesian(xlim = ax$limits, ylim = ylim, expand = FALSE) +
  labs(x = NULL, y = top_title) + theme_nature() +
  theme(axis.line = element_blank(), axis.ticks = element_blank(), axis.text.x = element_blank(),
        axis.title.x = element_blank(), axis.title.y = element_text(size = top_pt, lineheight = 0.9),
        plot.margin = margin(1, 3, 0.5, 1, "mm"))
make_bot <- function(Hb, extra = list(), y_title = ref_title, title_pt = ref_pt)
  ggplot(ref[ref$drawn, ], aes(two_theta)) +
  geom_segment(aes(xend = two_theta, y = 0, yend = height / 100 * Hs), linewidth = pt_line(0.75), colour = stick_col) +
  extra +
  scale_x_continuous(breaks = ax$breaks) + scale_y_continuous(breaks = NULL) +
  coord_cartesian(xlim = ax$limits, ylim = c(0, Hb), expand = FALSE) +
  labs(x = x_title, y = y_title) + theme_nature() +
  theme(axis.line.y = element_blank(), axis.ticks.y = element_blank(),
        axis.title.y = element_text(size = title_pt, lineheight = 0.9),
        axis.title.x = ggtext::element_markdown(size = NATURE$text_pt, colour = ink),
        plot.margin = margin(0, 3, 1, 1, "mm"))
two_rows <- function(top, bot, Hb) top / bot + plot_layout(heights = grid::unit(c(1, Hb), c("null", "mm")))

# Reference panel, measured in mm (its y axis IS millimetres): sticks up to Hs, then a
# strip of grey leader lines, then one row of hkl labels. Laid out until the panel
# height and both axis titles (each 7 pt, else 6 pt, else 6 pt on two lines) settle.
Hs <- round(max(6, min(20, 0.14 * H)), 1)               # height of the strongest stick
ref_title0 <- if (is.null(REF_LABEL)) "Reference" else REF_LABEL
top_title0 <- if (is.null(INTENSITY_UNIT)) "Intensity (a.u.)" else "Intensity"   # the bar carries the unit
title_fits <- function(s, pt, hb) max(text_width_mm(strsplit(s, "\n", fixed = TRUE)[[1]], pt)) <= hb - 0.5
fit_title <- function(s, room) {
  for (pt in c(NATURE$text_pt, NATURE$small_pt)) if (title_fits(s, pt, room)) return(list(s = s, pt = pt))
  if (grepl(" ", s)) {
    sp <- gregexpr(" ", s, fixed = TRUE)[[1]]; cut <- sp[which.min(abs(sp - nchar(s) / 2))]
    s2 <- paste0(substr(s, 1, cut - 1), "\n", substring(s, cut + 1))
    if (title_fits(s2, NATURE$small_pt, room)) return(list(s = s2, pt = NATURE$small_pt))
  }
  NULL
}
smallest_title <- function(s) {                        # the narrowest form fit_title() tries
  if (!grepl(" ", s)) return(list(s = s, pt = NATURE$small_pt))
  sp <- gregexpr(" ", s, fixed = TRUE)[[1]]; cut <- sp[which.min(abs(sp - nchar(s) / 2))]
  list(s = paste0(substr(s, 1, cut - 1), "\n", substring(s, cut + 1)), pt = NATURE$small_pt)
}
to_mm <- function(x) (x - ax$limits[1]) / diff(ax$limits) * Wp
from_mm <- function(m) ax$limits[1] + m / Wp * diff(ax$limits)
# Labels as close to their sticks as possible without overlapping (least squares under
# minimum spacing: isotonic regression), inside the panel; NULL when they cannot fit.
spread_1d <- function(cx, w, gap, lo, hi) {
  n <- length(cx); s <- c(0, cumsum((w[-1] + w[-n]) / 2 + gap))
  if (s[n] + (w[1] + w[n]) / 2 > hi - lo) return(NULL)
  q <- if (n > 1) stats::isoreg(cx - s)$yf else cx - s
  pmin(pmax(q, lo + w[1] / 2), hi - w[n] / 2 - s[n]) + s
}
# Label candidates: drawn reflections with Miller indices; reflections at the same
# 2theta (within 0.005 degrees) share one label, e.g. 511/333.
cand <- which(ref$drawn & nzchar(ref$label))
rows_of <- if (length(cand)) unname(split(cand, cumsum(c(TRUE, diff(ref$two_theta[cand]) > 0.005)))) else list()
lab <- data.frame(two_theta = vapply(rows_of, function(r) ref$two_theta[r[1]], 0),
                  label = vapply(rows_of, function(r) paste(unique(ref$label[r]), collapse = "/"), ""),
                  height = vapply(rows_of, function(r) max(ref$height[r]), 0), stringsAsFactors = FALSE)
stick_row <- which(ref$drawn)
em <- function(pt) pt * 25.4 / 72                      # height of a line of text, mm
CAP_MM <- 3                                            # farthest a label may sit from its stick
try_layout <- function(idx, pt, rot) {
  if (!length(idx)) return(list(idx = idx, pos = numeric(), pt = pt, rot = rot, maxd = 0, ext = 0, w = numeric()))
  w <- if (rot) rep(em(pt), length(idx)) else text_width_mm(lab$label[idx], pt)
  gap <- if (rot) 0.5 else 0.8
  p <- spread_1d(lab_mm[idx], w, gap, 0.2, Wp - 0.2)
  if (is.null(p)) return(NULL)
  list(idx = idx, pos = p, pt = pt, rot = rot, w = w, gap = gap, maxd = max(abs(p - lab_mm[idx])),
       ext = if (rot) max(text_width_mm(lab$label[idx], pt)) else em(pt))
}
# Labels are added one at a time, strongest first (equal heights: the most isolated
# stick first, then lower 2theta); a label is kept only if the whole row still fits,
# every label stays within CAP_MM of its stick, and no label that has left its own
# stick stands over a stick without a label.
fit_labels <- function(pt, rot) {
  own <- lapply(seq_len(nrow(lab)), function(j) stick_row %in% rows_of[[j]])
  nb <- vapply(own, function(o) if (all(o)) Inf else min(abs(stick_mm[!o] - stick_mm[o][1])), 0)
  sel <- integer(); best <- try_layout(integer(), pt, rot)
  for (j in order(-lab$height, -nb, lab$two_theta, method = "radix")) {
    idx <- sort(c(sel, j)); L <- try_layout(idx, pt, rot)
    if (is.null(L)) next
    dd <- abs(L$pos - lab_mm[idx])
    if (max(dd) > CAP_MM) next
    unl <- stick_mm[!Reduce(`|`, own[idx])]
    over <- dd > L$w / 2 + 0.2 & vapply(seq_along(idx), function(m) any(abs(unl - L$pos[m]) <= L$w[m] / 2 + 0.2), NA)
    if (any(over)) next
    sel <- idx; best <- L
  }
  best
}
opts <- list(c(6, 0), c(5, 0), c(6, 1), c(5, 1))        # label size (pt), rotated?
ref_title <- ref_title0; ref_pt <- NATURE$text_pt; top_title <- top_title0; top_pt <- NATURE$text_pt
Hb <- 15; state <- ""                                  # first guess of the panel height (mm)
for (pass in 1:4) {
  dims <- pw_panels(two_rows(make_top(range(pts$intensity)), make_bot(Hb), Hb), W, H)
  Wp <- dims$width_mm
  lab_mm <- to_mm(lab$two_theta); stick_mm <- to_mm(ref$two_theta[stick_row])
  fits <- lapply(opts, function(o) fit_labels(o[1], o[2] == 1))
  L <- fits[[which.max(vapply(fits, function(f) length(f$idx), 0L))]]   # most labels; ties: larger, upright
  rise <- min(3, 1 + 0.25 * L$maxd)                   # slanted part of the leaders
  y_l <- Hs + c(0.5, 0.9, 0.9 + rise, 1.3 + rise)        # leader: up, slant to the label, up
  y_lab <- y_l[4] + 0.4
  Hb_new <- if (length(L$idx)) round(y_lab + L$ext + 0.6, 2) else round(Hs + 1, 2)
  rt <- fit_title(ref_title0, Hb_new); if (is.null(rt)) rt <- list(s = "Ref", pt = NATURE$text_pt)
  tt <- fit_title(top_title0, dims$top_mm + Hb - Hb_new); if (is.null(tt)) tt <- smallest_title(top_title0)
  new_state <- paste(Hb_new, rt$s, rt$pt, tt$s, tt$pt)
  Hb <- Hb_new; ref_title <- rt$s; ref_pt <- rt$pt; top_title <- tt$s; top_pt <- tt$pt
  if (identical(new_state, state)) break
  state <- new_state
}
if (ref_title == "Ref" && !identical(ref_title0, "Ref"))
  message("REF_LABEL '", ref_title0, "' does not fit beside the reference panel (", Hb,
          " mm tall): shown as 'Ref'; use a shorter REF_LABEL, e.g. the phase name.")
ref$labelled <- FALSE
ref$labelled[unlist(rows_of[L$idx])] <- TRUE
n_cand <- length(cand); n_lab <- sum(ref$labelled)
if (n_lab < n_cand)
  message(sprintf(paste0("Too many reflections to label: hkl shown for %d of %d (each label within %g mm of its ",
                         "stick, none over an unlabelled stick); all are in the source data."), n_lab, n_cand, CAP_MM))
labd <- data.frame(x = lab$two_theta[L$idx], p = from_mm(L$pos), label = lab$label[L$idx])
leaders <- do.call(rbind, lapply(seq_len(nrow(labd)), function(i)
  data.frame(id = i, x = c(labd$x[i], labd$x[i], labd$p[i], labd$p[i]), y = y_l)))
bot_layers <- list(
  if (nrow(labd)) geom_path(data = leaders, aes(x, y, group = id), inherit.aes = FALSE,
                            linewidth = pt_line(0.25), colour = lead_col),
  if (nrow(labd)) geom_text(data = labd, aes(x = p, y = y_lab, label = label), inherit.aes = FALSE,
                            angle = if (L$rot) 90 else 0, hjust = if (L$rot) 0 else 0.5,
                            vjust = if (L$rot) 0.5 else 0, size = pt_text(L$pt), family = FONT, colour = ink))

# Measured panel: no tick values; a scale bar in the corner where the pattern leaves
# room, the panel top raised only as far as the bar needs.
Ht <- pw_panels(two_rows(make_top(range(pts$intensity)), make_bot(Hb), Hb), W, H)$top_mm
if (!title_fits(top_title, top_pt, Ht)) {
  need_mm <- max(text_width_mm(strsplit(top_title, "\n", fixed = TRUE)[[1]], top_pt)) + 0.5
  stop("D2F-E1001: ", sprintf(paste0("HEIGHT_MM = %g is too short: the measured panel would be %.1f mm tall, too short for its ",
                      "axis title '%s'. Set HEIGHT_MM to at least %d."), H, Ht, top_title0,
               ceiling(H + need_mm - Ht)), call. = FALSE)
}
yr <- diff(range(pts$intensity))
bar <- local({ e <- 10^floor(log10(0.3 * yr)); v <- c(1, 2, 5, 10) * e; max(v[v <= 0.3 * yr * (1 + 1e-9)]) })
bar_num <- format(bar, big.mark = ",", scientific = FALSE, trim = TRUE)
bar_plain <- if (is.null(INTENSITY_UNIT)) bar_num else paste(bar_num, gsub("^", "", INTENSITY_UNIT, fixed = TRUE))
bar_md <- if (is.null(INTENSITY_UNIT)) bar_num else paste(bar_num, unit_md(INTENSITY_UNIT))
lab_w <- text_width_mm(bar_plain, NATURE$small_pt)
deg_mm <- diff(ax$limits) / Wp
y0 <- min(pts$intensity) - 0.03 * yr; y_top0 <- max(pts$intensity) + 0.03 * yr
place_bar <- function(left) {
  xb <- if (left) ax$limits[1] + 2 * deg_mm else ax$limits[2] - (2 + 0.8 + lab_w) * deg_mm
  win <- pts$two_theta >= xb - 0.8 * deg_mm & pts$two_theta <= xb + (1.6 + lab_w) * deg_mm
  peak <- if (any(win)) max(pts$intensity[win]) else y0
  # bar bottom 1.5 mm above the data in its window, bar top 1 mm below the panel top
  top <- max(y_top0, (peak + bar - 2.5 * y0 / Ht) / (1 - 2.5 / Ht))
  mm_y <- (top - y0) / Ht
  list(x = xb, top = top, y1 = top - mm_y, y0 = top - mm_y - bar)
}
sb <- place_bar(TRUE); sb_r <- place_bar(FALSE)
if (sb_r$top < sb$top - 1e-9 * yr) sb <- sb_r
if (sb$top > y_top0) message(sprintf("Panel top raised by %.0f%% of the intensity range to fit the scale bar.",
                                     100 * (sb$top - y_top0) / yr))
top_layers <- list(
  annotate("segment", x = sb$x, xend = sb$x, y = sb$y0, yend = sb$y1, colour = ink, linewidth = pt_line(0.75)),
  annotate(ggtext::GeomRichText, x = sb$x + 0.8 * deg_mm, y = (sb$y0 + sb$y1) / 2, label = bar_md, hjust = 0,
           vjust = 0.5, size = pt_text(NATURE$small_pt), family = FONT, colour = ink, fill = NA,
           label.colour = NA, label.padding = grid::unit(0, "pt")))
p_top <- make_top(c(y0, sb$top), top_layers)
p_bot <- make_bot(Hb, bot_layers)
fig <- two_rows(p_top, p_bot, Hb)

## ---- 5e. Check, save, source data, legend -----------------------------------
name <- paste0("fig_xrd_", MODE)
nature_check(list(p_top, p_bot), W, H)
save_nature(fig, name, W, H)
write_source(data.frame(two_theta_deg = pts$two_theta, intensity = pts$intensity),
             file.path("nature_figures", paste0(name, "_source_data.csv")))
out <- if (use_list)
  data.frame(two_theta_deg = ref$two_theta, d_angstrom = ref$d, rel_intensity_listed = ref$rel,
             stick_height_strongest_100 = ref$height, hkl_listed = ref$hkl, hkl_shown = ref$label,
             drawn = ref$drawn, labelled = ref$labelled) else
  data.frame(h2_k2_l2 = ref$n, hkl = ref$hkl, hkl_families = ref$n_forms, multiplicity = ref$multiplicity,
             d_angstrom = ref$d, two_theta_deg = ref$two_theta, drawn = ref$drawn, labelled = ref$labelled)
write_source(out, file.path("nature_figures", paste0(name, "_source_data_reference.csv")))

en <- "\u2013"; ang <- "\u00c5"; th <- "\u03b8"; deg <- "\u00b0"; lam <- "\u03bb"
sample_txt <- if (is.null(SAMPLE_NAME)) "the sample" else SAMPLE_NAME
st_name <- c(simple = "primitive cubic", bcc = "body-centred cubic", fcc = "face-centred cubic",
             diamond = "diamond cubic")
rule_txt <- c(simple = "every hkl is allowed", bcc = "h + k + l even",
              fcc = "h, k and l all odd or all even",
              diamond = "h, k and l all odd, or all even with h + k + l a multiple of 4")
src_txt <- if (!is.null(REF_SOURCE)) REF_SOURCE else if (use_list) paste("the peak list", basename(REF_FILE)) else
  sprintf("a %s lattice with a = %s %s (computed)", st_name[[STRUCT]], num(LATTICE_A), ang)
unit_leg <- if (is.null(INTENSITY_UNIT)) "" else paste0(" ", unit_txt(INTENSITY_UNIT))
low_txt <- format(signif(min(pts$intensity), 3), big.mark = ",", scientific = FALSE, trim = TRUE)
moved <- any(abs(L$pos - lab_mm[L$idx]) > 0.05)
unl <- cand[!ref$labelled[cand]]
unl_txt <- local({                                     # 2theta ranges of the unlabelled candidates
  f <- !ref$labelled[cand]; if (!any(f)) return("")
  g <- cumsum(c(TRUE, f[-1] != f[-length(f)]))
  r <- vapply(unique(g[f]), function(k) { x <- ref$two_theta[cand][g == k]
    if (length(x) == 1) num(x, 1) else paste0(num(min(x), 1), en, num(max(x), 1)) }, "")
  if (length(r) <= 3) paste0(" (at 2", th, " = ", paste(r, collapse = ", "), deg, ")") else ""
})
strongest <- use_list && n_lab > 0 && length(unl) > 0 && min(ref$height[ref$labelled]) > max(ref$height[unl])
shared <- lengths(rows_of) > 1
coinc <- use_list && any(diff(ref$two_theta[ref$drawn]) <= 0.005)
skip_txt <- if (meas_csv || n_mid == 0) "" else
  sprintf("%s among the data lines of the pattern file %s not two numbers and %s skipped. ",
          nn(n_mid, "line"), if (n_mid == 1) "is" else "are", was(n_mid))
excl_txt <- function(cnt, what, f1, f2) if (cnt$n_out == 0) "" else
  sprintf("%d of %d %s %s excluded (%s missing in %d, not a number in %d; %s missing in %d, not a number in %d). ",
          cnt$n_out, cnt$n_in, what, was(cnt$n_out), f1, cnt$na_a, cnt$bad_a, f2, cnt$na_b, cnt$bad_b)
lab_txt <- if (n_cand == 0) {
  if (use_list) paste0("The reflections are unlabelled (", if (is.null(REF_HKL_COL)) "no Miller indices were given"
                       else "the peak list gives no Miller indices", "). ") else ""
} else if (n_lab == 0) {
  "The reflections are too crowded to label; their Miller indices are listed in the source data. "
} else paste0(
  "Labels give the Miller indices hkl",
  if (n_lab < n_cand) {
    if (strongest) paste0(" of the ", n_lab, " strongest of ", n_cand, " reflections (all in the source data)")
    else paste0(" of ", n_lab, " of the ", n_cand, " reflections", if (use_list) " (the strongest first, where a label fits)",
                "; the others", unl_txt, " are too crowded to label and are listed in the source data")
  },
  if (any(grepl("\u2212", ref$label[ref$labelled]))) " (a minus sign stands for an overbar)",
  if (moved) "; labels that would overlap are moved sideways and joined to their stick by a grey line" else "",
  if (any(shared[L$idx])) paste0("; reflections at the same 2", th, " share one label (e.g. ",
                                 lab$label[L$idx][shared[L$idx]][1], ")") else "", ". ",
  if (use_list && sum(ref$drawn & !nzchar(ref$label)) > 0)
    paste0(nn(sum(ref$drawn & !nzchar(ref$label)), "reflection"), " without Miller indices in the peak list ",
           if (sum(ref$drawn & !nzchar(ref$label)) == 1) "is" else "are", " drawn unlabelled. ") else "")
legend_txt <- paste0(
  "Fig. | Powder X-ray diffraction pattern of ", sample_txt, " with the reference reflections of ", src_txt, ". ",
  "Top, measured intensity against 2", th, " (", nrow(pts), " points, 2", th, " = ", num(xr[1], 3), en, num(xr[2], 3),
  deg, if (is.finite(step)) paste0(", median step ", num(step, 4), deg), ")",
  if (is.null(INTENSITY_UNIT)) " in arbitrary units",
  if (crystal[["WAVELENGTH"]]) paste0(", X-ray wavelength ", lam, " = ", num(WAVELENGTH, 5), " ", ang),
  "; no tick values: scale bar, ", bar_num,
  if (is.null(INTENSITY_UNIT)) " in the intensity units of the data file" else unit_leg,
  if (!neg) paste0("; the intensity axis does not start at zero (lowest intensity, ", low_txt, unit_leg, ")"),
  if (nzchar(gap_txt)) paste0("; no data at 2", th, " = ", gap_txt, deg, ", where the line is broken"),
  if (n_dup > 0) paste0("; ", nn(n_dup, paste0("2", th, " value")), if (n_dup == 1) " occurs" else " occur",
                        " twice or more in the file, and the line passes through each of their points in file order"),
  ". ",
  if (!crystal[["WAVELENGTH"]]) "[State the X-ray wavelength.] ",
  if (!is.null(PROCESSING)) paste0("Processing: ", sub("[. ]+$", "", PROCESSING), ". ")
  else if (neg) "[State how the intensities were processed: they go below zero, e.g. after background subtraction.] ",
  "Bottom, ",
  if (use_list) paste0("the ", nn(n_drawn, "reflection"), " of the peak list that fall",
    if (n_drawn == 1) "s", " inside the ", if (is.null(TTH_RANGE)) "measured" else "drawn", " range",
    if (sum(in_range) < nrow(ref)) paste0(" (of ", nrow(ref), " in the list)"),
    if (REF_POS_KIND == "d") paste0(", placed at 2", th, " = 2 arcsin(", lam, "/2d) from ", if (n_drawn == 1) "its" else
      "their", " listed d-spacing", if (n_drawn > 1) "s") else paste0(", at ", if (n_drawn == 1) "its" else "their",
      " listed 2", th, " position", if (n_drawn > 1) "s"),
    "; stick height, listed relative intensity (strongest reflection in the list = 100)",
    if (coinc) paste0("; reflections listed at the same 2", th, " are drawn on top of each other, so the stick ",
                      "shows the larger intensity"),
    if (n_zero) paste0("; ", n_zero, " more listed inside the range with zero intensity ",
                       if (n_zero == 1) "is" else "are", " not drawn"), ". ")
  else paste0("the ", nn(n_drawn, "reflection"), " allowed for a ", st_name[[STRUCT]], " lattice (a = ",
    num(LATTICE_A), " ", ang, ") inside the ", if (is.null(TTH_RANGE)) "measured" else "drawn", " range, at 2", th,
    " = 2 arcsin(", lam, "/2d) with d = a/\u221a(h\u00b2 + k\u00b2 + l\u00b2) and ",
    lam, " = ", num(WAVELENGTH, 5), " ", ang, "; extinction rule, ", rule_txt[[STRUCT]], ". All sticks have the same ",
    "height: positions are computed, intensities are not",
    if (any(grepl("/", ref$label[ref$drawn]))) "; reflections with the same d share one stick and one label (e.g. " else "",
    if (any(grepl("/", ref$label[ref$drawn]))) paste0(ref$label[ref$drawn][grepl("/", ref$label[ref$drawn])][1], ")") else "",
    ". "),
  lab_txt,
  if (meas_csv) excl_txt(mc, "rows of the pattern file", paste0("2", th), "intensity") else skip_txt,
  iso_txt,
  if (n_range_out > 0) paste0(n_range_out, " measured points outside 2", th, " = ", num(TTH_RANGE[1], 3), en,
                              num(TTH_RANGE[2], 3), deg, " are not shown. ") else "",
  if (use_list) excl_txt(rc, "rows of the peak list", "position", "intensity") else "",
  "Data: ", basename(DATA_FILE), if (use_list) paste0("; peak list: ", basename(REF_FILE)), ".")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
