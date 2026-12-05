
## Broken on purpose: part of an axis title coloured through a ggtext span. Must be blocked.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "<span style='color:#D55E00'>Eruption length</span> (min)") +
  theme_nature() + theme(axis.title.y = ggtext::element_markdown(size = 6, family = FONT))
nature_check(p, 89, 60)
save_nature(p, "broken_rich_text_colour", 89, 60)
