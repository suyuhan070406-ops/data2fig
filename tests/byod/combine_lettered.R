## data2fig: paste this whole file into RStudio and press Source.
## To use your own data, change only MODE and DATA_FILE (CSV or Excel) and the column and label settings just below.
## Windows paths: forward slashes, "C:/data/my_file.csv", or paste the path inside r"( )": r"(C:\data\my_file.csv)".
## Optional lines under DATA_FILE: SHEET <- "Sheet1" and SKIP <- 1 (Excel); WIDE_COLS <- c("A", "B") (one column per group, stacked into group/value).
## Your own colours: add COLOURS <- c("#1B9E77", "#D95F02"), or GROUP_COLOURS <- c(Control = "grey50") for one group (the checks still apply).
## The kit (Nature rules and checks) follows the settings: leave it as it is.
## The figure itself (data step, drawing, legend) starts at line 2083.
## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Pharmacokinetics: a, the one-compartment model with first-order absorption and its
##  fitted rates; b, concentration against time for every subject with the fitted curve and
##  its AUC shaded; c, the same on a log scale (the elimination phase is a straight line).
##  Non-compartmental summaries (AUC, Cmax, Tmax, half-life) per subject in the legend.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's Theoph: theophylline given by
                     # mouth to 12 subjects, Boeckmann, Sheiner and Beal, 1994)
## Your CSV: one row per sample, with these columns. The dose is given once, at time 0, by mouth.
SUBJECT_COL <- "Subject"  # subject identifier
TIME_COL    <- "Time"     # time since the dose, in TIME_UNIT
CONC_COL    <- "conc"     # concentration, in CONC_UNIT
DOSE_COL    <- "Dose"     # the subject's dose, in DOSE_UNIT (the same on every row of a subject)
TIME_UNIT   <- "h"
CONC_UNIT   <- "mg/L"
DOSE_UNIT   <- "mg/kg"
DRUG        <- NULL       # the drug's name for the legend; NULL = "the drug" (demo: theophylline)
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
##  5. The figure: pharmacokinetics of an oral dose.
##     Non-compartmental analysis per subject (the only part that differs by MODE):
##     AUC from 0 to the last measurable (above zero) sample by the linear trapezoidal
##     rule, Cmax and Tmax.
##     Then, the same in both modes: terminal rate lambda_z from a log-linear fit to the
##     last three samples, half-life ln2 / lambda_z, AUC to infinity; and a pooled fit of
##     the one-compartment model with first-order absorption (R's SSfol, nls).
##     Demo message: theophylline peaks within about 2 h and is eliminated with a
##     half-life of about 8 h.                                   (183 x 70 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  input <- as.data.frame(datasets::Theoph); input$Subject <- as.character(input$Subject)
  SUBJECT_COL <- "Subject"; TIME_COL <- "Time"; CONC_COL <- "conc"; DOSE_COL <- "Dose"
  message("Using the built-in demo data: datasets::Theoph")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(DRUG)) DRUG <- if (demo) "theophylline" else "the drug"
need <- c(SUBJECT_COL, TIME_COL, CONC_COL, DOSE_COL)
need_cols <- function(have) { miss <- setdiff(need, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), "; set the column names at the top; nothing was saved.") }

