## data2fig: paste this whole file into RStudio and press Source.
## This template has no demo data: set your own files and MODE in the settings just below.
## Windows paths: forward slashes, "C:/data/my_file.csv", or paste the path inside r"( )": r"(C:\data\my_file.csv)".
## Optional lines under DATA_FILE: SHEET <- "Sheet1" and SKIP <- 1 (Excel); WIDE_COLS <- c("A", "B") (one column per group, stacked into group/value).
## Your own colours: add COLOURS <- c("#1B9E77", "#D95F02"), or GROUP_COLOURS <- c(Control = "grey50") for one group (the checks still apply).
## The kit (Nature rules and checks) follows the settings: leave it as it is.
## The figure itself (data step, drawing, legend) starts at line 2133.
## =========================================================================
##  Nature-standard figure from YOUR data, in R mode or SQL mode
##  Gene-set enrichment dot plot from an enrichment results table you already
##  have (clusterProfiler, GSEA, fgsea, g:Profiler, DAVID, Enrichr or similar).
##  There is NO demo data: an enrichment result cannot be made up. Set
##  DATA_FILE, paste the WHOLE script into RStudio and press Source; with
##  DATA_FILE <- NULL the script stops before drawing and says what it needs.
##  The script never runs an enrichment test itself (that needs your gene list
##  and your gene sets); it only draws the results table you give it.
##  MODE "sql": DuckDB SQL filters and ranks the table; MODE "r": base R does.
##  Both give identical source data.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # REQUIRED: path to your results table, one row per term, saved as UTF-8 text: .csv, or
                     #   tab-separated .tsv/.txt/.xls (as GSEA writes it). A real Excel file must be saved as
                     #   "CSV UTF-8 (Comma delimited)" first. GSEA desktop writes TWO reports, one for gene sets
                     #   with positive NES and one for negative NES: give both, e.g.
                     #   DATA_FILE <- c("gsea_report_for_A_pos_1.tsv", "gsea_report_for_A_neg_1.tsv").
                     #   NULL = the script stops and lists what it needs.
## Columns of your table, by their name in its header row. NULL = found automatically
## from the usual names listed here (first match wins, case ignored); set a name if yours differs.
TERM_COL  <- NULL    # term name (text). Auto: Description, term_name, Term, NAME, pathway
ID_COL    <- NULL    # term ID: labels a term whose name is missing and tells apart terms with the same
                     #   name. Auto: ID, term_id. "none" = do not use an ID column
PADJ_COL  <- NULL    # ADJUSTED P value between 0 and 1 (not -log10, never a raw P value). Auto: p.adjust,
                     #   padj, adjusted_p_value, Adjusted P-value, FDR q-val, FDR, Benjamini.
                     #   gprofiler2::gost(): set "p_value" (gost already reports adjusted P).
X_COL     <- NULL    # x axis. Auto: GeneRatio (text "k/n", e.g. 12/180), NES, the ratio of two columns
                     #   written "A/B": intersection_size/query_size (g:Profiler) or Count/List Total (DAVID),
                     #   or Overlap (Enrichr: k genes of your list in a gene set of n). A column of plain
                     #   numbers is also accepted, e.g. "FoldEnrichment", "Odds Ratio", "Combined Score".
X_KIND    <- NULL    # "ratio" (gene ratio), "nes" (normalised enrichment score) or "other" (then set
                     #   X_TITLE); NULL = "nes" for a column called NES, "ratio" for "k/n" text or "A/B"
X_TITLE   <- NULL    # x-axis title; NULL = "Gene ratio", "Normalised enrichment score (NES)", a title for
                     #   known columns (Fold enrichment, Odds ratio, Combined score) or the column name
COUNT_COL <- NULL    # dot size: a whole number >= 0, or the k of a "k/n" column. Auto: Count,
                     #   intersection_size (genes of your list in the term), setSize, size, SIZE (gene-set
                     #   size, as GSEA and fgsea report it), Overlap (k of k/n, Enrichr); with none of
                     #   these, k of a "k/n" gene ratio (clusterProfiler's Count)
COUNT_TITLE <- NULL  # title of the dot-size key; NULL = "Genes from list" or "Gene-set size"
CATEGORY_COL  <- NULL  # analysis, database or ontology of each term; terms are then drawn in one panel per
                       #   category. Auto: Cluster (clusterProfiler compareCluster), query (g:Profiler with
                       #   several queries), source (g:Profiler), ONTOLOGY (clusterProfiler, ont = "ALL"),
                       #   Category (DAVID). A table that holds more than one analysis NEEDS this column.
                       #   Terms with no category in the table go to a panel "Unassigned".
                       #   Set "none" to ignore such a column.
CATEGORY_KEEP <- NULL  # optional: categories to keep, e.g. c("GO:BP"); NULL = every category
## What the figure shows
TOP_N     <- 20      # number of terms drawn: the TOP_N smallest adjusted P values below PADJ_MAX
PADJ_MAX  <- 0.05    # only terms with adjusted P below this are drawn
ORDER_BY  <- "x"     # rows from top to bottom: "x" (largest gene ratio or NES first) or "padj"
PADJ_FLOOR <- NULL   # only if your tool reports some adjusted P as exactly 0 (below its resolution,
                     #   e.g. GSEA FDR q-val 0.000): the resolution to draw them at, e.g. 0.001. The
                     #   script stops and asks for it rather than guessing.
GSEA_ONE_REPORT <- FALSE  # TRUE only to draw ONE GSEA report on purpose (gene sets of one NES sign);
                          #   the title then says that only that sign is shown
TERM_CASE <- "sentence"  # "sentence" capitalises a lower-case first word (immune response -> Immune
                         #   response; mRNA, tRNA kept); "asis" draws names exactly as in the table
TERM_LABELS <- NULL  # optional renames, e.g. c("HALLMARK_INTERFERON_GAMMA_RESPONSE" = "Interferon-gamma response")
                     #   Otherwise MSigDB names lose their prefix (HALLMARK_, GOBP_, REACTOME_ ...; shown
                     #   in brackets when several collections are drawn) and underscores, DAVID names lose
                     #   their ID (GO:0006955~), and names longer than two lines are shortened in the middle
                     #   with an ellipsis (full names stay in the source data).
## Wording for the figure legend (NULL = a [bracketed] gap in the legend that asks you to fill it in)
GENE_SETS   <- NULL  # what the terms are, e.g. "GO biological process (org.Hs.eg.db 3.19)"
PADJ_METHOD <- NULL  # how your tool adjusted P, e.g. "Benjamini-Hochberg"
ENRICH_TOOL <- NULL  # how the table was made, e.g. "clusterProfiler 4.12 enrichGO (one-sided hypergeometric test)"
BACKGROUND  <- NULL  # over-representation tests: the background (universe) genes, e.g.
                     #   "the 14,210 genes detected by RNA-seq"
RANKING     <- NULL  # GSEA or fgsea: how the genes were ranked, e.g. "log2 fold change, treated versus control"
WIDTH_MM  <- 89      # 89 (single column) or 183 (double column); the height follows the number of terms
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
##  5. The figure: gene-set enrichment dot plot from YOUR results table
##     Message (set by your data): which terms have the smallest adjusted P,
##     with their gene ratio (or NES), gene count and significance.
##     x = gene ratio or NES, dot area = gene count, colour = -log10 adjusted P
##     on a sequential scale. The script only filters and ranks the table: it
##     runs no enrichment test.         (89 or 183 mm wide; height from the rows)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = cran_repos())

## ---- 5a. What the script needs: it stops here, before drawing, without it --
need_txt <- paste(c(
  "",
  "This script draws YOUR gene-set enrichment results. It has no demo data and never makes data up.",
  "Set DATA_FILE at the top of the script to the path of your results table, for example",
  "  DATA_FILE <- \"~/project/go_enrichment.csv\"",
  "One row per term, saved as UTF-8 text (.csv, or tab-separated .tsv/.txt/.xls), with these columns",
  "(usual names found automatically; other names are set at the top):",
  "  term name    TERM_COL   Description, term_name, Term, NAME, pathway",
  "  adjusted P   PADJ_COL   p.adjust, padj, adjusted_p_value, Adjusted P-value, FDR q-val, FDR, Benjamini",
  "  x axis       X_COL      GeneRatio (k/n), NES, intersection_size/query_size, Count/List Total, Overlap",
  "  gene count   COUNT_COL  Count, intersection_size, setSize, size, Overlap",
  "GSEA writes two reports (positive and negative NES): give both as DATA_FILE <- c(\"pos.tsv\", \"neg.tsv\").",
  "The script never runs an enrichment test: that needs your gene list and your gene sets."),
  collapse = "\n")
if (is.null(DATA_FILE)) stop("D2F-E1001: ", "No results table given (DATA_FILE is NULL).", need_txt, call. = FALSE)
fail <- function(...) stop(..., call. = FALSE)
if (!is.character(DATA_FILE) || !length(DATA_FILE) %in% 1:2 || anyNA(DATA_FILE) || any(!nzchar(DATA_FILE)))
  fail("D2F-E1001: ", "DATA_FILE must be one path in quotes, e.g. DATA_FILE <- \"go_enrichment.csv\", or the two reports of ",
       "one GSEA run, c(\"..._pos_....tsv\", \"..._neg_....tsv\").", need_txt)
for (f in DATA_FILE) if (!file.exists(f) || dir.exists(f))
  fail("D2F-E2003: ", "File not found: ", f, " (working directory: ", getwd(), "). ",
       "Set DATA_FILE to the full path of your results table.")
if (anyDuplicated(normalizePath(DATA_FILE))) fail("D2F-E1001: ", "DATA_FILE names the same file twice.")
files_txt <- paste(basename(DATA_FILE), collapse = " and ")
if (!is.numeric(TOP_N) || length(TOP_N) != 1 || TOP_N < 1 || TOP_N != round(TOP_N))
  fail("D2F-E1001: ", "TOP_N must be a whole number of terms, e.g. TOP_N <- 20.")
if (!is.numeric(PADJ_MAX) || length(PADJ_MAX) != 1 || PADJ_MAX <= 0 || PADJ_MAX > 1)
  fail("D2F-E1001: ", "PADJ_MAX must be a number above 0 and at most 1, e.g. PADJ_MAX <- 0.05.")
