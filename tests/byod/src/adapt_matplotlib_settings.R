## ---- test settings: the worked matplotlib example of the skill, translated to ggplot2 (synthetic values) ----
my_plot <- local({
  df <- data.frame(strain = c("WT", "dA", "dB", "dAB"), mean_od = c(1.42, 1.10, 0.95, 0.61), sd_od = c(0.08, 0.10, 0.07, 0.09))
  df$strain <- factor(df$strain, levels = df$strain)
  ggplot(df, aes(strain, mean_od)) +
    geom_col(fill = "grey80", width = 0.6) +
    geom_errorbar(aes(ymin = mean_od - sd_od, ymax = mean_od + sd_od), width = 0) +
    labs(x = "Strain", y = "Optical density at 600 nm", title = "Growth after 24 h (synthetic test values)")
})
