
## Broken on purpose: a bare plotmath minus pulls the Symbol font into the PDF
## (on the macOS PDF device a bare / does not, so the minus is the real test).
## The source check only warns; the rendered-PDF font audit must block it.
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature() +
  annotate("text", x = 45, y = 5.2, label = 'italic(x) - italic(y)', parse = TRUE,
           hjust = 0, size = pt_text(6), family = FONT)
nature_check(p, 89, 60)
save_nature(p, "broken_symbol_font", 89, 60)
