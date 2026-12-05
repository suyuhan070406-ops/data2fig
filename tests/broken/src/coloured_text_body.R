
## Broken on purpose: an annotation set in coloured text. Must be blocked.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  annotate("text", x = 55, y = 5, label = "Short waits", size = 6 / ggplot2::.pt,
           family = FONT, colour = nature_pal[["vermillion"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_coloured_text", 89, 60)
