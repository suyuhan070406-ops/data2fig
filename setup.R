## ===========================================================================
##  data2fig setup: run once (open in RStudio and press Source).
##  Installs the packages the data2fig scripts use, then checks that Arial and
##  a PDF device that embeds fonts are available. Every script also installs
##  what it is missing, so this only saves waiting on the first run.
## ===========================================================================
ALL_EXAMPLES <- TRUE   # FALSE = only the packages every script needs

core <- c("ggplot2", "patchwork", "ggtext", "scales", "systemfonts", "ragg", "svglite",
          "pdftools", "farver", "rlang", "isoband", "DBI", "duckdb", "beeswarm",
          "png", "tiff", "jpeg")   # png, tiff and jpeg: the blot and microscopy templates
examples <- c("survival", "MASS", "nlme", "modeldata", "pls", "qqman", "ape", "did",
              "sda", "rtpcr", "SeuratObject", "metR", "sf", "rnaturalearth", "rnaturalearthdata",
              "mgcv", "class", "ripserr", "igraph", "igraphdata", "deldir", "spatstat.data",   # topology, network and spatial templates
              "readxl", "ISwR")   # Excel input; the Bland-Altman demo data (mgcv and class: time-series band, benchmark)
want <- if (ALL_EXAMPLES) c(core, examples) else core
missing <- want[!vapply(want, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  message("Installing ", length(missing), " package(s): ", paste(missing, collapse = ", "))
  repos <- getOption("repos")                        # a repository set up already (e.g. binary packages on Linux), else CRAN
  if (is.null(repos) || !nzchar(repos[1]) || repos[1] == "@CRAN@") repos <- "https://cloud.r-project.org"
  install.packages(missing, repos = repos)
}
still <- want[!vapply(want, requireNamespace, logical(1), quietly = TRUE)]
message(if (length(still)) paste("Could not install:", paste(still, collapse = ", "))
        else sprintf("All %d packages are installed.", length(want)))

## Arial (or Helvetica; any other font makes the scripts stop before drawing)
f <- systemfonts::match_fonts("Arial")
has_arial <- nzchar(f$path) && grepl("arial", basename(f$path), ignore.case = TRUE)
message(if (has_arial) "Arial: found." else
  "Arial: NOT found. Install Arial (or Helvetica): without it every script stops before drawing and says how to install it.")

## a PDF device that embeds the font
tmp <- tempfile(fileext = ".pdf")
ok <- tryCatch({ grDevices::cairo_pdf(tmp, 1, 1); grid::grid.text("x", gp = grid::gpar(fontfamily = "Arial"))
                 grDevices::dev.off(); TRUE }, error = function(e) FALSE, warning = function(w) FALSE)
message(if (ok) "PDF: cairo_pdf works." else if (Sys.info()[["sysname"]] == "Darwin")
  "PDF: ready (cairo_pdf is not usable here, so the scripts use the macOS PDF device)."
  else "PDF: cairo_pdf failed. Install Cairo support (on Windows it is built in) or use the SVG.")
message("Setup finished. Open any script in examples/ and press Source.")
