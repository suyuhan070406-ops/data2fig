## data2fig: paste this whole file into RStudio and press Source.
## This template has no demo data: set your own files and MODE in the settings just below.
## Windows paths: forward slashes, "C:/data/my_file.csv", or paste the path inside r"( )": r"(C:\data\my_file.csv)".
## Optional lines under DATA_FILE: SHEET <- "Sheet1" and SKIP <- 1 (Excel); WIDE_COLS <- c("A", "B") (one column per group, stacked into group/value).
## Your own colours: add COLOURS <- c("#1B9E77", "#D95F02"), or GROUP_COLOURS <- c(Control = "grey50") for one group (the checks still apply).
## The kit (Nature rules and checks) follows the settings: leave it as it is.
## The figure itself (data step, drawing, legend) starts at line 2137.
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