if (!identical(ORDER_BY, "x") && !identical(ORDER_BY, "padj")) fail("D2F-E1001: ", "ORDER_BY must be \"x\" or \"padj\".")
if (!identical(TERM_CASE, "sentence") && !identical(TERM_CASE, "asis")) fail("D2F-E1001: ", "TERM_CASE must be \"sentence\" or \"asis\".")
if (!is.numeric(WIDTH_MM) || length(WIDTH_MM) != 1 || !WIDTH_MM %in% c(89, 183))
  fail("D2F-E1001: ", "WIDTH_MM must be 89 (single column) or 183 (double column).")
if (!is.null(X_KIND) && !(length(X_KIND) == 1 && X_KIND %in% c("ratio", "nes", "other")))
  fail("D2F-E1001: ", "X_KIND must be NULL, \"ratio\", \"nes\" or \"other\".")
if (!is.null(PADJ_FLOOR) && (!is.numeric(PADJ_FLOOR) || length(PADJ_FLOOR) != 1 || PADJ_FLOOR <= 0 ||
                             PADJ_FLOOR >= PADJ_MAX))
  fail("D2F-E1001: ", "PADJ_FLOOR must be NULL or one number above 0 and below PADJ_MAX, e.g. 0.001.")
if (!is.logical(GSEA_ONE_REPORT) || length(GSEA_ONE_REPORT) != 1 || is.na(GSEA_ONE_REPORT))
  fail("D2F-E1001: ", "GSEA_ONE_REPORT must be TRUE or FALSE.")
if (!is.null(TERM_LABELS) && (!is.character(TERM_LABELS) || is.null(names(TERM_LABELS)) ||
                              any(!nzchar(names(TERM_LABELS)))))
  fail("D2F-E1001: ", "TERM_LABELS must be a named vector: c(\"name in your table\" = \"name to draw\").")
for (s in c("TERM_COL", "ID_COL", "PADJ_COL", "X_COL", "COUNT_COL", "CATEGORY_COL", "X_TITLE", "COUNT_TITLE",
            "GENE_SETS", "PADJ_METHOD", "ENRICH_TOOL", "BACKGROUND", "RANKING")) {
  v <- get(s)
  if (!is.null(v) && !(is.character(v) && length(v) == 1 && !is.na(v) && nzchar(v)))
    fail("D2F-E1001: ", s, " must be NULL or one text in quotes.")
}
NUMRE <- "^ *[-+]?([0-9]+[.]?[0-9]*|[.][0-9]+)([eE][-+]?[0-9]+)? *$"   # a plain decimal number
num <- function(v) {               # text -> finite number, else NA (Inf, NaN, "1,5" and "0x1A" give NA, as in SQL)
  v <- as.character(v); out <- rep(NA_real_, length(v)); ok <- !is.na(v) & grepl(NUMRE, v)
  out[ok] <- suppressWarnings(as.numeric(v[ok])); out[!is.finite(out)] <- NA_real_
  out
}
KN <- "^ *[0-9]+ */ *[0-9]+ *$"                             # a gene ratio written k/n, e.g. 12/180

## ---- 5a2. Check each file before reading it (both modes) --------------------
## Encoding, separator and the number of fields on every line are checked here, so that both
## modes read exactly the same table or stop with the same message.
check_file <- function(f) {
  nm <- basename(f)
  b <- readBin(f, "raw", file.size(f))
  if (length(b) >= 4 && (identical(b[1:4], as.raw(c(0x50, 0x4b, 0x03, 0x04))) ||
                         identical(b[1:4], as.raw(c(0xd0, 0xcf, 0x11, 0xe0)))))
    fail("D2F-E2003: ", nm, " is an Excel workbook. Open it, save the results sheet with File > Save As > ",
         "CSV UTF-8 (Comma delimited) and set DATA_FILE to the .csv file.")
  if (length(b) >= 2 && (identical(b[1:2], as.raw(c(0xff, 0xfe))) || identical(b[1:2], as.raw(c(0xfe, 0xff)))))
    fail("D2F-E1001: ", nm, " is UTF-16 text (what Excel calls 'Unicode Text'). Save the table with File > Save As > ",
         "CSV UTF-8 (Comma delimited) and set DATA_FILE to that file.")
  if (any(b == as.raw(0)))
    fail("D2F-E2003: ", nm, " contains zero bytes, so it is not a plain text table (UTF-16 text or a binary file?). ",
         "Save the table as CSV UTF-8 (Comma delimited).")
  if (length(b) >= 3 && identical(b[1:3], as.raw(c(0xef, 0xbb, 0xbf)))) b <- b[-(1:3)]   # UTF-8 byte-order mark
  txt <- rawToChar(b)
  lines <- strsplit(txt, "\n", fixed = TRUE, useBytes = TRUE)[[1]]
  if (!validUTF8(txt))
    fail("D2F-E2003: ", nm, " is not UTF-8 text: line ", which(!validUTF8(lines))[1], " has a character in another encoding ",
         "(Latin-1 or Windows-1252, as Excel's plain 'CSV (Comma delimited)' writes accented letters and ",
         "symbols). Save the table as CSV UTF-8 (Excel: File > Save As > CSV UTF-8 (Comma delimited); ",
         "R: write.csv(..., fileEncoding = \"UTF-8\")) and run again.")
  lines <- sub("\r$", "", lines)
  if (!length(lines) || !nzchar(trimws(lines[1]))) fail("D2F-E2003: ", nm, " is empty or starts with a blank line.")
  h <- lines[1]
  n_tab <- lengths(regmatches(h, gregexpr("\t", h))); n_com <- lengths(regmatches(h, gregexpr(",", h)))
  if (n_tab == 0 && n_com == 0 && grepl(";", h))
    fail("D2F-E2003: ", nm, " is separated by semicolons (a CSV saved with European settings, often with decimal commas). ",
         "Save it separated by commas: Excel: File > Save As > CSV UTF-8 (Comma delimited), with '.' as the ",
         "decimal separator; R: write.csv().")
  ext <- tolower(tools::file_ext(f))
  sep <- if (n_tab > 0 && n_com == 0) "\t" else if (n_com > 0 && n_tab == 0) "," else
    if (ext == "csv") "," else if (ext %in% c("tsv", "xls", "tab")) "\t" else if (n_tab > n_com) "\t" else ","
  cnt <- count.fields(f, sep = sep, quote = "\"", comment.char = "", blank.lines.skip = FALSE)
  rec <- which(!is.na(cnt) & cnt > 0)                     # last line of each record (blank lines skipped)
  if (!length(rec) || rec[1] != 1) fail("D2F-E2003: ", nm, ": the header row could not be read (a line break inside quotes?).")
  m <- cnt[1]; dl <- rec[-1]; d <- cnt[dl]
  if (!length(d)) fail("D2F-E2003: ", nm, " has a header row but no data rows: there are no terms to draw.")
  rh <- which(lines[dl] == h)
  if (length(rh))
    fail("D2F-E2003: ", "Line ", dl[rh[1]], " of ", nm, " repeats the header row: two tables were probably pasted together. ",
         "Give one table (the two reports of one GSEA run go in as DATA_FILE <- c(\"pos.tsv\", \"neg.tsv\")).")
  hdr <- scan(f, what = "", sep = sep, quote = "\"", nlines = 1, quiet = TRUE, na.strings = character(0),
              strip.white = FALSE, comment.char = "", blank.lines.skip = FALSE, encoding = "UTF-8")
  hdr[1] <- sub("^\ufeff", "", hdr[1])
  if (length(hdr) != m) fail("D2F-E2003: ", nm, ": the header row could not be read.")
  lay <- "plain"; cols <- hdr
  if (all(d == m)) {
  } else if (all(d == m + 1)) {                             # one field more on every data line
    if (isTRUE(all(endsWith(lines[dl], sep)))) { lay <- "trailing"; cols <- c(hdr, "") }
    else { lay <- "rownames"; cols <- c("", hdr) }          # write.table() layout: row names first
  } else if (m > 1 && all(d == m - 1) && hdr[m] == "") {
    lay <- "header_trailing"; cols <- hdr[-m]               # only the header ends with a separator
  } else {
    e <- if (sum(d == m + 1) > sum(d == m)) m + 1 else m
    i <- which(d != e)[1]; k <- d[i]
    fail("D2F-E2003: ", "Line ", dl[i], " of ", nm, " has ", k, " fields but ",
         if (e == m) paste0("the header has ", m) else paste0("the other lines have ", e), ". ",
         if (k > e) paste0("A value with a ", if (sep == "\t") "tab" else "comma", " in it (a term name such as ",
                           "'mRNA splicing, via spliceosome') is probably not in double quotes. ")
         else "The line is cut short, or a value in it holds a line break. ",
         "Save the table with write.csv() in R, or as CSV UTF-8 from Excel (both quote such values), and run again.")
  }
  list(file = f, sep = sep, cols = cols, n = length(d), lay = lay)
}
fi <- lapply(DATA_FILE, check_file)
sep <- fi[[1]]$sep; have <- fi[[1]]$cols
if (length(fi) == 2 && (!identical(fi[[2]]$sep, sep) || !identical(fi[[2]]$cols, have)))
  fail("D2F-E2001: ", "The two files in DATA_FILE must have the same columns in the same order (as the two reports of one ",
       "GSEA run do).")
n_file <- vapply(fi, function(z) as.numeric(z$n), 0)
for (z in fi) message("Reading data from ", normalizePath(z$file), if (z$sep == "\t") " (tab-separated" else " (comma-separated",
                      switch(z$lay, rownames = "; the first column holds row names", trailing = "; lines end with a separator",
                             header_trailing = "; the header ends with a separator", ""), ")")
cid <- function(col) paste0("c", match(col, have))          # columns are read by position (names may repeat)

