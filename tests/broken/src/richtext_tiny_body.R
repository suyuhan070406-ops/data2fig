
## Broken on purpose: a ggtext rich-text label at 4 pt. Before 7 November the source
## check did not look at ggtext layers; now it must block this.
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = "https://cloud.r-project.org")
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  ggtext::geom_richtext(data = data.frame(x = 45, y = 5.2), aes(x, y),
                        label = p_rich(2.3e-6), size = pt_text(4), family = FONT,
                        fill = NA, label.colour = NA, hjust = 0) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_richtext_tiny", 89, 60)
