
## Broken on purpose: hard-coded axis limits that leave two observations outside, so
## ggplot silently drops them. The source check must block it.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  scale_y_continuous(limits = c(1.7, 5)) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_dropped_data", 89, 60)
