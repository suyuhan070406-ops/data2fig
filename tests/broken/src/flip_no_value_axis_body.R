
## Broken on purpose: horizontal bars (coord_flip) whose value axis has no line or ticks. Must be blocked.
d <- data.frame(group = c("Control", "Drug A", "Drug B"), mean = c(4.1, 7.9, 11.2))
p <- ggplot(d, aes(group, mean)) + geom_col(width = 0.6, fill = nature_pal[["blue"]]) +
  coord_flip() + scale_y_continuous(limits = c(0, 12), expand = c(0, 0)) +
  labs(x = NULL, y = "Tumour volume (mm3)") +
  theme_nature() + theme(axis.line.x = element_blank(), axis.ticks.x = element_blank())
nature_check(p, 89, 40)
save_nature(p, "broken_flip_no_value_axis", 89, 40)
