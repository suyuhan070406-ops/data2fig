
## Broken on purpose: a 9 pt title, above Nature's 7 pt ceiling. Must be blocked.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature() + labs(title = "Old Faithful eruptions") +
  theme(plot.title = element_text(size = 9, face = "bold"))
nature_check(p, 89, 60)
save_nature(p, "broken_big_title", 89, 60)
