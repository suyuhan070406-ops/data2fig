
## Must PASS with five warnings: the soft rules report but do not block. Line weights (a
## 1.5 pt line), Axis labels (lower-case x title), Palette (a purple outside Okabe-Ito) and
## Light marks (4 mm points) must each print WARN; tests/broken/expected_rules.csv says so,
## and tools/mutation_test.R checks that switching any of them off is noticed.
d <- datasets::faithful[seq(1, 272, by = 8), ]
p <- ggplot(d, aes(waiting, eruptions)) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = nature_pal[["ink"]], linewidth = pt_line(1.5)) +
  geom_point(size = 4, shape = 16, colour = "#9467BD", alpha = 0.6) +
  labs(x = "waiting time (min)", y = "Eruption length (min)") + theme_nature()
nature_check(p, 89, 60)
save_nature(p, "edge_soft_warnings", 89, 60)
