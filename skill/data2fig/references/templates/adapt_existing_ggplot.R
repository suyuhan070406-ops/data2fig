## =========================================================================
##  Make an EXISTING ggplot2 figure Nature-standard.
##  1. Paste your own plotting code into the block below. It may read your data and load
##     other packages; its last line must be the plot (a ggplot, or patchwork panels).
##  2. Set the size and the file name, then paste the WHOLE script into RStudio and press Source.
##  The script moves the title into the legend text (Nature figures carry no titles),
##  applies Nature's theme (Arial 5-7 pt, plain axes, no grid), thins heavy lines, shrinks
##  oversized points and labels, optionally swaps discrete colours for a colour-blind-safe
##  palette, then runs every check and saves nothing if a rule still fails.
##  Figures from Python (matplotlib): translate the code to ggplot2 first (see the
##  skill's references/matplotlib_to_ggplot.md); figures that exist only as images must be
##  redrawn from the data.
##  Demo: a default-looking ggplot (grey theme, 14 pt text, a title, large points).
## =========================================================================
WIDTH_MM       <- 89     # 89 (one column) or 183 (two columns)
HEIGHT_MM      <- 70     # up to 170
FIGURE_NAME    <- "fig_adapted"
NATURE_COLOURS <- TRUE   # TRUE: discrete colours and fills use the colour-blind-safe palette (up to 7 groups)
if (!requireNamespace("ggplot2", quietly = TRUE)) install.packages("ggplot2", repos = (function(r) if (is.null(r) || !nzchar(r[1]) || r[1] == "@CRAN@") "https://cloud.r-project.org" else r)(getOption("repos")))
library(ggplot2)
my_plot <- local({
  ## ---- paste your code here -------------------------------------------------------------------
  ggplot(mtcars, aes(wt, mpg, colour = factor(cyl))) +
    geom_point(size = 3) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 1.5) +
    labs(title = "Fuel economy falls with weight", x = "Weight (1000 lb)", y = "Fuel economy (miles per gallon)",
         colour = "Cylinders") +
    theme_grey(base_size = 14)
  ## ---- end of your code -----------------------------------------------------------------------
})

## =========================================================================
##  5. Adapt the pasted plot, check it, save it.
## =========================================================================
if (!inherits(my_plot, "ggplot")) stop("D2F-E1001: ", "The pasted code must end with a ggplot (or patchwork) object; it gave a ", class(my_plot)[1],
                                       ". Base-R plots (plot(), barplot()) must be rewritten with ggplot2; nothing was saved.")
if (!is.numeric(WIDTH_MM) || !is.numeric(HEIGHT_MM)) stop("D2F-E1001: ", "WIDTH_MM and HEIGHT_MM must be numbers; nothing was saved.")
changes <- character()
moved <- unlist(my_plot$labels[intersect(c("title", "subtitle", "caption"), names(my_plot$labels))])
moved <- moved[nzchar(moved)]
if (length(moved)) { my_plot <- my_plot + labs(title = NULL, subtitle = NULL, caption = NULL)
  changes <- c(changes, paste0("moved the title/caption into the legend (\"", paste(moved, collapse = "\"; \""), "\")")) }
line_geoms <- c("GeomLine", "GeomPath", "GeomStep", "GeomSmooth", "GeomSegment", "GeomCurve", "GeomErrorbar", "GeomErrorbarh",
                "GeomLinerange", "GeomPointrange", "GeomCrossbar", "GeomHline", "GeomVline", "GeomAbline", "GeomDensity", "GeomContour")
