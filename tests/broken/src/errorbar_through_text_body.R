
## Broken on purpose: n values and a significance star printed where the error bars run
## through them. Must be blocked.
d <- data.frame(g = factor(c("Ctrl", "KO1", "KO2"), c("Ctrl", "KO1", "KO2")),
                m = c(4.1, 7.3, 6.2), se = c(0.8, 1.1, 1.0), lab = c("8", "*", "6"))
p <- ggplot(d, aes(g, m)) +
  geom_col(width = 0.6, fill = tint(nature_pal[["blue"]], 0.5)) +
  geom_errorbar(aes(ymin = m - se, ymax = m + se), width = 0.25, linewidth = pt_line(0.5),
                colour = nature_pal[["ink"]]) +
  geom_text(aes(y = m + 0.4, label = lab), size = pt_text(7), family = FONT) +
  scale_y_continuous(limits = c(0, 9), breaks = c(0, 3, 6, 9), expand = c(0, 0)) +
  labs(x = NULL, y = "Fold change") + theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_errorbar_through_text", 89, 60)
