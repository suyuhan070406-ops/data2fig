## ---- test settings: two panels already joined with patchwork, big points, thick lines, red and green ----
WIDTH_MM <- 183; HEIGHT_MM <- 60; FIGURE_NAME <- "fig_adapted_patchwork"
my_plot <- local({
  p1 <- ggplot(ToothGrowth, aes(factor(dose), len, colour = supp)) + geom_point(size = 4) +
    scale_colour_manual(values = c(OJ = "red", VC = "green")) +
    labs(x = "Vitamin C dose (mg per day)", y = "Odontoblast length (a.u.)", colour = "Supplement")
  p2 <- ggplot(airquality, aes(Day, Temp, colour = factor(Month))) + geom_line(linewidth = 2) +
    labs(x = "Day of month", y = "Temperature (\u00b0F)", colour = "Month")
  patchwork::wrap_plots(p1, p2)
})
