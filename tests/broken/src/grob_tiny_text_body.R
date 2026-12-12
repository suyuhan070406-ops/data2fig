
## Broken on purpose: a 4 pt note drawn as a grid text grob (annotation_custom), which the
## check table cannot read. The rendered-PDF audit must catch the size (found by
## tools/mutation_test.R: no other test needed the audit's text-size line).
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]]) +
  annotation_custom(grid::textGrob("n = 272", gp = grid::gpar(fontsize = 4, fontfamily = FONT)),
                    xmin = 50, xmax = 60, ymin = 5, ymax = 5.4) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") + theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_grob_tiny_text", 89, 60)
