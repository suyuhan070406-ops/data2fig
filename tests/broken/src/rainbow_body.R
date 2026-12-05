
## Broken on purpose: a rainbow (jet-like) colour scale. Must be blocked.
p <- ggplot(ggplot2::faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_raster() +
  scale_fill_gradientn(colours = grDevices::rainbow(7, end = 0.8), name = "Density") +
  scale_x_continuous(expand = c(0, 0)) + scale_y_continuous(expand = c(0, 0)) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_rainbow", 89, 60)
