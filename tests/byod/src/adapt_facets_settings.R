## ---- test settings: a faceted plot with default sizes, two columns wide ----
WIDTH_MM <- 183; HEIGHT_MM <- 60; FIGURE_NAME <- "fig_adapted_facets"
my_plot <- local({
  ggplot(ToothGrowth, aes(factor(dose), len, colour = supp)) + geom_boxplot(outlier.shape = NA) + geom_point(position = position_jitterdodge(seed = 1)) +
    facet_wrap(~ supp) + labs(x = "Vitamin C dose (mg per day)", y = "Odontoblast length (a.u.)", colour = "Supplement", subtitle = "Guinea pigs") + theme_bw()
})