fix_layers <- function(p) {
  for (i in seq_along(p$layers)) { L <- p$layers[[i]]; g <- class(L$geom)[1]; ap <- L$aes_params
    if (g %in% line_geoms) { lw <- ap$linewidth
      if (is.null(lw) || lw > pt_line(1)) { L$aes_params$linewidth <- if (is.null(lw)) pt_line(0.5) else pt_line(0.75); changes <<- c(changes, paste0(tolower(sub("Geom", "", g)), " lines set to ", if (is.null(lw)) "0.5" else "0.75", " pt")) } }
    if (g %in% c("GeomPoint", "GeomPointrange") && (is.null(ap$size) || ap$size > 2)) { L$aes_params$size <- 1.2; changes <<- c(changes, "points set to 1.2 mm") }
    if (g %in% c("GeomText", "GeomLabel", "GeomRichText", "GeomTextRepel", "GeomLabelRepel")) {
      L$aes_params$size <- NATURE$small_pt / .pt                       # size in mm ...
      if (!is.null(L$geom_params$size.unit)) L$geom_params$size.unit <- "mm"   # ... so a size.unit = "pt" must go
      changes <<- c(changes, "text labels set to 6 pt") }
    p$layers[[i]] <- L }
  p
}
discrete_n <- function(p, aesn) { b <- tryCatch(ggplot_build(p), error = function(e) NULL); if (is.null(b)) return(0)
  sc <- b$plot$scales$get_scales(aesn); if (is.null(sc) || !sc$is_discrete()) return(0); length(sc$get_limits()) }
# one plot: line, point and label sizes, then the palette; a patchwork: every panel in turn
# (its own panels are in $patches$plots, nested patchworks included; the last panel is the object itself)
adapt_one <- function(p) {
  p <- fix_layers(p)
  if (NATURE_COLOURS) for (a in c("colour", "fill")) {
    k <- discrete_n(if (inherits(p, "patchwork")) { q <- p; class(q) <- setdiff(class(q), "patchwork"); q } else p, a)
    if (k > 0 && k <= 7) { p <- suppressMessages(p + (if (a == "colour") scale_colour_nature() else scale_fill_nature())); changes <<- c(changes, paste0(a, ": colour-blind-safe palette (", k, " groups)")) }
    else if (k > 7) changes <<- c(changes, paste0(a, ": ", k, " groups is more than the palette has; kept as they were")) }
  p
}
adapt_any <- function(p) {
  if (inherits(p, "patchwork"))
    for (i in seq_along(p$patches$plots)) p$patches$plots[[i]] <- adapt_any(p$patches$plots[[i]])
  adapt_one(p)
}
my_plot <- adapt_any(my_plot)
if (inherits(my_plot, "patchwork")) {
  my_plot <- my_plot & theme_nature()
  changes <- c(changes, "Nature theme on every panel (Arial 5-7 pt, plain axes, no grid)")
} else {
  my_plot <- my_plot + theme_nature()
  changes <- c(changes, "Nature theme (Arial 5-7 pt, plain axes, no grid)")
}
changes <- unique(changes)
message("Changes: ", paste(changes, collapse = "; "))

## ---- check, save, legend ------------------------------------------------------------------------
panels_of <- function(p) {                 # a patchwork's panels as a list, in order, for nature_check()
  if (!inherits(p, "patchwork")) return(list(p))
  self <- p; class(self) <- setdiff(class(self), "patchwork")
  c(unlist(lapply(p$patches$plots, panels_of), recursive = FALSE), list(self))
}
nature_check(if (inherits(my_plot, "patchwork")) panels_of(my_plot) else my_plot, WIDTH_MM, HEIGHT_MM)
save_nature(my_plot, FIGURE_NAME, WIDTH_MM, HEIGHT_MM)
legend_txt <- paste0("Fig. | ", if (length(moved)) paste0(moved[1], ". ") else "Write the legend here. ",
  "Adapted from the author's own ggplot2 code: ", paste(changes, collapse = "; "), ". ",
  "Describe what each element shows, the statistics and n, in the legend rather than in the figure.")
write_text(legend_txt, file.path("nature_figures", paste0(FIGURE_NAME, "_legend.txt")))
message("Figure legend (draft): ", legend_txt)
if (interactive()) print(my_plot)
