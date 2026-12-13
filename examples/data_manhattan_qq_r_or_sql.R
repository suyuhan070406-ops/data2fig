## data2fig: paste this whole file into RStudio and press Source.
## To use your own data, change only MODE and DATA_FILE (CSV or Excel) and the column and label settings just below.
## Windows paths: forward slashes, "C:/data/my_file.csv", or paste the path inside r"( )": r"(C:\data\my_file.csv)".
## Optional lines under DATA_FILE: SHEET <- "Sheet1" and SKIP <- 1 (Excel); WIDE_COLS <- c("A", "B") (one column per group, stacked into group/value).
## Your own colours: add COLOURS <- c("#1B9E77", "#D95F02"), or GROUP_COLOURS <- c(Control = "grey50") for one group (the checks still apply).
## The kit (Nature rules and checks) follows the settings: leave it as it is.
## The figure itself (data step, drawing, legend) starts at line 2078.
## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (qqman::gwasResults, simulated)
# Your CSV: one row per tested marker, with columns
#   SNP  marker name (text, kept exactly as written, e.g. leading zeros)
#   CHR  chromosome as a whole number (e.g. X = 23, Y = 24, MT = 25)
#   BP   position on the chromosome (base pairs)
#   P    P value of the association test, 0 < P <= 1 (rows with P = 0 are listed in the legend, not drawn)
UNIT_NAME  <- "SNP"           # what one row is (legend)
GROUP_NAME <- "chromosome"    # what CHR numbers (x-axis title "Chromosome number" and legend)
GWS  <- 5e-8                  # genome-wide significance threshold
SUGG <- 1e-5                  # suggestive threshold
LOCUS_HALF_WIDTH <- 500000    # in BP units: markers this close to a lead SNP form its locus (legend, panel b)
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
##  5. The figure: genome-wide association scan, Manhattan plot (a) and
##     quantile-quantile plot (b) of the same P values.
##     Message (demo data): one locus on chromosome 3 passes genome-wide
##     significance while the rest of the genome follows the null (genomic
##     inflation factor near 1); counts and lambda are computed below.
##                                                             (183 x 70 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("ggtext", "patchwork", if (is.null(DATA_FILE)) "qqman"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)
W <- 183; H <- 70
FIELDS <- c("SNP", "CHR", "BP", "P")
demo <- is.null(DATA_FILE)
if (demo) {
  input <- qqman::gwasResults[, FIELDS]
  input$SNP <- as.character(input$SNP)
  message("Using the built-in demo data: qqman::gwasResults (simulated association results)")
} else message("Reading data from ", normalizePath(DATA_FILE))
units <- paste0(UNIT_NAME, "s"); groups <- paste0(GROUP_NAME, "s")
check_cols <- function(have) {
  gone <- setdiff(FIELDS, have)
  if (length(gone)) stop("D2F-E2001: ", "The data need columns SNP, CHR, BP and P; missing: ", paste(gone, collapse = ", "), ".")
}
need <- function(ok, what) if (!ok) stop("D2F-E9001: ", what)
msg_num <- "Columns CHR, BP and P must hold numbers (CHR as whole numbers: X = 23, Y = 24)."
msg_int <- "CHR must be a whole number for every row (e.g. X = 23, Y = 24)."

