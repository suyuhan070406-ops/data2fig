## data2fig: paste this whole file into RStudio and press Source.
## This template has no demo data: set your own files and MODE in the settings just below.
## Windows paths: forward slashes, "C:/data/my_file.csv", or paste the path inside r"( )": r"(C:\data\my_file.csv)".
## Optional lines under DATA_FILE: SHEET <- "Sheet1" and SKIP <- 1 (Excel); WIDE_COLS <- c("A", "B") (one column per group, stacked into group/value).
## Your own colours: add COLOURS <- c("#1B9E77", "#D95F02"), or GROUP_COLOURS <- c(Control = "grey50") for one group (the checks still apply).
## The kit (Nature rules and checks) follows the settings: leave it as it is.
## The figure itself (data step, drawing, legend) starts at line 2142.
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
##  Nature figure kit for R  (v0.2, 2026-11-07)
##  The kit: rules, palette, theme, mm canvas, helpers and the two blocking checks.
##  Section 5 below draws the figure; nothing is saved unless every check passes.
##
##  Rules from Nature's figure guide (research-figure-guide.nature.com):
##  89 mm single / 183 mm double column, at most 170 mm tall; Arial or
##  Helvetica text 5-7 pt; panel letters 8 pt bold upright lowercase;
##  editable vector PDF/SVG with embedded fonts; accessible colours (Wong
##  2011); no gridlines, shadows, patterns or coloured text.
##  TARGET <- "document" (settings header) prints the same figure larger for a
##  homework, report or thesis set in 11-12 pt: see DOC and fig_spec() below.
## =========================================================================

## ---- 0. Packages (installs anything missing, once) -----------------------
# packages come from the repository already set up in R (a local mirror, Posit Package Manager), else CRAN
cran_repos <- function() { r <- getOption("repos")
  if (is.null(r) || !length(r)) return("https://cloud.r-project.org")
  r[is.na(r) | !nzchar(r) | r == "@CRAN@"] <- "https://cloud.r-project.org"; r }
need <- c("ggplot2", "svglite", "ragg", "systemfonts", "pdftools")
miss <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) install.packages(miss, repos = cran_repos())
library(ggplot2)
KIT_VERSION <- "2.5.1"   # written into each figure's provenance record

## ---- 1. The spec: one place for every number ------------------------------
NATURE <- list(
  width_mm      = c(single = 89, double = 183),
  max_height_mm = 170,
  text_pt  = 7,     # ordinary text
  small_pt = 6,     # secondary text
  min_pt   = 5,     # floor for every rendered glyph (incl. super/subscripts)
  max_pt   = 7,     # ceiling for ordinary text
  tag_pt   = 8,     # panel letters a, b, c: bold, lowercase
  line_pt  = c(hair = 0.25, thin = 0.5, bold = 1),  # kit range 0.25-1 pt
  dpi      = 600   # PNG preview; TIFF is written at 300 dpi (Extended Data)
)

# Document mode (TARGET <- "document"): Nature sizes are too small in a homework,
# report or thesis set in 11-12 pt. The script is still written in Nature units
# (pt_text(6), pt_line(0.5), mm on nature_canvas(), widths 89/183, NATURE$...); the
# kit maps that design when it checks and saves: every length (canvas mm, lines,
# points, ticks, gaps, margins) x 1.5, so an 89 mm design prints 133.5 mm wide, and
# every text size + 3 pt, so 5-7 pt prints at 8-10 pt (9 pt the usual size) and
# panel letters at 11 pt bold. Text grows by 3 pt rather than x 1.5 so that all of
# it stays inside the document range of 8-11 pt; ordinary text may not exceed 10 pt,
# so a document figure that passes is a legal Nature design printed larger. The
# printed figure may be up to DOC_WIDTH_MM wide (default 165 mm, the text width of
# Letter paper with 1 in margins; A4 with 2.5 cm margins: DOC_WIDTH_MM <- 160) and
# DOC_HEIGHT_MM tall (default 230 mm; set it lower to leave room for a caption), so
# a design may be up to 110 x 153 mm; wider designs (183 mm) stop with advice. Every
# other rule is the same in both targets.
DOC <- list(
  scale         = 1.5,   # lengths: printed mm = design mm x 1.5
  text_add_pt   = 3,     # text: printed pt = design pt + 3
  width_mm      = 165,   # default text width; set DOC_WIDTH_MM to change it
  max_height_mm = 230,   # default; set DOC_HEIGHT_MM to change it
  min_pt = 8, max_pt = 10, tag_pt = 11   # max_pt = NATURE$max_pt + text_add_pt
)
# The target in force, read at call time: TARGET may be set in the settings header
# or in the figure section before drawing; without it the target is "nature". Only
# the word "document" switches document mode on, because older scripts use TARGET
# for other things (a search key, a gene name), which must keep drawing for Nature;
# a near miss ("doc", "documents", " document") stops instead of falling back to
# Nature without a word.
fig_spec <- function() {
  target <- get0("TARGET", ifnotfound = "nature")
  doc <- is.character(target) && length(target) == 1 && identical(tolower(target), "document")
  if (!doc && is.character(target) && length(target) == 1 && !is.na(target)) {
    w <- gsub("[^a-z]", "", tolower(target))
    if (w %in% c("doc", "docs", "document", "documents") ||
        (nchar(w) >= 6 && utils::adist(w, "document")[1, 1] <= 2))
      stop("D2F-E1001: ", sprintf(paste0("TARGET is \"%s\": did you mean TARGET <- \"document\"? ",
                          "(Without TARGET, or with TARGET <- \"nature\", the figure is drawn for Nature.)"),
                   target))
  }
  if (!doc)
    return(list(target = "nature", name = "Nature", zoom = 1, text = function(pt) pt,
                min_pt = NATURE$min_pt, max_pt = NATURE$max_pt, tag_pt = NATURE$tag_pt))
  wmax <- get0("DOC_WIDTH_MM", ifnotfound = DOC$width_mm)
  if (!is.numeric(wmax) || length(wmax) != 1 || !is.finite(wmax) || wmax <= 0)
    stop("D2F-E1001: ", "DOC_WIDTH_MM must be one number: the text width of the page in mm (e.g. 165).")
  hmax <- get0("DOC_HEIGHT_MM", ifnotfound = DOC$max_height_mm)
  if (!is.numeric(hmax) || length(hmax) != 1 || !is.finite(hmax) || hmax <= 0 || hmax > DOC$max_height_mm)
    stop("D2F-E1001: ", sprintf(paste0("DOC_HEIGHT_MM must be one number up to %g: the tallest the printed figure ",
                        "may be, in mm (e.g. 200 to leave room for a caption)."), DOC$max_height_mm))
  list(target = "document", name = "document", zoom = DOC$scale,
       text = function(pt) ifelse(pt > 0, pt + DOC$text_add_pt, pt),
       min_pt = DOC$min_pt, max_pt = DOC$max_pt, tag_pt = DOC$tag_pt,
       max_width_mm = wmax, max_height_mm = hmax)
}
# Advice when a design is too big for the page in document mode (NULL when it fits).
doc_size_problem <- function(width_mm, height_mm, sp = fig_spec()) {
  if (sp$target != "document") return(NULL)
  z <- sp$zoom; msg <- character()
  if (width_mm * z > sp$max_width_mm + 0.05)
    msg <- c(msg, sprintf(paste0(
      "In document mode a figure drawn %g mm wide prints %g mm wide (x %g), more than the ",
      "%g mm text width (DOC_WIDTH_MM; 165 for Letter, 160 for A4). Draw it at most %g mm wide%s",
      "%s."),
      width_mm, width_mm * z, z, sp$max_width_mm, floor(sp$max_width_mm / z),
      if (89 * z <= sp$max_width_mm) sprintf(" (the 89 mm single-column layout prints %g mm wide)", 89 * z) else "",
      # a wide (1.5- or 2-column) design: its panels can be stacked, or it can stay a journal figure
      if (width_mm > 110) paste0(" and put panels below each other instead of side by side, or keep ",
                                 "TARGET <- \"nature\" for a journal's double column") else ""))
  if (height_mm * z > sp$max_height_mm + 0.05)
    msg <- c(msg, sprintf(paste0(
      "In document mode a figure drawn %g mm tall prints %g mm tall (x %g), more than %g mm",
      " (DOC_HEIGHT_MM). Draw it at most %g mm tall, or split it into two figures."),
      height_mm, height_mm * z, z, sp$max_height_mm, floor(sp$max_height_mm / z)))
  if (length(msg)) paste(msg, collapse = " ") else NULL
}

# ggplot measures text and lines in mm; Nature specifies points.
pt_text <- function(pt) pt / ggplot2::.pt             # geom_text(size = ...)
pt_line <- function(pt) pt * 96 / 72 / ggplot2::.pt   # linewidth = ...
pt_stroke <- function(pt) pt / (ggplot2::.stroke / 2 * 72 / 96)   # geom_point(stroke = ...) outline in pt

# ---- The font: Arial or Helvetica, checked before anything is drawn ----
# The fonts Nature accepts, as a PDF names them (ArialMT, Arial-BoldMT, Helvetica-Bold).
# The Font row of nature_check() and the PDF audit of save_nature() use this one pattern.
NATURE_FONT_RE <- "^(Arial|Helvetica)"

# PDF device with embedded, editable TrueType text: cairo_pdf where it works
# (Windows, Linux, most Macs); otherwise the built-in macOS Quartz PDF device.
nature_pdf_device <- function(family = FONT) {
  ok <- tryCatch({
    f <- tempfile(fileext = ".pdf")
    grDevices::cairo_pdf(f, width = 1, height = 1)
    on.exit(grDevices::dev.off(), add = TRUE)
    grid::grid.text("x", gp = grid::gpar(fontfamily = family))
    TRUE
  }, error = function(e) FALSE, warning = function(w) FALSE)
  if (ok) return(grDevices::cairo_pdf)
  if (Sys.info()[["sysname"]] == "Darwin")
    return(function(filename, width, height, bg = "white", ...)
      grDevices::quartz(type = "pdf", file = filename, width = width,
                        height = height, bg = bg))
  stop("D2F-E6001: ", "No PDF device can embed ", family, ": install Cairo support or use the SVG.")
}

# The family the kit asks for: Arial, else Helvetica (the first one installed). With
# neither installed it still asks for Arial, so that font_used() sees what the computer
# puts in its place. TEST ONLY: the environment variable DATA2FIG_TEST_FONT_SUBSTITUTE
# names an installed font that stands in for Arial, as Linux substitutes Liberation Sans
# for a missing Arial, so that a computer that has Arial can show the stop below
# (tests/broken/src/no_arial_prekit.R). Never set it for a real figure.
nature_font <- function() {
  test_sub <- Sys.getenv("DATA2FIG_TEST_FONT_SUBSTITUTE")
  if (nzchar(test_sub)) return(test_sub)
  hit <- intersect(c("Arial", "Helvetica"), unique(systemfonts::system_fonts()$family))
  if (length(hit)) hit[1] else "Arial"
}

# The font the figure will really be set in. Asking for Arial is not getting it: without
# Arial, Linux sets the text in Liberation Sans, and the PDF audit (which reads the
# embedded font) would then block the save after every other check had passed. Both
# places that choose a font are asked: systemfonts (PNG, TIFF and SVG, and the text
# measurements of the checks) and the PDF device (a two-word test PDF, read back the way
# the PDF audit reads the figure). The result is kept per family; nature_check()'s Font
# row reports it, so the check table and the PDF audit cannot disagree.
font_used <- local({
  seen <- list()
  function(family = FONT) {
    if (!is.null(seen[[family]])) return(seen[[family]])
    preview <- tryCatch({
      m <- if (exists("match_fonts", envir = asNamespace("systemfonts"), inherits = FALSE))
        systemfonts::match_fonts(family) else suppressWarnings(systemfonts::match_font(family))
      i <- systemfonts::font_info(path = m$path[[1]], index = m$index[[1]])
      if (nzchar(i$name[1])) i$name[1] else i$family[1]
    }, error = function(e) NA_character_)
    pdf <- tryCatch(suppressWarnings({
      f <- tempfile(fileext = ".pdf")
      nature_pdf_device(family)(f, width = 1, height = 0.5, bg = "white")
      tryCatch({
        grid::grid.text("Ag", x = 0.3, gp = grid::gpar(fontfamily = family))
        grid::grid.text("Ag", x = 0.7, gp = grid::gpar(fontfamily = family, fontface = "bold"))
      }, finally = grDevices::dev.off())
      unique(sub("^[A-Z]{6}\\+", "", pdftools::pdf_fonts(f)$name))
    }), error = function(e) character())
    pre_ok <- !is.na(preview) && grepl(NATURE_FONT_RE, preview)
    ok <- pre_ok && length(pdf) > 0 && all(grepl(NATURE_FONT_RE, pdf))
    bad <- unique(c(pdf[!grepl(NATURE_FONT_RE, pdf)], if (!pre_ok && !is.na(preview)) preview))
    detail <- if (ok) sprintf("%s (the PDF embeds %s)", family, paste(pdf, collapse = ", ")) else
      sprintf("the text would be set in %s, not Arial or Helvetica (PDF: %s; PNG and SVG: %s)",
              if (length(bad)) bad[1] else "no font at all",
              if (length(pdf)) paste(pdf, collapse = ", ") else "no font embedded",
              if (is.na(preview)) "no font found" else preview)
    res <- list(family = family, ok = ok, pdf = pdf, preview = preview, bad = bad, detail = detail)
    seen[[family]] <<- res
    res
  }
})

# DATA2FIG_CHECK_WITHOUT_ARIAL=1, for a sandbox without Arial where no font can be
# installed (e.g. a Linux container): the figure is drawn in the substitute font so that
# every other check runs. The Font row and the PDF font audit still fail and nothing is
# saved; the figure is checked for the font when it runs on a computer with Arial.
check_without_arial <- function()
  tolower(Sys.getenv("DATA2FIG_CHECK_WITHOUT_ARIAL")) %in% c("1", "true", "yes")

FONT <- nature_font()
local({
  fu <- font_used(FONT)
  if (fu$ok) return(invisible())
  cat(sprintf("\nFont check (before drawing):\n Font  FAIL  %s\n\n", fu$detail))
  if (check_without_arial()) {
    message("DATA2FIG_CHECK_WITHOUT_ARIAL is set: the figure is drawn in ", if (length(fu$bad)) fu$bad[1] else "this font",
            " so that every other check runs. The Font row and the PDF font audit will fail and nothing will ",
            "be saved. Text is measured in this font: Liberation Sans has Arial's widths, other fonts do not, ",
            "so with them a text-width failure (cut off, overlap, labels inside) may come from the font.")
    return(invisible())
  }
  stop("D2F-E6001: ", paste0(
    "This computer would set the text in ", if (length(fu$bad)) fu$bad[1] else "no font at all",
    ", not Arial or Helvetica (Arial is missing, or the PDF device cannot use it). Nature accepts only ",
    "Arial or Helvetica, so the kit stops before drawing: nothing was drawn and nothing was saved. ",
    "The figure itself is fine; the font is missing from the computer. ",
    "Install Arial, restart R and run the script again. macOS and Windows include Arial; if it is ",
    "missing or switched off, restore it (macOS: Font Book > File > Restore Standard Fonts; Windows: ",
    "Settings > Personalisation > Fonts). Linux: install the Microsoft core fonts package of the ",
    "distribution (Debian and Ubuntu: sudo apt install ttf-mscorefonts-installer; Arch: ttf-ms-fonts), ",
    "or copy Arial's .ttf files into ~/.local/share/fonts and run fc-cache -f."), call. = FALSE)
})

## ---- 2. Colour-blind-safe palette ----------------------------------------
# Okabe-Ito colours (Wong, Nature Methods 8, 441; 2011) plus a grey ramp.
# One neutral family + one signal colour + at most one accent per figure.
nature_pal <- c(
  ink = "#1A1A1A", grey_dark = "#555555", grey_mid = "#8C8C8C",
  grey_light = "#CCCCCC", grey_pale = "#F2F2F2",
  blue = "#0072B2", orange = "#E69F00", green = "#009E73",
  vermillion = "#D55E00", sky = "#56B4E9", purple = "#CC79A7",
  yellow = "#F0E442"
)
# Series order: the first five are told apart at a glance. Sky blue comes sixth, after
# reddish purple, because next to blue it reads as a second blue (CIEDE2000 22 in normal
# vision; purple is at least 37 from the first four).
nature_series <- unname(nature_pal[c("blue", "orange", "green", "vermillion",
                                     "purple", "sky", "yellow")])
scale_colour_nature <- function(...) scale_colour_manual(values = nature_series, ...)
scale_fill_nature   <- function(...) scale_fill_manual(values = nature_series, ...)
tint <- function(col, amount = 0.6) {          # mix a colour with white
  m <- grDevices::col2rgb(col) / 255
  grDevices::rgb(t(m + (1 - m) * amount))
}

## ---- 2b. Negative numbers: a true minus sign -------------------------------
# Nature sets a negative number with a minus sign (U+2212), never a hyphen ("-20").
# The kit's continuous scales below (x, y, colour, fill, size, alpha, linewidth), which
# are also the ones ggplot2 uses when a script names no scale, pass every label through
# true_minus(), whatever the labels setting is (none, a function such as
# scales::label_comma(), or text). label_minus() formats numbers with a true minus for
# labels built by hand (geom_text, the legend). save_nature() blocks a hyphen used as a
# minus anywhere in the rendered figure, so text made some other way is caught too.
MINUS <- "\u2212"
true_minus <- function(s) {        # "-20" -> minus 20; "IL-6", "1-5" and "1e-04" are left alone
  if (!is.character(s)) return(s)  # plotmath expressions are left as they are
  gsub("(^|[^[:alnum:]])-([.]?[0-9])", paste0("\\1", MINUS, "\\2"), s)
}
label_minus <- function(..., big.mark = "")
  scales::label_number(..., big.mark = big.mark, style_negative = "minus")
