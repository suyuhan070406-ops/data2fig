
## Broken on purpose: two labels printed on top of each other. The source check cannot
## see this; the rendered-PDF audit must block it.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature() +
  annotate("text", x = 60, y = 4.6, label = "Short eruptions", hjust = 0,
           size = pt_text(6), family = FONT) +
  annotate("text", x = 62, y = 4.6, label = "Long eruptions", hjust = 0,
           size = pt_text(6), family = FONT)
nature_check(p, 89, 60)
save_nature(p, "broken_overlap", 89, 60)
