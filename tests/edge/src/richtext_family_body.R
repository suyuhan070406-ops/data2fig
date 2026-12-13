## Must PASS: a rich-text label written without family = FONT (as an agent wrote it in the
## benchmark, orthodont skill run 3). ggtext looks the font up itself; before kit 2.5.1 the
## label fell back to the system's "sans", which is Nimbus Sans on Linux, and the PDF audit
## refused the figure there. The kit now gives ggtext's layers FONT by default.
d <- data.frame(g = factor(c("Female", "Male"), c("Female", "Male")), m = c(22.6, 25.0))
p <- ggplot(d, aes(g, m)) + geom_col(width = 0.6, fill = nature_pal[["blue"]]) +
  annotate("segment", x = 1, xend = 2, y = 27, yend = 27, linewidth = pt_line(0.5)) +
  ggtext::geom_richtext(data = data.frame(x = 1.5, y = 27.4, lab = "Welch *P* = 0.002"),
                        aes(x, y, label = lab), vjust = 0, size = pt_text(6), colour = nature_pal[["ink"]],
                        fill = NA, label.colour = NA, label.padding = grid::unit(0, "pt"), inherit.aes = FALSE) +
  scale_y_continuous(limits = c(0, 30), breaks = c(0, 10, 20, 30), expand = c(0, 0)) +
  labs(x = NULL, y = "Distance (mm)") + theme_nature()
nature_check(p, 89, 60)
save_nature(p, "edge_richtext_family", 89, 60)