minus_labels <- function(sc) {
  if (!inherits(sc, c("ScaleContinuous", "ScaleBinned")) || is.null(sc$labels)) return(sc)
  lab <- sc$labels
  f <- if (inherits(lab, "waiver")) {
    tr <- if (is.function(sc$get_transformation)) sc$get_transformation() else sc$trans
    tr$format
  } else if (is.function(lab)) lab
  sc$labels <- if (is.null(f)) true_minus(lab) else function(x) true_minus(f(x))
  sc
}
minus_scale <- function(name) {
  f <- getExportedValue("ggplot2", name)
  function(...) minus_labels(f(...))
}
for (.s in c(outer(c("scale_x_", "scale_y_"), c("continuous", "log10", "sqrt", "reverse", "binned"), paste0),
             outer(c("scale_colour_", "scale_color_", "scale_fill_"),
                   c("continuous", "gradient", "gradient2", "gradientn", "distiller", "viridis_c",
                     "binned", "steps", "steps2", "stepsn", "fermenter", "viridis_b"), paste0),
             "scale_size", "scale_size_continuous", "scale_size_area", "scale_size_binned", "scale_radius",
             "scale_alpha", "scale_alpha_continuous", "scale_linewidth", "scale_linewidth_continuous"))
  if (.s %in% getNamespaceExports("ggplot2")) assign(.s, minus_scale(.s))
rm(.s)

## ---- 3. Theme (data plots) and canvas (schematics) ------------------------
theme_nature <- function(base_pt = NATURE$text_pt, family = FONT) {
  theme_classic(base_size = base_pt, base_family = family) +
    theme(
      line         = element_line(linewidth = pt_line(0.5), colour = nature_pal[["ink"]]),
      axis.line    = element_line(linewidth = pt_line(0.5), colour = nature_pal[["ink"]]),
      axis.ticks   = element_line(linewidth = pt_line(0.5), colour = nature_pal[["ink"]]),
      axis.ticks.length = unit(1, "mm"),
      axis.text    = element_text(size = NATURE$small_pt, colour = nature_pal[["ink"]]),
      axis.title   = element_text(size = base_pt, colour = nature_pal[["ink"]]),
      legend.title = element_text(size = NATURE$small_pt),
      legend.text  = element_text(size = NATURE$small_pt),
      legend.key.size   = unit(3, "mm"),
      legend.background = element_blank(),
      strip.background  = element_blank(),
      strip.text   = element_text(size = base_pt, face = "bold"),
      plot.title   = element_text(size = base_pt, face = "bold", hjust = 0),
      plot.tag     = element_text(size = NATURE$tag_pt, face = "bold"),
      panel.grid   = element_blank(),
      plot.margin  = margin(1, 1, 1, 1, "mm")
    )
}

# A blank drawing area measured in millimetres of the FINAL figure:
# x runs 0..width_mm and y runs 0..height_mm, so every size is physical.
nature_canvas <- function(width_mm, height_mm) {
  ggplot() +
    coord_fixed(xlim = c(0, width_mm), ylim = c(0, height_mm),
                expand = FALSE, clip = "off") +
    theme_void(base_size = NATURE$text_pt, base_family = FONT) +
    theme(plot.margin = margin(0, 0, 0, 0),
          plot.background = element_rect(fill = "white", colour = NA))
}

# Text placed in mm with its size in pt; parse = TRUE allows italic(n) etc.
mm_text <- function(x, y, label, pt = NATURE$text_pt, parse = FALSE,
                    hjust = 0.5, vjust = 0.5, fontface = "plain",
                    colour = nature_pal[["ink"]]) {
  annotate("text", x = x, y = y, label = label, size = pt_text(pt),
           parse = parse, hjust = hjust, vjust = vjust, family = FONT,
           fontface = fontface, colour = colour)
}

# Rich text placed in mm (ggtext markdown: *italic*, md_sub(), md_sup()); installs
# ggtext on first use. Use it for labels that mix styles, e.g. "*q*" + md_sub("0").
mm_rich <- function(x, y, label, pt = NATURE$text_pt, hjust = 0.5, vjust = 0.5,
                    colour = nature_pal[["ink"]]) {
  if (!requireNamespace("ggtext", quietly = TRUE))
    install.packages("ggtext", repos = cran_repos())
  annotate(ggtext::GeomRichText, x = x, y = y, label = label, size = pt_text(pt),
           hjust = hjust, vjust = vjust, family = FONT, colour = colour, fill = NA,
           label.colour = NA, label.padding = grid::unit(0, "pt"))
}

# ggtext's rich-text layers look their font up by name themselves, so a label written without
# family = FONT falls back to the system's "sans": Arial on macOS and Windows, often Nimbus Sans
# on Linux, where the PDF audit then refuses the figure. Give those layers FONT by default.
if (requireNamespace("ggtext", quietly = TRUE))
  for (g in intersect(c("GeomRichText", "GeomTextBox"), getNamespaceExports("ggtext")))
    ggplot2::update_geom_defaults(getExportedValue("ggtext", g), list(family = FONT))

# Rounded rectangles as polygons (no extra package needed).
round_boxes <- function(x, y, w, h, r = 0.7, n = 8) {
  y <- rep_len(y, length(x)); w <- rep_len(w, length(x)); h <- rep_len(h, length(x))
  a <- seq(0, pi / 2, length.out = n)
  do.call(rbind, lapply(seq_along(x), function(i) {
    cx <- x[i] + c(1, -1, -1, 1) * (w[i] / 2 - r)
    cy <- y[i] + c(1, 1, -1, -1) * (h[i] / 2 - r)
    data.frame(
      x  = c(cx[1] + r * cos(a), cx[2] + r * cos(a + pi / 2),
             cx[3] + r * cos(a + pi), cx[4] + r * cos(a + 3 * pi / 2)),
      y  = c(cy[1] + r * sin(a), cy[2] + r * sin(a + pi / 2),
             cy[3] + r * sin(a + pi), cy[4] + r * sin(a + 3 * pi / 2)),
      id = i)
  }))
}

# Width of text in mm of the design (pt in design units, as everywhere in section 5);
# in document mode the text is set larger, so its width is measured at that size and
# given back in design mm.
text_width_mm <- function(label, pt, bold = FALSE) {
  sp <- fig_spec()
  if (sp$zoom == 1) return(text_width_raw(label, pt, bold))
  text_width_raw(label, sp$text(pt), bold) / sp$zoom
}
# Width of text in printed mm at printed pt (handles the systemfonts 1.2 change from
# `bold` to `weight`).
text_width_raw <- function(label, pt, bold = FALSE) {
  bold <- rep_len(bold, length(label)); pt <- rep_len(pt, length(label))
  has_weight <- "weight" %in% names(formals(systemfonts::string_width))
  vapply(seq_along(label), function(i) {
    w <- if (has_weight)
      systemfonts::string_width(label[i], family = FONT, size = pt[i], res = 720,
                                weight = if (bold[i]) "bold" else "normal")
    else systemfonts::string_width(label[i], family = FONT, size = pt[i], res = 720, bold = bold[i])
    as.numeric(w) * 25.4 / 720     # 720 dpi: systemfonts rounds to whole pixels
  }, numeric(1))
}

# TRUE for each character the figure font can draw (a missing glyph would be
# replaced by another font, which the PDF audit rejects).
has_glyph <- function(chars) {
  systemfonts::glyph_info(chars, family = FONT)$index != 0
}

# P values. fmt_p() gives plain text for legends ("0.0013", "1.3 x 10^-25" with
# Unicode superscripts, fine in a text file); p_rich() gives markup for a
# ggtext::geom_richtext() label in the figure, with the exponent set at 5 pt so it
# never falls below Nature's floor (plotmath ^ would render at 4.9 pt).
fmt_p <- function(p, digits = 2) {
  vapply(p, function(x) {
    if (x >= 0.001) return(formatC(signif(x, digits), digits = digits, format = "fg", flag = "#"))
    e <- floor(log10(x)); m <- signif(x / 10^e, digits)
    sup <- chartr("-0123456789", "\u207b\u2070\u00b9\u00b2\u00b3\u2074\u2075\u2076\u2077\u2078\u2079", as.character(e))
    paste0(formatC(m, digits = digits, format = "fg", flag = "#"), " \u00d7 10", sup)
  }, character(1))
}
p_rich <- function(p, digits = 2, prefix = "*P* = ") {
  vapply(p, function(x) {
    if (x >= 0.001) return(paste0(prefix, formatC(signif(x, digits), digits = digits, format = "fg", flag = "#")))
    e <- floor(log10(x)); m <- signif(x / 10^e, digits)
    paste0(prefix, formatC(m, digits = digits, format = "fg", flag = "#"), " \u00d7 10",
           "<sup style='font-size:", fig_spec()$text(5), "pt'>", sub("-", "\u2212", as.character(e)), "</sup>")
  }, character(1))
}

# Shapes for logic diagrams (all coordinates in mm on a nature_canvas()).
circle_df <- function(x, y, r, n = 72) {
  a <- seq(0, 2 * pi, length.out = n)
  data.frame(x = x + r * cos(a), y = y + r * sin(a))
}
# Filled triangular arrowhead with its tip at (x, y), pointing along angle (degrees).
arrow_head <- function(x, y, angle, len = 1.3, width = 1) {
  a <- angle * pi / 180
  bx <- x - len * cos(a); by <- y - len * sin(a)
  data.frame(x = c(x, bx + width / 2 * sin(a), bx - width / 2 * sin(a)),
             y = c(y, by - width / 2 * cos(a), by + width / 2 * cos(a)))
}
# Quadratic Bezier from (x0, y0) to (x1, y1); bend > 0 bows to the left of the
# direction of travel. The end tangent angle (for arrow_head) is in attr "angle".
curve_df <- function(x0, y0, x1, y1, bend = 0.3, n = 60) {
  mx <- (x0 + x1) / 2; my <- (y0 + y1) / 2
  cx <- mx - bend * (y1 - y0); cy <- my + bend * (x1 - x0)
  t <- seq(0, 1, length.out = n)
  d <- data.frame(x = (1 - t)^2 * x0 + 2 * (1 - t) * t * cx + t^2 * x1,
                  y = (1 - t)^2 * y0 + 2 * (1 - t) * t * cy + t^2 * y1)
  attr(d, "angle") <- atan2(y1 - cy, x1 - cx) * 180 / pi
  d
}

# Directed edge between two circular nodes (centres x0,y0 and x1,y1, radii r0, r1),
# straight (bend = 0) or curved. Returns list(line = path, head = arrowhead polygon):
# the path starts on the first circle, the arrow tip touches the second circle, and
# the line stops at the base of the head so it never shows past the tip.
edge_arrow <- function(x0, y0, x1, y1, r0, r1, bend = 0, len = 1.3, width = 1, n = 400) {
  d <- curve_df(x0, y0, x1, y1, bend = bend, n = n)
  d0 <- sqrt((d$x - x0)^2 + (d$y - y0)^2); d1 <- sqrt((d$x - x1)^2 + (d$y - y1)^2)
  i0 <- which(d0 >= r0)[1]; i1 <- max(which(d1 >= r1))
  tip <- d[i1, ]
  far <- sqrt((d$x - tip$x)^2 + (d$y - tip$y)^2) >= len
  base <- max(which(far & seq_len(nrow(d)) < i1))     # last point before the tip, len away
  ang <- atan2(tip$y - d$y[base], tip$x - d$x[base]) * 180 / pi
  list(line = d[i0:base, ], head = arrow_head(tip$x, tip$y, ang, len, width))
}
# Self-loop on a circular node (centre x,y, radius r) pointing out at `angle`
# degrees (90 = above). Returns list(line, head, label_x, label_y).
self_loop <- function(x, y, r, angle = 90, size = 0.6, len = 1.3, width = 1, n = 400) {
  a <- angle * pi / 180; rl <- size * r; dc <- r + 0.55 * rl
  cx <- x + dc * cos(a); cy <- y + dc * sin(a)
  t <- seq(a - pi, a + pi, length.out = n)          # start on the node side
  px <- cx + rl * cos(t); py <- cy + rl * sin(t)
  out <- which(sqrt((px - x)^2 + (py - y)^2) > r)
  path <- data.frame(x = px[out], y = py[out])      # arc outside the node, anticlockwise
  tip <- path[nrow(path), ]
  base <- max(which(sqrt((path$x - tip$x)^2 + (path$y - tip$y)^2) >= len))
  ang <- atan2(tip$y - path$y[base], tip$x - path$x[base]) * 180 / pi
  list(line = path[seq_len(base), ], head = arrow_head(tip$x, tip$y, ang, len, width),
       label_x = cx + (rl + 1.6) * cos(a), label_y = cy + (rl + 1.6) * sin(a))
}

# Superscripts and subscripts that stay at or above 5 pt (Arial lacks a superscript
# minus and subscript digits, and plotmath scripts render at 70 %). Use the result
# inside ggtext: ggtext::geom_richtext() labels, or element_markdown() axis titles,
# e.g. labs(y = paste0("Rate (counts min", md_sup("\u22121"), ")")) +
#      theme(axis.title.y = ggtext::element_markdown()).
# (pt is in design units; in document mode the label gets the printed size, + 3 pt.)
md_sup <- function(x, pt = 5) sprintf("<sup style='font-size:%gpt'>%s</sup>", fig_spec()$text(pt), x)
md_sub <- function(x, pt = 5.5) sprintf("<sub style='font-size:%gpt'>%s</sub>", fig_spec()$text(pt), x)

# Size of the plotting panel(s) in mm when `plot` is drawn at width_mm x height_mm
# (needed to keep marks a fixed distance apart, size swarms, or fit coord_fixed).
# In document mode the plot is measured as printed and the result given in design mm.
panel_size_mm <- function(plot, width_mm, height_mm) {
  sp <- fig_spec()
  if (sp$zoom == 1) return(panel_size_raw(plot, width_mm, height_mm))
  r <- panel_size_raw(zoom_plot(plot, sp), width_mm * sp$zoom, height_mm * sp$zoom)
  lapply(r, function(v) v / sp$zoom)
}
panel_size_raw <- function(plot, width_mm, height_mm) {
  ragg::agg_png(tempfile(fileext = ".png"), width = width_mm, height = height_mm, units = "mm", res = 72)
  on.exit(grDevices::dev.off())
  g <- ggplotGrob(plot)
  split <- function(u, total) {
    nul <- grid::unitType(u) == "null"
    fixed <- sum(grid::convertWidth(u[!nul], "mm", valueOnly = TRUE))
    w <- as.numeric(u); w[!nul] <- 0
    (total - fixed) * w / sum(w)
  }
  hs <- g$heights; hs_fixed <- grid::unitType(hs) != "null"
  h_fixed <- sum(grid::convertHeight(hs[hs_fixed], "mm", valueOnly = TRUE))
  hw <- as.numeric(hs); hw[hs_fixed] <- 0
  wd <- split(g$widths, width_mm); ht <- (height_mm - h_fixed) * hw / sum(hw)
  list(width_mm = wd[wd > 0], height_mm = ht[ht > 0])
}

# Breaks and limits for a continuous axis: the axis ends at a labelled tick at most
# `max_over` (10 %) of the data range beyond the data at each end. Use as
# scale_x_continuous(breaks = a$breaks, limits = a$limits, expand = c(0, 0)).
nice_axis <- function(x, n = 5, max_over = 0.1, include_zero = FALSE) {
  r <- range(c(x, if (include_zero) 0), na.rm = TRUE); span <- diff(r)
  if (span == 0) span <- abs(r[1]) + 1
  for (k in c(n, n + 1, n - 1, n + 2, n + 3, 3)) {
    b <- pretty(r, n = k)
    if ((r[1] - min(b)) / span <= max_over && (max(b) - r[2]) / span <= max_over && length(b) >= 3) {
      lim <- range(b); pad <- 0.02 * diff(lim)        # marks exactly at a limit would be cut in half
      if (r[2] >= lim[2]) lim[2] <- lim[2] + pad
      if (r[1] <= lim[1] && !(include_zero && lim[1] == 0)) lim[1] <- lim[1] - pad
      return(list(breaks = b, limits = lim))
    }
  }
  b <- pretty(r, n = n); b <- b[b >= r[1] & b <= r[2]]
  list(breaks = b, limits = r + c(-0.02, 0.02) * span)   # fallback: ticks inside the data
}

# Data input for the two modes. SQL mode: a DuckDB connection with a view or table
# `raw_data` (the demo data frame registered directly, or the user's CSV). R mode:
# the demo data frame, or the CSV read with the same missing-value rules.
duck_raw <- function(demo_df = NULL, file = NULL) {
  for (p in c("DBI", "duckdb"))
    if (!requireNamespace(p, quietly = TRUE))
      install.packages(p, repos = cran_repos())
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  if (is.null(file)) duckdb::duckdb_register(con, "raw_data", demo_df)
  else DBI::dbExecute(con, sprintf(
    "CREATE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''])",
    gsub("'", "''", normalizePath(file))))
  con
}
read_input <- function(demo_df = NULL, file = NULL) {
  if (is.null(file)) demo_df else read.csv(file, na.strings = c("NA", ""))
}

# Graph drawing on a nature_canvas() (all in mm).
# layout_circle(): n points on a circle, first at the top, clockwise.
layout_circle <- function(n, cx, cy, radius, start = 90) {
  a <- (start - 360 * (seq_len(n) - 1) / n) * pi / 180
  data.frame(x = cx + radius * cos(a), y = cy + radius * sin(a))
}
# draw_graph(): nodes = data.frame(id, x, y, label[, fill]); edges = data.frame(from, to
# [, weight][, highlight][, bend]). Undirected edges are straight and trimmed at the node
# circles; directed edges use edge_arrow(). Highlighted edges are drawn in `accent` at
# 1 pt, the others in grey at 0.5 pt. Weights sit beside the edge midpoint, never on it.
draw_graph <- function(nodes, edges, r = 3, directed = FALSE, accent = nature_pal[["blue"]],
                       label_pt = NATURE$text_pt, weight_pt = NATURE$small_pt) {
  ink <- nature_pal[["ink"]]; L <- list()
  if (is.null(edges$highlight)) edges$highlight <- rep(FALSE, nrow(edges))   # rep: a graph may have no edges
  if (is.null(edges$bend)) edges$bend <- rep(0, nrow(edges))
  pos <- function(id) nodes[match(id, nodes$id), c("x", "y")]
  ord <- order(edges$highlight)                       # highlighted edges on top
  for (k in ord) {
    a <- pos(edges$from[k]); b <- pos(edges$to[k])
    col <- if (edges$highlight[k]) accent else nature_pal[["grey_mid"]]
    lw <- pt_line(if (edges$highlight[k]) 1 else 0.5)
    if (directed) {
      e <- edge_arrow(a$x, a$y, b$x, b$y, r, r, bend = edges$bend[k])
      L[[length(L) + 1]] <- annotate("path", x = e$line$x, y = e$line$y, colour = col, linewidth = lw)
      L[[length(L) + 1]] <- annotate("polygon", x = e$head$x, y = e$head$y, fill = col, colour = NA)
      mid <- curve_df(a$x, a$y, b$x, b$y, bend = edges$bend[k], n = 3)[2, ]
    } else {
      d <- sqrt((b$x - a$x)^2 + (b$y - a$y)^2); ux <- (b$x - a$x) / d; uy <- (b$y - a$y) / d
      L[[length(L) + 1]] <- annotate("segment", x = a$x + r * ux, y = a$y + r * uy,
                                     xend = b$x - r * ux, yend = b$y - r * uy, colour = col, linewidth = lw)
      mid <- data.frame(x = (a$x + b$x) / 2, y = (a$y + b$y) / 2)
    }
    if (!is.null(edges$weight) && !is.na(edges$weight[k])) {
      dx <- b$x - a$x; dy <- b$y - a$y; d <- sqrt(dx^2 + dy^2)
      nx <- -dy / d; ny <- dx / d                      # unit normal; put the label above/left
      if (ny < 0 || (ny == 0 && nx < 0)) { nx <- -nx; ny <- -ny }
      L[[length(L) + 1]] <- mm_text(mid$x + 1.5 * nx, mid$y + 1.5 * ny, edges$weight[k], pt = weight_pt)
    }
  }
  fills <- if (is.null(nodes$fill)) rep("white", nrow(nodes)) else nodes$fill
  for (i in seq_len(nrow(nodes))) {
    c1 <- circle_df(nodes$x[i], nodes$y[i], r)
    L[[length(L) + 1]] <- annotate("polygon", x = c1$x, y = c1$y, fill = fills[i], colour = ink,
                                   linewidth = pt_line(0.5))
  }
  c(L, list(mm_text(nodes$x, nodes$y, nodes$label, pt = label_pt)))
}

