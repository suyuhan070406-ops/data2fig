
## Broken on purpose: two groups told apart only by pure red and pure green. Must be blocked.
d <- datasets::mtcars; d$Transmission <- ifelse(d$am == 1, "Manual", "Automatic")
p <- ggplot(d, aes(wt * 453.6, mpg * 0.425, colour = Transmission)) +
  geom_point(size = 0.8, shape = 16) +
  scale_colour_manual(values = c(Automatic = "#E41A1C", Manual = "#2CA02C")) +
  labs(x = "Weight (kg)", y = "Fuel economy (km per l)") +
  theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_red_green", 89, 60)
