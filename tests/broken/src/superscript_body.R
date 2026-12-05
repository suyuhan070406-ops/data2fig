
## Broken on purpose: R^2 at 7 pt; plotmath draws the superscript at about 4.9 pt,
## below the 5 pt floor. Must be blocked.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature() +
  annotate("text", x = 45, y = 5.2, label = 'italic(R)^2*" = 0.81"', parse = TRUE,
           hjust = 0, size = pt_text(7), family = FONT)
nature_check(p, 89, 60)
save_nature(p, "broken_superscript", 89, 60)