## ---- 3b. Document mode: the design printed larger -------------------------
# zoom_plot() returns a copy of a ggplot or patchwork in which every length is
# multiplied by sp$zoom and every text size mapped by sp$text() (see DOC above):
# theme text, lines, ticks, margins and spacing; the size, linewidth and stroke of
# every mark (set, mapped or default) and of the parameter lists of ggplot2 4 (box-plot
# medians, whiskers, outliers, crossbar middles), legend keys (once, so a size key
# matches the marks it explains; override.aes too), colour-bar ticks, arrows, label
# padding and absolute patchwork widths. Coordinates on a nature_canvas() stay in design mm, so
# a canvas grows with the page. nature_check(), save_nature() and panel_size_mm()
# call it in document mode; section 5 never needs to.
zoom_unit <- function(u, s) {
  if (!grid::is.unit(u)) return(u)
  ty <- grid::unitType(u)
  absolute <- ty %in% c("mm", "cm", "inches", "points", "bigpts", "picas", "dida", "cicero", "scaledpts")
  if (all(absolute)) return(u * s)
  if (!any(absolute)) return(u)
  do.call(grid::unit.c, lapply(seq_along(u), function(i) if (absolute[i]) u[i] * s else u[i]))
}
zoom_theme <- function(th, s, f, complete = TRUE) {
  if (!inherits(th, "theme") || !length(th)) return(th)
  num <- function(v) is.numeric(v) && length(v) == 1 && !inherits(v, "rel") && !is.na(v)
  out <- th
  for (nm in names(th)) {
    e <- th[[nm]]
    if (is.null(e) || inherits(e, c("element_blank", "ggplot2::element_blank", "ggplot2::element_geom"))) next
    props <- if (inherits(e, "S7_object")) S7::prop_names(e) else names(e)
    if (inherits(e, "element_text")) {
      sz <- if (complete) tryCatch(calc_element(nm, th)$size, error = function(err) NULL) else e$size
      if (num(sz)) e$size <- f(sz)
      for (a in intersect(c("margin", "padding", "r"), props))      # padding, r: ggtext boxes
        if (grid::is.unit(e[[a]])) e[[a]] <- zoom_unit(e[[a]], s)
    } else if (inherits(e, c("element_line", "element_rect", "element_polygon", "element_point"))) {
      for (a in intersect(c("linewidth", "size", "stroke"), props))
        if (num(e[[a]])) e[[a]] <- e[[a]] * s
      if (inherits(e, "element_line") && inherits(e$arrow, "arrow")) {
        ar <- e$arrow; ar$length <- zoom_unit(ar$length, s); e$arrow <- ar
      }
    } else if (grid::is.unit(e)) e <- zoom_unit(e, s)
    else next
    out[[nm]] <- e
  }
  out
}
# TRUE when legend keys pass through the layer's compute_geom_2() before they are drawn
# (ggplot2 4: GuideLegend$get_layer_key() calls it), so zoom_layer() has already enlarged
# them; older ggplot2 builds keys from the geom defaults and they are enlarged when drawn.
legend_keys_via_geom2 <- function() {
  f <- tryCatch(environment(ggplot2::GuideLegend$get_layer_key)$f, error = function(err) NULL)
  is.function(f) && any(grepl("compute_geom_2", deparse(f), fixed = TRUE))
}
zoom_guide <- function(g, s, f, keys_zoomed = legend_keys_via_geom2()) {
  # a colour bar named by a string is the default guide_colourbar(), made here so that
  # its tick width can be enlarged
  if (is.character(g) && length(g) == 1 && g %in% c("colourbar", "colorbar")) g <- ggplot2::guide_colourbar()
  if (!inherits(g, "Guide")) return(g)
  pr <- g$params
  if (inherits(pr$theme, "theme")) pr$theme <- zoom_theme(pr$theme, s, f, complete = FALSE)
  # colour-bar ticks and frame: absolute line widths kept in the guide, not in the theme
  for (k in intersect(c("default_ticks", "default_frame"), names(pr))) {
    e <- pr[[k]]
    if (inherits(e, c("element_line", "element_rect")) && is.numeric(e$linewidth) && length(e$linewidth) == 1) {
      e$linewidth <- e$linewidth * s; pr[[k]] <- e
    }
  }
  # override.aes replaces key values after compute_geom_2() has enlarged them, so its
  # sizes are enlarged here (x 1.5; a text key's size, too, is scaled, not + 3 pt)
  if (keys_zoomed && length(pr$override.aes))
    for (a in c("size", "linewidth", "stroke", "segment.size", "segment.linewidth", "point.size"))
      if (is.numeric(pr$override.aes[[a]])) pr$override.aes[[a]] <- pr$override.aes[[a]] * s
  g2 <- ggproto(NULL, g); g2$params <- pr
  g2
}
zoom_layer <- function(l, s, f, keys_zoomed = legend_keys_via_geom2()) {
  text <- inherits(l$geom, c("GeomText", "GeomLabel", "GeomRichText", "GeomTextBox",
                             "GeomTextRepel", "GeomLabelRepel"))
  zoom_data <- function(d) {
    if (!is.data.frame(d) || !nrow(d)) return(d)
    if (is.numeric(d$size)) {
      if (text) {
        pt <- text_size_pt(d$size, l)
        d$size <- ifelse(!is.na(pt) & pt > 0, d$size * f(pt) / pt, d$size)
      } else d$size <- d$size * s
    }
    for (a in c("linewidth", "stroke", "segment.size", "segment.linewidth", "point.size"))
      if (is.numeric(d[[a]])) d[[a]] <- d[[a]] * s
    d
  }
  if (inherits(l$geom, "GeomBlank")) return(l)
  l2 <- ggproto(NULL, l, compute_geom_2 = function(self, data, ...)
    zoom_data(ggproto_parent(l, self)$compute_geom_2(data, ...)))
  # legend keys: enlarged once, by compute_geom_2() above (ggplot2 4) or when drawn (older)
  key <- l$geom$draw_key
  if (!keys_zoomed && is.function(key))
    l2$geom <- ggproto(NULL, l$geom, draw_key = function(data, params, size) key(zoom_data(data), params, size))
  gp <- l$geom_params
  for (nm in names(gp)) {
    if (is.symbol(gp[[nm]])) next    # an argument left unset, e.g. the deprecated fatten in ggplot2 4
    v <- gp[[nm]]
    if (inherits(v, "arrow")) { v$length <- zoom_unit(v$length, s); gp[[nm]] <- v }
    else if (grid::is.unit(v)) gp[[nm]] <- zoom_unit(v, s)
    else if (is.numeric(v) && length(v) == 1 && grepl("(linewidth|[.]size|[.]stroke)$", nm)) gp[[nm]] <- v * s
    else if (is.list(v) && grepl("_gp$", nm)) {    # ggplot2 4 lists: median_gp, whisker_gp, box_gp, outlier_gp, middle_gp, ...
      for (a in intersect(c("linewidth", "size", "stroke"), names(v))) if (is.numeric(v[[a]])) v[[a]] <- v[[a]] * s
      gp[[nm]] <- v
    }
  }
  l2$geom_params <- gp
  l2
}
zoom_plot <- function(p, sp = fig_spec()) {
  if (sp$zoom == 1 || !inherits(p, "ggplot")) return(p)
  s <- sp$zoom; f <- sp$text; kz <- legend_keys_via_geom2()
  q <- p
  if (inherits(p, "patchwork")) {
    pa <- p$patches
    pa$plots <- lapply(pa$plots, zoom_plot, sp = sp)
    for (k in c("widths", "heights")) if (grid::is.unit(pa$layout[[k]])) pa$layout[[k]] <- zoom_unit(pa$layout[[k]], s)
    if (inherits(pa$annotation$theme, "theme"))
      pa$annotation$theme <- zoom_theme(pa$annotation$theme, s, f, complete = FALSE)
    q$patches <- pa
  }
  q$layers <- lapply(p$layers, zoom_layer, s = s, f = f, keys_zoomed = kz)
  th <- tryCatch(ggplot2::complete_theme(p$theme), error = function(err)     # ggplot2 < 3.5
    if (isTRUE(attr(p$theme, "complete"))) p$theme else theme_get() + p$theme)
  q$theme <- zoom_theme(th, s, f)
  sc <- p$scales$clone()
  for (i in seq_along(sc$scales)) {
    g <- sc$scales[[i]]$guide
    if (inherits(g, "Guide") || (is.character(g) && length(g) == 1 && g %in% c("colourbar", "colorbar"))) {
      one <- sc$scales[[i]]$clone(); one$guide <- zoom_guide(g, s, f, keys_zoomed = kz); sc$scales[[i]] <- one
    }
  }
  q$scales <- sc
  if (length(p$guides$guides)) {
    gs <- ggproto(NULL, p$guides); gs$guides <- lapply(p$guides$guides, zoom_guide, s = s, f = f, keys_zoomed = kz)
    q$guides <- gs
  }
  q
}

## ---- 4. Check and save ---------------------------------------------------
# Plain-text version of a plotmath label, used only to measure its width.
plain_label <- function(s) {
  s <- gsub("italic\\(([^)]*)\\)|bold\\(([^)]*)\\)", "\\1\\2", s)
  s <- gsub("%\\*%", " x ", s)
  s <- gsub("~~?", " ", s)
  s <- gsub("[\"*]", "", s)
  gsub("-", " - ", s, fixed = TRUE)
}

# ---- Colour helpers for the colour rules ----
# The colour a mark really shows on white paper: alpha (from the colour or the
# layer) is composited over white.
flat_colour <- function(cols, alpha = 1) {
  if (!length(cols)) return(character())
  alpha <- rep_len(if (is.null(alpha)) 1 else alpha, length(cols))
  ok <- !is.na(cols) & cols != "transparent"
  cols <- as.character(cols[ok]); alpha <- alpha[ok]; alpha[is.na(alpha)] <- 1
  valid <- vapply(cols, function(x) !inherits(try(grDevices::col2rgb(x), silent = TRUE), "try-error"), TRUE)
  cols <- cols[valid]; alpha <- alpha[valid]
  if (!length(cols)) return(character())
  m <- grDevices::col2rgb(cols, alpha = TRUE)
  a <- m[4, ] / 255 * alpha
  rgb <- sweep(m[1:3, , drop = FALSE], 2, a, "*") + outer(rep(255, 3), 1 - a)
  unique(grDevices::rgb(t(rgb), maxColorValue = 255))
}
col_hsv <- function(cols) {
  cols <- unique(cols[!is.na(cols)])
  if (!length(cols)) return(data.frame(col = character(), h = numeric(), s = numeric(), v = numeric()))
  m <- grDevices::rgb2hsv(grDevices::col2rgb(cols))
  data.frame(col = cols, h = m[1, ] * 360, s = m[2, ], v = m[3, ])
}
is_red   <- function(h) h >= 335 | h <= 20     # Okabe-Ito vermillion (26) is outside
is_warm  <- function(h) h >= 335 | h <= 45     # red, vermillion, orange: confused with green
is_green <- function(h) h >= 70 & h <= 170
is_blue  <- function(h) h >= 190 & h <= 260
# Colours named inside rich-text labels: <span style='color:#D55E00'>, <font color='red'>
span_colours <- function(labels) {
  labels <- as.character(labels[!is.na(labels)])
  m <- regmatches(labels, gregexpr("colou?r\\s*[:=]\\s*['\"]?(#[0-9A-Fa-f]{3,8}|[A-Za-z]+)", labels, perl = TRUE))
  sub("^colou?r\\s*[:=]\\s*['\"]?", "", unlist(m), perl = TRUE)
}
# Colour-vision deficiency: Machado et al. (2009) matrices at full severity, applied in
# linear RGB; distance is CIEDE2000. A red-green pair closer than 12 for deutan or protan
# readers cannot be told apart (Okabe-Ito pairs stay at 12 or more).
cvd_matrix <- list(
  deutan = matrix(c(0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413,
                    -0.011820, 0.042940, 0.968881), 3, byrow = TRUE),
  protan = matrix(c(0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216,
                    -0.003882, -0.048116, 1.051998), 3, byrow = TRUE))
cvd_sim <- function(cols, m) {
  x <- grDevices::col2rgb(cols) / 255
  x <- ifelse(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055)^2.4)
  y <- pmin(pmax(m %*% x, 0), 1)
  y <- ifelse(y <= 0.0031308, 12.92 * y, 1.055 * y^(1 / 2.4) - 0.055)
  grDevices::rgb(t(y))
}
# Matrix of the smallest deutan/protan distance between colours a[i] and b[j]
cvd_distance <- function(a, b) {
  Reduce(pmin, lapply(cvd_matrix, function(m)
    farver::compare_colour(farver::decode_colour(cvd_sim(a, m)), farver::decode_colour(cvd_sim(b, m)),
                           "rgb", method = "cie2000")))
}
# Red-green verdict for colours shown together: "fail" when a red and a green are
# indistinguishable for colour-blind readers or are vivid traffic-light colours;
# "warn" when they are told apart by lightness; "" when there is no red-green pair.
red_green_verdict <- function(cols, strongest_only = FALSE) {
  h <- col_hsv(cols); h <- h[h$s >= 0.3 & h$v >= 0.25, ]
  r <- h[is_warm(h$h), ]; g <- h[is_green(h$h), ]
  if (!nrow(r) || !nrow(g)) return(list(level = "", pairs = character()))
  if (strongest_only) { r <- r[which.max(r$s), ]; g <- g[which.max(g$s), ] }
  # images with thousands of colours: judge the 200 most saturated of each side
  r <- utils::head(r[order(-r$s), ], 200); g <- utils::head(g[order(-g$s), ], 200)
  dist <- cvd_distance(r$col, g$col)
  red <- outer(is_red(r$h), rep(TRUE, nrow(g)))
  vivid <- outer(r$s >= 0.85 & r$v >= 0.6 & is_red(r$h), g$s >= 0.85 & g$v >= 0.6 & g$h >= 90 & g$h <= 150, "&")
  bad <- dist < 12 | vivid                     # orange-green counts only when indistinguishable
  warn <- red & !bad                           # true red with green, told apart by lightness
  show <- function(m) { k <- which(m, arr.ind = TRUE); k <- utils::head(k[order(dist[k]), , drop = FALSE], 3)
    sprintf("%s/%s (colour-blind distance %.0f)", r$col[k[, 1]], g$col[k[, 2]], dist[k]) }
  if (any(bad)) list(level = "fail", pairs = show(bad))
  else if (any(warn)) list(level = "warn", pairs = show(warn))
  else list(level = "", pairs = character())
}
# Is a theme line actually drawn (not blank, not NA, not zero width, not the background)?
line_drawn <- function(e, bg, class = "element_line") {
  if (!inherits(e, class) || is.null(e$colour) || is.na(e$colour)) return(FALSE)
  if (!is.null(e$linewidth) && isTRUE(e$linewidth <= 0)) return(FALSE)
  fc <- flat_colour(e$colour)
  length(fc) > 0 && !isTRUE(all(grDevices::col2rgb(fc) == grDevices::col2rgb(flat_colour(bg))))
}
# Text size of a text layer in pt (size.unit may be "mm", the default, "pt", "cm", "in" or "pc")
text_size_pt <- function(size, layer) {
  u <- layer$geom_params$size.unit
  if (is.null(u)) u <- layer$aes_params$size.unit
  if (is.null(u)) u <- "mm"
  size * switch(u, pt = 1, cm = 10 * ggplot2::.pt, `in` = 72.27, pc = 12, ggplot2::.pt)
}
# Number of NA labels in a text layer (labels left out on purpose, e.g. ifelse(sig, gene, NA))
na_labels <- function(layer, plot_data) {
  m <- layer$mapping$label
  if (is.null(m) && isTRUE(layer$inherit.aes)) m <- NULL
  if (is.null(m)) return(0)
  ld <- tryCatch(layer$layer_data(plot_data), error = function(err) NULL)
  if (!is.data.frame(ld)) return(0)
  lab <- tryCatch(rlang::eval_tidy(m, ld), error = function(err) NULL)
  sum(is.na(lab))
}
# Axis titles that need no unit (counts, ratios, scores, embeddings, ...)
UNITLESS <- paste0("\\b(ratios?|fold|log|log2|log10|relative|normali[sz]ed|accuracy|precision|recall|",
                   "sensitivity|specificity|correlation|coefficient|frequency|incidence|survival|",
                   "probability|proportion|fraction|percentile|quantile|counts?|number|rank|index|",
                   "scores?|z-score|AUC|F1|odds|hazard|epochs?|iterations?|generations?|passage|steps?|",
                   "pH|UMAP|t-?SNE|PC[0-9]+|dimension|component|enrichment|positive rate|negative rate|",
                   "error rate|response rate|years?|r|rho|R2|eruptions|per|optical density|absorbance|OD[0-9]*)\\b|",
                   "^density$|^days?$|^age$")

