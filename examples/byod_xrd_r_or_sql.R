## data2fig: paste this whole file into RStudio and press Source.
## This template has no demo data: set your own files and MODE in the settings just below.
## Windows paths: forward slashes, "C:/data/my_file.csv", or paste the path inside r"( )": r"(C:\data\my_file.csv)".
## Optional lines under DATA_FILE: SHEET <- "Sheet1" and SKIP <- 1 (Excel); WIDE_COLS <- c("A", "B") (one column per group, stacked into group/value).
## Your own colours: add COLOURS <- c("#1B9E77", "#D95F02"), or GROUP_COLOURS <- c(Control = "grey50") for one group (the checks still apply).
## The kit (Nature rules and checks) follows the settings: leave it as it is.
## The figure itself (data step, drawing, legend) starts at line 2125.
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
