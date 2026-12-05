
## Broken on purpose: 100 mm wide; Nature allows 89 or 183 mm (or 120-136 mm for 1.5 columns). Must be blocked.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature()
nature_check(p, 100, 60)
save_nature(p, "broken_wrong_width", 100, 60)