# Audits a figure against the spec before it is saved. strict = TRUE stops
# on any FAIL, so a non-compliant figure is never written. For a multi-panel
# (patchwork) figure pass its panels as a list: nature_check(list(p_a, p_b), w, h).
# width_mm and height_mm are the design size; in document mode the figure is
# checked as printed (zoom_plot()) against the document limits.
nature_check <- function(plot, width_mm, height_mm, strict = TRUE) {
  plot_label <- paste(deparse(substitute(plot)), collapse = "")
  plot <- if (inherits(plot, "ggplot")) apply_group_colours(plot) else if (is.list(plot)) apply_group_colours_list(plot) else plot   # GROUP_COLOURS, then check
  out <- data.frame(check = character(), status = character(),
                    detail = character(), stringsAsFactors = FALSE)
  add <- function(check, ok, detail, soft = FALSE) {
    out[nrow(out) + 1, ] <<- list(check, if (isTRUE(ok)) "PASS" else if (soft) "WARN" else "FAIL", detail)
  }
  if (inherits(plot, "patchwork"))
    stop("D2F-E1001: ", "Pass the panels of a multi-panel figure as a list: nature_check(list(p_a, p_b), w, h)")
  parts <- if (inherits(plot, "ggplot")) list(plot) else plot
  sp <- fig_spec(); zoom <- sp$zoom
  if (sp$target == "nature") {
    std_w <- any(abs(width_mm - NATURE$width_mm) < 0.5)
    add("Width", std_w || (width_mm >= 120 && width_mm <= 136),
        if (std_w) sprintf("%.1f mm (Nature: 89 single / 183 double column)", width_mm)
        else sprintf("%.1f mm: only 89 or 183 mm, or 120-136 mm for 1.5 columns", width_mm),
        soft = !std_w && width_mm >= 120 && width_mm <= 136)
    add("Height", height_mm <= NATURE$max_height_mm,
        sprintf("%.1f mm (max %d)", height_mm, NATURE$max_height_mm))
  } else {
    parts <- lapply(parts, zoom_plot, sp = sp)
    add("Width", width_mm * zoom <= sp$max_width_mm + 0.05,
        sprintf("%g mm printed (drawn at %g mm x %g; at most %g mm, the text width)",
                width_mm * zoom, width_mm, zoom, sp$max_width_mm))
    add("Height", height_mm * zoom <= sp$max_height_mm + 0.05,
        sprintf("%g mm printed (drawn at %g mm x %g; max %g)", height_mm * zoom, height_mm, zoom, sp$max_height_mm))
  }
  fu <- font_used(FONT)                  # the font the devices really use (section 1)
  add("Font", fu$ok, fu$detail)

  text_geoms <- c("GeomText", "GeomLabel", "GeomRichText", "GeomTextBox", "GeomTextRepel", "GeomLabelRepel")
  text_pt <- numeric(); script_pt <- numeric()
  line_pt <- numeric(); overflow <- character(); symbol_ops <- character()
  dropped <- character()
  cand <- data.frame(label = character(), pt = numeric(), pos_ok = logical(), inside = logical(),
                     bold = logical())
  plot_tags <- data.frame(label = character(), pt = numeric(), bold = logical())
  text_cols <- character(); disc_cols <- character()
  rg_fail <- character(); rg_warn <- character(); rainbow <- character()
  mark_mm <- numeric(); outline_pt <- numeric(); sized_points <- 0L
  grid_bad <- character(); axis_bad <- character(); unit_warn <- character()
  label_na <- 0
  catch_drop <- function(expr) withCallingHandlers(expr, warning = function(w) {
    msg <- conditionMessage(w)
    if (grepl("Removed [0-9]+ rows?", msg)) {
      n <- as.numeric(sub("^.*Removed ([0-9]+) rows?.*$", "\\1", msg))
      text_geom <- grepl("`geom_(text|label|richtext|text_repel|label_repel)\\(\\)`", msg)
      ref_line <- grepl("`geom_(hline|vline|abline)\\(\\)`", msg)    # a missing reference line is not data
      if (!(text_geom && isTRUE(n <= label_na)) && !ref_line) dropped <<- c(dropped, trimws(msg))
      invokeRestart("muffleWarning")
    }
  })
  # placeholders (plot_spacer(), wrap_elements()) draw no layers of their own: nothing to audit here
  parts <- Filter(function(x) inherits(x, "ggplot") && length(x$layers) > 0, parts)
  for (p in parts) {
    label_na <- sum(vapply(p$layers, function(l)
      if (inherits(l$geom, text_geoms)) na_labels(l, p$data) else 0, numeric(1)))
    b <- catch_drop(ggplot_build(p))
    for (i in seq_along(b$data)) {          # a polygon with an NA corner is silently not drawn (no warning from ggplot2)
      d <- b$data[[i]]
      if (inherits(p$layers[[i]]$geom, "GeomPolygon") && all(c("x", "y") %in% names(d)) && any(is.na(d$x) | is.na(d$y)))
        dropped <- c(dropped, sprintf("A polygon layer has %d corners with a missing coordinate; it is not drawn.", sum(is.na(d$x) | is.na(d$y))))
    }
    ragg::agg_png(tempfile(fileext = ".png")); catch_drop(ggplotGrob(p)); grDevices::dev.off()
    th <- p$theme
    if (!isTRUE(attr(th, "complete"))) th <- theme_get() + th
    el <- function(n) tryCatch(calc_element(n, th), error = function(err) NULL)
    bg <- local({ pb <- el("panel.background"); gb <- el("plot.background")
      if (inherits(pb, "element_rect") && !is.null(pb$fill) && !is.na(pb$fill)) pb$fill
      else if (inherits(gb, "element_rect") && !is.null(gb$fill) && !is.na(gb$fill)) gb$fill else "white" })
    lims <- p$coordinates$limits$x
    canvas <- !is.null(p$coordinates$ratio) && length(lims) == 2 &&
      isTRUE(all.equal(as.numeric(lims), c(0, width_mm)))
    cartesian <- inherits(p$coordinates, "CoordCartesian")
    flip <- inherits(p$coordinates, "CoordFlip")
    pps <- b$layout$panel_params
    # data-space ranges of each panel (panel_params are in drawn space, flipped by coord_flip)
    rng <- function(k, axis) {
      pk <- pps[[k]]
      if (!cartesian) return(c(NA_real_, NA_real_))
      r <- if (xor(axis == "x", flip)) pk$x.range else pk$y.range
      if (length(r) == 2) r else c(NA_real_, NA_real_)
    }
    # small closed shapes (nodes, cells, bars): a letter inside one is a label, not a panel letter
    shapes <- list()
    for (i in seq_along(b$data)) {
      d <- b$data[[i]]; g <- b$plot$layers[[i]]$geom
      if (!nrow(d) || inherits(g, text_geoms)) next
      if (all(c("xmin", "xmax", "ymin", "ymax") %in% names(d)) && !inherits(g, c("GeomErrorbar", "GeomLinerange", "GeomPointrange", "GeomCrossbar", "GeomRibbon", "GeomArea", "GeomBoxplot")))
        shapes[[length(shapes) + 1]] <- data.frame(PANEL = d$PANEL, x0 = d$xmin, x1 = d$xmax, y0 = d$ymin, y1 = d$ymax)
      else if (inherits(g, "GeomPolygon") && all(c("x", "y", "group") %in% names(d))) {
        a <- stats::aggregate(cbind(x, y) ~ PANEL + group, d, range)
        shapes[[length(shapes) + 1]] <- data.frame(PANEL = a$PANEL, x0 = a$x[, 1], x1 = a$x[, 2], y0 = a$y[, 1], y1 = a$y[, 2])
      } else if (inherits(g, "GeomPoint") && all(c("x", "y") %in% names(d)))
        shapes[[length(shapes) + 1]] <- data.frame(PANEL = d$PANEL, x0 = d$x, x1 = d$x, y0 = d$y, y1 = d$y)
    }
    shapes <- do.call(rbind, shapes)
    inside_shape <- function(d) {
      if (!cartesian || is.null(shapes) || !nrow(shapes)) return(rep(FALSE, nrow(d)))
      vapply(seq_len(nrow(d)), function(r) {
        k <- as.integer(d$PANEL[r]); xr <- rng(k, "x"); yr <- rng(k, "y")
        s <- shapes[as.integer(shapes$PANEL) == k, ]
        small <- if (anyNA(c(xr, yr))) rep(TRUE, nrow(s))
                 else (s$x1 - s$x0) < 0.5 * diff(xr) & (s$y1 - s$y0) < 0.5 * diff(yr)
        any(small & d$x[r] >= s$x0 - 1e-9 & d$x[r] <= s$x1 + 1e-9 &
              d$y[r] >= s$y0 - 1e-9 & d$y[r] <= s$y1 + 1e-9, na.rm = TRUE)
      }, logical(1))
    }
    # trained colour scales of this panel: continuous ones are judged as a whole
    cont_aes <- character()
    for (a in c("colour", "fill")) {
      sc <- b$plot$scales$get_scales(a)
      if (!is.null(sc) && inherits(sc, c("ScaleContinuous", "ScaleBinned"))) {
        cont_aes <- c(cont_aes, a)
        lim <- tryCatch(as.numeric(sc$get_limits()), error = function(err) NULL)
        pal <- if (length(lim) == 2 && all(is.finite(lim)))
          tryCatch(flat_colour(sc$map(seq(lim[1], lim[2], length.out = 64))), error = function(err) character())
        else character()
        if (length(pal)) {
          hv <- col_hsv(pal); hv <- hv[hv$s > 0.3 & hv$v > 0.4, ]
          if (any(is_red(hv$h)) && any(is_green(hv$h)) && any(is_blue(hv$h)))
            rainbow <- c(rainbow, paste(a, "scale"))
          v <- red_green_verdict(pal, strongest_only = TRUE)
          if (v$level == "fail") rg_fail <- c(rg_fail, v$pairs)
          if (v$level == "warn") rg_warn <- c(rg_warn, v$pairs)
        }
      }
    }
    for (a in c("colour", "fill")) {
      sc <- b$plot$scales$get_scales(a)
      if (is.null(sc) || !inherits(sc, "ScaleDiscrete")) next
      lim <- tryCatch(sc$get_limits(), error = function(err) NULL)
      ordered_lv <- length(lim) >= 5 && (all(grepl("^[[(].*,.*[])]$", lim)) ||
                                          !anyNA(suppressWarnings(as.numeric(lim))))
      if (ordered_lv) {
        pal <- tryCatch(flat_colour(sc$map(lim)), error = function(err) character())
        hv <- col_hsv(pal); hv <- hv[hv$s > 0.3 & hv$v > 0.4, ]
        if (any(is_red(hv$h)) && any(is_green(hv$h)) && any(is_blue(hv$h)))
          rainbow <- c(rainbow, paste(a, "scale (ordered levels)"))
      }
    }
    for (sc in b$plot$scales$scales)
      if (!any(sc$aesthetics %in% c("x", "y", "xmin", "xmax", "ymin", "ymax", "xend", "yend")))
        text_cols <- c(text_cols, flat_colour(span_colours(tryCatch(sc$get_labels(), error = function(err) NULL))))
    fvars <- setdiff(names(b$layout$layout), c("PANEL", "ROW", "COL", "SCALE_X", "SCALE_Y", "AXIS_X", "AXIS_Y"))
    for (v in fvars) text_cols <- c(text_cols, flat_colour(span_colours(as.character(b$layout$layout[[v]]))))
    for (gd in p$guides$guides) {
      gth <- tryCatch(gd$params$theme, error = function(err) NULL)
      if (inherits(gth, "theme")) for (e in gth)
        if (inherits(e, "element_text") && !is.null(e$colour)) text_cols <- c(text_cols, flat_colour(e$colour))
    }
    part_cols <- character()
    for (i in seq_along(b$data)) {
      d <- b$data[[i]]; layer <- b$plot$layers[[i]]
      if (!nrow(d)) next
      if (inherits(layer$geom, text_geoms)) {
        pt <- text_size_pt(d$size, layer)
        face <- as.character(d$fontface)
        bold <- face %in% c("bold", "2", "bold.italic", "4")
        # a bold single letter may be a panel letter; decided after all panels are read
        is_letter <- grepl("^[A-Za-z]$", d$label) & (bold | !canvas)
        if (any(is_letter)) {
          hv <- t(vapply(seq_len(nrow(d)), function(r) {
            k <- as.integer(d$PANEL[r]); xr <- rng(k, "x"); yr <- rng(k, "y")
            h <- (d$x[r] - xr[1]) / diff(xr); v <- (d$y[r] - yr[1]) / diff(yr)
            if (flip) c(v, h) else c(h, v)            # drawn (horizontal, vertical)
          }, numeric(2)))
          inside <- inside_shape(d)
          one_per_panel <- max(table(d$PANEL)) <= 1
          pos_ok <- !is.na(hv[, 2]) & hv[, 2] >= 0.5 & !inside &
            (canvas | (one_per_panel & !is.na(hv[, 1]) & hv[, 1] <= 0.5))
          # plain letters count only when placed like a panel letter (top-left, one per panel)
          pos_ok <- pos_ok & (bold | (!canvas & !is.na(hv[, 1]) & hv[, 1] <= 0.25 & hv[, 2] >= 0.75))
          cand <- rbind(cand, data.frame(label = d$label[is_letter], pt = pt[is_letter],
                                         pos_ok = pos_ok[is_letter], inside = inside[is_letter] | !bold[is_letter],
                                         bold = bold[is_letter]))
        }
        text_pt <- c(text_pt, pt[!is_letter])
        tcol <- if (inherits(layer$geom, c("GeomLabel", "GeomRichText", "GeomTextBox"))) {
          tc <- c(layer$aes_params$text.colour, layer$geom_params$text.colour)
          if (length(tc)) tc[1] else d$colour
        } else d$colour
        text_cols <- c(text_cols, flat_colour(tcol), flat_colour(span_colours(d$label)))
        parsed <- isTRUE(layer$geom_params$parse) || isTRUE(layer$aes_params$parse)
        lab <- if (parsed) plain_label(d$label) else gsub("<[^>]+>|[*]", "", d$label)
        if (parsed) {
          script_pt <- c(script_pt, pt[grepl("\\^|\\[", d$label)] * 0.7)
          # plotmath operators (- / + = ~ %*%) outside quotes come from the Symbol font
          bare <- gsub('"[^"]*"', "", d$label)
          symbol_ops <- c(symbol_ops, d$label[grepl("[-+/=~]|%[^%]*%", bare)])
        }
        # Does every label stay inside the figure? (mm canvas plots only)
        if (canvas) {                     # positions in design mm, text measured as printed
          w <- text_width_raw(lab, pt, bold = bold) / zoom
          hj <- if (is.null(d$hjust)) rep(0.5, nrow(d)) else d$hjust
          hj <- if (is.numeric(hj)) hj else {
            named <- c(left = 0, center = 0.5, centre = 0.5, middle = 0.5, right = 1)
            out_h <- unname(named[as.character(hj)])
            inw <- as.character(hj) == "inward"; outw <- as.character(hj) == "outward"
            out_h[inw] <- ifelse(d$x[inw] < width_mm / 2, 0, 1)
            out_h[outw] <- ifelse(d$x[outw] < width_mm / 2, 1, 0)
            out_h }
          ang <- if (is.null(d$angle)) 0 else d$angle * pi / 180
          span <- abs(w * cos(ang)) + abs(pt * 0.3528 / zoom * sin(ang))   # horizontal extent in mm
          hj <- ifelse(abs(cos(ang)) >= 0.5, hj, 0.5)
          left <- d$x - hj * span; right <- left + span
          over <- !is.na(left) & (left < -0.01 | right > width_mm + 0.01)
          overflow <- c(overflow, lab[over])
        }
      } else {
        for (a in c("colour", "fill")) {
          if (is.null(d[[a]])) next
          mapped_cont <- a %in% cont_aes &&
            (a %in% names(layer$computed_mapping) || length(unique(d[[a]])) > 12)
          area <- inherits(layer$geom, c("GeomRect", "GeomTile", "GeomRaster", "GeomRibbon", "GeomArea",
                                         "GeomPolygon", "GeomDensity", "GeomViolin", "GeomBar", "GeomCol"))
          if (!mapped_cont) part_cols <- c(part_cols, flat_colour(d[[a]], if (area) d$alpha else 1))
        }
        # gridlines drawn as reference lines at three or more axis breaks
        if (inherits(layer$geom, c("GeomHline", "GeomVline")) && cartesian) {
          a <- if (inherits(layer$geom, "GeomHline")) "yintercept" else "xintercept"
          vs <- pps[[1]][[if (xor(a == "xintercept", flip)) "x" else "y"]]
          brk <- tryCatch(as.numeric(stats::na.omit(vs$get_breaks())), error = function(err) numeric(),
                          warning = function(w) numeric())
          z <- unique(stats::na.omit(d[[a]]))
          same_style <- is.null(d$linetype) || length(unique(d$linetype)) == 1
          if (!is.null(vs) && inherits(vs$scale, c("ScaleContinuous", "ScaleBinned")) && length(brk) && length(z)) {
            tol <- 1e-8 * max(1, abs(brk))
            hits <- sum(vapply(brk, function(k) any(abs(z - k) < tol), TRUE))
            if (same_style && hits >= max(4, length(brk) - 1))
              grid_bad <- c(grid_bad, sprintf("%s at the axis breaks", sub("^geom", "geom_", tolower(class(layer$geom)[1]))))
          }
        }
      }
      if (inherits(layer$geom, "GeomPoint") && !is.null(d$size)) {
        if ("size" %in% names(layer$computed_mapping)) sized_points <- sized_points + 1L   # dot size shows a value
        else mark_mm <- c(mark_mm, d$size[!is.na(d$size)])
      }
      if (inherits(layer$geom, "GeomPoint") && !is.null(d$stroke) && !is.null(d$shape)) {
        outlined <- suppressWarnings(as.numeric(d$shape)) %in% c(0:14, 21:25) &
          !is.na(d$colour) & !is.na(d$stroke) & d$stroke > 0
        line_pt <- c(line_pt, d$stroke[outlined] * ggplot2::.stroke / 2 * 72 / 96)   # outline width in pt
        outline_pt <- c(outline_pt, d$stroke[outlined] * ggplot2::.stroke / 2 * 72 / 96)
      }
      if (!is.null(d$linewidth) && !inherits(layer$geom, c("GeomText", "GeomPoint"))) {
        visible <- if (is.null(d$colour)) TRUE else !is.na(d$colour)   # borders drawn with colour = NA are invisible
        lw <- d$linewidth[visible & !is.na(d$linewidth) & d$linewidth > 0]
        if (inherits(layer$geom, "GeomBoxplot") && length(lw))   # median drawn thicker
          lw <- c(lw, if (!is.null(layer$geom_params$median.linewidth))
            layer$geom_params$median.linewidth else 2 * max(lw))
        line_pt <- c(line_pt, lw * ggplot2::.pt * 72 / 96)
      }
    }
    disc_cols <- c(disc_cols, part_cols)
    v <- red_green_verdict(part_cols)
    if (v$level == "fail") rg_fail <- c(rg_fail, v$pairs)
    if (v$level == "warn") rg_warn <- c(rg_warn, v$pairs)

    # Theme text: audit the elements the panel actually draws, down to their leaves
    maps <- unique(c(names(p$mapping), unlist(lapply(p$layers, function(l) names(l$mapping)))))
    labs_b <- b$plot$labels
    drawn <- c("axis.text.x.bottom", "axis.text.x.top", "axis.text.y.left", "axis.text.y.right",
               "axis.title.x.bottom", "axis.title.x.top", "axis.title.y.left", "axis.title.y.right")
    if (any(maps %in% c("colour", "fill", "shape", "size", "linetype", "alpha")))
      drawn <- c(drawn, "legend.text", "legend.title")
    if (inherits(p$facet, "FacetWrap")) drawn <- c(drawn, "strip.text.x.top", "strip.text.x.bottom")
    if (inherits(p$facet, "FacetGrid")) {
      if (length(p$facet$params$cols)) drawn <- c(drawn, "strip.text.x.top", "strip.text.x.bottom")
      if (length(p$facet$params$rows)) drawn <- c(drawn, "strip.text.y.right", "strip.text.y.left")
    }
    for (n in c("title", "subtitle", "caption"))
      if (!is.null(labs_b[[n]]) && !(is.character(labs_b[[n]]) && grepl("^[A-Za-z]$", labs_b[[n]])))
        drawn <- c(drawn, paste0("plot.", n))
    for (n in drawn) {
      e <- el(n)
      if (inherits(e, "element_text") && !is.null(e$size)) text_pt <- c(text_pt, e$size)
      if (inherits(e, "element_text") && !is.null(e$colour)) text_cols <- c(text_cols, flat_colour(e$colour))
    }
    text_cols <- c(text_cols, flat_colour(span_colours(unlist(Filter(is.character, labs_b)))))
    for (n in c("title", "subtitle"))       # ggtitle("a") used as a panel letter
      if (is.character(labs_b[[n]]) && grepl("^[A-Za-z]$", labs_b[[n]])) {
        e <- el(paste0("plot.", n))
        plot_tags <- rbind(plot_tags, data.frame(label = labs_b[[n]],
          pt = if (inherits(e, "element_text")) e$size else NA_real_,
          bold = inherits(e, "element_text") && isTRUE(e$face %in% c("bold", "bold.italic"))))
        if (inherits(e, "element_text") && !is.null(e$colour)) text_cols <- c(text_cols, flat_colour(e$colour))
      }
    if (!is.null(labs_b$tag) && is.character(labs_b$tag)) {
      e <- el("plot.tag")
      plot_tags <- rbind(plot_tags, data.frame(label = labs_b$tag,
        pt = if (inherits(e, "element_text")) e$size else NA_real_,
        bold = inherits(e, "element_text") && isTRUE(e$face %in% c("bold", "bold.italic"))))
    }

    # Axes and style (data plots only; mm canvases are diagrams)
    if (!canvas) {
      for (g in c("panel.grid.major.x", "panel.grid.major.y", "panel.grid.minor.x", "panel.grid.minor.y"))
        if (line_drawn(el(g), bg)) grid_bad <- c(grid_bad, g)
      if (cartesian) for (a in c("x", "y")) {
        vs <- pps[[1]][[a]]
        if (is.null(vs)) next
        labs_ax <- tryCatch(vs$get_labels(), error = function(err) NULL)
        text_cols <- c(text_cols, flat_colour(span_colours(labs_ax)))
        if (!inherits(vs$scale, c("ScaleContinuous", "ScaleBinned"))) next
        brk <- tryCatch(stats::na.omit(vs$get_breaks()), error = function(err) numeric())
        if (!length(brk) || is.null(labs_ax) || !any(nzchar(stats::na.omit(as.character(labs_ax))))) next
        side <- vs$position
        if (is.null(side) || !side %in% c("bottom", "top", "left", "right"))
          side <- if (a == "x") "bottom" else "left"
        leaf <- function(base) paste(base, a, side, sep = ".")
        if (!inherits(el(leaf("axis.text")), "element_text")) next
        if (!line_drawn(el(leaf("axis.line")), bg) && !line_drawn(el("panel.border"), bg, "element_rect"))
          axis_bad <- c(axis_bad, paste(leaf("axis.line"), "missing"))
        tl <- el(leaf("axis.ticks.length"))
        if (!line_drawn(el(leaf("axis.ticks")), bg) || (!is.null(tl) && isTRUE(all(abs(as.numeric(tl)) < 1e-9))))
          axis_bad <- c(axis_bad, paste(leaf("axis.ticks"), "missing"))
        t <- vs$scale$name
        if (is.null(t) || inherits(t, "waiver")) t <- labs_b[[vs$scale$aesthetics[1]]]
        if (is.character(t) && length(t) == 1 && nzchar(t) && !grepl("\\(", t) &&
            !grepl(UNITLESS, trimws(gsub("<[^>]+>", "", t)), ignore.case = TRUE))
          unit_warn <- c(unit_warn, t)
      }
    }
  }
  # Panel letters. An 8 pt bold single letter outside any shape is a panel letter.
  # Other bold single letters are panel letters when they sit in the upper half of
  # their panel (data plots: left half, one per panel, not a mapped data label), outside
  # any node or cell, and form a run (one containing "a", or two or more consecutive
  # letters). Everything else, e.g. a bold "n" header or significance letters, is text.
  tags <- plot_tags
  if (nrow(cand)) {
    lw <- tolower(cand$label)
    is8 <- abs(cand$pt - sp$tag_pt) < 0.05 & !cand$inside
    pool <- sort(unique(lw[cand$pos_ok | is8]))
    idx <- match(pool, letters); run_id <- cumsum(c(1, diff(idx) != 1))
    keep <- unlist(lapply(split(pool, run_id), function(r) if ("a" %in% r || length(r) >= 2) r))
    is_tag <- is8 | (cand$pos_ok & lw %in% keep)
    tags <- rbind(tags, data.frame(label = cand$label[is_tag], pt = cand$pt[is_tag], bold = cand$bold[is_tag]))
    text_pt <- c(text_pt, cand$pt[!is_tag])
  }
  all_pt <- c(text_pt, script_pt)
  if (length(all_pt)) {
    add("Text floor", min(all_pt) >= sp$min_pt - 1e-6,
        sprintf("smallest glyph %.1f pt (min %d; plotmath scripts count at 70%%)",
                min(all_pt), sp$min_pt))
    add("Text ceiling", max(text_pt) <= sp$max_pt + 1e-6,
        sprintf("largest ordinary text %.1f pt (max %d)", max(text_pt), sp$max_pt))
  }
  if (nrow(tags)) {
    bad_case <- tags$label[grepl("[A-Z]", tags$label)]
    add("Panel letters", all(abs(tags$pt - sp$tag_pt) < 0.05, na.rm = FALSE) &&
          all(tags$bold) && !length(bad_case),
        sprintf("%d letter(s) at %s pt%s%s (%s: %g pt bold lowercase)",
                nrow(tags), paste(unique(round(tags$pt, 1)), collapse = "/"),
                if (all(tags$bold)) " bold" else ", not all bold",
                if (length(bad_case)) paste0(", uppercase: ", paste(unique(bad_case), collapse = " ")) else "",
                sp$name, sp$tag_pt))
  }
  if (length(line_pt))     # kit range 0.25-1 pt, x 1.5 in document mode
    add("Line weights", min(line_pt) >= 0.25 * zoom - 1e-6 && max(line_pt) <= 1 * zoom + 1e-6,
        sprintf("%.2f-%.2f pt (kit range %g-%g pt)", min(line_pt), max(line_pt), 0.25 * zoom, 1 * zoom),
        soft = TRUE)
  # Nature axis labels: sentence case (first letter capitalised), no full stop
  ax <- unlist(lapply(parts, function(p) c(p$labels$x, p$labels$y)))
  ax <- ax[is.character(ax) & nzchar(ax)]
  ok_start <- grepl("^[A-Z0-9(\\[]|^-|^\u2212|^[^ -~]", ax) |
    grepl("^(pH|t-SNE|log|ln|m[RN]NA|n |k[a-z]*[A-Z]|d[A-Z])", ax)
  bad_ax <- ax[!ok_start | grepl("\\.$", ax)]
  if (length(ax))
    add("Axis labels", length(bad_ax) == 0,
        if (length(bad_ax)) paste("not sentence case or ends with a full stop:", paste(bad_ax, collapse = "; "))
        else "sentence case, no full stop", soft = TRUE)
  add("One typeface", length(symbol_ops) == 0,
      if (length(symbol_ops)) paste0("Symbol-font operator in: ", paste(unique(symbol_ops), collapse = "; "),
                                     ' -> quote it, e.g. italic(n)*"/2", italic(n)*" calls", "\\u2212"')
      else paste("all text set in", FONT), soft = TRUE)
  add("Axes and grid", !length(grid_bad) && !length(axis_bad),
      if (length(grid_bad) || length(axis_bad))
        paste(c(if (length(grid_bad)) paste("gridlines drawn:", paste(unique(grid_bad), collapse = ", ")),
                unique(axis_bad)), collapse = "; ")
      else "no gridlines; continuous axes have lines and ticks")
  if (length(unit_warn))
    add("Axis units", FALSE, paste("no unit in parentheses:", paste(unique(unit_warn), collapse = "; ")), soft = TRUE)
  tc <- col_hsv(text_cols)
  coloured_text <- tc$col[tc$s > 0.15 & tc$v > 0.15]
  add("Text colour", length(coloured_text) == 0,
      if (length(coloured_text)) paste("coloured text:", paste(coloured_text, collapse = ", "))
      else "all text in ink, grey or white")
  # Palette (soft): every chromatic colour of a discrete mark should be an Okabe-Ito hue or
  # a tint of one (tint() and transparency keep the hue); greys always pass
  ph <- col_hsv(nature_pal); ph <- ph$h[ph$s > 0.15]
  dc <- col_hsv(disc_cols); dc <- dc[dc$s > 0.15, ]
  hue_gap <- vapply(dc$h, function(h) min(abs(((h - ph) + 180) %% 360 - 180)), numeric(1))
  off <- dc$col[hue_gap > 6]
  add("Palette", length(off) == 0,
      if (length(off)) paste("outside Okabe-Ito and its tints:", paste(off, collapse = ", "))
      else "Okabe-Ito hues, tints and greys only", soft = TRUE)
  if (length(rg_fail)) add("Red-green pair", FALSE,
      paste("red/orange and green not distinguishable for colour-blind readers:", paste(unique(rg_fail), collapse = "; ")))
  else if (length(rg_warn)) add("Red-green pair", FALSE,
      paste("red and green used together (Nature asks to avoid this):", paste(unique(rg_warn), collapse = "; ")), soft = TRUE)
  else add("Red-green pair", TRUE, "no red-green pair")
  add("No rainbow scale", !length(rainbow),
      if (length(rainbow)) paste("rainbow (red-green-blue) colour scale:", paste(unique(rainbow), collapse = ", "))
      else "no rainbow colour scale")
  # Light marks (soft): points about 1-1.5 mm across, outlines no heavier than the 0.5 pt axes
  if (length(mark_mm) || length(outline_pt) || sized_points) {
    big <- if (length(mark_mm)) max(mark_mm) else 0
    heavy <- if (length(outline_pt)) max(outline_pt) else 0
    add("Light marks", big <= 2 * zoom + 1e-6 && heavy <= 0.5 * zoom + 1e-6,
        paste0(if (length(mark_mm)) sprintf("largest point %.1f mm (aim %g-%g, max %g)", big, 1 * zoom, 1.5 * zoom, 2 * zoom)
               else "no fixed-size points",
               if (sized_points) "; points sized by data are not limited (their key must explain the size)",
               sprintf("; heaviest outline %.2f pt (max %g, the axis weight)", heavy, 0.5 * zoom)),
        soft = TRUE)
  }
  add("No data dropped", length(dropped) == 0,
      if (length(dropped)) paste0(unique(dropped), collapse = " ")
      else "every row is drawn (no NA left, nothing outside the axis limits)")
  add("Labels inside figure", length(overflow) == 0,
      if (length(overflow)) paste("overflow:", paste(overflow, collapse = "; ")) else "all labels fit")

  if (sp$target == "nature")
    cat(sprintf("\nNature check: %s  (%g x %g mm)\n", plot_label,
                width_mm, height_mm))
  else cat(sprintf("\nDocument check: %s  (%g x %g mm printed; drawn at %g x %g mm, x %g, text + %g pt)\n",
                   plot_label, width_mm * zoom, height_mm * zoom,
                   width_mm, height_mm, zoom, DOC$text_add_pt))
  print(out, row.names = FALSE, right = FALSE)
  # DATA2FIG_CHECK_WITHOUT_ARIAL: the Font row fails but does not stop the other checks
  # (nothing is saved either way: the PDF font audit in save_nature() still fails)
  fail <- out$status == "FAIL" & !(check_without_arial() & out$check == "Font")
  if (strict && any(out$status == "FAIL") && !any(fail))
    message("Only the Font row fails, because Arial is not installed here (DATA2FIG_CHECK_WITHOUT_ARIAL); ",
            "the other checks continue, and nothing will be saved.")
  if (strict && any(fail)) {
    if (sp$target == "nature") stop("D2F-E4001: ", "Figure fails the Nature spec: fix the FAIL rows above before saving.")
    too_big <- doc_size_problem(width_mm, height_mm, sp)
    other <- any(fail & !out$check %in% c("Width", "Height"))
    stop("D2F-E4001: ", "Figure fails the document spec: ", if (!is.null(too_big)) too_big,
         if (is.null(too_big)) "fix the FAIL rows above before saving."
         else if (other) " Then fix the other FAIL rows above.")
  }
  invisible(out)
}