## ---- 5a. Read, clean, non-compartmental summaries (the only part that differs by MODE) --------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  if (!demo) DBI::dbExecute(con, sprintf("CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], types = {'%s': 'VARCHAR'})",
                                         gsub("'", "''", normalizePath(DATA_FILE)), gsub("'", "''", SUBJECT_COL)))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT CAST(%s AS VARCHAR) AS id, TRY_CAST(%s AS DOUBLE) AS t,
                               TRY_CAST(%s AS DOUBLE) AS c, TRY_CAST(%s AS DOUBLE) AS dose FROM raw_data", qi(SUBJECT_COL), qi(TIME_COL), qi(CONC_COL), qi(DOSE_COL)))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  pts <- DBI::dbGetQuery(con, "SELECT id, t, c, dose FROM obs WHERE id IS NOT NULL AND t IS NOT NULL AND c IS NOT NULL AND dose IS NOT NULL
                               ORDER BY id, t")
  nca <- DBI::dbGetQuery(con, "
    WITH o AS (SELECT id, t, c, dose FROM obs WHERE id IS NOT NULL AND t IS NOT NULL AND c IS NOT NULL AND dose IS NOT NULL),
         s AS (SELECT id, t, c, dose, LAG(t) OVER (PARTITION BY id ORDER BY t) AS t0, LAG(c) OVER (PARTITION BY id ORDER BY t) AS c0 FROM o),
         m AS (SELECT id, MAX(c) AS cmax, MAX(CASE WHEN c > 0 THEN t END) AS tlast FROM o GROUP BY id)
    SELECT s.id, MAX(s.dose) AS dose, SUM(CASE WHEN t0 IS NULL OR s.t > m.tlast THEN 0 ELSE (t - t0) * (c + c0) / 2 END) AS auc_0_t,
           MAX(m.cmax) AS cmax, MIN(CASE WHEN s.c = m.cmax THEN s.t END) AS tmax, MAX(m.tlast) AS tlast, COUNT(*) AS n_samples
    FROM s JOIN m USING (id) GROUP BY s.id ORDER BY s.id")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE, colClasses = setNames("character", SUBJECT_COL))
  need_cols(names(raw)); n_in <- nrow(raw)
  pts <- data.frame(id = as.character(raw[[SUBJECT_COL]]), t = suppressWarnings(as.numeric(raw[[TIME_COL]])),
                    c = suppressWarnings(as.numeric(raw[[CONC_COL]])), dose = suppressWarnings(as.numeric(raw[[DOSE_COL]])))
  pts <- pts[complete.cases(pts), ]; pts <- pts[order(pts$id, pts$t, method = "radix"), ]
  nca <- do.call(rbind, lapply(split(pts, pts$id), function(p) { tl <- if (any(p$c > 0)) max(p$t[p$c > 0]) else NA_real_
    q <- p[!is.na(tl) & p$t <= tl, ]                              # AUC to the last measurable concentration
    data.frame(id = p$id[1], dose = max(p$dose), auc_0_t = if (nrow(q) > 1) sum(diff(q$t) * (head(q$c, -1) + tail(q$c, -1)) / 2) else 0,
      cmax = max(p$c), tmax = min(p$t[p$c == max(p$c)]), tlast = tl, n_samples = nrow(p)) }))
  nca <- nca[order(nca$id, method = "radix"), ]
}
rownames(pts) <- NULL; rownames(nca) <- NULL
for (v in c("auc_0_t", "cmax", "tmax", "tlast")) nca[[v]] <- signif(nca[[v]], 10)
message(sprintf("[%s mode] rows read: %d; %d complete samples from %d subjects", toupper(MODE), n_in, nrow(pts), nrow(nca)))
if (nrow(nca) < 1 || nrow(pts) < 4) stop("D2F-E3001: ", "Too few complete samples for a pharmacokinetic analysis; nothing was saved.")
dup <- duplicated(pts[c("id", "t")])
if (any(dup)) stop("D2F-E2005: ", "Two samples of subject ", pts$id[dup][1], " have the same time (", pts$t[dup][1], "); average or remove them; nothing was saved.")
if (any(pts$c < 0)) stop("D2F-E1001: ", "Negative concentrations found; check CONC_COL; nothing was saved.")
if (any(tapply(pts$dose, pts$id, function(d) length(unique(d)) > 1))) stop("D2F-E2005: ", "A subject has more than one dose value; the template expects one oral dose per subject; nothing was saved.")

## ---- 5b. Terminal phase and the pooled one-compartment fit (same in both modes) ---------------
lz <- t(vapply(nca$id, function(i) { p <- pts[pts$id == i & pts$c > 0, ]; p <- p[p$t > p$t[which.max(p$c)], ]
  if (nrow(p) < 3) return(c(NA_real_, NA_real_)); q <- tail(p, 3); f <- stats::lm(log(c) ~ t, data = q)
  c(-unname(stats::coef(f)[2]), summary(f)$r.squared) }, c(0, 0)))
nca$lambda_z <- signif(lz[, 1], 10); nca$r2_lambda_z <- signif(lz[, 2], 10); nca$lambda_z[!is.finite(nca$lambda_z) | nca$lambda_z <= 0] <- NA
nca$half_life <- log(2) / nca$lambda_z
clast <- vapply(seq_len(nrow(nca)), function(k) { p <- pts[pts$id == nca$id[k] & pts$t == nca$tlast[k], ]; if (nrow(p)) p$c[1] else NA_real_ }, 0)
nca$auc_0_inf <- nca$auc_0_t + clast / nca$lambda_z
nca$pct_extrapolated <- 100 * (nca$auc_0_inf - nca$auc_0_t) / nca$auc_0_inf
fit <- tryCatch(stats::nls(c ~ stats::SSfol(dose, t, lKe, lKa, lCl), data = pts), error = function(e) NULL)
if (is.null(fit)) stop("D2F-E3002: ", "The one-compartment model with first-order absorption could not be fitted to these data; nothing was saved.")
cf <- stats::coef(fit); ke <- exp(cf[["lKe"]]); ka <- exp(cf[["lKa"]]); CL <- exp(cf[["lCl"]]); V <- CL / ke
dose_med <- stats::median(nca$dose); tg <- seq(0, max(pts$t), length.out = 400)
curve <- data.frame(t = tg, c = dose_med * ka * ke / (CL * (ka - ke)) * (exp(-ke * tg) - exp(-ka * tg)))
auc_curve <- dose_med * ka * ke / (CL * (ka - ke)) * ((1 - exp(-ke * max(tg))) / ke - (1 - exp(-ka * max(tg))) / ka)

