
## Broken on purpose: ticks hidden by giving them zero length. Must be blocked.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature() + theme(axis.ticks.length = unit(0, "pt"))
nature_check(p, 89, 60)
save_nature(p, "broken_zero_ticks", 89, 60)