# (nature_pdf_device(), the PDF device with embedded TrueType text, is defined in section 1,
# where the font is checked before anything is drawn.)

# Audits the RENDERED PDF: every font must be Arial/Helvetica, embedded, and
# TrueType (Nature rejects Type 3 and unembedded fonts); every word must be set
# at 5-7 pt (panel letters 8 pt bold; document mode 8-10 pt, letters 11 pt bold);
# no two words may overlap; no word may
# run past the page edge (a clipped tick label) (catches collisions the source check cannot see, e.g. a table number
# on top of a row label); and no negative number may be set with a hyphen instead of
# a minus sign (U+2212). Returns the problems found.
nature_audit_pdf <- function(pdf_file, tol_pt = 0.5, words_pdf = pdf_file) {
  sp <- fig_spec()
  f <- pdftools::pdf_fonts(pdf_file)
  nm <- sub("^[A-Z]{6}\\+", "", f$name)
  tt <- grepl("truetype", f$type, ignore.case = TRUE)
  bad_fonts <- unique(c(
    nm[!grepl(NATURE_FONT_RE, nm)],
    if (any(!f$embedded)) paste0(nm[!f$embedded], " (not embedded)"),
    if (any(!tt)) paste0(nm[!tt], " (", f$type[!tt], ", not TrueType)")))
  # words from words_pdf: save_nature passes a text-only render, so points drawn as
  # font glyphs (e.g. "+" censor marks) are not mistaken for text
  w <- as.data.frame(pdftools::pdf_data(words_pdf, font_info = TRUE)[[1]])
  # rendered text sizes: 5-7 pt, except panel letters (8 pt bold lowercase)
  is_tag <- grepl("^[a-z]$", w$text) & grepl("Bold", w$font_name) &
    abs(w$font_size - sp$tag_pt) < 0.05
  sz <- w$font_size[!is_tag]
  pg <- pdftools::pdf_pagesize(pdf_file)[1, ]
  outside <- unique(w$text[w$x < -0.2 | w$y < -0.2 | w$x + w$width > pg$width + 0.2 |
                           w$y + w$height > pg$height + 0.2])
  bad_sizes <- unique(w$text[!is_tag][sz < sp$min_pt - 0.05 | sz > sp$max_pt + 0.05])
  # a hyphen used as a minus: "-" before a digit at the start of a word or after a sign or
  # bracket ("-20", "(-0.5", "=-3"); after a letter or digit it is a hyphen ("IL-6", "1-5")
  hyphen_minus <- unique(w$text[grepl("(^|[^[:alnum:]])-[.]?[0-9]", w$text)])
  hits <- character()
  if (nrow(w) > 1) for (i in seq_len(nrow(w) - 1)) for (j in (i + 1):nrow(w)) {
    ox <- min(w$x[i] + w$width[i], w$x[j] + w$width[j]) - max(w$x[i], w$x[j])
    oy <- min(w$y[i] + w$height[i], w$y[j] + w$height[j]) - max(w$y[i], w$y[j])
    if (ox > tol_pt && oy > tol_pt)
      hits <- c(hits, sprintf("'%s' overlaps '%s'", w$text[i], w$text[j]))
  }
  list(bad_fonts = bad_fonts, overlaps = hits, bad_sizes = bad_sizes, outside = outside,
       hyphen_minus = hyphen_minus, sizes_pt = sort(unique(round(w$font_size, 2))))
}

