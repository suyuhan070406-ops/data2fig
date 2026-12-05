## Must never run: the kit stops before drawing because the font is not Arial or Helvetica.
## (With Arial, this figure passes every check and saves.)
cat("FIGURE SECTION REACHED\n")
d <- data.frame(x = datasets::faithful$waiting, y = datasets::faithful$eruptions)
p <- ggplot(d, aes(x, y)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_no_arial", 89, 60)
