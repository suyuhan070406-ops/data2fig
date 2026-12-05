
## Broken on purpose: tick labels at 4 pt, below Nature's 5 pt floor. Must be blocked.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature() + theme(axis.text = element_text(size = 4))
nature_check(p, 89, 60)
save_nature(p, "broken_tiny_text", 89, 60)
