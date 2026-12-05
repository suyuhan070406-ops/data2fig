
## Broken on purpose: major gridlines drawn; Nature figures have none. Must be blocked.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature() + theme(panel.grid.major = element_line(colour = "grey85", linewidth = 0.25))
nature_check(p, 89, 60)
save_nature(p, "broken_gridlines", 89, 60)
