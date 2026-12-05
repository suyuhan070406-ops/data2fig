
## Must PASS: text that sits on lines or fills on purpose and correctly. a, a series
## label on a white box that masks its line; b, numbers inside heatmap tiles; c, a
## label inside a shaded confidence band.
library(patchwork)
d <- data.frame(day = 0:10); d$size <- 20 + 8 * d$day
p_a <- ggplot(d, aes(day, size)) +
  geom_line(linewidth = pt_line(0.75), colour = nature_pal[["blue"]]) +
  annotate("label", x = 5, y = 60, label = "Treated", size = pt_text(6), family = FONT,
           colour = nature_pal[["ink"]], fill = "white", border.colour = NA,
           label.padding = unit(0.6, "mm")) +
  scale_x_continuous(breaks = c(0, 5, 10)) +
  labs(x = "Time (days)", y = "Tumour size (mm3)") + theme_nature()
z <- expand.grid(col = factor(1:4), row = factor(1:3))
z$v <- c(12, 40, 33, 8, 25, 61, 17, 44, 9, 30, 52, 21)
p_b <- ggplot(z, aes(col, row, fill = v)) + geom_tile(colour = "white", linewidth = pt_line(0.5)) +
  geom_text(aes(label = v, colour = v > 35), size = pt_text(6), family = FONT) +
  scale_fill_viridis_c(direction = -1, end = 0.85, guide = "none") +
  scale_colour_manual(values = c(`FALSE` = nature_pal[["ink"]], `TRUE` = "white"), guide = "none") +
  scale_x_discrete(expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  labs(x = "Plate column", y = "Plate row") + theme_nature() +
  theme(axis.line = element_blank(), axis.ticks = element_blank())
t <- seq(0, 10, 0.1); band <- data.frame(t = t, m = 5 + sin(t / 2))
p_c <- ggplot(band, aes(t, m)) +
  geom_ribbon(aes(ymin = m - 1.6, ymax = m + 1.6), fill = tint(nature_pal[["blue"]], 0.75)) +
  geom_line(linewidth = pt_line(0.75), colour = nature_pal[["blue"]]) +
  annotate("text", x = 1.5, y = 6.9, label = "95% CI", size = pt_text(6), family = FONT,
           colour = nature_pal[["ink"]], hjust = 0) +
  scale_x_continuous(breaks = c(0, 5, 10)) + scale_y_continuous(limits = c(0, 10), breaks = c(0, 5, 10)) +
  labs(x = "Time (h)", y = "Signal (a.u.)") + theme_nature()
fig <- p_a + p_b + p_c + plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
nature_check(list(p_a, p_b, p_c), 183, 55)
save_nature(fig, "edge_text_masks", 183, 55)
