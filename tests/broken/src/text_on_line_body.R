
## Broken on purpose: a series label written across its own line. Must be blocked.
d <- data.frame(day = 0:10)
d$size <- 20 + 8 * d$day
p <- ggplot(d, aes(day, size)) +
  geom_line(linewidth = pt_line(0.75), colour = nature_pal[["blue"]]) +
  annotate("text", x = 5, y = 60, label = "Treated", size = pt_text(6), family = FONT,
           colour = nature_pal[["ink"]]) +
  scale_x_continuous(breaks = c(0, 5, 10)) +
  labs(x = "Time (days)", y = "Tumour size (mm3)") + theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_text_on_line", 89, 60)