## ---- 5b. Read and count (the only part that differs by MODE) ----------------
## Every column is read as text and converted here, so both modes see the same values.
## Each mode defines the same four steps: col_stats(), build(), counts(), top_rows().
tab_terms <- NULL; tab_complete <- NULL                     # R mode: filled by build()
if (MODE == "sql") {
  for (p in c("DBI", "duckdb"))
    if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  ql <- function(s) as.character(DBI::dbQuoteString(con, s))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  qc <- function(col) qi(cid(col))
  dnum <- function(e) sprintf(paste0("(CASE WHEN regexp_full_match(%1$s, %2$s) AND isfinite(TRY_CAST(trim(%1$s) AS DOUBLE)) ",
                                     "THEN TRY_CAST(trim(%1$s) AS DOUBLE) END)"), e, ql(NUMRE))
  coldef <- paste0("{", paste(sprintf("'c%d': 'VARCHAR'", seq_along(have)), collapse = ", "), "}")
  rd <- function(k) sprintf(paste0("SELECT *, %d AS file_no FROM read_csv(%s, delim = %s, quote = '\"', escape = '\"', ",
                                   "header = false, skip = 1, columns = %s, nullstr = ['NA', ''], auto_detect = false)"),
                            k, ql(normalizePath(DATA_FILE[k])), ql(sep), coldef)
  tryCatch(DBI::dbExecute(con, paste("CREATE TABLE raw_data AS",
                                     paste(vapply(seq_along(DATA_FILE), rd, ""), collapse = " UNION ALL "))),
           error = function(e) fail("D2F-E2003: ", "DuckDB could not read ", files_txt, ": ", sub("\n.*", "", conditionMessage(e)),
                                    ". Save the table as CSV UTF-8 (values with commas in double quotes) and run again."))
  nr <- DBI::dbGetQuery(con, "SELECT file_no, COUNT(*) AS n FROM raw_data GROUP BY 1 ORDER BY 1")
  n_read <- as.numeric(nr$n[match(seq_along(DATA_FILE), nr$file_no)])
  col_stats <- function(col) DBI::dbGetQuery(con, sprintf(
    "SELECT COUNT(%s) AS n_x, COUNT(*) FILTER (WHERE regexp_full_match(%s, ' *[0-9]+ */ *[0-9]+ *')) AS n_kn FROM raw_data",
    qc(col), qc(col)))
  kpart <- function(e, i) sprintf("trim(split_part(%s, '/', %d))", e, i)
  build <- function() {
    if (x_form == "pair") {
      a <- qc(x_pair[1]); b <- qc(x_pair[2])
      x_text <- sprintf("CASE WHEN %s IS NULL OR %s IS NULL THEN NULL ELSE %s || '/' || %s END", a, b, a, b)
      x_num <- sprintf("%s / NULLIF(%s, 0)", dnum(a), dnum(b))
    } else {
      x_text <- qc(x_col)
      x_num <- if (x_form == "kn") sprintf("%s / NULLIF(%s, 0)", dnum(kpart(x_text, 1)), dnum(kpart(x_text, 2))) else dnum(x_text)
    }
    cnt_raw <- if (!is.null(count_k_col)) kpart(qc(count_k_col), 1) else qc(count_col)
    term <- if (is.null(id_col)) qc(term_col) else sprintf("COALESCE(%s, %s)", qc(term_col), qc(id_col))
    DBI::dbExecute(con, sprintf(paste(
      "CREATE VIEW terms AS SELECT *, (term IS NOT NULL AND padj_raw IS NOT NULL AND x_text IS NOT NULL",
      "AND cnt_raw IS NOT NULL) AS ok FROM (SELECT %s AS term, %s AS no_name, %s AS id, %s AS category, %s AS no_cat,",
      "%s AS padj_raw, %s AS padj, %s AS x_text, %s AS x, %s AS cnt_raw, %s AS n_genes, %s AS bg, file_no FROM raw_data)"),
      term, if (is.null(id_col)) "FALSE" else sprintf("(%s IS NULL AND %s IS NOT NULL)", qc(term_col), qc(id_col)),
      if (is.null(id_col)) "CAST(NULL AS VARCHAR)" else qc(id_col),
      if (is.null(cat_col)) "CAST(NULL AS VARCHAR)" else sprintf("COALESCE(%s, 'Unassigned')", qc(cat_col)),
      if (is.null(cat_col)) "FALSE" else sprintf("(%s IS NULL)", qc(cat_col)),
      qc(padj_col), dnum(qc(padj_col)), x_text, x_num, cnt_raw, dnum(cnt_raw),
      if (is.null(bg_col)) "CAST(NULL AS DOUBLE)" else if (bg_kn) dnum(kpart(qc(bg_col), 2)) else dnum(qc(bg_col))))
    DBI::dbExecute(con, "CREATE VIEW complete AS SELECT * FROM terms WHERE ok")
  }
  keep_sql <- function() if (is.null(CATEGORY_KEEP)) "TRUE" else
    sprintf("category IN (%s)", paste(ql(as.character(CATEGORY_KEEP)), collapse = ", "))
  pmax_sql <- sprintf("%.17g", PADJ_MAX)
  counts <- function() {
    cnt <- DBI::dbGetQuery(con, sprintf("
      SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(term) AS na_term, COUNT(*) - COUNT(padj_raw) AS na_padj,
             COUNT(*) - COUNT(x_text) AS na_x, COUNT(*) - COUNT(cnt_raw) AS na_count,
             COUNT(*) FILTER (WHERE no_cat) AS na_cat, COUNT(*) FILTER (WHERE no_name) AS by_id,
             COUNT(*) FILTER (WHERE padj_raw IS NOT NULL AND padj IS NULL) AS bad_padj,
             COUNT(*) FILTER (WHERE padj < 0 OR padj > 1) AS out_padj, MAX(padj) AS max_padj,
             COUNT(*) FILTER (WHERE x_text IS NOT NULL AND x IS NULL) AS bad_x,
             COUNT(*) FILTER (WHERE cnt_raw IS NOT NULL AND (n_genes IS NULL OR n_genes < 0
                                                             OR n_genes <> FLOOR(n_genes))) AS bad_count,
             COUNT(*) FILTER (WHERE NOT ok AND padj < %1$s AND %2$s) AS sx,
             COUNT(*) FILTER (WHERE NOT ok AND padj < %1$s AND %2$s AND term IS NULL) AS sx_term,
             COUNT(*) FILTER (WHERE NOT ok AND padj < %1$s AND %2$s AND x_text IS NULL) AS sx_x,
             COUNT(*) FILTER (WHERE NOT ok AND padj < %1$s AND %2$s AND cnt_raw IS NULL) AS sx_count
      FROM terms", pmax_sql, keep_sql()))
    ex <- function(raw_col, cond) DBI::dbGetQuery(con, sprintf(
      "SELECT DISTINCT %s AS v FROM terms WHERE %s ORDER BY 1 LIMIT 3", raw_col, cond))$v
    cnt$ex_padj <- list(ex("padj_raw", "padj_raw IS NOT NULL AND padj IS NULL"))
    cnt$ex_x <- list(ex("x_text", "x_text IS NOT NULL AND x IS NULL"))
    cnt$ex_count <- list(ex("cnt_raw", "cnt_raw IS NOT NULL AND (n_genes IS NULL OR n_genes < 0 OR n_genes <> FLOOR(n_genes))"))
    cats <- DBI::dbGetQuery(con, "SELECT category, COUNT(*) AS n FROM complete GROUP BY 1 ORDER BY 1")
    sel <- DBI::dbGetQuery(con, sprintf(paste(
      "SELECT COUNT(*) AS n_complete, COUNT(*) FILTER (WHERE %2$s) AS n_kept,",
      "COUNT(*) FILTER (WHERE %2$s AND padj < %1$s) AS n_sig, MIN(padj) FILTER (WHERE %2$s) AS min_padj,",
      "MIN(padj) FILTER (WHERE %2$s AND padj > 0) AS min_pos, MIN(x) FILTER (WHERE %2$s) AS min_x,",
      "MAX(x) FILTER (WHERE %2$s) AS max_x FROM complete"), pmax_sql, keep_sql()))
    dups <- DBI::dbGetQuery(con, sprintf(paste(
      "SELECT term, category, COUNT(*) AS n, COUNT(DISTINCT id) AS n_id FROM complete WHERE %s",
      "GROUP BY term, category HAVING COUNT(*) > 1 ORDER BY term, category"), keep_sql()))
    fsign <- DBI::dbGetQuery(con, "SELECT file_no, MIN(x) AS lo, MAX(x) AS hi FROM complete GROUP BY 1 ORDER BY 1")
    list(cnt = cnt, cats = if (is.null(cat_col)) c() else setNames(as.numeric(cats$n), cats$category), sel = sel,
         dups = dups, fsign = fsign)
  }
  top_rows <- function() {
    out <- DBI::dbGetQuery(con, sprintf(paste(
      "SELECT term, no_name, id, category, padj, x, x_text, n_genes, bg FROM complete WHERE %s AND padj < %s",
      "ORDER BY padj, ABS(x) DESC, term, category, id, n_genes LIMIT %d"),
      keep_sql(), pmax_sql, as.integer(TOP_N) + 1L))
    DBI::dbDisconnect(con, shutdown = TRUE)
    out
  }
} else {
  rd <- function(k) {
    r <- tryCatch(utils::read.table(DATA_FILE[k], header = FALSE, skip = 1, sep = sep, quote = "\"",
                                    na.strings = c("NA", ""), colClasses = "character",
                                    col.names = paste0("c", seq_along(have)), check.names = FALSE,
                                    comment.char = "", fill = FALSE, strip.white = FALSE, encoding = "UTF-8"),
                  warning = function(w) fail("D2F-E2003: ", "R could not read ", basename(DATA_FILE[k]), ": ", conditionMessage(w),
                                             ". Save the table as CSV UTF-8 and run again."),
                  error = function(e) fail("D2F-E2003: ", "R could not read ", basename(DATA_FILE[k]), ": ", conditionMessage(e),
                                           ". Save the table as CSV UTF-8 and run again."))
    r$file_no <- rep(k, nrow(r))
    r
  }
  raw <- do.call(rbind, lapply(seq_along(DATA_FILE), rd))
  n_read <- vapply(seq_along(DATA_FILE), function(k) as.numeric(sum(raw$file_no == k)), 0)
  col_stats <- function(col) { v <- raw[[cid(col)]]; data.frame(n_x = sum(!is.na(v)), n_kn = sum(grepl(KN, v))) }
  kpart <- function(v, i) trimws(if (i == 1) sub("/.*$", "", v) else sub("^[^/]*/", "", v))
  build <- function() {
    if (x_form == "pair") {
      a <- raw[[cid(x_pair[1])]]; b <- raw[[cid(x_pair[2])]]
      x_text <- ifelse(is.na(a) | is.na(b), NA_character_, paste0(a, "/", b))
      den <- num(b); den[!is.na(den) & den == 0] <- NA
      x <- num(a) / den
    } else {
      x_text <- raw[[cid(x_col)]]
      if (x_form == "kn") {
        den <- num(kpart(x_text, 2)); den[!is.na(den) & den == 0] <- NA
        x <- num(kpart(x_text, 1)) / den
      } else x <- num(x_text)
    }
    cnt_raw <- if (!is.null(count_k_col)) kpart(raw[[cid(count_k_col)]], 1) else raw[[cid(count_col)]]
    nm <- raw[[cid(term_col)]]; id <- if (is.null(id_col)) rep(NA_character_, nrow(raw)) else raw[[cid(id_col)]]
    cat_v <- if (is.null(cat_col)) rep(NA_character_, nrow(raw)) else raw[[cid(cat_col)]]
    bg_v <- if (is.null(bg_col)) NA_real_ else if (bg_kn) num(kpart(raw[[cid(bg_col)]], 2)) else num(raw[[cid(bg_col)]])
    tt <- data.frame(term = ifelse(is.na(nm), id, nm), no_name = is.na(nm) & !is.na(id), id = id,
                     category = if (is.null(cat_col)) cat_v else ifelse(is.na(cat_v), "Unassigned", cat_v),
                     no_cat = !is.null(cat_col) & is.na(cat_v), padj_raw = raw[[cid(padj_col)]],
                     padj = num(raw[[cid(padj_col)]]), x_text = x_text, x = x, cnt_raw = cnt_raw,
                     n_genes = num(cnt_raw), bg = bg_v, file_no = raw$file_no, stringsAsFactors = FALSE)
    tt$ok <- !is.na(tt$term) & !is.na(tt$padj_raw) & !is.na(tt$x_text) & !is.na(tt$cnt_raw)
    tab_terms <<- tt
    tab_complete <<- tt[tt$ok, ]
  }
  keep_r <- function(d) if (is.null(CATEGORY_KEEP)) rep(TRUE, nrow(d)) else d$category %in% CATEGORY_KEEP
  counts <- function() {
    t <- tab_terms
    bad_c <- !is.na(t$cnt_raw) & (is.na(t$n_genes) | (!is.na(t$n_genes) & (t$n_genes < 0 | t$n_genes != floor(t$n_genes))))
    bad_p <- !is.na(t$padj_raw) & is.na(t$padj); bad_x <- !is.na(t$x_text) & is.na(t$x)
    sx <- !t$ok & !is.na(t$padj) & t$padj < PADJ_MAX & keep_r(t)
    ex <- function(v) head(sort(unique(v), method = "radix"), 3)
    cnt <- data.frame(n_in = nrow(t), na_term = sum(is.na(t$term)), na_padj = sum(is.na(t$padj_raw)),
                      na_x = sum(is.na(t$x_text)), na_count = sum(is.na(t$cnt_raw)), na_cat = sum(t$no_cat),
                      by_id = sum(t$no_name), bad_padj = sum(bad_p),
                      out_padj = sum(!is.na(t$padj) & (t$padj < 0 | t$padj > 1)),
                      max_padj = if (any(!is.na(t$padj))) max(t$padj, na.rm = TRUE) else NA_real_,
                      bad_x = sum(bad_x), bad_count = sum(bad_c), sx = sum(sx), sx_term = sum(sx & is.na(t$term)),
                      sx_x = sum(sx & is.na(t$x_text)), sx_count = sum(sx & is.na(t$cnt_raw)))
    cnt$ex_padj <- list(ex(t$padj_raw[bad_p])); cnt$ex_x <- list(ex(t$x_text[bad_x]))
    cnt$ex_count <- list(ex(t$cnt_raw[bad_c]))
    cc <- tab_complete; k <- keep_r(cc)
    cats <- if (is.null(cat_col)) c() else { tb <- table(cc$category); tb <- tb[order(names(tb), method = "radix")]
                                             setNames(as.numeric(tb), names(tb)) }
    mn <- function(v) if (length(v)) min(v) else NA_real_
    mx <- function(v) if (length(v)) max(v) else NA_real_
    sel <- data.frame(n_complete = nrow(cc), n_kept = sum(k), n_sig = sum(k & cc$padj < PADJ_MAX),
                      min_padj = mn(cc$padj[k]), min_pos = mn(cc$padj[k & cc$padj > 0]), min_x = mn(cc$x[k]),
                      max_x = mx(cc$x[k]))
    ck <- cc[k, ]; key <- paste(ck$category, ck$term, sep = "\r"); dk <- unique(key[duplicated(key)])
    dups <- do.call(rbind, c(list(data.frame(term = character(), category = character(), n = numeric(), n_id = numeric())),
                             lapply(dk, function(g) { s <- ck[key == g, ]
                               data.frame(term = s$term[1], category = s$category[1], n = nrow(s),
                                          n_id = length(unique(s$id[!is.na(s$id)]))) })))
    dups <- dups[order(dups$term, dups$category, method = "radix"), ]
    fs <- sort(unique(cc$file_no))
    fsign <- data.frame(file_no = fs, lo = vapply(fs, function(i) min(cc$x[cc$file_no == i]), 0),
                        hi = vapply(fs, function(i) max(cc$x[cc$file_no == i]), 0))
    list(cnt = cnt, cats = cats, sel = sel, dups = dups, fsign = fsign)
  }
  top_rows <- function() {
    d <- tab_complete[keep_r(tab_complete) & tab_complete$padj < PADJ_MAX,
                      c("term", "no_name", "id", "category", "padj", "x", "x_text", "n_genes", "bg")]
    head(d[order(d$padj, -abs(d$x), d$term, d$category, d$id, d$n_genes, method = "radix"), ], TOP_N + 1)
  }
}
if (anyNA(n_read) || any(n_read != n_file))
  fail("D2F-E3001: ", "Only ", sum(n_read, na.rm = TRUE), " of the ", sum(n_file), " data rows of ", files_txt, " could be read in ",
       MODE, " mode. Save the table as CSV UTF-8 (values with commas in double quotes) and run again.")

## ---- 5c. Find the columns, check the values, pick the terms (both modes) ---
have_txt <- function() paste(ifelse(nzchar(have), have, "(unnamed)"), collapse = ", ")
pick <- function(set, auto, setting) {
  if (!is.null(set)) {
    hit <- have[have == set]
    if (!length(hit)) hit <- have[tolower(have) == tolower(set)]
    if (!length(hit)) fail("D2F-E2001: ", setting, " = \"", set, "\" is not a column of ", files_txt,
                           ". Its columns are: ", have_txt(), ".")
    return(hit[1])
  }
  for (a in auto) { hit <- have[tolower(have) == tolower(a)]; if (length(hit)) return(hit[1]) }
  NULL
}
none_found <- function(what, setting, auto, extra = "")
  fail("D2F-E2001: ", "No ", what, " column found in ", files_txt, " (looked for ", paste(auto, collapse = ", "),
       "). Set ", setting, " at the top of the script to its name.", extra, " The columns are: ",
       have_txt(), ".")
AUTO_TERM <- c("Description", "term_name", "Term", "NAME", "pathway")
AUTO_PADJ <- c("p.adjust", "padj", "adjusted_p_value", "Adjusted P-value", "FDR q-val", "FDR", "Benjamini")
AUTO_COUNT <- c("Count", "intersection_size", "setSize", "size", "Overlap")
AUTO_CAT <- c("Cluster", "query", "source", "ONTOLOGY", "Category")
term_col <- pick(TERM_COL, AUTO_TERM, "TERM_COL")
if (is.null(term_col)) none_found("term-name", "TERM_COL", AUTO_TERM)
id_col <- if (identical(ID_COL, "none")) NULL else pick(ID_COL, c("ID", "term_id"), "ID_COL")
if (identical(id_col, term_col)) id_col <- NULL
padj_col <- pick(PADJ_COL, AUTO_PADJ, "PADJ_COL")
if (is.null(padj_col)) none_found("adjusted-P", "PADJ_COL", AUTO_PADJ,
  " For gprofiler2::gost() results set PADJ_COL <- \"p_value\" (gost reports adjusted P there).")
x_col <- NULL; x_pair <- NULL
if (!is.null(X_COL)) {
  if (any(tolower(have) == tolower(X_COL)) || !grepl("/", X_COL)) x_col <- pick(X_COL, NULL, "X_COL")
  else {
    ab <- trimws(strsplit(X_COL, "/", fixed = TRUE)[[1]])
    if (length(ab) != 2) fail("D2F-E1001: ", "X_COL = \"", X_COL, "\": write one column, or two columns as \"A/B\".")
    x_pair <- c(pick(ab[1], NULL, "X_COL"), pick(ab[2], NULL, "X_COL"))
  }
} else {
  x_col <- pick(NULL, c("GeneRatio", "NES"), "X_COL")
  if (is.null(x_col)) for (pr in list(c("intersection_size", "query_size"), c("Count", "List Total"))) {
    a <- pick(NULL, pr[1], ""); b <- pick(NULL, pr[2], "")
    if (is.null(x_pair) && !is.null(a) && !is.null(b)) x_pair <- c(a, b)
  }
  if (is.null(x_col) && is.null(x_pair)) x_col <- pick(NULL, "Overlap", "X_COL")
  if (is.null(x_col) && is.null(x_pair))
    none_found("x-axis", "X_COL", c("GeneRatio", "NES", "intersection_size/query_size", "Count/List Total", "Overlap"))
}
x_name <- if (is.null(x_pair)) x_col else paste(x_pair, collapse = "/")
count_col <- pick(COUNT_COL, AUTO_COUNT, "COUNT_COL")
cat_col <- if (identical(CATEGORY_COL, "none")) NULL else pick(CATEGORY_COL, AUTO_CAT, "CATEGORY_COL")
bg_col <- pick(NULL, c("BgRatio", "effective_domain_size", "Pop Total"), "")
bg_kn <- !is.null(bg_col) && tolower(bg_col) == "bgratio"
x_form <- "pair"
if (is.null(x_pair)) {
  xs <- col_stats(x_col)
  if (xs$n_x == 0) fail("D2F-E2001: ", "Column '", x_col, "' (x axis) is empty.")
  x_form <- if (xs$n_kn == xs$n_x) "kn" else if (xs$n_kn == 0) "num" else
    fail("D2F-E2001: ", "Column '", x_col, "' mixes gene ratios written k/n (", xs$n_kn, " rows) with other values (",
         xs$n_x - xs$n_kn, " rows). X_COL must be one kind of value.")
}
count_k_col <- NULL                                       # a column whose k of "k/n" gives the gene count
if (!is.null(count_col)) {
  cs <- col_stats(count_col)
  if (cs$n_x > 0 && cs$n_kn == cs$n_x) count_k_col <- count_col
} else if (x_form == "kn") count_k_col <- x_col
if (is.null(count_col) && is.null(count_k_col))
  none_found("gene-count", "COUNT_COL", AUTO_COUNT, " (A gene ratio written k/n would also give the count.)")
count_name <- if (!is.null(count_k_col)) paste0("k of ", count_k_col) else count_col
invisible(build())
cc <- counts(); cnt <- cc$cnt; sel <- cc$sel
showv <- function(v) paste0("\"", unlist(v), "\"", collapse = ", ")
if (cnt$bad_padj > 0)
  fail("D2F-E2002: ", "Column '", padj_col, "' (adjusted P) holds values that are not numbers in ", cnt$bad_padj, " rows, e.g. ",
       showv(cnt$ex_padj), ". PADJ_COL must be the adjusted P value written as a number.")
if (cnt$out_padj > 0)
  fail("D2F-E2001: ", "Column '", padj_col, "' has ", cnt$out_padj, " values outside 0 to 1 (largest ", signif(cnt$max_padj, 3),
       "). PADJ_COL must be an adjusted P value between 0 and 1, not -log10(P), a score or a count.")
if (cnt$bad_x > 0)
  fail("D2F-E2001: ", "Column ", x_name, " (x axis) has ", cnt$bad_x, " values that give no number, e.g. ", showv(cnt$ex_x),
       if (x_form == "pair") " (a zero or text in the denominator?)" else "", ". Set X_COL to the gene ratio or NES.")
if (cnt$bad_count > 0)
  fail("D2F-E3001: ", if (!is.null(count_k_col)) paste0("The k of '", count_k_col, "'") else paste0("Column '", count_col, "'"),
       " (gene count) has ", cnt$bad_count, " values that are not whole numbers of 0 or more, e.g. ",
       showv(cnt$ex_count), ". Set COUNT_COL to the number of genes per term.")
if (sel$n_complete == 0) fail("D2F-E9001: ", "No row of ", files_txt, " has all of term, adjusted P, x and gene count.")
if (!is.null(CATEGORY_KEEP)) {
  if (is.null(cat_col)) fail("D2F-E1001: ", "CATEGORY_KEEP is set but there is no category column: set CATEGORY_COL too.")
  gone <- setdiff(CATEGORY_KEEP, names(cc$cats))
  if (length(gone)) fail("D2F-E2001: ", "CATEGORY_KEEP: ", paste(gone, collapse = ", "), " not found in column '", cat_col,
                         "'. Its categories: ", paste(names(cc$cats), collapse = ", "), ".")
}
x_kind <- if (!is.null(X_KIND)) X_KIND else if (x_form != "num") "ratio" else
  if (tolower(x_col) == "nes") "nes" else "other"
if (x_kind == "ratio" && !is.na(sel$min_x) && sel$min_x < 0)
  fail("D2F-E1001: ", "X_KIND is \"ratio\" but column ", x_name, " has negative values. Set X_KIND <- \"nes\" or \"other\".")
n_ex <- cnt$n_in - sel$n_complete
na_v <- c("term" = cnt$na_term, "adjusted P" = cnt$na_padj, "x" = cnt$na_x, "gene count" = cnt$na_count)
na_txt <- paste(names(na_v), na_v, collapse = ", ")
message(sprintf("[%s mode] rows read: %d; missing values per field: %s; %d rows excluded (some may miss more than one); %d complete%s; %d with adjusted P < %s",
                toupper(MODE), as.integer(cnt$n_in), na_txt, as.integer(n_ex), as.integer(sel$n_complete),
                if (is.null(CATEGORY_KEEP)) "" else sprintf(", %d in %s", as.integer(sel$n_kept),
                                                             paste(CATEGORY_KEEP, collapse = ", ")),
                as.integer(sel$n_sig), format(PADJ_MAX)))
rows_n <- function(n) paste0(n, if (n == 1) " row" else " rows")
if (cnt$by_id > 0) message(rows_n(cnt$by_id), " without a term name: the ", id_col, " is used as the name.")
if (cnt$na_cat > 0) message(rows_n(cnt$na_cat), " without a ", cat_col, ": drawn in a panel 'Unassigned'.")
if (cnt$sx > 0) message("Not drawn although adjusted P < ", format(PADJ_MAX), ": ", cnt$sx, if (cnt$sx == 1) " incomplete row" else " incomplete rows", " (missing term ",
                        cnt$sx_term, ", x ", cnt$sx_x, ", gene count ", cnt$sx_count, "); the legend says so.")
cat_other <- setdiff(have[tolower(have) %in% tolower(AUTO_CAT)], cat_col)
message("Columns used: term '", term_col, "'", if (!is.null(id_col)) paste0(", ID '", id_col, "'") else "",
        ", adjusted P '", padj_col, "', x '", x_name, "' (", x_kind, "), gene count ",
        if (!is.null(count_k_col)) paste0("k of '", count_k_col, "'") else paste0("'", count_col, "'"),
        if (!is.null(cat_col)) paste0(", category '", cat_col, "'") else "",
        if (length(cat_other)) paste0(" (also present: ", paste(cat_other, collapse = ", "),
                                      "; set CATEGORY_COL to use it for the panels instead)") else "")
is_gsea <- (any(tolower(have) == "fdr q-val") && any(tolower(have) == "nes")) ||
  any(grepl("gsea_report_for_.*_(pos|neg)[_.]", basename(DATA_FILE)))
one_sign <- NULL
if (length(DATA_FILE) == 2) {
  fs <- cc$fsign
  if (x_kind != "nes" || nrow(fs) != 2 || !((fs$hi[1] <= 0 && fs$lo[2] >= 0) || (fs$lo[1] >= 0 && fs$hi[2] <= 0)))
    fail("D2F-E1001: ", "DATA_FILE has two files. That is only for the two reports of one GSEA run: one with only positive NES, ",
         "the other with only negative NES (x = NES). To draw one table, give one file.")
} else if (x_kind == "nes" && is_gsea && (sel$min_x >= 0 || sel$max_x <= 0)) {
  one_sign <- if (sel$min_x >= 0) "positive" else "negative"
  if (!GSEA_ONE_REPORT) {
    b0 <- basename(DATA_FILE)
    b1 <- if (grepl("_pos[_.]", b0)) sub("_pos([_.])", "_neg\\1", b0) else
      if (grepl("_neg[_.]", b0)) sub("_neg([_.])", "_pos\\1", b0) else ""
    fail("D2F-E2005: ", b0, " looks like one GSEA report: every NES in it is ", one_sign, ". GSEA writes the gene sets with ",
         if (one_sign == "positive") "negative" else "positive", " NES to a second report",
         if (nzchar(b1) && file.exists(file.path(dirname(DATA_FILE), b1))) paste0(" (", b1, ", in the same folder)") else
           paste0(" (gsea_report_for_<phenotype>_", if (one_sign == "positive") "neg" else "pos", "_<number>.tsv)"),
         ". Give both: DATA_FILE <- c(\"", b0, "\", \"", if (nzchar(b1)) b1 else "<the other report>", "\"). ",
         "To draw only gene sets with ", one_sign, " NES on purpose, set GSEA_ONE_REPORT <- TRUE; the title then says so.")
  }
}
dd <- cc$dups
same <- dd[is.null(id_col) | dd$n_id < dd$n, ]
if (nrow(same))
  fail("D2F-E2001: ", "The term '", substr(same$term[1], 1, 80), "' appears ", same$n[1], " times",
       if (!is.null(cat_col)) paste0(" in ", cat_col, " '", substr(same$category[1], 1, 40), "'") else "",
       if (!is.null(id_col)) paste0(" with the same ", id_col) else "",
       if (nrow(same) > 1) paste0(", and ", nrow(same) - 1, " more terms appear more than once") else "",
       ". The table probably holds more than one analysis (for example clusterProfiler compareCluster clusters, ",
       "several g:Profiler queries or several contrasts); drawn as one, results from different gene lists ",
       "would be mixed. Set CATEGORY_COL to the column that tells the analyses apart (one panel each), or keep ",
       "one analysis with CATEGORY_KEEP; if the rows are copies, remove them.")
id_tag_keys <- paste(dd$category, dd$term)                  # same name, different IDs: the label shows the ID
if (sel$n_sig == 0)
  fail("D2F-E2005: ", "No term has adjusted P below PADJ_MAX = ", format(PADJ_MAX), " (smallest: ", signif(sel$min_padj, 3),
       "), so there is nothing to draw. If a less strict threshold is justified for your analysis, set PADJ_MAX ",
       "and state it in the legend.")
top <- as.data.frame(top_rows())
for (v in c("term", "id", "category", "x_text")) top[[v]] <- as.character(top[[v]])
top$no_name <- as.logical(top$no_name)
for (v in c("padj", "x", "n_genes", "bg")) top[[v]] <- as.numeric(top[[v]])
tie_at_cut <- nrow(top) > TOP_N && top$padj[TOP_N + 1] == top$padj[TOP_N]
top <- top[seq_len(min(nrow(top), TOP_N)), ]
rownames(top) <- NULL
n_draw <- nrow(top)
if (n_draw < TOP_N) message("Only ", n_draw, " terms have adjusted P < ", format(PADJ_MAX), ": all are drawn.")
n_zero <- sum(top$padj == 0)
if (n_zero > 0 && is.null(PADJ_FLOOR))
  fail("D2F-E2005: ", n_zero, " of the terms to draw have adjusted P reported as exactly 0 (your tool writes 0 below its ",
       "resolution, e.g. GSEA with 1,000 permutations). -log10(0) cannot be drawn. Set PADJ_FLOOR to the ",
       "resolution of your test (e.g. PADJ_FLOOR <- 0.001); those terms are then drawn at that value and the ",
       "legend says they are below it.")
if (n_zero > 0 && !is.na(sel$min_pos) && PADJ_FLOOR > sel$min_pos)
  fail("D2F-E1001: ", "PADJ_FLOOR = ", PADJ_FLOOR, " is larger than the smallest non-zero adjusted P in the table (",
       signif(sel$min_pos, 3), "); set it to the resolution of your test, at most ", signif(sel$min_pos, 3), ".")
if (all(top$n_genes == 0)) fail("D2F-E1001: ", "Every term to draw has a gene count of 0: check COUNT_COL.")
top$padj_drawn <- ifelse(top$padj == 0, if (is.null(PADJ_FLOOR)) NA else PADJ_FLOOR, top$padj)
top$neg_log10_padj <- -log10(top$padj_drawn)

## ---- 5d. Order rows and name them (both modes) -----------------------------
ink <- nature_pal[["ink"]]
W <- WIDTH_MM
lab_max <- if (W == 89) 40 else 80                         # widest term name, mm (6 pt)
cats_kept <- names(cc$cats); if (!is.null(CATEGORY_KEEP)) cats_kept <- intersect(cats_kept, CATEGORY_KEEP)
use_cat <- !is.null(cat_col) && length(cats_kept) > 1      # a panel per category, named even if it is the only one drawn
o <- if (ORDER_BY == "x") order(-top$x, top$padj, top$term, method = "radix") else seq_len(n_draw)
cat_lv <- if (use_cat) {                                   # panels: the category with the smallest P first
  best <- tapply(top$padj, top$category, min)
  names(best)[order(best, names(best), method = "radix")]
} else NULL
if (use_cat) o <- o[order(match(top$category[o], cat_lv))]
top <- top[o, ]; rownames(top) <- NULL
ell <- if (has_glyph("\u2026")) "\u2026" else "..."
MSIGDB <- "^(HALLMARK|GOBP|GOCC|GOMF|GO|HP|KEGG_MEDICUS|KEGG|REACTOME|WP|BIOCARTA|PID|NABA)_"
MSIGDB_NAME <- c(HALLMARK = "Hallmark", GOBP = "GO BP", GOCC = "GO CC", GOMF = "GO MF", GO = "GO", HP = "HPO",
                 KEGG_MEDICUS = "KEGG Medicus", KEGG = "KEGG", REACTOME = "Reactome", WP = "WikiPathways",
                 BIOCARTA = "BioCarta", PID = "PID", NABA = "NABA")
DBID <- "^([^ ~]+~|([a-z]{2,4}[0-9]{5}|IPR[0-9]+|R-[A-Z]{3}-[0-9]+|SM[0-9]+|PF[0-9]+):)"   # DAVID-style ID before a name
clean_term <- function(s) {                                # name to draw, MSigDB prefix removed, ID removed
  t <- s; pre <- ""; idc <- ""
  if (!grepl(" ", t) && grepl("_", t)) {
    if (grepl(MSIGDB, t)) { pre <- sub("_$", "", regmatches(t, regexpr(MSIGDB, t))); t <- sub(MSIGDB, "", t) }
    t <- gsub("_+", " ", sub("^[0-9]+_", "", t))
  } else if (grepl(DBID, t) && nzchar(trimws(sub(DBID, "", t)))) {
    idc <- regmatches(t, regexpr(DBID, t)); t <- sub(DBID, "", t)
  }
  t <- gsub("[[:space:]]+", " ", trimws(t))
  if (!nzchar(t)) { t <- s; pre <- ""; idc <- "" }
  if (TERM_CASE == "sentence" && grepl("^[a-z][a-z-]*( |$)", t)) t <- paste0(toupper(substr(t, 1, 1)), substring(t, 2))
  c(t, pre, idc)
}
wd <- function(t) text_width_mm(t, NATURE$small_pt)
fit_line <- function(t) {                                  # cut one line to lab_max with an ellipsis at the end
  if (wd(t) <= lab_max) return(t)
  while (nchar(t) > 1 && wd(paste0(t, ell)) > lab_max) t <- substr(t, 1, nchar(t) - 1)
  paste0(sub("[ ,;:(-]+$", "", t), ell)
}
wrap_term <- function(s) {                                 # at most two lines; longer names lose their middle
  ws <- strsplit(s, " ", fixed = TRUE)[[1]]; lines <- character(); cur <- ""; n1 <- 0
  for (w in ws) {
    t <- if (nzchar(cur)) paste(cur, w) else w
    if (nzchar(cur) && wd(t) > lab_max) { lines <- c(lines, cur); cur <- w } else cur <- t
  }
  lines <- c(lines, cur)
  if (length(lines) <= 2) return(paste(vapply(lines, fit_line, ""), collapse = "\n"))
  rest <- ws[-seq_along(strsplit(lines[1], " ", fixed = TRUE)[[1]])]
  k <- length(rest)                                        # keep as many last words as fit after the ellipsis
  while (k > 1 && wd(paste0(ell, paste(rest[(k - 1):length(rest)], collapse = " "))) <= lab_max) k <- k - 1
  l2 <- paste(rest[k:length(rest)], collapse = " ")
  while (nchar(l2) > 1 && wd(paste0(ell, l2)) > lab_max) l2 <- substring(l2, 2)
  paste0(fit_line(lines[1]), "\n", ell, l2)
}
renamed <- if (is.null(TERM_LABELS)) rep(FALSE, n_draw) else top$term %in% names(TERM_LABELS)
if (!is.null(TERM_LABELS) && any(!names(TERM_LABELS) %in% top$term))
  message("TERM_LABELS entries not among the drawn terms (ignored): ",
          paste(setdiff(names(TERM_LABELS), top$term), collapse = "; "))
cl <- vapply(top$term, clean_term, character(3), USE.NAMES = FALSE)
shown <- ifelse(renamed, unname(TERM_LABELS[top$term]), cl[1, ])
pre <- ifelse(renamed, "", cl[2, ]); id_cut <- !renamed & nzchar(cl[3, ])
underscores <- !renamed & !nzchar(pre) & grepl("_", top$term) & !grepl(" ", top$term)
pres <- unique(pre[nzchar(pre)])
tag <- ifelse(nzchar(pre) & length(pres) > 1, paste0(" (", MSIGDB_NAME[pre], ")"), "")
id_tag <- !is.na(top$id) & paste(top$category, top$term) %in% id_tag_keys
tag[id_tag] <- paste0(" (", top$id[id_tag], ")")
shown <- paste0(shown, tag)
top$label <- vapply(shown, wrap_term, "", USE.NAMES = FALSE)
shortened <- grepl(ell, top$label, fixed = TRUE) & !grepl(ell, shown, fixed = TRUE)
grp <- if (use_cat) top$category else rep("", n_draw)
same_lab <- function(k) { i <- which(k %in% k[duplicated(k)]); i[k[i] == k[i[1]]] }
k1 <- paste(grp, shown, sep = "\r"); k2 <- paste(grp, top$label, sep = "\r")
if (anyDuplicated(k1)) {
  i <- same_lab(k1)
  fail("D2F-E1001: ", "Terms ", paste0("'", top$term[i], "'", collapse = " and "), " would both be drawn as '", shown[i[1]],
       "'. Give them names that tell them apart with TERM_LABELS, e.g. TERM_LABELS <- c(\"", top$term[i[1]], "\" = \"...\").")
}
if (anyDuplicated(k2)) {
  i <- same_lab(k2)
  fail("D2F-E1001: ", "Terms ", paste0("'", shown[i], "'", collapse = " and "), " are shortened to the same label '",
       gsub("\n", " ", top$label[i[1]]), "'. ", if (W == 89) "Set WIDTH_MM <- 183 for wider names, or g" else "G",
       "ive them shorter names with TERM_LABELS, e.g. TERM_LABELS <- c(\"", top$term[i[1]], "\" = \"...\").")
}
chars <- setdiff(unique(strsplit(paste(top$label, collapse = ""), "")[[1]]), "\n")
no_glyph <- chars[!has_glyph(chars)]
if (length(no_glyph))
  fail("D2F-E6001: ", "The font ", FONT, " cannot draw these characters in term names: ", paste(no_glyph, collapse = " "),
       ". Rename those terms with TERM_LABELS.")

## ---- 5e. Draw ---------------------------------------------------------------
pq_kind <- tolower(padj_col)                               # what the colour shows, named as the table names it
pq <- if (pq_kind == "fdr q-val") "FDR q" else if (pq_kind == "fdr") "FDR" else
  if (pq_kind %in% c("qvalue", "q.value", "q-value", "q_value")) "q value" else "adjusted P"
pq_md <- switch(pq, "FDR q" = "FDR *q*", "FDR" = "FDR", "q value" = "*q* value", "adjusted *P*")
top$row_id <- sprintf("r%03d", seq_len(n_draw))
pd <- top
pd$row_id <- factor(pd$row_id, levels = rev(pd$row_id))     # first row at the top
if (use_cat) pd$category <- factor(pd$category, levels = cat_lv)
n_lines <- max(lengths(strsplit(pd$label, "\n", fixed = TRUE)))
row_mm <- if (n_lines > 1) 5.2 else 3.4                    # one row per term
max_size <- min(3.5, row_mm - 0.8) / 0.75                  # largest dot about row_mm - 0.8 mm across
max_count <- max(pd$n_genes)
whole <- function(b) b[b > 0 & b <= max_count & b == round(b)]
size_br <- if (max_count <= 4) seq_len(max_count) else whole(pretty(c(0, max_count), n = 3))
if (length(size_br) < 2 && max_count > 4) size_br <- whole(pretty(c(0, max_count), n = 4))
if (!length(size_br) || length(unique(pd$n_genes)) == 1) size_br <- max_count   # one key entry when all are equal
c_rng <- range(pd$neg_log10_padj); if (diff(c_rng) == 0) c_rng <- range(c(0, c_rng))
ac <- NULL
for (mo in c(0.1, 0.15, 0.2, 0.3, 0.5)) {                   # colour key: at most five ticks, labelled at both ends
  a <- nice_axis(c_rng, n = 4, max_over = mo)
  if (length(a$breaks) <= 5 && min(a$breaks) <= c_rng[1] && max(a$breaks) >= c_rng[2]) { ac <- a; break }
}
if (is.null(ac)) {                                          # else ticks that cover the range (pretty() does), at most five
  b <- NULL
  for (k in c(3, 2, 1)) { b <- pretty(c_rng, n = k); if (length(b) <= 5) break }
  s <- diff(b[1:2])
  while (length(b) > 5) { s <- 2 * s; b <- seq(floor(c_rng[1] / s) * s, ceiling(c_rng[2] / s) * s, by = s) }
  ac <- list(breaks = b, limits = range(b))
}
zero_line <- x_kind == "nes" && min(pd$x) < 0 && max(pd$x) > 0
x_overlap <- x_form == "kn" && tolower(x_col) == "overlap"
KNOWN_X <- c("foldenrichment" = "Fold enrichment", "fold enrichment" = "Fold enrichment", "richfactor" = "Rich factor",
             "odds ratio" = "Odds ratio", "oddsratio" = "Odds ratio", "combined score" = "Combined score",
             "es" = "Enrichment score (ES)", "enrichmentscore" = "Enrichment score (ES)")
x_title <- if (!is.null(X_TITLE)) X_TITLE else switch(x_kind,
  ratio = if (x_overlap) "Overlap (genes from list / gene-set size)" else "Gene ratio",
  nes = "Normalised enrichment score (NES)",
  other = if (!is.na(KNOWN_X[tolower(x_name)])) unname(KNOWN_X[tolower(x_name)]) else x_name)
if (x_kind == "other" && is.null(X_TITLE) && is.na(KNOWN_X[tolower(x_name)]))
  message("X_TITLE is not set: the x axis is titled '", x_name, "' as in the table. Set X_TITLE to a ",
          "sentence-case title (with units in brackets if it has any).")
count_kind <- if (!is.null(count_k_col) || tolower(count_col) %in% c("count", "intersection_size")) "overlap" else
  if (tolower(count_col) %in% c("setsize", "size")) "setsize" else "other"
count_title <- if (!is.null(COUNT_TITLE)) COUNT_TITLE else switch(count_kind, overlap = "Genes from list",
  setsize = "Gene-set size", other = count_col)
col_title <- paste0("\u2212log", md_sub(10), " ", pq_md)
make_fig <- function(ax) {
  p <- ggplot(pd, aes(x = x, y = row_id))
  if (zero_line) p <- p + geom_vline(xintercept = 0, linewidth = pt_line(0.25), colour = nature_pal[["grey_mid"]])
  p <- p +
    geom_point(aes(size = n_genes, fill = neg_log10_padj), shape = 21, colour = ink, stroke = pt_stroke(0.25)) +
    scale_size_area(max_size = max_size, limits = c(0, max_count), breaks = size_br, name = count_title,
                    labels = function(b) formatC(b, format = "d", big.mark = ""),
                    guide = guide_legend(order = 1, nrow = 1,
                                         override.aes = list(fill = nature_pal[["grey_light"]]))) +
    scale_fill_viridis_c(direction = -1, end = 0.85, limits = ac$limits, breaks = ac$breaks, name = col_title,
                         guide = guide_colourbar(order = 2, theme = theme(
                           legend.key.width = unit(18, "mm"), legend.key.height = unit(2, "mm"),
                           legend.ticks = element_blank()))) +
    scale_x_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0), labels = x_lab) +
    scale_y_discrete(labels = setNames(pd$label, as.character(pd$row_id)), expand = expansion(add = 0.6)) +
    labs(x = x_title, y = NULL) +
    theme_nature() +
    theme(axis.text.y = element_text(size = NATURE$small_pt, colour = ink, lineheight = 1, hjust = 1),
          legend.position = "bottom", legend.box = "horizontal", legend.location = "plot",
          legend.justification = "right",                 # keys end at the right margin, never beyond it
          legend.title = ggtext::element_markdown(size = NATURE$small_pt, colour = ink),
          legend.title.position = "top", legend.key.spacing.x = unit(1, "mm"),
          legend.spacing.x = unit(4, "mm"), legend.box.spacing = unit(1.5, "mm"),
          legend.margin = margin(0, 2, 0, 2, "mm"),
          strip.text = element_text(size = NATURE$small_pt, face = "plain", colour = ink, hjust = 0,
                                    margin = margin(0.8, 0, 0.6, 0.5, "mm")),
          strip.clip = "off", panel.spacing.y = unit(1, "mm"),
          plot.margin = margin(1, 3, 1, 1, "mm"))
  if (use_cat) p <- p + facet_wrap(~category, ncol = 1, scales = "free_y", space = "free_y")
  p
}
rows_per <- if (use_cat) as.numeric(table(pd$category)) else n_draw
target_ph <- sum(rows_per + 0.2) * row_mm                    # panel height: row_mm per term
# x axis: ends at labelled ticks (minus signs as \u2212); fewer ticks when their labels would crowd
x_lab <- scales::label_number(style_negative = "minus", big.mark = "")
choose_ax <- function(lo, hi, n) {
  for (mo in c(0.1, 0.2, 0.3, 0.5)) {
    a <- nice_axis(c(lo, hi, if (zero_line) 0), n = n, max_over = mo)
    if (min(a$breaks) <= lo && max(a$breaks) >= hi) return(list(breaks = a$breaks, limits = range(a$breaks)))
  }
  b <- pretty(c(lo, hi, if (zero_line) 0), n = n)           # pretty() always covers the range
  list(breaks = b, limits = range(b))
}
same_x <- diff(range(pd$x)) == 0                           # every term at one x: the axis runs from 0 to it
x_rng <- range(c(pd$x, if (same_x) 0)); if (diff(x_rng) == 0) x_rng <- x_rng + c(-1, 1)
if (same_x && n_draw > 1)
  message("Every drawn term has the same x (", format(pd$x[1]), "): the x axis runs from 0 to that value.")
