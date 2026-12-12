
## Broken on purpose: a plotmath label with a bare operator, italic(n)/2 (R may set "/" in the
## Symbol font), and 4 pt tick labels. The check table must WARN on One typeface and FAIL on
## Text floor, so the script stops before drawing on every system; the tick labels only make
## the stop independent of how each PDF device sets the operator (tools/mutation_test.R
## found that no test needed the One typeface rule).
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]]) +
  annotate("text", x = 55, y = 5.2, label = "italic(n)/2", parse = TRUE, size = pt_text(6), family = FONT) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") + theme_nature() +
  theme(axis.text = element_text(size = 4))
nature_check(p, 89, 60)
save_nature(p, "broken_plotmath_operator", 89, 60)
