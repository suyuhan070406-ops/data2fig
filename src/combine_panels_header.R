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