n_x <- if (W == 89) 4 else 6
ax <- choose_ax(x_rng[1], x_rng[2], n_x)
H0 <- target_ph + 30
fixed_mm <- H0 - sum(panel_size_mm(make_fig(ax), W, H0)$height_mm)
H <- ceiling(fixed_mm + target_ph)
if (H > NATURE$max_height_mm) {
  k_fit <- floor((NATURE$max_height_mm - fixed_mm) / row_mm - 0.2 * length(rows_per))
  fail("D2F-E1001: ", n_draw, " terms need a figure ", H, " mm tall, more than Nature's ", NATURE$max_height_mm, " mm. Set TOP_N to at most ",
       k_fit, if (W == 89) " or WIDTH_MM <- 183 (wider names need fewer lines)" else "", ".")
}
# x axis wide enough that every dot, drawn at its true x, stays 0.5 mm clear of the axis lines
r_mm <- 0.375 * max_size * sqrt(pd$n_genes / max_count) + 0.15
for (it in 1:8) {
  pw <- panel_size_mm(make_fig(ax), W, H)$width_mm[1]
  ux <- diff(ax$limits) / pw
  lo <- min(c(pd$x - (r_mm + 0.5) * ux, x_rng[1])); hi <- max(c(pd$x + (r_mm + 0.5) * ux, x_rng[2]))
  crowded <- n_x > 2 && max(text_width_mm(x_lab(ax$breaks), NATURE$small_pt)) + 2 > pw / (length(ax$breaks) - 1)
  if (lo >= ax$limits[1] && hi <= ax$limits[2] && !crowded) break
  if (crowded) n_x <- n_x - 1
  ax <- choose_ax(lo, hi, n_x)
}
if (lo < ax$limits[1] || hi > ax$limits[2]) ax$limits <- c(min(ax$limits[1], lo), max(ax$limits[2], hi))
fig <- make_fig(ax)

