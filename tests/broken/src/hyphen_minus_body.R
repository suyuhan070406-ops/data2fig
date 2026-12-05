## Broken on purpose: negative tick labels set with a hyphen ("-1") instead of a minus sign
## (U+2212). The scale is ggplot2's own (ggplot2::scale_y_continuous), which bypasses the
## kit's true-minus labels, as a script written without the kit would. The source check
## cannot see this; the rendered-PDF audit must block it.
d <- data.frame(x = datasets::faithful$waiting, y = as.numeric(scale(datasets::faithful$eruptions)))
p <- ggplot(d, aes(x, y)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  ggplot2::scale_y_continuous(labels = function(b) format(b, trim = TRUE)) +
  labs(x = "Waiting time (min)", y = "Eruption length (z-score)") +
  theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_hyphen_minus", 89, 60)
