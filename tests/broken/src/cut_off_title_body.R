## Broken on purpose: a 25 mm tall figure whose y-axis title is longer than the figure is
## tall, so both ends of the title run off the page. Must be blocked (found by the
## template review: the page-bounds test alone passed it).
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Length of each eruption of the geyser (min)") +
  theme_nature()
nature_check(p, 89, 25)
save_nature(p, "broken_cut_off_title", 89, 25)