## ---- 5f. Check, save, source data, legend ---------------------------------
name <- paste0("fig_enrichment_", MODE)
nature_check(fig, W, H)
message(sprintf(paste0("Dot area shows the gene count: the largest dot is %.1f mm across (the Light marks row above ",
                       "measures only points of one fixed size)."), 2 * max(r_mm)))
save_nature(fig, name, W, H)
x_out <- switch(x_kind, ratio = "gene_ratio", nes = "nes", other = "x_value")
src <- data.frame(row_top_to_bottom = seq_len(n_draw), category = top$category,
                  term = ifelse(top$no_name, NA_character_, top$term), id = top$id,
                  label_drawn = gsub("\n", " ", top$label, fixed = TRUE), adjusted_p = top$padj,
                  adjusted_p_drawn = top$padj_drawn, neg_log10_adjusted_p = top$neg_log10_padj,
                  x = top$x, x_as_given = top$x_text, gene_count = top$n_genes, stringsAsFactors = FALSE)
names(src)[names(src) == "x"] <- x_out; names(src)[names(src) == "x_as_given"] <- paste0(x_out, "_as_given")
if (is.null(cat_col)) src$category <- NULL
if (is.null(id_col)) src$id <- NULL
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
low1 <- function(s) if (grepl("^[A-Z][a-z]*([ (-]|$)", s)) paste0(tolower(substr(s, 1, 1)), substring(s, 2)) else s
cap1 <- function(s) paste0(toupper(substr(s, 1, 1)), substring(s, 2))
big <- function(v) formatC(v, format = "d", big.mark = ",")
per_panel <- function(v) {                                 # one value, or one per panel when they differ
  v <- round(v); g <- if (use_cat) as.character(top$category) else rep("", n_draw)
  ok <- !is.na(v); if (!any(ok)) return("")
  if (length(unique(v[ok])) == 1) return(big(v[ok][1]))
  if (!use_cat) return(paste0(big(min(v[ok])), "\u2013", big(max(v[ok]))))
  pv <- tapply(v[ok], g[ok], function(z) if (length(unique(z)) == 1) big(z[1]) else paste0(big(min(z)), "\u2013", big(max(z))))
  pv <- pv[intersect(cat_lv, names(pv))]
  paste(paste0(pv, " in ", names(pv)), collapse = ", ")
}
cnt_rng <- if (min(top$n_genes) == max(top$n_genes)) format(max(top$n_genes)) else
  paste0(min(top$n_genes), "\u2013", max(top$n_genes))
