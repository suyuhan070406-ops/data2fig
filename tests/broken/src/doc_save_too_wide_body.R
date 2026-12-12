
## Broken on purpose: document mode, a 183 mm design saved WITHOUT nature_check() first. It
## would print 274.5 mm wide; save_nature() itself must refuse it (D2F-E4003), so the size
## limit holds even when a script skips the check table (found by tools/mutation_test.R).
TARGET <- "document"
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") + theme_nature()
save_nature(p, "broken_doc_save_too_wide", 183, 60)