## ---- 5a. Read, clean, cumulative positions (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  ty <- DBI::dbGetQuery(con, "DESCRIBE raw_data"); check_cols(ty$column_name)
  if (!demo)    # read marker names as text, exactly as written (no date or number guessing)
    DBI::dbExecute(con, sprintf(paste0("CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', ",
                                       "nullstr = ['NA', ''], types = {'SNP': 'VARCHAR'})"),
                                gsub("'", "''", normalizePath(DATA_FILE))))
  ty <- DBI::dbGetQuery(con, "DESCRIBE raw_data")
  need(all(grepl("^(U?TINYINT|U?SMALLINT|U?INTEGER|U?BIGINT|U?HUGEINT|FLOAT|REAL|DOUBLE|DECIMAL)",
                 ty$column_type[match(c("CHR", "BP", "P"), ty$column_name)])), msg_num)
  need(DBI::dbGetQuery(con, "SELECT COUNT(*) AS k FROM raw_data
                             WHERE CHR IS NOT NULL AND CAST(CHR AS DOUBLE) <> FLOOR(CAST(CHR AS DOUBLE))")$k == 0, msg_int)
  miss <- DBI::dbGetQuery(con, "
    SELECT CAST(COUNT(*) AS INTEGER) AS n_in, CAST(COUNT(*) - COUNT(SNP) AS INTEGER) AS SNP,
           CAST(COUNT(*) - COUNT(CHR) AS INTEGER) AS CHR, CAST(COUNT(*) - COUNT(BP) AS INTEGER) AS BP,
           CAST(COUNT(*) - COUNT(P) AS INTEGER) AS P,
           CAST(COUNT(*) FILTER (WHERE SNP IS NULL OR CHR IS NULL OR BP IS NULL OR P IS NULL) AS INTEGER) AS any_na,
           CAST(COUNT(*) FILTER (WHERE SNP IS NOT NULL AND CHR IS NOT NULL AND BP IS NOT NULL
                                   AND (P < 0 OR P > 1)) AS INTEGER) AS bad_p,
           CAST(COUNT(*) FILTER (WHERE SNP IS NOT NULL AND CHR IS NOT NULL AND BP IS NOT NULL
                                   AND P = 0) AS INTEGER) AS p_zero
    FROM raw_data")
  zero <- DBI::dbGetQuery(con, "
    SELECT CAST(SNP AS VARCHAR) AS snp, CAST(CHR AS INTEGER) AS chr, CAST(BP AS DOUBLE) AS bp
    FROM raw_data WHERE SNP IS NOT NULL AND CHR IS NOT NULL AND BP IS NOT NULL AND P = 0")
  DBI::dbExecute(con, "
    CREATE VIEW clean AS
    SELECT CAST(SNP AS VARCHAR) AS snp, CAST(CHR AS INTEGER) AS chr,
           CAST(BP AS DOUBLE) AS bp, CAST(P AS DOUBLE) AS p
    FROM raw_data
    WHERE SNP IS NOT NULL AND CHR IS NOT NULL AND BP IS NOT NULL AND P > 0 AND P <= 1")
  # chromosome blocks laid end to end: offset = running total of the previous blocks' last position
  DBI::dbExecute(con, "
    CREATE VIEW chrom AS
    SELECT chr, n, bp_min, bp_max,
           COALESCE(SUM(bp_max) OVER (ORDER BY chr ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0)
             AS chr_offset
    FROM (SELECT chr, CAST(COUNT(*) AS INTEGER) AS n, MIN(bp) AS bp_min, MAX(bp) AS bp_max
          FROM clean GROUP BY chr)")
  chrom <- DBI::dbGetQuery(con, "
    SELECT chr, n, bp_min, bp_max, chr_offset, chr_offset + (bp_min + bp_max) / 2 AS centre
    FROM chrom ORDER BY chr")
  gw <- DBI::dbGetQuery(con, "
    SELECT c.snp, c.chr, c.bp, c.bp + k.chr_offset AS pos, c.p,
           CAST(ROW_NUMBER() OVER (ORDER BY c.p, c.bp + k.chr_offset, c.snp) AS INTEGER) AS p_rank
    FROM clean c JOIN chrom k ON c.chr = k.chr
    ORDER BY pos, c.snp")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  if (demo) raw <- input else {
    check_cols(names(read.csv(DATA_FILE, nrows = 1)))
    raw <- read.csv(DATA_FILE, na.strings = c("NA", ""), colClasses = c(SNP = "character"))
  }
  check_cols(names(raw))
  need(all(vapply(raw[, c("CHR", "BP", "P")], function(v) is.numeric(v) || all(is.na(v)), TRUE)), msg_num)
  need(all(raw$CHR[!is.na(raw$CHR)] == floor(raw$CHR[!is.na(raw$CHR)])), msg_int)
  na <- vapply(raw[, FIELDS], function(v) sum(is.na(v)), 0)
  ok <- complete.cases(raw[, FIELDS])
  miss <- data.frame(n_in = nrow(raw), t(na), any_na = sum(!ok),
                     bad_p = sum(ok & (raw$P < 0 | raw$P > 1)), p_zero = sum(ok & raw$P == 0))
  zero <- data.frame(snp = as.character(raw$SNP[ok & raw$P == 0]), chr = as.integer(raw$CHR[ok & raw$P == 0]),
                     bp = as.numeric(raw$BP[ok & raw$P == 0]))
  k <- ok & raw$P > 0 & raw$P <= 1
  gw <- data.frame(snp = as.character(raw$SNP[k]), chr = as.integer(raw$CHR[k]),
                   bp = as.numeric(raw$BP[k]), p = as.numeric(raw$P[k]))
  chrom <- do.call(rbind, lapply(split(gw, gw$chr), function(d)
    data.frame(chr = d$chr[1], n = nrow(d), bp_min = min(d$bp), bp_max = max(d$bp))))
  chrom <- chrom[order(chrom$chr), ]
  chrom$chr_offset <- c(0, cumsum(chrom$bp_max)[-nrow(chrom)])
  chrom$centre <- chrom$chr_offset + (chrom$bp_min + chrom$bp_max) / 2
  gw$pos <- gw$bp + chrom$chr_offset[match(gw$chr, chrom$chr)]
  o <- order(gw$p, gw$pos, gw$snp, method = "radix")      # radix = byte order, as in DuckDB
  gw$p_rank <- integer(nrow(gw)); gw$p_rank[o] <- seq_len(nrow(gw))
  gw <- gw[order(gw$pos, gw$snp, method = "radix"), c("snp", "chr", "bp", "pos", "p", "p_rank")]
  rm(raw)
}
zero <- zero[order(zero$chr, zero$bp, zero$snp, method = "radix"), , drop = FALSE]
rownames(gw) <- NULL; rownames(chrom) <- NULL; rownames(zero) <- NULL
if (nrow(gw) < 10) stop("D2F-E3001: ", "Fewer than 10 rows with a P value in (0, 1]; nothing to plot.")
na_txt <- paste(sprintf("%s %d", FIELDS, unlist(miss[1, FIELDS])), collapse = ", ")
message(sprintf("[%s mode] rows read: %d, used: %d, excluded: %d (missing values: %s; %d rows miss any; P outside [0, 1]: %d; P = 0: %d)",
                toupper(MODE), miss$n_in, nrow(gw), miss$n_in - nrow(gw), na_txt, miss$any_na, miss$bad_p, miss$p_zero))

## ---- 5b. Statistics (identical in both modes) --------------------------------
n <- nrow(gw)
gw$neg_log10_p <- -log10(gw$p)
gw$expected_neg_log10_p <- -log10((gw$p_rank - 0.5) / n)      # uniform order statistics, as ppoints(n)
gw$class <- ifelse(gw$p < GWS, "genome-wide", ifelse(gw$p < SUGG, "suggestive", "none"))
chisq <- qchisq(gw$p, df = 1, lower.tail = FALSE)              # 1-df chi-squared statistic for each P
lambda <- median(chisq) / qchisq(0.5, df = 1)                  # genomic inflation factor
n_gws <- sum(gw$p < GWS); n_sugg <- sum(gw$p < SUGG)
gws_chr <- sort(unique(gw$chr[gw$p < GWS])); sugg_chr <- sort(unique(gw$chr[gw$p < SUGG]))
lead <- do.call(rbind, lapply(gws_chr, function(ch) { d <- gw[gw$chr == ch, ]; d[which.min(d$p), ] }))
# pointwise 95% interval of the i-th smallest of n uniform P values: Beta(i, n - i + 1)
q_upper <- function(i, n) -log10(qbeta(0.025, i, n - i + 1))
i_b <- unique(round(exp(seq(0, log(n), length.out = 400))))
band <- data.frame(rank = i_b, expected_neg_log10_p = -log10((i_b - 0.5) / n),
                   lower = -log10(qbeta(0.975, i_b, n - i_b + 1)), upper = q_upper(i_b, n))
# Where the observed curve leaves the band: the run of points, from the top down, that lie
# clearly above it (by more than EXCESS in -log10 P; a pointwise band is so narrow that many
# points of a null scan graze it by about 0.01)
EXCESS <- 0.05
gw$excess_over_band <- gw$neg_log10_p - q_upper(gw$p_rank, n)
ex <- gw$excess_over_band[order(gw$p_rank)]
k_run <- if (ex[1] <= EXCESS) 0L else if (all(ex > EXCESS)) n else which(ex <= EXCESS)[1] - 1L
x_on <- if (k_run > 0) -log10((k_run - 0.5) / n) else NA
# the same plot without the lead loci (markers within LOCUS_HALF_WIDTH of a lead SNP)
win <- if (demo) 50 else LOCUS_HALF_WIDTH      # demo positions are marker indices, not base pairs
in_locus <- rep(FALSE, n)
for (i in seq_len(if (is.null(lead)) 0 else nrow(lead)))
  in_locus <- in_locus | (gw$chr == lead$chr[i] & abs(gw$bp - lead$bp[i]) <= win)
gw$in_lead_locus <- in_locus
n2 <- sum(!in_locus); rest <- NULL
if (n_gws > 0 && k_run > 0 && n2 >= 100) {
  r2 <- rank(gw$p_rank[!in_locus]); ex2 <- -log10(gw$p[!in_locus]) - q_upper(r2, n2)
  rest <- data.frame(n_without_loci = n2, n_clearly_above_without_loci = sum(ex2 > EXCESS),
                     max_excess_without_loci = max(ex2),
                     lambda_without_loci = median(chisq[!in_locus]) / qchisq(0.5, df = 1))
}
summ <- data.frame(n_snps = n, n_chromosomes = nrow(chrom), n_genome_wide = n_gws, n_suggestive = n_sugg,
                   n_p_zero_not_drawn = nrow(zero), median_chisq = median(chisq), lambda = lambda,
                   n_top_run_clearly_above_band = k_run, max_excess_over_band = max(ex))
message(sprintf("%d %s on %d %s; P < %g: %d; P < %g: %d; lambda = %.3f",
                n, units, nrow(chrom), groups, GWS, n_gws, SUGG, n_sugg, lambda))

## ---- 5c. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]; sig_col <- nature_pal[["vermillion"]]; minus <- "\u2212"
sig_edge <- grDevices::rgb(t(grDevices::col2rgb(sig_col)) * 0.6 / 255)   # darker vermillion, same hue
st_out <- pt_stroke(0.3)
stopifnot(has_glyph(c("\u2212", "\u00d7", "\u03bb")))
y_title <- paste0(minus, "log", md_sub("10 "), "*P*")        # the space sits inside the subscript
sci_rich <- function(p) {                                     # "P = 5 x 10^-8" with a 5 pt exponent
  e <- floor(log10(p) + 1e-9); m <- signif(p / 10^e, 3)
  paste0("*P* = ", format(m), " \u00d7 10",
         md_sup(sub("-", minus, as.character(e))))
}
plain <- function(s) gsub("\\*", "", gsub("<[^>]+>", "", s))
gw$chr_shade <- factor(ifelse(match(gw$chr, chrom$chr) %% 2 == 1, "odd", "even"), c("odd", "even"))
ax_y <- nice_axis(c(0, gw$neg_log10_p, -log10(GWS)))         # padded below 0: points clear the axis line
span <- max(chrom$chr_offset + chrom$bp_max) - min(chrom$bp_min)
lim_x <- c(min(chrom$bp_min) - 0.01 * span, max(chrom$chr_offset + chrom$bp_max) + 0.01 * span)
ax_q <- nice_axis(c(0, gw$expected_neg_log10_p), max_over = 0.12)   # end at a labelled tick
lines_df <- data.frame(y = -log10(c(GWS, SUGG)), lt = c("22", "11"),
                       label = c(sci_rich(GWS), sci_rich(SUGG)))
x_title <- paste0(toupper(substr(GROUP_NAME, 1, 1)), substring(GROUP_NAME, 2), " number")   # the tick labels

make_a <- function(chr_labels, labs_df = NULL) {
  ggplot(gw, aes(pos, neg_log10_p)) +
    geom_hline(data = lines_df, aes(yintercept = y, linetype = lt), linewidth = pt_line(0.5),
               colour = nature_pal[["grey_dark"]]) +
    geom_point(data = gw[gw$p >= GWS, ], aes(colour = chr_shade), size = 0.45, shape = 16) +
    geom_point(data = gw[gw$p < GWS, ], size = 1.2, shape = 21, fill = sig_col, colour = sig_edge, stroke = st_out) +
    { if (!is.null(labs_df)) ggtext::geom_richtext(data = labs_df, aes(lx, ly, label = label, hjust = hj),
        inherit.aes = FALSE, size = pt_text(NATURE$small_pt), family = FONT, colour = ink,
        fill = NA, label.colour = NA, label.padding = unit(0, "mm"), vjust = 0.5) } +
    scale_colour_manual(values = c(odd = nature_pal[["grey_dark"]], even = nature_pal[["grey_mid"]]), guide = "none") +
    scale_linetype_identity() +
    scale_x_continuous(breaks = chrom$centre, labels = chr_labels, limits = lim_x, expand = c(0, 0)) +
    scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
    labs(x = x_title, y = y_title) +
    theme_nature() + theme(axis.title.y = ggtext::element_markdown(), plot.margin = margin(1, 2, 1, 1, "mm"))
}
qq_x <- c(min(ax_q$limits[1], 0), min(ax_q$limits[2], ax_y$limits[2]))
p_b <- ggplot(gw, aes(expected_neg_log10_p, neg_log10_p)) +
  geom_ribbon(data = band, aes(x = expected_neg_log10_p, ymin = lower, ymax = upper), inherit.aes = FALSE,
              fill = nature_pal[["grey_light"]], colour = NA) +
  annotate("segment", x = 0, y = 0, xend = qq_x[2], yend = qq_x[2], linewidth = pt_line(0.5),
           colour = nature_pal[["grey_mid"]]) +
  geom_point(data = gw[gw$p >= GWS, ], size = 0.45, shape = 16, colour = nature_pal[["grey_dark"]]) +
  geom_point(data = gw[gw$p < GWS, ], size = 1.2, shape = 21, fill = sig_col, colour = sig_edge, stroke = st_out) +
  scale_x_continuous(breaks = ax_q$breaks, limits = ax_q$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
  labs(x = paste0("Expected ", y_title), y = paste0("Observed ", y_title)) +
  theme_nature() + theme(axis.title.x = ggtext::element_markdown(), axis.title.y = ggtext::element_markdown(),
                         plot.margin = margin(1, 3, 1, 3, "mm"))
combine <- function(pa) pa + p_b + plot_layout(widths = c(2.7, 1)) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

# Panel a in mm of the final figure: thin the chromosome labels if they would touch, then place
# the threshold labels and the lead-SNP labels where no point, line or other label is.
# patchwork gives the two panels widths in the ratio 2.7 : 1 of what the axes and margins leave
pa0 <- panel_size_mm(make_a(as.character(chrom$chr)), W / 2, H); pb0 <- panel_size_mm(p_b, W / 2, H)
fixed_w <- (W / 2 - pa0$width_mm[1]) + (W / 2 - pb0$width_mm[1])
pw <- (W - fixed_w) * 2.7 / 3.7; ph <- min(pa0$height_mm[1], pb0$height_mm[1])
to_mm <- function(x, y) cbind((x - lim_x[1]) / diff(lim_x) * pw, (y - ax_y$limits[1]) / diff(ax_y$limits) * ph)
cx <- to_mm(chrom$centre, 0)[, 1]; cw <- text_width_mm(as.character(chrom$chr), NATURE$small_pt)
keep <- logical(nrow(chrom)); last <- -Inf
for (j in seq_len(nrow(chrom))) if (cx[j] - cw[j] / 2 >= last + 0.8) { keep[j] <- TRUE; last <- cx[j] + cw[j] / 2 }
chr_labels <- ifelse(keep, as.character(chrom$chr), "")
if (!all(keep)) message(x_title, " labels thinned (too close to read): ", paste(chrom$chr[!keep], collapse = ", "))

pts_mm <- to_mm(gw$pos, gw$neg_log10_p); r_pt <- ifelse(gw$p < GWS, 0.75, 0.4)
line_mm <- to_mm(0, lines_df$y)[, 2]
th <- 0.75 * NATURE$small_pt * 25.4 / 72; pad <- 0.35; boxes <- matrix(numeric(), 0, 4)
clear <- function(b, gap_line = 0.4) {
  !any(pts_mm[, 1] + r_pt > b[1] & pts_mm[, 1] - r_pt < b[2] & pts_mm[, 2] + r_pt > b[3] & pts_mm[, 2] - r_pt < b[4]) &&
    !any(line_mm > b[3] - gap_line & line_mm < b[4] + gap_line) &&
    !(nrow(boxes) > 0 && any(boxes[, 1] < b[2] & boxes[, 2] > b[1] & boxes[, 3] < b[4] & boxes[, 4] > b[3])) &&
    b[1] > 0 && b[2] < pw && b[3] > 0 && b[4] < ph
}
labs_df <- data.frame(lx = numeric(), ly = numeric(), label = character(), hj = numeric())
add_label <- function(cxm, cym, tw, label, hj) {
  boxes <<- rbind(boxes, c(cxm - tw / 2 - pad, cxm + tw / 2 + pad, cym - th / 2 - pad, cym + th / 2 + pad))
  ax <- if (hj == 0) cxm - tw / 2 else if (hj == 1) cxm + tw / 2 else cxm
  labs_df <<- rbind(labs_df, data.frame(lx = lim_x[1] + ax / pw * diff(lim_x),
                                        ly = ax_y$limits[1] + cym / ph * diff(ax_y$limits), label = label, hj = hj))
}
# lead SNPs first (beside their point), then the two threshold labels (just above their line)
lead_placed <- logical(if (is.null(lead)) 0 else nrow(lead))
for (i in seq_along(lead_placed)) {
  c0 <- to_mm(lead$pos[i], lead$neg_log10_p[i]); tw <- text_width_mm(lead$snp[i], NATURE$small_pt)
  dx <- c(1, -1, 1, -1, 0, 0); dy <- c(0, 0, -1, -1, 1, -1)
  for (j in seq_along(dx)) {
    cxm <- c0[1] + dx[j] * (0.75 + 0.6 + tw / 2); cym <- c0[2] + dy[j] * (0.75 + 0.6 + th / 2)
    b <- c(cxm - tw / 2 - pad, cxm + tw / 2 + pad, cym - th / 2 - pad, cym + th / 2 + pad)
    if (clear(b)) { add_label(cxm, cym, tw, lead$snp[i], 0.5); lead_placed[i] <- TRUE; break }
  }
}
line_placed <- logical(nrow(lines_df))
for (i in seq_len(nrow(lines_df))) {
  tw <- text_width_mm(plain(lines_df$label[i]), NATURE$small_pt); th_r <- th * 1.25
  cym <- line_mm[i] + 0.6 + th_r / 2 + pad
  for (f in c(seq(1, 0, by = -0.05))) {                          # from the right end leftwards
    cxm <- 0.5 + tw / 2 + pad + f * (pw - tw - 2 * pad - 1)
    b <- c(cxm - tw / 2 - pad, cxm + tw / 2 + pad, cym - th_r / 2 - pad, cym + th_r / 2 + pad)
    if (clear(b)) { add_label(cxm, cym, tw, lines_df$label[i], 0.5); line_placed[i] <- TRUE; break }
  }
}
if (!all(lead_placed)) message("Lead ", UNIT_NAME, "s without a label in a (no free space): ",
                               paste(lead$snp[!lead_placed], collapse = ", "))
if (!all(line_placed)) message("Threshold labels left out in a (no free space): ",
                               paste(plain(lines_df$label[!line_placed]), collapse = ", "))
p_a <- make_a(chr_labels, if (nrow(labs_df)) labs_df)
# significant SNPs whose markers hide each other in a (centres closer than half a marker diameter)
sig_mm <- pts_mm[gw$p < GWS, , drop = FALSE]
n_marks <- if (nrow(sig_mm) > 1) length(unique(cutree(hclust(dist(sig_mm), "single"), h = 0.65))) else nrow(sig_mm)
fig <- combine(p_a)

## ---- 5d. Check, legend, save, source data -----------------------------------
name <- paste0("fig_manhattan_qq_", MODE)
nature_check(list(p_a, p_b), W, H)
big <- function(x) format(x, big.mark = ",", trim = TRUE)
thr <- function(x) sub("\\. ", " ", fmt_p(x, 1))           # "5 x 10^-8", no stray decimal point
and_list <- function(x) if (length(x) < 2) x else paste(paste(head(x, -1), collapse = ", "), "and", tail(x, 1))
s_ <- function(k, word) paste0(word, if (k != 1) "s")
on_chr <- function(ch) paste0(s_(length(ch), GROUP_NAME), " ", and_list(ch))
win_txt <- if (demo) paste0(win, " marker positions") else paste0(big(win), " bp")
lead_txt <- if (n_gws == 0) paste0("no ", UNIT_NAME, " reaches genome-wide significance") else paste0(
  big(n_gws), " ", s_(n_gws, UNIT_NAME), if (n_gws == 1) " reaches" else " reach",
  " genome-wide significance (vermillion circles; ", on_chr(gws_chr), "); lead ", s_(nrow(lead), UNIT_NAME), " ",
  paste(sprintf("%s (P = %s)", lead$snp, fmt_p(lead$p)), collapse = ", "),
  if (!all(lead_placed)) paste0(" (", if (any(lead_placed)) paste(lead$snp[!lead_placed], collapse = ", ")
                                else "all", " not labelled in a for lack of space)"))
sugg_txt <- if (n_sugg == 0) paste0("no ", UNIT_NAME, " has P < ", thr(SUGG), ". ") else paste0(
  big(n_sugg), " ", s_(n_sugg, UNIT_NAME),
  if (length(sugg_chr) == 1 || n_gws > 0) paste0(", ",
    if (length(sugg_chr) == 1) paste0(if (n_sugg > 1) "all " , "on ", on_chr(sugg_chr)),
    if (length(sugg_chr) == 1 && n_gws > 0) " and ",
    if (n_gws > 0) paste0("including the ", big(n_gws), " above"), ","),
  if (n_sugg == 1) " has" else " have", " P < ", thr(SUGG), ". ")
zero_txt <- if (nrow(zero) == 0) "" else paste0(
  nrow(zero), " ", s_(nrow(zero), "row"), " with P = 0 (too small to be stored, so among the strongest results) ",
  if (nrow(zero) == 1) "is" else "are", " not drawn",
  if (nrow(zero) <= 8) paste0(": ", paste(sprintf("%s (%s %d)", zero$snp, GROUP_NAME, zero$chr), collapse = ", "))
  else paste0(" (", on_chr(sort(unique(zero$chr))), ")"),
  if (n_gws > 0) "; lead SNPs are the strongest drawn", ". ")
f2 <- function(x) sprintf("%.2f", x)
dep_txt <- if (k_run == 0) paste0("No point at the top lies more than ", EXCESS, " above the band. ") else paste0(
  "From expected ", minus, "log10 P = ", sprintf("%.1f", x_on), " upwards, ",
  if (k_run == 1) "the top point lies" else paste0("all ", big(k_run), " points lie"), " more than ", EXCESS,
  " (up to ", f2(max(ex)), ") above the band",
  if (is.null(rest)) ". " else paste0("; without the ", big(n - n2), " ", units, " within ",
    win_txt, " of the lead ", s_(nrow(lead), UNIT_NAME), " (", on_chr(lead$chr), "), ",
    if (rest$n_clearly_above_without_loci == 0) paste0("no point lies more than ", EXCESS, " above it (largest excess ",
                                                       f2(rest$max_excess_without_loci), "; ")
    else paste0(big(rest$n_clearly_above_without_loci), " points still do ("),
    "\u03bb = ", f2(rest$lambda_without_loci), ")",
    if (rest$n_clearly_above_without_loci == 0) paste0(", so the departure comes from ",
                                                       if (nrow(lead) == 1) "that locus" else "those loci"), ". "))
legend_txt <- paste0("Fig. | ",
  if (n_gws > 0) paste0("Genome-wide significant association", if (length(gws_chr) > 1) "s", " on ", on_chr(gws_chr))
  else "No genome-wide significant association",
  if (lambda <= 1.05) " and no genome-wide inflation of test statistics. " else " with inflated test statistics. ",
  if (demo) "Simulated data: the association results shipped with the qqman R package, not a real study. ",
  "a, Manhattan plot: ", minus, "log10 P of ", big(n), " ", units, " on ", nrow(chrom), " ", groups, " against position, ",
  groups, " laid end to end (alternating dark and mid grey); dashed line, genome-wide significance (P = ",
  thr(GWS), "); dotted line, suggestive threshold (P = ", thr(SUGG), "); ", lead_txt, "; ", sugg_txt,
  if (n_marks < n_gws) sprintf("Markers of significant %s with nearly equal position and P coincide in a (%s visible); all %s are visible in b. ",
                               units, big(n_marks), big(n_gws)),
  "b, Quantile-quantile plot of observed against expected ", minus, "log10 P under the null (uniform P values, ",
  "expected (i ", minus, " 0.5)/n); line, identity; grey band, pointwise 95% interval of the uniform order statistics ",
  "(beta distribution). ", dep_txt, "Genomic inflation factor \u03bb = ", sprintf("%.2f", lambda),
  " (median of the 1-df chi-squared statistics corresponding to the P values, divided by ", sprintf("%.3f", qchisq(0.5, 1)),
  "). ", zero_txt, miss$n_in - n, " of ", big(miss$n_in), " rows were not drawn (", miss$any_na, " with missing values, ",
  miss$bad_p, " with P outside 0", "\u2013", "1, ", miss$p_zero, " with P = 0). ",
  if (demo) "Data: qqman::gwasResults (Turner, J. Open Source Softw. 3, 731; 2018); positions are consecutive marker indices, not base pairs."
  else paste0("Data: ", basename(DATA_FILE), "."))
save_nature(fig, name, W, H)
src_file <- function(part = "") file.path("nature_figures", paste0(name, "_source_data", part, ".csv"))
write_source(gw[, setdiff(names(gw), "chr_shade")], src_file())
write_source(chrom, src_file("_chromosomes"))
write_source(band, src_file("_qq_band"))
write_source(if (is.null(rest)) summ else cbind(summ, rest), src_file("_summary"))
if (nrow(zero)) write_source(zero, src_file("_p_zero_not_drawn"))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