p_lo <- if (n_zero) paste0("< ", format(PADJ_FLOOR)) else fmt_p(min(top$padj_drawn))   # floored: below the resolution
p_rng <- if (n_zero == n_draw || n_draw == 1) p_lo else paste0(p_lo, " to ", fmt_p(max(top$padj_drawn)))
n_list <- per_panel(if (x_kind == "ratio" && !x_overlap && x_form != "num") num(sub("^[^/]*/", "", top$x_text)) else
  rep(NA_real_, n_draw))                                   # list size n: the denominator of k/n
x_desc <- switch(x_kind,
  ratio = if (x_overlap) paste0("overlap (", x_col, ": genes of the list in the term divided by the genes in its gene set)")
          else if (x_form == "pair") paste0("gene ratio (", x_pair[1], " divided by ", x_pair[2],
                                            if (nzchar(n_list)) paste0(", n = ", n_list) else "", ")")
          else if (x_form == "kn" && tolower(x_col) == "generatio")
            paste0("gene ratio (", x_col, ": genes of the list in the term divided by genes of the list with any ",
                   "annotation, n = ", n_list, ")")
          else paste0("gene ratio (", x_col, if (x_form == "kn") ", k/n" else "", " as given in the table)"),
  nes = paste0("normalised enrichment score (", x_col, "; positive, gene set enriched at the top of the list of genes ",
               "ranked by ", if (!is.null(RANKING)) RANKING else "[state the ranking metric and contrast here]",
               "; negative, at the bottom)"),
  other = paste0(low1(x_title), " (", x_name, ", as given in the table)"))
