## Broken on purpose: document mode (TARGET <- "document") with tick labels designed at
## 4 pt, which print at 7 pt, below the document floor of 8 pt. Must be blocked.
TARGET <- "document"
p <- ggplot(datasets::faithful, aes(waiting, eruptions)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature() + theme(axis.text = element_text(size = 4))
nature_check(p, 89, 60)
save_nature(p, "broken_doc_tiny_text", 89, 60)