# ---- Text crossing lines or marks (rendered check) ----
# The figure as one grob tree, built once so that every file (and every audit render)
# shows the same thing, e.g. the same jittered points.
plot_grob <- function(plot) {
  if (inherits(plot, "patchwork")) patchwork::patchworkGrob(plot)
  else if (inherits(plot, "ggplot")) ggplotGrob(plot) else plot
}
# Draws a grob tree into a temporary PDF on the figure's PDF device.
render_pdf <- function(g, width_mm, height_mm) {
  f <- tempfile(fileext = ".pdf")
  nature_pdf_device()(f, width = width_mm / 25.4, height = height_mm / 25.4, bg = "white")
  tryCatch(grid::grid.draw(g), finally = grDevices::dev.off())   # no grid.newpage(): page 1
  f
}
# The same grob tree drawn at its own size in the middle of a larger page: words that run
# off the real page are complete here, so comparing the two word lists finds clipped text
# (a long axis title on a short figure) that the page-bounds test cannot see.
render_pdf_wide <- function(g, width_mm, height_mm, pad_mm = 40) {
  f <- tempfile(fileext = ".pdf")
  nature_pdf_device()(f, width = (width_mm + 2 * pad_mm) / 25.4, height = (height_mm + 2 * pad_mm) / 25.4,
                      bg = "white")
  tryCatch({
    grid::pushViewport(grid::viewport(width = grid::unit(width_mm, "mm"), height = grid::unit(height_mm, "mm"),
                                      clip = "off"))
    grid::grid.draw(g)
    grid::popViewport()
  }, finally = grDevices::dev.off())
  f
}
words_cut_off <- function(page_pdf, wide_pdf) {
  wa <- pdftools::pdf_data(page_pdf)[[1]]$text
  wb <- pdftools::pdf_data(wide_pdf)[[1]]$text
  # the same characters on both pages: nothing is cut off, even if a PDF reader splits
  # a word differently ("n/2" as "n" + "/2") on the two pages
  chars <- function(w) table(strsplit(paste(w, collapse = ""), "")[[1]])
  ca <- chars(wa); cb <- chars(wb)
  have_c <- as.integer(ca[names(cb)]); have_c[is.na(have_c)] <- 0L
  if (all(as.integer(cb) <= have_c)) return(character())
  a <- table(wa); b <- table(wb)
  k <- names(b)
  have <- as.integer(a[k]); have[is.na(have)] <- 0L
  k[as.integer(b) > have]
}
# Text made transparent (sizes kept, so the layout is unchanged); label boxes stay,
# because a white box behind a label is a deliberate mask. Rasters are smoothed so the
# steps between data cells of a raster do not look like lines.
hide_text <- function(g) {
  if (inherits(g, c("textrepeltree", "labelrepeltree"))) return(grid::nullGrob())
  if (inherits(g, "text")) {
    if (is.null(g$gp)) g$gp <- grid::gpar(col = NA) else g$gp$col <- NA
    return(g)
  }
  if (inherits(g, "rastergrob")) { g$interpolate <- TRUE; return(g) }
  if (inherits(g, "gtable")) { g$grobs <- lapply(g$grobs, hide_text); return(g) }
  if (inherits(g, "gTree") && length(g$children)) g$children[] <- lapply(g$children, hide_text)
  g
}
# Only the text, in black, so its ink can be located (points drawn as glyphs, such as
# "+" censor marks, are marks and disappear here).
only_text <- function(g) {
  if (inherits(g, "text")) {
    if (is.null(g$gp)) g$gp <- grid::gpar(col = "black", alpha = 1) else { g$gp$col <- "black"; g$gp$alpha <- 1 }
    return(g)
  }
  if (inherits(g, "gtable")) { g$grobs <- lapply(g$grobs, only_text); return(g) }
  if (inherits(g, "gTree") && !inherits(g, c("textrepeltree", "labelrepeltree"))) {
    if (length(g$children)) g$children[] <- lapply(g$children, only_text)
    return(g)
  }
  grid::nullGrob()
}
# For each word: find its ink in the text-only render, shrink that box by shrink_mm
# (less for glyphs narrower than 4 x shrink), and look in the text-free render for sharp
# colour edges inside it. A line, curve, point or border running through a word leaves
# edges; text on a plain fill (a node, a cell, a band, a white label box) leaves none.
nature_audit_marks <- function(plot, width_mm, height_mm, dpi = 300,
                               shrink_mm = 0.3, edge = 40, min_edges = 3) {
  g <- if (grid::is.grob(plot)) plot else {                # measure text on the PDF device
    f <- tempfile(fileext = ".pdf")
    nature_pdf_device()(f, width = width_mm / 25.4, height = height_mm / 25.4, bg = "white")
    tryCatch(plot_grob(plot), finally = grDevices::dev.off())
  }
  text_pdf <- render_pdf(only_text(g), width_mm, height_mm)
  free_pdf <- render_pdf(hide_text(g), width_mm, height_mm)
  ink <- pdftools::pdf_render_page(text_pdf, page = 1, dpi = dpi, numeric = FALSE)
  bm  <- pdftools::pdf_render_page(free_pdf, page = 1, dpi = dpi, numeric = FALSE)
  w <- as.data.frame(pdftools::pdf_data(text_pdf)[[1]])
  px <- dpi / 72; s <- shrink_mm / 25.4 * dpi; W <- dim(bm)[2]; H <- dim(bm)[3]
  # ink runs (merging gaps of up to 3 px between letters) that touch the word's core range
  runs_touching <- function(v, core) {
    r <- rle(v); ends <- cumsum(r$lengths); starts <- ends - r$lengths + 1
    gap <- !r$values & r$lengths <= 3 & seq_along(r$values) > 1 & seq_along(r$values) < length(r$values)
    r$values[gap] <- TRUE
    r2 <- rle(inverse.rle(r)); e2 <- cumsum(r2$lengths); s2 <- e2 - r2$lengths + 1
    keep <- r2$values & e2 >= core[1] & s2 <= core[2]
    if (!any(keep)) return(NULL)
    c(min(s2[keep]), max(e2[keep]))
  }
  hits <- character()
  for (i in seq_len(nrow(w))) {
    # pdf_data boxes are whole points (cut, not rounded): search 2 pt beyond them
    xs <- max(1, floor((w$x[i] - 1) * px) + 1):min(W, ceiling((w$x[i] + w$width[i] + 2) * px))
    ys <- max(1, floor((w$y[i] - 1) * px) + 1):min(H, ceiling((w$y[i] + w$height[i] + 2) * px))
    if (length(xs) < 2 || length(ys) < 2) next
    m <- Reduce(pmin, lapply(1:3, function(k) matrix(as.integer(ink[k, xs, ys]), length(xs)))) < 160
    cx <- runs_touching(apply(m, 1, any), c(floor(w$x[i] * px) + 1, ceiling((w$x[i] + w$width[i]) * px)) - xs[1] + 1)
    cy <- runs_touching(apply(m, 2, any), c(floor(w$y[i] * px) + 1, ceiling((w$y[i] + w$height[i]) * px)) - ys[1] + 1)
    if (is.null(cx) || is.null(cy)) next
    sx <- min(s, (diff(cx) + 1) / 4); sy <- min(s, (diff(cy) + 1) / 4)
    bx <- (xs[1] - 1 + cx[1] + ceiling(sx)):(xs[1] - 1 + cx[2] - ceiling(sx))
    by <- (ys[1] - 1 + cy[1] + ceiling(sy)):(ys[1] - 1 + cy[2] - ceiling(sy))
    if (length(bx) < 1 || length(by) < 1 || bx[1] > bx[length(bx)] || by[1] > by[length(by)]) next
    bx <- max(1, bx[1] - 1):min(W, bx[length(bx)] + 1); by <- max(1, by[1] - 1):min(H, by[length(by)] + 1)
    ch <- lapply(1:3, function(k) matrix(as.integer(bm[k, bx, by]), length(bx)))
    dh <- Reduce(pmax, lapply(ch, function(z) abs(z[-1, , drop = FALSE] - z[-nrow(z), , drop = FALSE])))
    dv <- Reduce(pmax, lapply(ch, function(z) abs(z[, -1, drop = FALSE] - z[, -ncol(z), drop = FALSE])))
    if (sum(dh > edge) + sum(dv > edge) >= min_edges) hits <- c(hits, w$text[i])
  }
  list(crossed = unique(hits), text_pdf = text_pdf)
}

# Text files and CSVs are written as UTF-8 whatever the session's locale: under a
# non-UTF-8 locale (LC_ALL=C) R would write a degree sign marked as UTF-8 as "<U+00B0>".
# Strings marked UTF-8 or latin1 are converted to UTF-8; unmarked strings are kept as
# they are when they are valid UTF-8 and converted from the native encoding otherwise;
# the bytes are then written without translation.
utf8_bytes <- function(x) {
  x <- as.character(x)
  enc <- Encoding(x)
  conv <- !is.na(x) & (enc %in% c("UTF-8", "latin1") | (enc == "unknown" & !validUTF8(x)))
  x[conv] <- enc2utf8(x[conv])
  Encoding(x) <- "unknown"            # declared native: written byte for byte
  x
}
# A legend or any other text file, as UTF-8.
alt_text <- function(legend) {                     # a short description for screen readers, from the legend
  t <- sub("^Fig\\. \\|\\s*", "", legend)
  sent <- strsplit(t, "(?<=\\.) (?=[A-Za-z])", perl = TRUE)[[1]]
  m <- regmatches(t, gregexpr("(?<=\\. |^)([a-h](?:, [a-h])*), .*?(?=\\. [A-Za-z]|; |$)", t, perl = TRUE))[[1]]
  m <- vapply(m, function(x) { if (lengths(regmatches(x, gregexpr("(", x, fixed = TRUE))) > lengths(regmatches(x, gregexpr(")", x, fixed = TRUE))))
    x <- sub("\\s*\\([^()]*$", "", x); x }, "", USE.NAMES = FALSE)
  out <- if (length(m)) paste0("Figure: ", sent[1], " ", paste0("Panel ", sub(", ", ": ", m, fixed = TRUE), ".", collapse = " "))
         else paste0("Figure: ", paste(utils::head(sent, 2), collapse = " "))
  if (nchar(out) > 600) { cut <- gregexpr("\\. ", substr(out, 1, 600))[[1]]; out <- substr(out, 1, max(cut)) }
  out
}
write_text <- function(text, file) {
  if ((exists("COLOURS") && length(COLOURS)) || (exists("GROUP_COLOURS") && length(GROUP_COLOURS)))
    if (grepl("\\b(blue|orange|green|vermillion|purple|sky blue|yellow|grey|black)\\b", text, ignore.case = TRUE)) {
      text <- paste0(text, " [The colours were changed: check the colour names in this legend.]")
      message("Colours were changed: the legend names colours; check them.") }
  if (grepl("_legend\\.txt$", file) && length(.d2f_stats)) {     # section 12: assumption checks, said in the legend
    text <- paste0(text, " Checks of the test assumptions (data2fig): ", paste(unique(.d2f_stats), collapse = "; "), ".")
    stats_to_provenance(sub("_legend\\.txt$", "", file))
  }
  writeLines(utf8_bytes(text), file, useBytes = TRUE)
  if (grepl("_legend\\.txt$", file)) writeLines(utf8_bytes(alt_text(text)), sub("_legend\\.txt$", "_alt_text.txt", file), useBytes = TRUE)
  invisible(file)
}
# A CSV as UTF-8 (text columns and column names), otherwise exactly as utils::write.csv().
write_csv_utf8 <- function(df, file, row.names = FALSE) {
  df <- as.data.frame(df)
  txt <- vapply(df, function(v) is.character(v) || is.factor(v), logical(1))
  df[txt] <- lapply(df[txt], utf8_bytes)
  names(df) <- utf8_bytes(names(df))
  utils::write.csv(df, file, row.names = row.names)
  invisible(file)
}

# Source data, written so that R mode and SQL mode give byte-identical files: numbers
# are rounded to 12 significant digits (DuckDB and R sum in different orders); UTF-8.
write_source <- function(df, file) {
  df <- as.data.frame(df)
  if (grepl("_source_data[A-Za-z0-9_]*\\.csv$", file)) fidelity_check(df, sub("_source_data[A-Za-z0-9_]*\\.csv$", "", file), basename(file))   # section 11
  num <- vapply(df, is.numeric, logical(1))
  df[num] <- lapply(df[num], function(v) signif(v, 12))
  write_csv_utf8(df, file)
}

