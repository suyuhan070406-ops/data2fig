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
