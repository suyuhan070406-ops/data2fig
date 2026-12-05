
## Must PASS: correct figures that an early version of the text-over-marks audit blocked
## (red team round 3, 9 November). a, survival curves with "+" censor marks (points drawn
## as font glyphs); b, cluster names in white on a density map drawn as a raster; c, bars
## without x ticks and stars set just above a comparison bracket.
library(patchwork)
km <- data.frame(t = c(0, 2, 4, 6, 9, 12, 15, 0, 3, 5, 8, 11, 14),
                 s = c(1, 0.9, 0.78, 0.66, 0.5, 0.41, 0.33, 1, 0.82, 0.62, 0.45, 0.3, 0.22),
                 grp = rep(c("Female", "Male"), c(7, 6)))
cens <- data.frame(t = c(5, 10.5, 13.5, 4, 9.5), s = c(0.78, 0.5, 0.41, 0.82, 0.45),
                   grp = c("Female", "Female", "Female", "Male", "Male"))
p_a <- ggplot(km, aes(t, s, colour = grp)) +
  geom_step(linewidth = pt_line(0.75)) +
  geom_point(data = cens, shape = 3, size = 1.5, stroke = pt_stroke(0.5)) +
  annotate("text", x = 15.5, y = 0.33, label = "Female", hjust = 0, size = pt_text(6), family = FONT) +
  annotate("text", x = 14.5, y = 0.16, label = "Male", hjust = 0, size = pt_text(6), family = FONT) +
  scale_colour_manual(values = c(Female = nature_pal[["vermillion"]], Male = nature_pal[["blue"]]), guide = "none") +
  scale_x_continuous(limits = c(0, 20), breaks = c(0, 5, 10, 15, 20)) +
  scale_y_continuous(limits = c(0, 1), breaks = c(0, 0.5, 1)) +
  labs(x = "Time (months)", y = "Survival probability") + theme_nature()
xy <- expand.grid(u = seq(-6, 6, length.out = 60), v = seq(-6, 6, length.out = 60))
xy$dens <- exp(-((xy$u + 3)^2 + xy$v^2) / 3) + exp(-((xy$u - 2.5)^2 + (xy$v - 2.5)^2) / 2.5)
p_b <- ggplot(xy, aes(u, v, fill = dens)) + geom_raster() +
  annotate("text", x = c(-3, 2.5), y = c(0, 2.5), label = c("Naive T cells", "Effector T cells"),
           colour = "white", size = pt_text(6), family = FONT) +
  scale_fill_viridis_c(option = "A", name = "Density", breaks = c(0.25, 0.75)) +
  scale_x_continuous(expand = c(0, 0), breaks = c(-5, 0, 5)) +
  scale_y_continuous(expand = c(0, 0), breaks = c(-5, 0, 5)) +
  labs(x = "UMAP 1", y = "UMAP 2") + theme_nature() +
  theme(legend.key.width = unit(2, "mm"), legend.key.height = unit(5, "mm"))
b <- data.frame(g = factor(c("WT", "KO", "Rescue"), c("WT", "KO", "Rescue")), m = c(3.1, 6.4, 3.5))
p_c <- ggplot(b, aes(g, m)) + geom_col(width = 0.6, fill = nature_pal[["blue"]]) +
  annotate("segment", x = 1, xend = 2, y = 7.2, yend = 7.2, linewidth = pt_line(0.5)) +
  annotate("text", x = 1.5, y = 7.35, label = "***", vjust = 0, size = pt_text(7), family = FONT) +
  scale_y_continuous(limits = c(0, 8.5), breaks = c(0, 4, 8), expand = c(0, 0)) +
  labs(x = NULL, y = "Expression (a.u.)") + theme_nature() + theme(axis.ticks.x = element_blank())
fig <- p_a + p_b + p_c + plot_layout(widths = c(1, 1, 0.8)) + plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
nature_check(list(p_a, p_b, p_c), 183, 55)
save_nature(fig, "edge_marks_pass", 183, 55)
