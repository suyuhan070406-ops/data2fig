
## Broken on purpose: continuous axes without axis lines. Must be blocked.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature() + theme(axis.line = element_blank())
nature_check(p, 89, 60)
save_nature(p, "broken_no_axis_line", 89, 60)
