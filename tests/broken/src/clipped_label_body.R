
## Broken on purpose: the x axis ends exactly at its last labelled tick with no right
## margin, so the "100" tick label is cut off at the page edge. The PDF audit must block it.
p <- ggplot(data.frame(x = c(0, 25, 50, 75, 100), y = c(1, 3, 2, 5, 4)), aes(x, y)) +
  geom_point(size = 1, shape = 16, colour = nature_pal[["blue"]]) +
  scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 25), expand = c(0, 0)) +
  labs(x = "Time (min)", y = "Signal (a.u.)") +
  theme_nature() + theme(plot.margin = margin(1, 0, 1, 1, "mm"))
nature_check(p, 89, 50)
save_nature(p, "broken_clipped_label", 89, 50)