## ---- units of the volume and clearance: litres when the dose and concentration units allow it --------
mass_g <- function(u) { u <- sub("^\u00b5|^\u03bc", "u", trimws(u)); c(g = 1, mg = 1e-3, ug = 1e-6, mcg = 1e-6, ng = 1e-9, pg = 1e-12)[u] }
vol_l <- function(u) c(L = 1, l = 1, dL = 0.1, dl = 0.1, mL = 1e-3, ml = 1e-3, uL = 1e-6)[trimws(u)]
per_kg <- grepl("/ *kg$", DOSE_UNIT); dm <- mass_g(sub("/ *kg$", "", DOSE_UNIT)); cu <- strsplit(CONC_UNIT, "/", fixed = TRUE)[[1]]
v_fac <- if (!is.na(dm) && length(cu) == 2 && !is.na(mass_g(cu[1])) && !is.na(vol_l(cu[2]))) unname(dm / (mass_g(cu[1]) / vol_l(cu[2]))) else NA
V_out <- if (is.na(v_fac)) V else V * v_fac; CL_out <- if (is.na(v_fac)) CL else CL * v_fac
v_unit <- if (is.na(v_fac)) paste0(DOSE_UNIT, " per ", CONC_UNIT) else if (per_kg) "L/kg" else "L"
cl_unit <- if (is.na(v_fac)) paste0(DOSE_UNIT, " per ", CONC_UNIT, " per ", TIME_UNIT) else paste0("L/", TIME_UNIT, if (per_kg) "/kg" else "")

