
## Broken on purpose: 89 x 260 mm, taller than Nature's 247 mm page height. Must be blocked
## by the Height rule (no other test makes that rule fail; found by tools/mutation_test.R).
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") + theme_nature()
nature_check(p, 89, 260)
save_nature(p, "broken_too_tall", 89, 260)
