
## Broken on purpose: panel letters made with ggtitle(), which theme_nature() sets in 7 pt
## instead of 8 pt. Must be blocked.
library(patchwork)
p_a <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)", title = "a") + theme_nature()
p_b <- ggplot(datasets::faithful, aes(eruptions)) +
  geom_histogram(bins = 20, fill = nature_pal[["blue"]], colour = "white", linewidth = pt_line(0.25)) +
  labs(x = "Eruption length (min)", y = "Count", title = "b") + theme_nature()
nature_check(list(p_a, p_b), 183, 60)
save_nature(p_a + p_b, "broken_title_letters", 183, 60)