## ---- 5c. Draw -------------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; H <- if (doc) 150 else 70
pt <- NATURE$small_pt; num <- function(v, d = 3) as.character(signif(v, d))
lab <- c("Dose (by mouth)", "Gut", paste0("Central, V/F = ", num(V_out), " ", v_unit), "Eliminated")
bw <- text_width_mm(lab, pt) * 1.25 + 6; WA <- if (doc) 100 else 52
by <- c(42, 28, 14, 2) + 2; bx <- rep(WA / 2, 4); bh <- 7
boxes <- round_boxes(bx[2:3], by[2:3], bw[2:3], bh)
p_a <- nature_canvas(WA, 52) +
  annotate("polygon", x = boxes$x, y = boxes$y, group = boxes$id, fill = c(rep(tint(nature_pal[["orange"]], 0.7), sum(boxes$id == 1)),
           rep(tint(nature_pal[["blue"]], 0.7), sum(boxes$id == 2))), colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
  mm_text(bx, by, lab, pt = pt)
for (k in 1:3) {
  y0 <- by[k] - (if (k == 1) 1.6 else bh / 2) - 0.6; y1 <- by[k + 1] + (if (k + 1 == 4) 1.6 else bh / 2) + 0.6
  hd <- arrow_head(WA / 2, y1, -90, len = 1.3, width = 1.1)
  p_a <- p_a + annotate("segment", x = WA / 2, xend = WA / 2, y = y0, yend = y1 + 1.2, colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
    annotate("polygon", x = hd$x, y = hd$y, fill = nature_pal[["ink"]], colour = NA) +
    mm_text(WA / 2 + 2, (y0 + y1) / 2, c("", paste0("ka = ", num(ka), " per ", TIME_UNIT), paste0("ke = ", num(ke), " per ", TIME_UNIT))[k], pt = pt, hjust = 0)
}
ax_t <- nice_axis(c(0, pts$t), include_zero = TRUE); ax_c <- nice_axis(c(0, pts$c, curve$c), include_zero = TRUE)
xl <- paste0("Time after dose (", TIME_UNIT, ")"); yl <- paste0("Concentration (", CONC_UNIT, ")")
p_b <- ggplot() +
  geom_area(data = curve, aes(t, c), fill = tint(nature_pal[["blue"]], 0.75), colour = NA) +
  geom_line(data = pts, aes(t, c, group = id), colour = nature_pal[["grey_light"]], linewidth = pt_line(0.25)) +
  geom_point(data = pts, aes(t, c), colour = nature_pal[["grey_mid"]], size = 0.4, shape = 16) +
  geom_line(data = curve, aes(t, c), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
  scale_x_continuous(breaks = ax_t$breaks, limits = ax_t$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_c$breaks, limits = ax_c$limits, expand = c(0, 0)) +
  labs(x = xl, y = yl) + theme_nature() + theme(plot.margin = margin(1, 3, 1, 2, "mm"))
pl <- pts[pts$c > 0, ]; cl <- curve[curve$c > 0 & curve$t > 0, ]
cand <- sort(as.vector(outer(c(1, 2, 5), 10^(floor(log10(min(pl$c))):ceiling(log10(max(pl$c, cl$c)))))))
y_top <- min(cand[cand >= max(pl$c, cl$c) * (1 - 1e-9)]); y_bot <- max(cand[cand <= min(pl$c) * (1 + 1e-9)])
yb <- cand[cand >= y_bot & cand <= y_top]; dec <- yb[abs(log10(yb) - round(log10(yb))) < 1e-9]
if (length(dec) >= 2) yb <- sort(unique(c(y_bot, dec, y_top)))
p_c <- ggplot() +
  geom_line(data = pl, aes(t, c, group = id), colour = nature_pal[["grey_light"]], linewidth = pt_line(0.25)) +
  geom_point(data = pl, aes(t, c), colour = nature_pal[["grey_mid"]], size = 0.4, shape = 16) +
  geom_line(data = cl[cl$c >= min(yb), ], aes(t, c), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
  scale_x_continuous(breaks = ax_t$breaks, limits = ax_t$limits, expand = c(0, 0)) +
  scale_y_log10(breaks = yb, labels = format(yb, scientific = FALSE, drop0trailing = TRUE, trim = TRUE), limits = range(yb), expand = c(0, 0)) +
  labs(x = xl, y = paste0(yl, ", log scale")) + theme_nature() + theme(plot.margin = margin(1, 3, 1, 2, "mm"))
fig <- (if (doc) p_a / (p_b + p_c) + plot_layout(heights = c(1, 1.3)) else p_a + p_b + p_c + plot_layout(widths = c(0.8, 1, 1))) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_pk_", MODE)
nature_check(list(p_a, p_b, p_c), W, H)
save_nature(fig, name, W, H)
write_source(pts, file.path("nature_figures", paste0(name, "_source_data_samples.csv")))
write_source(nca, file.path("nature_figures", paste0(name, "_source_data_nca.csv")))
write_source(data.frame(parameter = c("ka", "ke", "CL/F", "V/F"), estimate = c(ka, ke, CL_out, V_out),
                        unit = c(paste0("per ", TIME_UNIT), paste0("per ", TIME_UNIT), cl_unit, v_unit)),
             file.path("nature_figures", paste0(name, "_source_data_model.csv")))
mi <- function(v) { v <- v[is.finite(v)]; if (length(v) == 1) return(num(v)); paste0(num(stats::median(v)), " (", num(min(v)), "\u2013", num(max(v)), ")") }
ns <- nrow(nca); subj <- function(k) paste(k, if (k == 1) "subject" else "subjects")
early <- sum(nca$tmax <= vapply(nca$id, function(i) min(pts$t[pts$id == i]), 0))
big_ex <- sum(nca$pct_extrapolated > 20, na.rm = TRUE)
at0 <- length(unique(pts$id[pts$t == 0 & pts$c > 0.5 * nca$cmax[match(pts$id, nca$id)]]))   # an oral dose cannot be near its peak at once
legend_txt <- paste0("Fig. | Pharmacokinetics of ", DRUG, " after one oral dose in ", subj(ns), ". ",
  "a, One-compartment model with first-order absorption, fitted to all ", nrow(pts), " samples together (naive pooling; R's SSfol by ",
  "nonlinear least squares): absorption rate ka = ", num(ka), " per ", TIME_UNIT, ", elimination rate ke = ", num(ke), " per ", TIME_UNIT,
  ", apparent clearance CL/F = ", num(CL_out), " ", cl_unit, " and apparent volume V/F = CL/ke = ", num(V_out), " ", v_unit,
  " (F, the share of the dose absorbed, is not known from oral data). ",
  "b, Concentration against time for each subject (grey) and the fitted curve for the median dose, ", num(dose_med), " ", DOSE_UNIT,
  " (blue)", if (length(unique(nca$dose)) > 1) "; the doses differ between subjects and the grey curves are not dose-normalised" else "",
  "; the shaded area is its AUC from 0 to ", num(max(tg)), " ", TIME_UNIT, ", ", num(auc_curve), " ", CONC_UNIT, "\u00b7", TIME_UNIT, ". ",
  "c, The same on a log scale, where elimination at a constant rate is a straight line. ",
  "Non-compartmental summaries per subject, median (range): Cmax ", mi(nca$cmax), " ", CONC_UNIT, "; Tmax ", mi(nca$tmax), " ", TIME_UNIT,
  "; AUC from 0 to the last measurable concentration (linear trapezoidal rule) ", mi(nca$auc_0_t), " ", CONC_UNIT, "\u00b7", TIME_UNIT,
  "; terminal half-life (log-linear fit to the last three samples) ", mi(nca$half_life), " ", TIME_UNIT,
  "; AUC to infinity ", mi(nca$auc_0_inf), " ", CONC_UNIT, "\u00b7", TIME_UNIT, ", of which ", mi(nca$pct_extrapolated), "% extrapolated",
  if (any(is.na(nca$lambda_z))) paste0("; no terminal rate for ", subj(sum(is.na(nca$lambda_z))), " (fewer than three falling samples)") else "", ". ",
  if (big_ex) paste0("For ", subj(big_ex), " more than 20% of the AUC to infinity is extrapolated, so that value is unreliable there. ") else "",
  if (at0) paste0("In ", subj(at0), " the concentration is already above half its peak at time 0, which does not fit one oral dose given at time 0. ") else "",
  if (early > ns / 2) paste0("Cmax is at the first sample in ", subj(early), ": the absorption phase is not captured, so ka is poorly determined (or the dose was not oral). ") else "",
  if (n_in > nrow(pts)) paste0(n_in - nrow(pts), " of ", n_in, if (n_in - nrow(pts) == 1) " rows was" else " rows were", " excluded for a missing value. ") else "No values were missing. ",
  if (demo) "Data: R dataset Theoph (Boeckmann, Sheiner and Beal, NONMEM Users Guide, 1994)." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
## data2fig: paste this whole file into RStudio and press Source.
## To use your own data, change only MODE and DATA_FILE (CSV or Excel) and the column and label settings just below.
## Windows paths: forward slashes, "C:/data/my_file.csv", or paste the path inside r"( )": r"(C:\data\my_file.csv)".
## Optional lines under DATA_FILE: SHEET <- "Sheet1" and SKIP <- 1 (Excel); WIDE_COLS <- c("A", "B") (one column per group, stacked into group/value).
## Your own colours: add COLOURS <- c("#1B9E77", "#D95F02"), or GROUP_COLOURS <- c(Control = "grey50") for one group (the checks still apply).
## The kit (Nature rules and checks) follows the settings: leave it as it is.
## The figure itself (data step, drawing, legend) starts at line 2079.
## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's InsectSprays data)
## Your CSV: one row per observation (e.g. one field plot), with at least these two columns
VALUE_COL   <- "count"   # the measured value: numbers, in the unit named in VALUE_LABEL
GROUP_COL   <- "spray"   # the group of each row: text or whole numbers, 2 to 10 groups
GROUP_ORDER <- NULL      # order on the x axis, e.g. c("Low", "Medium", "High"); NULL = order of first appearance
## Wording on the axes and in the legend (NULL = the demo wording, or the column name for your CSV)
VALUE_LABEL <- NULL      # y-axis title with its unit, e.g. "Days absent (days)"
GROUP_LABEL <- NULL      # x-axis title, e.g. "Age group"
ROW_NOUN    <- NULL      # what one row is, plural, e.g. "children"
UNIT_COL    <- NULL      # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent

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
##  5. The figure: one value per observation in each group, a box plot beside
##     every point. Demo message: insect counts differ between sprays (C, D
##     and E low; A, B and F high).   (89 x 60 mm; 75 or 90 mm tall if needed)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("beeswarm", quietly = TRUE))
  install.packages("beeswarm", repos = cran_repos())
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(count = datasets::InsectSprays$count,
                      spray = as.character(datasets::InsectSprays$spray))
  VALUE_COL <- "count"; GROUP_COL <- "spray"
  message("Using the built-in demo data: datasets::InsectSprays")
} else message("Reading data from ", normalizePath(DATA_FILE))
DATA_FILE <- unit_guard(GROUP_COL, VALUE_COL)   # several rows per mouse, person or culture: n = units
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(VALUE_LABEL)) VALUE_LABEL <- if (demo) "Insects per plot" else cap1(VALUE_COL)
if (is.null(GROUP_LABEL)) GROUP_LABEL <- if (demo) "Spray" else cap1(GROUP_COL)
if (is.null(ROW_NOUN))    ROW_NOUN    <- if (demo) "plots" else "observations"
check_cols <- function(have) {
  miss <- setdiff(c(VALUE_COL, GROUP_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set VALUE_COL and GROUP_COL at the top of the script.")
}

## ---- 5a. Read and count missing values (the only part that differs by MODE) -
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE TABLE obs AS SELECT %s AS grp, %s AS val FROM raw_data",
                              qi(GROUP_COL), qi(VALUE_COL)))         # a table keeps the CSV row order
  val_numeric <- is.numeric(DBI::dbGetQuery(con, "SELECT val FROM obs LIMIT 0")$val)
  cnt <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(val) AS na_val, COUNT(*) - COUNT(grp) AS na_grp FROM obs")
  pts <- if (!val_numeric) NULL else DBI::dbGetQuery(con, "
    SELECT CAST(grp AS VARCHAR) AS grp, CAST(val AS DOUBLE) AS val FROM obs
    WHERE grp IS NOT NULL AND val IS NOT NULL ORDER BY rowid")
  DBI::dbDisconnect(con, shutdown = TRUE)
  n_in <- cnt$n_in; na_val <- cnt$na_val; na_grp <- cnt$na_grp
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  val_numeric <- is.numeric(raw[[VALUE_COL]]) || all(is.na(raw[[VALUE_COL]]))
  n_in <- nrow(raw); na_val <- sum(is.na(raw[[VALUE_COL]])); na_grp <- sum(is.na(raw[[GROUP_COL]]))
  keep <- !is.na(raw[[VALUE_COL]]) & !is.na(raw[[GROUP_COL]])
  pts <- data.frame(grp = as.character(raw[[GROUP_COL]][keep]), val = as.numeric(raw[[VALUE_COL]][keep]))
}

## ---- 5b. Check the data, order the groups, summarise and test (identical) ---
if (!val_numeric) stop("D2F-E2002: ", "Column '", VALUE_COL, "' must hold numbers (VALUE_COL); it holds text.")
message(sprintf("[%s mode] rows read: %d; missing %s in %d, %s in %d; %d rows excluded (some may miss both); %d used",
                toupper(MODE), n_in, VALUE_COL, na_val, GROUP_COL, na_grp, n_in - nrow(pts), nrow(pts)))
first <- unique(pts$grp)                                   # order of first appearance in the data
groups <- if (is.null(GROUP_ORDER)) first else as.character(GROUP_ORDER)
if (length(setdiff(first, groups)))
  stop("D2F-E1001: ", "GROUP_ORDER does not list these groups: ", paste(setdiff(first, groups), collapse = ", "))
if (length(setdiff(groups, first)))
  message("Groups in GROUP_ORDER with no data, left out: ", paste(setdiff(groups, first), collapse = ", "))
groups <- groups[groups %in% first]; k <- length(groups)
if (k < 2) stop("D2F-E3001: ", "At least two groups with data are needed; found ", k, " in column '", GROUP_COL, "'.")
if (k > 10) stop("D2F-E3001: ", k, " groups do not fit an 89 mm figure (at most 10); combine groups or draw two figures.")
pts$grp <- factor(pts$grp, levels = groups)
pts <- pts[order(pts$grp, pts$val), ]; rownames(pts) <- NULL
box <- do.call(rbind, lapply(groups, function(g) {        # Tukey boxes, quantile type 7 as in ggplot2
  v <- pts$val[pts$grp == g]; q <- stats::quantile(v, c(0.25, 0.5, 0.75), names = FALSE)
  w <- 1.5 * (q[3] - q[1])
  data.frame(group = g, n = length(v), whisker_low = min(v[v >= q[1] - w]), q1 = q[1], median = q[2],
             q3 = q[3], whisker_high = max(v[v <= q[3] + w]))
}))
kw <- kruskal.test(val ~ grp, data = pts)
same_n <- length(unique(box$n)) == 1

## ---- 5c. Draw: box left of each tick, points swarmed to its right -----------
zero <- min(pts$val) >= 0 && min(pts$val) <= 0.3 * max(pts$val)   # counts and the like start at 0
ax <- nice_axis(pts$val, include_zero = zero)
if (max(ax$breaks) < max(pts$val) || min(ax$breaks) > min(pts$val))   # axis must end at a labelled tick
  ax <- nice_axis(pts$val, include_zero = zero, max_over = 0.2)
box$x <- seq_len(k) - 0.26                                # box centre, left of the group tick
lab <- if (same_n) groups else sprintf("%s\nn = %d", groups, box$n)
outline <- grDevices::rgb(t(grDevices::col2rgb(nature_pal[["blue"]]) * 0.6) / 255)   # darker blue
draw <- function(p, size = 1.2) {
  ggplot() +
    geom_boxplot(data = box, stat = "identity", width = 0.2, fill = NA, colour = nature_pal[["ink"]],
                 aes(x = x, group = group, ymin = whisker_low, lower = q1, middle = median, upper = q3,
                     ymax = whisker_high), linewidth = pt_line(0.5), median.linewidth = pt_line(0.75)) +
    (if (!is.null(p)) geom_point(data = p, aes(x, val), shape = 21, size = size,
                                 fill = nature_pal[["blue"]], colour = outline, stroke = pt_stroke(0.25))) +
    scale_x_discrete(limits = groups, labels = lab) +
    scale_y_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0)) +
    coord_cartesian(xlim = c(0.5, k + 0.5), expand = FALSE, clip = "off") +   # points at a limit drawn whole
    labs(x = GROUP_LABEL, y = VALUE_LABEL) +
    theme_nature() + theme(plot.margin = margin(1.5, 1.5, 1, 1, "mm"))
}
x0 <- -0.1; room <- 0.6 - x0           # points start right of the box (at i - 0.1) and stop 0.1 before the next one
ax0 <- ax; fits <- FALSE
for (H in c(60, 75, 90)) {             # figure height (mm): taller only when the points need it
  ps <- panel_size_mm(draw(NULL), 89, H)
  for (size in c(1.2, 1.0, 0.85)) {    # point size (mm); centres about 0.1 mm more apart than the drawn disc
    g <- (size / 2 + 0.5) / ps$height_mm          # the lowest point stays 0.5 mm clear of the x-axis line
    ax$limits <- c(min(ax0$limits[1], (min(pts$val) - g * ax0$limits[2]) / (1 - g)), ax0$limits[2])
    xs <- (size + 0.1) / ps$width_mm * k; ys <- (size + 0.1) / ps$height_mm * diff(ax$limits)
    pts$x <- NA_real_
    for (i in seq_len(k)) {
      j <- which(pts$grp == groups[i])
      pts$x[j] <- beeswarm::swarmx(rep(i + x0, length(j)), pts$val[j], xsize = xs, ysize = ys,
                                   log = "", cex = 1, side = 1L, compact = TRUE)$x
    }
    if (fits <- max(pts$x - as.integer(pts$grp) - x0) <= room) break
  }
  if (fits) break
}
if (!fits) stop("D2F-E4003: ", "Too many coincident values to show every point side by side at 89 mm; ",
                "use a 183 mm figure or bin the values.")
pt_size <- size
fig <- draw(pts, pt_size)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_box_points_", MODE)
nature_check(fig, 89, H)
save_nature(fig, name, 89, H)
src <- setNames(data.frame(as.character(pts$grp), pts$val), c(GROUP_COL, VALUE_COL))
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(box[, c("group", "n", "whisker_low", "q1", "median", "q3", "whisker_high")],
             file.path("nature_figures", paste0(name, "_source_data_boxes.csv")))
write_source(data.frame(test = "Kruskal-Wallis", H = unname(kw$statistic), df = unname(kw$parameter),
                        p = kw$p.value, n = nrow(pts)),
             file.path("nature_figures", paste0(name, "_source_data_test.csv")))
en <- "\u2013"
and_list <- function(s) if (length(s) < 3) paste(s, collapse = " and ") else
  paste0(paste(s[-length(s)], collapse = ", "), " and ", s[length(s)])
n_txt <- if (same_n) sprintf("%d %s per group", box$n[1], ROW_NOUN) else
  sprintf("n = %s %s for %s, respectively", and_list(box$n), ROW_NOUN, and_list(groups))
test_txt <- sprintf("Kruskal%sWallis test, H = %.1f, d.f. = %d, P = %s", en, kw$statistic, as.integer(kw$parameter),
                    fmt_p(kw$p.value))
legend_txt <- paste0("Fig. | ", sub(" \\([^)]*\\)$", "", VALUE_LABEL), " by ", tolower(GROUP_LABEL), ". ",
  "Points are individual ", ROW_NOUN, " (", nrow(pts), " in ", k, " groups; ", n_txt, "), spread sideways ",
  "within each group so that equal values stay visible; their horizontal position carries no meaning. ",
  "Boxes, left of the points, show the median (thick line) and interquartile range; whiskers extend to the ",
  "most extreme values within 1.5 times the interquartile range. ",
  if (kw$p.value < 0.05) paste0("The distributions differ between groups (", test_txt, ").")
  else paste0(test_txt, "."),
  if (n_in > nrow(pts)) sprintf(" %d rows with a missing value were excluded.", n_in - nrow(pts)) else "",
  if (demo) paste0(" Data: R dataset InsectSprays (Beall, Biometrika 32, 243", en, "262; 1942).")
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
## =========================================================================
##  Combine figures made by data2fig scripts into ONE multi-panel figure
##  (for example a, a box plot; b, survival curves; c, a heatmap).
##  1. Run each figure script first, in the same working directory: each one saves
##     nature_figures/<name>.rds next to its PDF.
##  2. List those .rds files below in the order the panels should be lettered, arrange
##     them with LAYOUT, paste the WHOLE script into RStudio and press Source.
##  The panels are re-lettered a, b, c ... (a figure that already had panels a-c keeps
##  them as consecutive letters), the combined figure is checked like any other and
##  nothing is saved if a rule fails, e.g. when a panel has too little room.
## =========================================================================
PANELS <- c("nature_figures/fig_box_points_r.rds",      # A
            "nature_figures/fig_histogram_density_r.rds") # B
LAYOUT <- "AB"          # one letter per panel (A = the first file above); one line per row, e.g. "AB\nCC";
                        # a letter repeated takes more room; "#" leaves a gap
WIDTH_MM    <- 183      # 89 (one column) or 183 (two columns)
HEIGHT_MM   <- NULL     # NULL = worked out from the panels' own shapes; or a number up to 170
FIGURE_NAME <- "fig_combined"
## ---- test settings: a figure with panels a-c (pharmacokinetics) above a box plot: a-c then d ----
PANELS <- c("nature_figures/fig_pk_r.rds", "nature_figures/fig_box_points_r.rds"); LAYOUT <- "AAA\nB##"
WIDTH_MM <- 183; FIGURE_NAME <- "fig_00_combined"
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
##  5. Combine the saved figures, re-letter the panels, check and save.
## =========================================================================
library(patchwork)
if (!length(PANELS) || length(PANELS) > 8) stop("D2F-E1001: ", "PANELS must list 1 to 8 saved figures (.rds); nothing was saved.")
miss <- PANELS[!file.exists(PANELS)]
if (length(miss)) stop("D2F-E2003: ", "Not found: ", paste(miss, collapse = ", "), ". Run that figure's script first (it saves nature_figures/<name>.rds), ",
                       "in this working directory (", getwd(), "); nothing was saved.")
obj <- lapply(PANELS, readRDS)
rebind <- function(p, e) {                                       # each panel looks up its own script's values, not this script's
  q <- function(m) { for (n in names(m)) if (rlang::is_quosure(m[[n]])) m[[n]] <- rlang::quo_set_env(m[[n]], e); m }
  f <- function(x) { if (is.function(x) && identical(environment(x), globalenv())) environment(x) <- e; x }
  if (inherits(p, "patchwork")) p$patches$plots <- lapply(p$patches$plots, rebind, e = e)
  if (!is.null(p$mapping)) p$mapping <- q(p$mapping)
  p$plot_env <- e
  for (L in p$layers) { L$mapping <- q(L$mapping); for (nm in c("stat_params", "geom_params", "aes_params")) if (is.list(L[[nm]])) L[[nm]] <- lapply(L[[nm]], f)
    if (is.function(L$data)) L$data <- f(L$data) }
  for (sc in p$scales$scales) for (nm in c("labels", "breaks", "minor_breaks", "rescaler", "oob")) if (is.function(sc[[nm]])) sc[[nm]] <- f(sc[[nm]])
  p
}
obj <- lapply(obj, function(o) { if (!is.null(o$globals)) o$plot <- rebind(o$plot, list2env(o$globals, parent = globalenv())); o })
if (!all(vapply(obj, function(o) is.list(o) && inherits(o$plot, "ggplot"), TRUE))) stop("D2F-E1001: ", "A file in PANELS is not a figure saved by a data2fig script; nothing was saved.")
k <- length(PANELS)
lay <- strsplit(gsub("\r", "", LAYOUT), "\n", fixed = TRUE)[[1]]; lay <- lay[nzchar(trimws(lay))]
ch <- unique(strsplit(paste(lay, collapse = ""), "")[[1]])
if (length(unique(nchar(lay))) != 1) stop("D2F-E1001: ", "Every row of LAYOUT must have the same number of letters; nothing was saved.")
if (length(setdiff(ch, c(LETTERS[seq_len(k)], "#")))) stop("D2F-E1001: ", "LAYOUT may use only ", paste(LETTERS[seq_len(k)], collapse = ", "), " and #; nothing was saved.")
if (length(setdiff(LETTERS[seq_len(k)], ch))) stop("D2F-E1001: ", "LAYOUT leaves out panel(s) ", paste(setdiff(LETTERS[seq_len(k)], ch), collapse = ", "), "; nothing was saved.")
for (L in LETTERS[seq_len(k)]) { rows <- which(grepl(L, lay, fixed = TRUE)); cols <- lapply(lay[rows], function(r) which(strsplit(r, "")[[1]] == L))
  if (any(diff(rows) != 1) || length(unique(vapply(cols, paste, "", collapse = ","))) != 1 || any(diff(cols[[1]]) != 1))
    stop("D2F-E1001: ", "Panel ", L, " must fill one rectangle in LAYOUT; nothing was saved.") }
if (is.null(HEIGHT_MM)) {                                       # a narrower slot shrinks a panel in proportion
  rowh <- vapply(lay, function(r) { cc <- strsplit(r, "")[[1]]
    hs <- vapply(setdiff(unique(cc), "#"), function(L) { i <- match(L, LETTERS); nr <- sum(grepl(L, lay, fixed = TRUE))
      obj[[i]]$height_mm * min(1, sum(cc == L) / length(cc) * WIDTH_MM / obj[[i]]$width_mm) / nr }, 0)   # wider slot: same height
    if (length(hs)) max(hs) else 10 }, 0)
  HEIGHT_MM <- ceiling(sum(rowh))
}
if (HEIGHT_MM > 170 && fig_spec()$target == "nature") stop("D2F-E4003: ", "The combined figure would be ", HEIGHT_MM, " mm high (at most 170 at ", WIDTH_MM,
  " mm wide). Put more panels side by side in LAYOUT, or set HEIGHT_MM and let the panels shrink; nothing was saved.")
design <- paste(lay, collapse = "\n")
leaves <- function(p) {                                          # every ggplot inside, in drawing order
  if (!inherits(p, "patchwork")) return(list(p))
  main <- p; main$patches <- NULL; class(main) <- setdiff(class(main), "patchwork")
  c(unlist(lapply(p$patches$plots, leaves), recursive = FALSE), if (length(main$layers)) list(main))
}
counter <- 0
relabel <- function(p, all) {                                   # new letters: one per lettered panel, or one per figure
  take <- function(q) { if (!length(q$layers) || (!all && counter >= first_tag)) return(NULL); counter <<- counter + 1; letters[counter] }
  if (inherits(p, "patchwork")) {
    p$patches$plots <- lapply(p$patches$plots, relabel, all = all)
    main <- p; main$patches <- NULL; class(main) <- setdiff(class(main), "patchwork")
    return(p + labs(tag = take(main)))
  }
  p + labs(tag = take(p))
}
n_tag <- integer(k)
for (i in seq_len(k)) { p <- obj[[i]]$plot
  lettered <- (inherits(p, "patchwork") && length(p$patches$annotation$tag_levels) > 0) ||
              any(vapply(leaves(p), function(l) !is.null(l$labels$tag), TRUE))
  before <- counter; first_tag <- counter + 1
  obj[[i]]$plot <- relabel(p, all = lettered); n_tag[i] <- counter - before }
if (counter > 26) stop("D2F-E4003: ", "More than 26 panels in total; nothing was saved.")
tag_end <- cumsum(n_tag); tag_start <- tag_end - n_tag + 1; n_leaf <- n_tag
fig <- wrap_plots(lapply(obj, `[[`, "plot"), design = design) &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- check, save, legend ------------------------------------------------------------------------
nature_check(unlist(lapply(obj, function(o) leaves(o$plot)), recursive = FALSE), WIDTH_MM, HEIGHT_MM)
save_nature(fig, FIGURE_NAME, WIDTH_MM, HEIGHT_MM)
part <- vapply(seq_len(k), function(i) {
  lf <- sub("\\.rds$", "_legend.txt", PANELS[i]); txt <- if (file.exists(lf)) paste(readLines(lf, warn = FALSE, encoding = "UTF-8"), collapse = " ") else "(no legend file found)"
  txt <- sub("^Fig\\. \\| ", "", txt)
  tags <- if (n_leaf[i] == 1) letters[tag_start[i]] else paste0(letters[tag_start[i]], "\u2013", letters[tag_end[i]])
  paste0(tags, ", ", txt, if (n_leaf[i] > 1) paste0(" [Its panels a\u2013", letters[n_leaf[i]], " are ", tags, " here: rename them in this text.]") else "")
}, "")
legend_txt <- paste0("Fig. | Write the title of the combined figure here. ", paste(part, collapse = " "))
write_text(legend_txt, file.path("nature_figures", paste0(FIGURE_NAME, "_legend.txt")))
message("Figure legend (draft, from the panels' own legends): ", legend_txt)
if (interactive()) print(fig)
