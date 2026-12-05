## Broken on purpose: document mode (TARGET <- "document") with a 183 mm double-column
## design, which would print 274.5 mm wide, more than the 165 mm text width. Must be
## blocked with advice on what to do instead.
TARGET <- "document"
library(patchwork)
p_a <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") + theme_nature()
p_b <- ggplot(datasets::faithful, aes(eruptions)) +
  geom_histogram(binwidth = 0.25, boundary = 1.5, fill = nature_pal[["grey_mid"]], colour = "white",
                 linewidth = pt_line(0.25)) +
  scale_y_continuous(expand = c(0, 0)) +
  labs(x = "Eruption length (min)", y = "Number of eruptions") + theme_nature()
fig <- p_a + p_b + plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
nature_check(list(p_a, p_b), 183, 60)
save_nature(fig, "broken_doc_too_wide", 183, 60)