if (zero_line) x_desc <- paste0(x_desc, ", with a grey line at 0")
if (same_x && n_draw > 1) x_desc <- paste0(x_desc, "; every term drawn has the value ", format(pd$x[1]))
cnt_desc <- switch(count_kind,
  overlap = paste0("genes of the list in the term (", count_name, ")"),
  setsize = paste0("genes in the gene set (", count_name, ", as reported)"),
  other = paste0(low1(count_title), " (", count_name, ")"))
adj_desc <- paste0(padj_col, "; ", if (!is.null(PADJ_METHOD)) PADJ_METHOD else "[name the adjustment method here]")
bg_n <- per_panel(top$bg)
bg_txt <- if (x_kind == "ratio" || nzchar(bg_n))
  paste0("Background: ", if (!is.null(BACKGROUND)) BACKGROUND else "[describe the background (universe) genes here]",
         if (nzchar(bg_n)) paste0("; ", bg_n, " annotated genes (", bg_col, ")") else "", ". ") else ""
cat_in <- if (!is.null(CATEGORY_KEEP)) paste0(" in ", paste(CATEGORY_KEEP, collapse = ", ")) else
  if (!is.null(cat_col) && !use_cat) paste0(" in ", cats_kept) else ""
sign_txt <- if (!is.null(one_sign) && length(DATA_FILE) == 1) paste0(", ", one_sign, " NES only (one GSEA report)") else ""
title_txt <- paste0("Gene-set enrichment: ",
                    if (n_draw < TOP_N) paste0(if (cnt$sx > 0) "the " else "all ", n_draw, if (cnt$sx > 0) " complete" else "",
                                               " terms with ", pq, " < ", format(PADJ_MAX))
                    else paste0("the ", n_draw, " terms with the smallest ", pq),
                    cat_in, sign_txt, if (!is.null(GENE_SETS)) paste0(" (", GENE_SETS, ")") else "")