# Writes, all at final size:
#   .pdf           main-figure file (vector, Arial embedded as TrueType, editable)
#   .svg           vector copy with editable text (refers to Arial; fonts not embedded)
#   .png           600 dpi preview for Word or slides (not a Nature main-figure format)
#   .tiff          300 dpi RGB, Nature's Extended Data format (max 300 dpi)
# The PDF is rendered to a temporary file and audited first; nothing is written
# if the audit finds a bad font, a bad text size, overlapping text, text cut off at
# the edge, text crossed by a line or mark, or a hyphen used as a minus sign.
# Document mode: width_mm and height_mm are the design size; the files are written
# at the printed size (x 1.5, zoom_plot()) as PDF, SVG and PNG (no TIFF).
# The workspace values a figure refers to (followed through functions and the values they use), so
# tools/combine_panels.R can redraw it; other objects in the workspace (earlier scripts, other data)
# are not saved. Connections and objects over 50 MB are left out.
plot_globals <- function(plot, g = globalenv()) {
  avail <- ls(g); if (!requireNamespace("codetools", quietly = TRUE)) return(list())
  names_in <- character(); seen <- list()
  skip_env <- function(e) identical(e, g) || identical(e, emptyenv()) || identical(e, baseenv()) ||
    isNamespace(e) || nzchar(environmentName(e))
  walk <- function(x, depth = 0) {
    if (is.null(x) || is.data.frame(x)) return(invisible())   # environments are visited once (seen), lists cannot loop
    if (is.function(x)) {
      if (!is.primitive(x)) {
        e <- environment(x)
        # only a function that looks names up in the workspace can need a workspace value
        # (functions from packages, ggplot2's own included, cannot), so only these are read
        if (!is.null(e) && identical(topenv(e), g))
          names_in <<- c(names_in, tryCatch(suppressWarnings(codetools::findGlobals(x)), error = function(e) character()))
        if (!is.null(e) && !skip_env(e)) walk(e, depth + 1)
      }
    } else if (is.language(x)) {
      names_in <<- c(names_in, all.names(x))
    } else if (is.environment(x)) {
      if (skip_env(x) || any(vapply(seen, identical, TRUE, x))) return(invisible())
      seen[[length(seen) + 1]] <<- x
      for (v in setdiff(ls(x, all.names = TRUE), "..."))
        walk(tryCatch(get(v, x, inherits = FALSE), error = function(e) NULL), depth + 1)
    } else if (inherits(x, "S7_object")) {                 # ggplot2 4: a plot's parts are S7 properties
      at <- attributes(x); at$S7_class <- NULL; at$class <- NULL; walk(at, depth + 1)
      if (typeof(x) == "list") walk(unclass(x), depth + 1)   # aes(), labels and themes are S7 lists
    } else if (is.list(x)) {
      for (v in x) walk(v, depth + 1)
    }
    invisible()
  }
  walk(plot)
  keep <- character(); todo <- intersect(unique(names_in), avail)
  while (length(todo)) {
    v <- todo[1]; todo <- todo[-1]; if (v %in% keep) next
    obj <- get(v, g)
    if (inherits(obj, c("DBIConnection", "connection")) || as.numeric(utils::object.size(obj)) >= 50e6) next
    keep <- c(keep, v); before <- length(names_in); walk(obj)
    todo <- union(todo, setdiff(intersect(unique(names_in[-seq_len(before)]), avail), keep))
  }
  mget(keep, envir = g)
}
file_hash <- function(f) {                              # SHA-256 where R has it (4.5+), MD5 before
  if (exists("sha256sum", envir = asNamespace("tools"), inherits = FALSE))
    paste0("sha256:", unname(getExportedValue("tools", "sha256sum")(f)))
  else paste0("md5:", unname(tools::md5sum(f)))
}
json_str <- function(x) {
  x <- enc2utf8(as.character(x))
  x <- gsub("\\", "\\\\", x, fixed = TRUE); x <- gsub("\"", "\\\"", x, fixed = TRUE)
  x <- gsub("\n", "\\n", x, fixed = TRUE); x <- gsub("\t", "\\t", x, fixed = TRUE)
  paste0("\"", gsub("[[:cntrl:]]", " ", x), "\"")
}
# <name>_provenance.json: how the saved files were made, so another person can check them
# (the same data file, R and package versions should give the same figure). Written only
# after every check has passed. It holds the data file's name, not its folder.
write_provenance <- function(stem, files, width_mm, height_mm, target) {
  pk <- sort(loadedNamespaces())
  pk <- vapply(pk, function(p) tryCatch(as.character(utils::packageVersion(p)), error = function(e) "?"), "")
  kv <- function(k, v) paste0("    ", json_str(k), ": ", v)
  data_lines <- if (!is.null(.d2f_input) && file.exists(.d2f_input))
    c(kv("file", json_str(basename(.d2f_input))), kv("hash", json_str(file_hash(.d2f_input))))
  else kv("file", "null")
  out_lines <- vapply(files[file.exists(files)], function(f) kv(basename(f), json_str(file_hash(f))), "")
  pk_lines <- kv(names(pk), json_str(pk))
  block <- function(lines) paste0("{\n", paste(lines, collapse = ",\n"), "\n  }")
  txt <- paste0("{\n",
    "  \"data2fig_kit\": ", json_str(KIT_VERSION), ",\n",
    "  \"created_utc\": ", json_str(format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")), ",\n",
    "  \"target\": ", json_str(target), ",\n",
    "  \"size_mm\": [", width_mm, ", ", height_mm, "],\n",
    "  \"checks\": \"nature_check() and the PDF audit passed\",\n",
    "  \"data_fidelity\": ", json_str(.d2f_fidelity), ",\n",
    "  \"statistics_checks\": ", json_str(if (length(.d2f_stats)) paste(unique(.d2f_stats), collapse = "; ") else "none recorded"), ",\n",
    "  \"r_version\": ", json_str(R.version.string), ",\n",
    "  \"platform\": ", json_str(R.version$platform), ",\n",
    "  \"data\": ", block(data_lines), ",\n",
    "  \"outputs\": ", block(out_lines), ",\n",
    "  \"packages\": ", block(pk_lines), "\n}\n")
  writeLines(enc2utf8(txt), paste0(stem, "_provenance.json"), useBytes = TRUE)
}

save_nature <- function(plot, name, width_mm, height_mm,
                        dir = "nature_figures", dpi = NATURE$dpi) {
  if (inherits(plot, "ggplot")) plot <- apply_group_colours(plot)                          # GROUP_COLOURS
  keep <- list(plot = plot, width_mm = width_mm, height_mm = height_mm,   # for tools/combine_panels.R
               globals = plot_globals(plot))
  if (!requireNamespace("pdftools", quietly = TRUE))
    install.packages("pdftools", repos = cran_repos())
  sp <- fig_spec()
  if (sp$target == "document") {
    too_big <- doc_size_problem(width_mm, height_mm, sp)
    if (!is.null(too_big)) stop("D2F-E4003: ", too_big, " Nothing was saved.")
    if (!inherits(plot, "ggplot"))
      stop("D2F-E1001: ", "Document mode enlarges a ggplot or patchwork figure; this one is a ", class(plot)[1],
           ". Pass the ggplot or patchwork object, or set TARGET <- \"nature\". Nothing was saved.")
    plot <- zoom_plot(plot, sp)
    width_mm <- width_mm * sp$zoom; height_mm <- height_mm * sp$zoom
  }
  sz <- list(width = width_mm, height = height_mm, units = "mm", bg = "white")
  # build once (on the PDF device, which measures the text) and save every file from it
  tmp <- tempfile(fileext = ".pdf")
  nature_pdf_device()(tmp, width = width_mm / 25.4, height = height_mm / 25.4, bg = "white")
  g <- tryCatch({ g <- plot_grob(plot); grid::grid.draw(g); g }, finally = grDevices::dev.off())
  marks <- nature_audit_marks(g, width_mm, height_mm)
  crossed <- marks$crossed
  audit <- nature_audit_pdf(tmp, words_pdf = marks$text_pdf)
  audit$outside <- unique(c(audit$outside, words_cut_off(tmp, render_pdf_wide(g, width_mm, height_mm))))
  cat(sprintf("PDF audit: fonts %s; text sizes %s; text overlaps: %s; text inside page: %s\n",
              if (length(audit$bad_fonts)) paste("FAIL", paste(audit$bad_fonts, collapse = ", ")) else "PASS",
              if (length(audit$bad_sizes)) paste(sprintf("FAIL outside %g-%g pt:", sp$min_pt, sp$max_pt),
                                                 paste(audit$bad_sizes, collapse = ", "))
              else paste0("PASS (", paste(audit$sizes_pt, collapse = "/"), " pt)"),
              if (length(audit$overlaps)) paste("FAIL", paste(audit$overlaps, collapse = "; ")) else "PASS",
              if (length(audit$outside)) paste("FAIL (cut off at the edge):", paste(audit$outside, collapse = ", ")) else "PASS"))
  cat(sprintf("Text over lines or marks: %s\n", if (length(crossed))
    paste("FAIL (a line, curve, point or border runs through):", paste(crossed, collapse = ", ")) else "PASS"))
  cat(sprintf("Minus signs: %s\n", if (length(audit$hyphen_minus))
    paste0("FAIL (hyphen instead of a minus sign, U+2212; use label_minus() or true_minus()): ",
           paste(audit$hyphen_minus, collapse = ", ")) else "PASS"))
  if (length(audit$bad_fonts) || length(audit$overlaps) || length(audit$bad_sizes) || length(audit$outside) ||
      length(crossed) || length(audit$hyphen_minus))
    stop("D2F-E4002: ", "Rendered PDF fails the audit above: nothing was saved.",
         if (length(audit$bad_fonts) && check_without_arial())
           paste0(" (DATA2FIG_CHECK_WITHOUT_ARIAL: the fonts fail because Arial is not installed here; the ",
                  "other lines are measured in the substitute font, which has Arial's widths only if it is ",
                  "Liberation Sans.)"))
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  stem <- file.path(dir, name)
  file.copy(tmp, paste0(stem, ".pdf"), overwrite = TRUE)
  do.call(ggsave, c(list(paste0(stem, ".svg"), g, device = svglite::svglite), sz))
  if (sp$target == "document") {
    do.call(ggsave, c(list(paste0(stem, ".png"), g, device = ragg::agg_png, dpi = dpi), sz))
    saveRDS(keep, paste0(stem, ".rds"))                  # the figure object, to combine panels later
    write_provenance(stem, paste0(stem, c(".pdf", ".svg", ".png")), width_mm, height_mm, sp$target)
    message(sprintf("Saved %s.{pdf,svg,png}  (%g x %g mm, document size)",
                    file.path(normalizePath(dir), name), width_mm, height_mm))
    return(invisible(paste0(stem, c(".pdf", ".svg", ".png"))))
  }
  do.call(ggsave, c(list(paste0(stem, ".tiff"), g, device = ragg::agg_tiff,
                         dpi = 300, compression = "lzw"), sz))
  do.call(ggsave, c(list(paste0(stem, ".png"), g, device = ragg::agg_png,
                         dpi = dpi), sz))
  saveRDS(keep, paste0(stem, ".rds"))                    # the figure object, to combine panels later
  write_provenance(stem, paste0(stem, c(".pdf", ".svg", ".tiff", ".png")), width_mm, height_mm, sp$target)
  message(sprintf("Saved %s.{pdf,svg,tiff,png}  (%g x %g mm)",
                  file.path(normalizePath(dir), name), width_mm, height_mm))
  invisible(paste0(stem, c(".pdf", ".svg", ".tiff", ".png")))
}

# ---------------------------------------------------------------------------
# 7. Excel workbooks. If DATA_FILE names an .xlsx, .xlsm or .xls file, the sheet SHEET
#    (default: the first) is written to a temporary UTF-8 CSV, rows above the header can
#    be skipped with SKIP, and DATA_FILE then points at that CSV, so R mode and SQL mode
#    read exactly the same data. The checks are those of tools/excel_to_csv.R.
# ---------------------------------------------------------------------------
excel_as_csv <- function(path, sheet = 1, skip = 0) {
  if (!requireNamespace("readxl", quietly = TRUE)) install.packages("readxl", repos = cran_repos())
  if (!file.exists(path)) stop("D2F-E2003: ", "No file at ", path, " (working directory: ", getwd(), "); set DATA_FILE to the full path; nothing was saved.")
  sheets <- readxl::excel_sheets(path)
  sh <- if (is.numeric(sheet)) sheets[sheet] else sheet
  if (length(sh) != 1 || is.na(sh) || !sh %in% sheets)
    stop("D2F-E2003: ", "Sheet ", sheet, " is not in ", basename(path), ". Its sheets: ", paste(sheets, collapse = ", "), "; set SHEET; nothing was saved.")
  tb <- readxl::read_excel(path, sheet = sh, skip = skip, .name_repair = "minimal", guess_max = 10000)
  d <- as.data.frame(tb, stringsAsFactors = FALSE); names(d) <- names(tb)
  empty <- as.matrix(as.data.frame(lapply(d, function(v) is.na(v) | (is.character(v) & trimws(v) == ""))))
  keep_c <- if (ncol(d)) colSums(!empty) > 0 else logical(); keep_r <- if (ncol(d)) rowSums(!empty) > 0 else logical()
  nm <- names(d); d <- d[keep_r, keep_c, drop = FALSE]; nm <- nm[keep_c]
  if (!nrow(d) || !ncol(d)) stop("D2F-E2003: ", "Sheet ", sh, " of ", basename(path), " has no data; nothing was saved.")
  blank <- !nzchar(trimws(nm))
  if (sum(blank) >= max(1, ncol(d) - 1))
    stop("D2F-E2003: ", "The header row of sheet ", sh, " is mostly empty: if the first row is a title, add SKIP <- 1 (or more) under DATA_FILE; nothing was saved.")
  nm[blank] <- paste0("column_", which(blank)); nm <- make.unique(nm, sep = "_"); names(d) <- nm
  for (j in seq_along(d)) if (inherits(d[[j]], c("POSIXct", "Date"))) d[[j]] <- format(d[[j]], "%Y-%m-%d %H:%M:%S")
  for (j in seq_along(d)) if (is.character(d[[j]]) && all(is.na(d[[j]]) | grepl(" 00:00:00$", d[[j]]))) d[[j]] <- sub(" 00:00:00$", "", d[[j]])
  out <- file.path(tempdir(), paste0(sub("\\.(xlsx|xlsm|xls)$", "", basename(path), ignore.case = TRUE), "_", gsub("[^A-Za-z0-9_-]+", "_", sh), ".csv"))
  utils::write.csv(d, out, row.names = FALSE, na = "", fileEncoding = "UTF-8")
  message("Read sheet '", sh, "' of ", basename(path), " (", nrow(d), " rows; columns: ", paste(nm, collapse = ", "), ")")
  out
}
# the user's own data file, before any cleaned copy replaces DATA_FILE: its SHA-256 goes into
# the provenance record that save_nature() writes next to each figure
.d2f_input <- if (exists("DATA_FILE") && is.character(DATA_FILE) && length(DATA_FILE) == 1 &&
                  !is.na(DATA_FILE) && nzchar(DATA_FILE) && file.exists(DATA_FILE)) normalizePath(DATA_FILE) else NULL
if (exists("DATA_FILE") && is.character(DATA_FILE) && length(DATA_FILE) == 1 && grepl("\\.(xlsx|xlsm|xls)$", DATA_FILE, ignore.case = TRUE))
  DATA_FILE <- excel_as_csv(DATA_FILE, if (exists("SHEET")) SHEET else 1, if (exists("SKIP")) SKIP else 0)

# ---------------------------------------------------------------------------
# 8. Other CSV dialects, wide tables and colours (all optional, set at the top of a script).
#    A CSV saved by Excel in many European locales uses ";" between fields and "," as the
#    decimal mark, often in Windows-1252, and Excel's "CSV UTF-8" starts with a byte-order
#    mark; tab-separated files are common too. Such a file is rewritten as a plain UTF-8
#    CSV first, so R mode and SQL mode read the same table.
#    WIDE_COLS <- c("Day0", "Day7") stacks those columns into two: NAMES_TO (default
#    "group") holds the column name and VALUES_TO (default "value") its value; the other
#    columns are repeated on every row.
#    COLOURS overrides the palette: named (blue = "#1F77B4") or, unnamed, in series order
#    (first, second, ... colour). The colour checks still run on the result.
# ---------------------------------------------------------------------------
plain_csv <- function(d, path) {                       # numbers unquoted, text quoted, as written by hand
  num_like <- vapply(d, function(v) all(is.na(v) | grepl("^\\s*[+-]?(\\d+\\.?\\d*|\\.\\d+)([eE][+-]?\\d+)?\\s*$", v)), TRUE)
  utils::write.csv(d, path, row.names = FALSE, na = "", quote = which(!num_like), fileEncoding = "UTF-8")
  path
}
clean_csv <- function(path) {
  if (!file.exists(path)) return(path)
  cut <- file.size(path) > 5e6
  gz <- grepl("\\.gz$", path, ignore.case = TRUE)          # .csv.gz / .tsv.gz: read through gzfile()
  if (gz) cut <- TRUE
  zc <- gzfile(path, "rb"); raw <- readBin(zc, "raw", 5e6); close(zc); bom <- length(raw) >= 3 && all(raw[1:3] == as.raw(c(0xef, 0xbb, 0xbf)))
  body <- if (bom) raw[-(1:3)] else raw; body <- body[body != as.raw(0)]
  # a cut at 5 MB can split a character: allow up to 3 incomplete bytes at the end
  ok_k <- Filter(function(k) validUTF8(rawToChar(body[seq_len(length(body) - k)])),
                 0:(if (cut) min(3, length(body) - 1) else 0))
  utf8 <- length(ok_k) > 0
  if (utf8) body <- body[seq_len(length(body) - ok_k[1])]  # drop a character split by the cut
  enc <- if (utf8) "UTF-8" else "CP1252"
  first <- readLines(textConnection(iconv(rawToChar(body), enc, "UTF-8")), n = 1, warn = FALSE)
  unq <- gsub('"[^"]*"', "", first)                       # separators inside quoted names do not count
  cnt <- function(ch) lengths(regmatches(unq, gregexpr(ch, unq, fixed = TRUE)))
  sep <- c(",", ";", "\t")[which.max(c(cnt(","), cnt(";"), cnt("\t")) + c(0.5, 0, 0))]
  if (!bom && utf8 && sep == "," && !gz) return(path)   # a plain CSV: read as it is (a .gz is unpacked below)
  con <- file(path, encoding = if (bom) "UTF-8-BOM" else enc)
  d <- utils::read.table(con, sep = sep, header = TRUE, colClasses = "character", check.names = FALSE, quote = "\"",
                         na.strings = c("NA", ""), comment.char = "", strip.white = TRUE, fill = TRUE)
  conv <- character()
  if (sep == ";") for (j in seq_along(d)) {             # decimal commas (and dots as thousands marks) in number columns
    v <- d[[j]]; ok <- is.na(v) | grepl("^[+-]?(\\d{1,3}(\\.\\d{3})+|\\d+)(,\\d+)?([eE][+-]?\\d+)?$", v)
    if (all(ok) && any(grepl(",", v[!is.na(v)]))) { d[[j]] <- sub(",", ".", gsub(".", "", v, fixed = TRUE), fixed = TRUE); conv <- c(conv, names(d)[j]) }
  }
  out <- file.path(tempdir(), paste0("clean_", basename(sub("\\.(txt|tsv)$", ".csv", sub("\\.gz$", "", path, ignore.case = TRUE), ignore.case = TRUE))))
  plain_csv(d, out)
  message("Read ", basename(path), " as ", c("," = "comma", ";" = "semicolon", "\t" = "tab")[[sep]], "-separated", if (!utf8) ", Windows-1252 text" else "",
          if (bom) ", with a byte-order mark" else "", if (length(conv)) paste0("; decimal commas in: ", paste(conv, collapse = ", ")) else "")
  out
}
if (exists("DATA_FILE") && is.character(DATA_FILE) && length(DATA_FILE) == 1 && grepl("\\.(csv|txt|tsv)(\\.gz)?$", DATA_FILE, ignore.case = TRUE))
  DATA_FILE <- clean_csv(DATA_FILE)
if (exists("WIDE_COLS") && length(WIDE_COLS)) {
  if (!exists("DATA_FILE") || is.null(DATA_FILE)) message("WIDE_COLS applies to your own file; the demo data are used as they are.") else {
    nt <- if (exists("NAMES_TO")) NAMES_TO else "group"; vt <- if (exists("VALUES_TO")) VALUES_TO else "value"
    wd <- utils::read.csv(DATA_FILE, check.names = FALSE, colClasses = "character", na.strings = c("NA", ""))
    miss <- setdiff(WIDE_COLS, names(wd))
    if (length(miss)) stop("D2F-E2001: ", "WIDE_COLS names column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ", paste(names(wd), collapse = ", "), "; nothing was saved.")
    ids <- setdiff(names(wd), WIDE_COLS)
    if (any(c(nt, vt) %in% ids)) stop("D2F-E1001: ", "The data already have a column called ", paste(intersect(c(nt, vt), ids), collapse = " and "), "; set NAMES_TO and VALUES_TO to other names; nothing was saved.")
    long <- do.call(rbind, lapply(WIDE_COLS, function(w) { x <- wd[ids]; x[[nt]] <- w; x[[vt]] <- wd[[w]]; x }))
    long <- long[!is.na(long[[vt]]) & nzchar(trimws(long[[vt]])), , drop = FALSE]
    DATA_FILE <- plain_csv(long, file.path(tempdir(), paste0("long_", basename(DATA_FILE))))
    message("Stacked ", length(WIDE_COLS), " columns into '", nt, "' and '", vt, "': ", nrow(long), " rows. Use these as the column names below.")
  }
}
if (exists("COLOURS") && length(COLOURS)) {
  series_names <- c("blue", "orange", "green", "vermillion", "purple", "sky", "yellow")
  if (is.null(names(COLOURS))) { if (length(COLOURS) > 7) stop("D2F-E1001: ", "COLOURS gives more than 7 colours; nothing was saved."); names(COLOURS) <- series_names[seq_along(COLOURS)] }
  bad <- setdiff(names(COLOURS), names(nature_pal))
  if (length(bad)) stop("D2F-E1001: ", "COLOURS names unknown colour(s): ", paste(bad, collapse = ", "), ". Use: ", paste(names(nature_pal), collapse = ", "), "; nothing was saved.")
  okc <- vapply(COLOURS, function(cl) !inherits(try(grDevices::col2rgb(cl), silent = TRUE), "try-error"), TRUE)
  if (!all(okc)) stop("D2F-E1001: ", "Not a colour: ", paste(COLOURS[!okc], collapse = ", "), " (use e.g. \"#1F77B4\" or \"steelblue\"); nothing was saved.")
  nature_pal[names(COLOURS)] <- vapply(COLOURS, function(cl) grDevices::rgb(t(grDevices::col2rgb(cl)) / 255), "")
  nature_series <- unname(nature_pal[series_names])
  message("Colours replaced: ", paste(names(COLOURS), collapse = ", "), "; the colour checks still apply.")
}

# ---------------------------------------------------------------------------
# 9. GROUP_COLOURS <- c(Control = "grey50", Treated = "#D55E00") gives a named group its own
#    colour, in any figure whose colours or fills come from groups. It is applied to the plot
#    before the checks and before saving, so the colour checks judge the final colours. A
#    name that matches no group stops the script with the groups it does have.
# ---------------------------------------------------------------------------
.gc_seen <- new.env()
gc_hex <- function(x) { m <- grDevices::col2rgb(x, alpha = TRUE); toupper(grDevices::rgb(m[1, ], m[2, ], m[3, ], m[4, ], maxColorValue = 255)) }
recolour_leaf <- function(p) {
  b <- tryCatch(ggplot_build(p), error = function(e) NULL); if (is.null(b)) return(p)
  old <- list(); for (a in c("colour", "fill")) { sc <- b$plot$scales$get_scales(a)
    if (!is.null(sc) && sc$is_discrete()) { lv <- as.character(sc$get_limits()); if (length(lv)) old[[a]] <- list(sc = sc, map = stats::setNames(as.character(sc$map(lv)), lv)) } }
  if (!length(old)) return(p)
  assign("levels", unique(c(get0("levels", .gc_seen, ifnotfound = character()), unlist(lapply(old, function(o) names(o$map))))), envir = .gc_seen)
  swap <- character()                                            # old colour (RGBA hex) -> new colour
  for (a in names(old)) { o <- old[[a]]; hit <- intersect(names(GROUP_COLOURS), names(o$map)); if (!length(hit)) next
    cols <- o$map
    for (h in hit) { new <- GROUP_COLOURS[[h]]; alpha <- grDevices::col2rgb(cols[[h]], alpha = TRUE)[4] / 255
      if (a == "fill" && !is.null(old$colour) && h %in% names(old$colour$map)) {   # keep a template's lighter fill
        f <- grDevices::col2rgb(cols[[h]])[, 1] / 255; cc <- grDevices::col2rgb(old$colour$map[[h]])[, 1] / 255; room <- 1 - cc
        amt <- if (any(room > 0.05)) max(0, min(0.95, mean(((f - cc) / room)[room > 0.05]))) else 0
        if (amt > 0.05) new <- tint(new, amt) }
      new <- scales::alpha(new, alpha); swap[gc_hex(cols[[h]])] <- new; cols[[h]] <- new }
    sc <- o$sc; args <- list(values = cols, na.value = sc$na.value, guide = sc$guide)
    if (!inherits(sc$name, "waiver")) args["name"] <- list(sc$name)          # keep an empty (NULL) legend title empty
    for (f in c("labels", "breaks", "limits")) if (!is.null(sc[[f]]) && !inherits(sc[[f]], "waiver")) args[[f]] <- sc[[f]]
    p <- suppressMessages(p + do.call(if (a == "colour") scale_colour_manual else scale_fill_manual, args)) }
  if (length(swap)) {                                            # also lighter tints of each old colour (box fills, bands)
    for (h in names(swap)) for (amt in seq(0.1, 0.9, by = 0.05)) { t_old <- gc_hex(tint(substr(h, 1, 7), amt)); if (!t_old %in% names(swap)) swap[t_old] <- tint(substr(swap[[h]], 1, 7), amt) }
    assign("swap", c(get0("swap", .gc_seen, ifnotfound = character()), swap), envir = .gc_seen) }
  p
}
swap_fixed <- function(p) {                                      # hand-drawn keys, labels and diagram boxes in the old colours
  sw <- get0("swap", .gc_seen, ifnotfound = character()); if (!length(sw)) return(p)
  if (inherits(p, "patchwork")) p$patches$plots <- lapply(p$patches$plots, swap_fixed)
  for (L in p$layers) for (nm in c("colour", "fill")) { v <- L$aes_params[[nm]]
    if (is.character(v) && length(v)) { hx <- gc_hex(ifelse(is.na(v), "white", v)); k <- !is.na(v) & hx %in% names(sw); if (any(k)) { v[k] <- sw[hx[k]]; L$aes_params[[nm]] <- v } } }
  p
}
recolour <- function(p) {
  if (!inherits(p, "patchwork")) return(if (length(p$layers)) recolour_leaf(p) else p)
  p$patches$plots <- lapply(p$patches$plots, recolour)
  main <- p; main$patches <- NULL; class(main) <- setdiff(class(main), "patchwork")
  if (length(main$layers)) { m2 <- recolour_leaf(main); p$scales <- m2$scales }
  p
}
apply_group_colours <- function(p) {
  if (!exists("GROUP_COLOURS") || !length(GROUP_COLOURS)) return(p)
  if (is.null(names(GROUP_COLOURS)) || any(!nzchar(names(GROUP_COLOURS)))) stop("D2F-E1001: ", "GROUP_COLOURS needs a group name for every colour, e.g. c(Control = \"grey50\"); nothing was saved.")
  okc <- vapply(GROUP_COLOURS, function(cl) !inherits(try(grDevices::col2rgb(cl), silent = TRUE), "try-error"), TRUE)
  if (!all(okc)) stop("D2F-E1001: ", "Not a colour: ", paste(GROUP_COLOURS[!okc], collapse = ", "), "; nothing was saved.")
  assign("levels", character(), envir = .gc_seen); assign("swap", character(), envir = .gc_seen)
  p <- swap_fixed(recolour(p))
  lv <- get("levels", .gc_seen)
  if (!length(lv)) stop("D2F-E1001: ", "GROUP_COLOURS: this figure has no groups coloured by a legend; use COLOURS to change its colours; nothing was saved.")
  miss <- setdiff(names(GROUP_COLOURS), lv)
  if (length(miss)) stop("D2F-E1001: ", "GROUP_COLOURS names group(s) not in the figure: ", paste(miss, collapse = ", "), ". Its groups: ", paste(lv, collapse = ", "), "; nothing was saved.")
  p
}
apply_group_colours_list <- function(l) {
  if (!exists("GROUP_COLOURS") || !length(GROUP_COLOURS)) return(l)
  assign("levels", character(), envir = .gc_seen); assign("swap", character(), envir = .gc_seen); all_lv <- character()
  out <- lapply(l, function(p) { if (!inherits(p, "ggplot")) return(p); assign("levels", character(), envir = .gc_seen)
    q <- recolour(p); all_lv <<- c(all_lv, get("levels", .gc_seen)); q })
  out <- lapply(out, function(p) if (inherits(p, "ggplot")) swap_fixed(p) else p)
  if (!length(all_lv)) stop("D2F-E1001: ", "GROUP_COLOURS: this figure has no groups coloured by a legend; use COLOURS to change its colours; nothing was saved.")
  miss <- setdiff(names(GROUP_COLOURS), all_lv)
  if (length(miss)) stop("D2F-E1001: ", "GROUP_COLOURS names group(s) not in the figure: ", paste(miss, collapse = ", "), ". Its groups: ", paste(unique(all_lv), collapse = ", "), "; nothing was saved.")
  out
}

# ---------------------------------------------------------------------------
# 10. Experimental unit (pseudo-replication guard). A test that compares groups assumes
#    each row is an independent unit. If several rows come from one animal, person,
#    culture or plate (3 mice x 100 cells), n is the number of units, not of rows.
#    unit_guard() reads your file before the figure is drawn:
#      UNIT_COL <- NULL (default): if a column named like an ID (mouse_id, subject,
#        patient, replicate, well, ...) repeats inside a group, the script stops and asks;
#      UNIT_COL <- "mouse_id": the rows of each unit are averaged, so the statistics and
#        n use one value per unit; a unit found in more than one group stops the script
#        (a paired or repeated design: use the paired-slopes or time-course template);
#      UNIT_COL <- "none": you confirm that every row is an independent unit.
#    value may name several columns (x and y of a scatter plot): each is averaged per unit.
#    between: the columns a unit may not cross (default: all of keys); a Michaelis-Menten
#    series measures one preparation at every concentration, so there it is the state only.
#    The demo data are used as they are.
# ---------------------------------------------------------------------------
UNIT_ID_RE <- paste0("(^|[^a-z])(id|ids|subject|subjects|animal|animals|mouse|mice|rat|rats|patient|patients|",
                     "donor|donors|participant|participants|individual|individuals|replicate|replicates|rep|",
                     "biorep|batch|plate|well|culture|litter|cage|specimen|embryo|organoid|pot|plot)([^a-z]|$)")
unit_guard <- function(keys, value, file = DATA_FILE, unit = if (exists("UNIT_COL")) UNIT_COL else NULL,
                       between = keys) {
  if (is.null(file) || !is.character(file) || !file.exists(file)) return(file)        # demo data
  d <- utils::read.csv(file, check.names = FALSE, na.strings = c("NA", ""), stringsAsFactors = FALSE)
  if (!all(c(keys, value) %in% names(d)) || !all(vapply(d[value], is.numeric, TRUE))) return(file)   # the template reports it
  if (identical(unit, "none")) {
    message("Experimental unit: each row is an independent unit (UNIT_COL = \"none\"), n = rows.")
    return(file)
  }
  groups_of <- function(cols) if (length(cols)) interaction(d[cols], drop = TRUE, sep = " / ") else factor(rep("all", nrow(d)))
  cell <- groups_of(keys)
  if (is.null(unit)) {
    cand <- setdiff(names(d)[grepl(UNIT_ID_RE, tolower(names(d)))], c(keys, value))
    reps <- Filter(function(cn) any(tapply(d[[cn]], cell, function(v) anyDuplicated(v[!is.na(v)]) > 0)), cand)
    if (!length(reps)) {
      message("Experimental unit: no ID column repeats inside a group, so each row counts as one independent unit ",
              "(n = rows). If several rows come from one animal, person or culture, set UNIT_COL.")
      return(file)
    }
    cn <- reps[1]; nu <- length(unique(d[[cn]][!is.na(d[[cn]])]))
    stop("D2F-E3003: ", sprintf(paste0(
      "Column '%s' looks like an ID and repeats inside groups: the %d rows come from %d units, and one unit ",
      "has several rows in the same group, so those rows are not independent replicates (pseudo-replication: ",
      "n would count rows, not units). Set UNIT_COL <- \"%s\" to average the rows of each unit in each group, ",
      "or UNIT_COL <- \"none\" if every row really is an independent unit; nothing was saved."), cn, nrow(d), nu, cn))
  }
  if (!unit %in% names(d))
    stop("D2F-E2001: ", "UNIT_COL names a column not in the data: '", unit, "'. The data have: ",
         paste(names(d), collapse = ", "), "; nothing was saved.")
  if (anyNA(d[[unit]]))
    stop("D2F-E2005: ", sum(is.na(d[[unit]])), " row(s) have no value in UNIT_COL '", unit,
         "': fill them in or remove those rows; nothing was saved.")
  span <- tapply(as.character(groups_of(between)), d[[unit]], function(g) length(unique(g)))
  if (any(span > 1))
    stop("D2F-E3003: ", sprintf(paste0(
      "%d unit(s) of '%s' appear in more than one group (e.g. '%s'): this is a paired or repeated-measures design, ",
      "and this template compares independent groups. Use the paired-slopes or time-course template; nothing was saved."),
      sum(span > 1), unit, names(span)[span > 1][1]))
  key <- interaction(cell, d[[unit]], drop = TRUE, lex.order = TRUE)
  first <- !duplicated(key)
  out <- d[first, c(keys, unit), drop = FALSE]
  for (v in value) out[[v]] <- as.numeric(tapply(d[[v]], key, mean, na.rm = TRUE)[as.character(key[first])])
  per <- table(key)
  dir.create(file.path(tempdir(), "unit_means"), showWarnings = FALSE)
  path <- plain_csv(out, file.path(tempdir(), "unit_means", basename(file)))   # same file name in the legend
  if (exists("ROW_NOUN") && is.null(ROW_NOUN)) assign("ROW_NOUN", paste0(unit, " means"), envir = globalenv())
  message(sprintf("Experimental unit: UNIT_COL '%s': %d rows from %d units averaged to %d means, one per unit in each group (%s rows each); the statistics and n use the means.",
                  unit, nrow(d), length(unique(d[[unit]])), nrow(out), if (min(per) == max(per)) min(per) else paste0(min(per), "-", max(per))))
  path
}

# ---------------------------------------------------------------------------
# 11. Data fidelity. The figure code is written freely, so the kit checks what it drew
#    against your file on its own. When a figure's main source data (<name>_source_data.csv)
#    holds only columns of your file (one row per observation, as the data templates write
#    it), every row in it must be a row of your file with the same values, and every complete
#    row of your file (no missing value in those columns) must be in it, unless the script
#    said why it left rows out: exclude_rows(n, "reason"). Rows changed, invented or dropped
#    without a stated reason stop the script (D2F-E4006) and the figure's files are removed.
#    Summary tables (means, fits) carry computed columns and are not compared; the provenance
#    record says whether the check ran and what it found. Demo data are not compared. The
#    file compared is the one the figure read: after Excel, CSV dialect, WIDE_COLS and
#    UNIT_COL (unit means) steps of this kit.
# ---------------------------------------------------------------------------
.d2f_excluded <- list()
.d2f_fidelity <- "not checked (no source data of single rows from your file)"
exclude_rows <- function(n, reason) {
  if (n > 0) .d2f_excluded[[length(.d2f_excluded) + 1]] <<- list(n = n, reason = reason)
  invisible(n)
}
fidelity_check <- function(src, stem, part = "") {
  file <- if (exists("DATA_FILE")) DATA_FILE else NULL
  if (is.null(.d2f_input) || !is.character(file) || length(file) != 1 || !file.exists(file) || !nrow(src))
    return(invisible(NULL))
  inp <- tryCatch(utils::read.csv(file, check.names = FALSE, na.strings = c("NA", ""), stringsAsFactors = FALSE),
                  error = function(e) NULL)
  cols <- names(src)   # compared only if every column is a column of your file (one row per observation)
  if (is.null(inp) || !all(cols %in% names(inp)) || !any(vapply(inp[cols], is.numeric, TRUE))) {
    message("Data fidelity: ", part, " not compared (it holds computed or renamed columns)")
    return(invisible(NULL))
  }
  key <- function(d) do.call(paste, c(lapply(d[cols], function(v)
    if (is.numeric(v)) sprintf("%.9g", v) else as.character(v)), sep = "\r"))
  want <- inp[stats::complete.cases(inp[cols]), cols, drop = FALSE]
  ks <- table(key(src)); kw <- table(key(want)); both <- intersect(names(ks), names(kw))
  extra <- c(ks[setdiff(names(ks), names(kw))], pmax(ks[both] - kw[both], 0)); extra <- extra[extra > 0]
  gone  <- c(kw[setdiff(names(kw), names(ks))], pmax(kw[both] - ks[both], 0)); gone <- gone[gone > 0]
  said <- sum(vapply(.d2f_excluded, function(e) as.numeric(e$n), numeric(1)))
  why <- if (length(.d2f_excluded)) paste(vapply(.d2f_excluded, function(e) sprintf("%d %s", as.integer(e$n), e$reason), ""),
                                          collapse = "; ") else ""
  show <- function(k) paste(utils::head(gsub("\r", ", ", names(k)), 3), collapse = " | ")
  if (length(extra) || sum(gone) != said) {
    rm_files <- list.files(dirname(stem), full.names = TRUE,
                           pattern = paste0("^", gsub("([.()+^$])", "\\\\\\1", basename(stem)), "(\\.(pdf|svg|png|tiff|rds)|_provenance\\.json)$"))
    unlink(rm_files)
    stop("D2F-E4006: ", "The figure's source data do not match your file (", basename(.d2f_input), "), columns ",
         paste(cols, collapse = ", "), ": ",
         if (length(extra)) sprintf("%d row(s) are not rows of your file (values changed or invented), e.g. %s; ", sum(extra), show(extra)),
         if (sum(gone) != said) sprintf("%d complete row(s) of your file are missing (e.g. %s) but %d were declared with exclude_rows()%s; ",
                                        sum(gone), show(gone), as.integer(said), if (nzchar(why)) paste0(" (", why, ")") else ""),
         "the figure's files were removed, so nothing was saved. Draw every row of the file, or state why rows are left out.")
  }
  .d2f_fidelity <<- sprintf("passed: the %d source-data rows are rows of the table read from %s, and all %d complete rows of it are drawn%s",
                            nrow(src), basename(.d2f_input), nrow(want), if (said) sprintf(" except %d stated (%s)", as.integer(said), why) else "")
  message("Data fidelity: ", .d2f_fidelity)
  pj <- paste0(stem, "_provenance.json")
  if (file.exists(pj)) {
    txt <- readLines(pj, warn = FALSE, encoding = "UTF-8")
    i <- grep("^  \"data_fidelity\": ", txt)
    if (length(i)) txt[i] <- paste0("  \"data_fidelity\": ", json_str(.d2f_fidelity), ",")
    writeLines(enc2utf8(txt), pj, useBytes = TRUE)
  }
  invisible(NULL)
}

# ---------------------------------------------------------------------------
# 12. Test assumptions and multiple comparisons. The checks above cannot judge whether a
#    test suits the data, but two common problems can be measured and reported:
#    check_assumptions(fit) after a t test, ANOVA or regression: Shapiro-Wilk on the
#      residuals (3 to 5000 of them) and, with groups and values, a Brown-Forsythe test of
#      equal variances (skipped when the test is Welch's, which does not assume them);
#    p_family(p, "holm") for several P values that answer one question: adjusts them and
#      records the family and the method.
#    What they find is appended to the figure legend ("Checks of the test assumptions") and
#    written to the provenance record as statistics_checks. They report; they never block,
#    because whether a departure matters depends on the study: a person decides.
# ---------------------------------------------------------------------------
.d2f_stats <- character()
p_text <- function(p) if (is.na(p)) "NA" else if (p < 0.001) "< 0.001" else sprintf("= %.2g", p)
check_assumptions <- function(fit = NULL, resid = NULL, groups = NULL, values = NULL,
                              what = "the model", welch = FALSE) {
  r <- if (!is.null(fit)) stats::residuals(fit) else resid
  r <- r[is.finite(r)]
  notes <- if (length(r) >= 3 && length(r) <= 5000 && stats::sd(r) > 0) {
    sw <- stats::shapiro.test(r)$p.value
    sprintf("normality of the residuals of %s, Shapiro-Wilk P %s (n = %d)%s", what, p_text(sw), length(r),
            if (sw < 0.05) ", a departure: compare a rank-based test or a transformation" else "")
  } else sprintf("normality of %s not testable (n = %d)", what, length(r))
  if (!welch && !is.null(groups) && !is.null(values)) {
    g <- factor(groups); keep <- g %in% names(which(table(g) >= 2)) & is.finite(values)
    if (length(unique(g[keep])) >= 2) {
      gk <- droplevels(g[keep]); v <- values[keep]
      dev <- abs(v - stats::ave(v, gk, FUN = stats::median))
      bf <- stats::anova(stats::lm(dev ~ gk))[1, "Pr(>F)"]
      notes <- c(notes, sprintf("equal variances across groups, Brown-Forsythe P %s%s", p_text(bf),
                                if (!is.na(bf) && bf < 0.05) ", unequal: compare a test that does not assume them (Welch's test, robust standard errors)" else ""))
    }
  }
  .d2f_stats <<- c(.d2f_stats, notes)
  message("Assumption check: ", paste(notes, collapse = "; "))
  invisible(notes)
}
p_family <- function(p, method = "holm", what = "comparisons") {
  adj <- stats::p.adjust(p, method = method)
  nm <- c(holm = "Holm", BH = "Benjamini-Hochberg", bonferroni = "Bonferroni", hochberg = "Hochberg")
  if (sum(!is.na(p)) > 1)
    .d2f_stats <<- c(.d2f_stats, sprintf("%d %s, P values adjusted by the %s method", sum(!is.na(p)), what,
                                         if (method %in% names(nm)) nm[[method]] else method))
  adj
}
stats_to_provenance <- function(stem) {
  pj <- paste0(stem, "_provenance.json")
  if (!file.exists(pj)) return(invisible(NULL))
  txt <- readLines(pj, warn = FALSE, encoding = "UTF-8")
  i <- grep("^  \"statistics_checks\": ", txt)
  if (length(i)) txt[i] <- paste0("  \"statistics_checks\": ", json_str(paste(unique(.d2f_stats), collapse = "; ")), ",")
  writeLines(enc2utf8(txt), pj, useBytes = TRUE)
  invisible(NULL)
}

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