CODES <- c("BP" = "GO biological process", "CC" = "GO cellular component", "MF" = "GO molecular function",
           "GO:BP" = "GO biological process", "GO:CC" = "GO cellular component", "GO:MF" = "GO molecular function",
           "REAC" = "Reactome", "WP" = "WikiPathways", "TF" = "TRANSFAC", "MIRNA" = "miRTarBase",
           "HPA" = "Human Protein Atlas", "HP" = "Human Phenotype Ontology", "KEGG_PATHWAY" = "KEGG pathways",
           "REACTOME_PATHWAY" = "Reactome pathways", "INTERPRO" = "InterPro", "SMART" = "SMART domains",
           "PIR_SUPERFAMILY" = "PIR superfamilies", "UP_SEQ_FEATURE" = "UniProt sequence features")
code_desc <- function(v) {
  d <- unname(CODES[v])
  go <- grepl("^GOTERM_(BP|CC|MF)_", v)
  d[go] <- paste0(CODES[sub("^GOTERM_(BP|CC|MF)_.*$", "\\1", v[go])], ", ", tolower(sub("^GOTERM_(BP|CC|MF)_", "", v[go])))
  kw <- grepl("^UP_KW_", v)
  d[kw] <- paste0("UniProt keywords, ", tolower(gsub("_", " ", sub("^UP_KW_", "", v[kw]))))
  d[v == "Unassigned"] <- paste0("no ", cat_col, " in the table")
  d
}
panel_txt <- if (use_cat) {
  cd <- code_desc(cat_lv); cd_txt <- paste(paste0(cat_lv, ", ", cd)[!is.na(cd)], collapse = "; ")
  miss <- setdiff(cats_kept, cat_lv)
  paste0(", in panels by ", cat_col, " (", if (nzchar(cd_txt)) paste0(cd_txt, "; ") else "",
         "the panel with the smallest ", pq, " first",
         if (length(miss)) paste0("; ", if (length(miss) <= 3) paste(miss, collapse = ", ") else paste(length(miss), "categories"),
                                  " had no term among those drawn") else "", ")")
} else ""
x_short <- switch(x_kind, ratio = if (x_overlap) "overlap" else "gene ratio", nes = "NES", other = low1(x_title))
tbl_txt <- paste0("Of ", cnt$n_in, " rows in the table, ", sel$n_complete, " are complete",
                  if (!is.null(CATEGORY_KEEP)) paste0(" (", sel$n_kept, cat_in, ")") else "",
                  " and ", sel$n_sig, " have ", pq, " < ", format(PADJ_MAX),
                  if (n_draw < sel$n_sig) paste0("; the ", n_draw, " with the smallest ", pq, " are drawn",
                                                 if (tie_at_cut) paste0(" (ties at the cut broken by the larger absolute ",
                                                                        x_short, ", then by name)") else "") else "",
                  ". ")
na_nz <- na_v[na_v > 0]
excl_txt <- if (n_ex > 0)
  paste0("Missing values: ", paste0(names(na_nz), " in ", na_nz, ifelse(na_nz == 1, " row", " rows"), collapse = ", "),
         if (cnt$sx > 0)
    paste0("; ", cnt$sx, if (cnt$sx == 1) " incomplete row has " else " incomplete rows have ", pq, " < ", format(PADJ_MAX),
           " and ", if (cnt$sx == 1) "is" else "are", " not drawn") else "", ". ") else ""
fl <- gsub("\n", " ", top$label[top$padj == 0], fixed = TRUE)
floor_txt <- if (n_zero) paste0(cap1(pq), " reported as 0 for ", n_zero, if (n_zero == 1) " term" else " terms", " (",
                                if (n_zero <= 3) paste(fl, collapse = "; ") else paste0(paste(fl[1:3], collapse = "; "), "; and ",
                                                                                         n_zero - 3, " more"),
                                ") is drawn at ", format(PADJ_FLOOR), " and means ", pq, " < ", format(PADJ_FLOOR), ". ") else ""
notes <- c(if (length(pres) == 1) paste0("the MSigDB prefix ", pres, "_ and underscores are removed from names"),
           if (length(pres) > 1) "MSigDB prefixes are removed from names and shown in brackets, and underscores removed",
           if (!length(pres) && any(underscores)) "underscores in names are shown as spaces",
           if (any(id_cut)) paste0("IDs before names (e.g. ", cl[3, which(id_cut)[1]], ") are removed"),
           if (any(shortened)) paste0(sum(shortened), if (sum(shortened) == 1) " name longer than two lines is" else
             " names longer than two lines are", " shortened in the middle (", ell, ")"),
           if (any(id_tag)) "terms with the same name are followed by their ID",
           if (any(top$no_name)) paste0(sum(top$no_name), if (sum(top$no_name) == 1) " term without a name in the table is" else
             " terms without a name in the table are", " labelled with its ", id_col))
if (length(pres) || any(id_cut) || any(shortened)) notes <- c(notes, "full names are in the source data")
legend_txt <- paste0("Fig. | ", title_txt, ". ",
  "Each row is one term", panel_txt, "; rows are ordered by ",
  if (ORDER_BY == "x") paste0(low1(x_title), ", largest at the top") else paste0(pq, ", smallest at the top"), ". ",
  "x, ", x_desc, "; dot area, ", cnt_desc, ", ", cnt_rng, "; colour, \u2212log10 ", pq, " (", adj_desc, "), ", p_rng, ". ",
  bg_txt, tbl_txt, excl_txt, floor_txt,
  if (length(notes)) paste0(cap1(paste(notes, collapse = "; ")), ". ") else "",
  "Statistics as reported by ",
  if (!is.null(ENRICH_TOOL)) ENRICH_TOOL else "[name the tool, test, gene-set database and version here]",
  "; this figure filters and ranks them and computes no enrichment. Data: ", files_txt, ".")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend (", length(strsplit(legend_txt, "\\s+")[[1]]), " words): ", legend_txt)
if (interactive()) print(fig)
