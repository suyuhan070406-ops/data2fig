# Choices: data are repeated measures (4 ages per subject), so the unit of analysis is the
# subject; distance_mm is averaged per subject and sexes compared with Welch t-test
# (plus Wilcoxon as check, and Cohen's d with 95% CI via t-based estimate).
# Figure: single-column Nature width (89 mm), Arial 6-7 pt, colour-blind-safe Okabe-Ito palette,
# points = subjects, box = median/IQR, annotation = p, d, n. Saved as PDF + PNG.
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv("orthodont.csv")
s <- aggregate(distance_mm ~ subject + sex, d, mean)
s$sex <- factor(s$sex, levels = c("Female", "Male"))
tt <- t.test(distance_mm ~ sex, data = s)
wt <- suppressWarnings(wilcox.test(distance_mm ~ sex, data = s, exact = FALSE))
n <- table(s$sex)
m <- tapply(s$distance_mm, s$sex, mean); v <- tapply(s$distance_mm, s$sex, var)
sp <- sqrt(((n[1]-1)*v[1] + (n[2]-1)*v[2]) / (sum(n)-2))
dc <- unname((m[2]-m[1]) / sp)
diff <- unname(m[2]-m[1])
ptxt <- if (tt$p.value < 0.001) "P < 0.001" else sprintf("P = %.3f", tt$p.value)
lab <- sprintf("Welch t-test, %s\nDiff = %.1f mm (95%% CI %.1f to %.1f)\nCohen's d = %.2f", ptxt,
               diff, -tt$conf.int[2], -tt$conf.int[1], dc)
cat(lab, "\nWilcoxon p =", wt$p.value, "\nn =", n, "\n")
ymax <- max(s$distance_mm)
cols <- c(Female = "#D55E00", Male = "#0072B2")
fam <- "Helvetica"  # Arial-metric; safe with base pdf device
p <- ggplot(s, aes(sex, distance_mm, colour = sex)) +
  geom_boxplot(width = 0.45, outlier.shape = NA, linewidth = 0.3, fill = NA) +
  geom_point(position = position_jitter(width = 0.1, height = 0, seed = 1), size = 1, alpha = 0.85) +
  annotate("segment", x = 1, xend = 2, y = ymax + 1.2, yend = ymax + 1.2, linewidth = 0.3, colour = "black") +
  annotate("text", x = 1.5, y = ymax + 1.5, label = ptxt, size = 6/.pt, vjust = 0, family = fam) +
  scale_colour_manual(values = cols, guide = "none") +
  scale_x_discrete(labels = sprintf("%s\n(n = %d)", levels(s$sex), as.integer(n))) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.12))) +
  labs(x = NULL, y = "Mean distance per subject (mm)",
       caption = sprintf("Diff (M - F) = %.1f mm, 95%% CI %.1f to %.1f; d = %.2f", diff, -tt$conf.int[2], -tt$conf.int[1], dc)) +
  theme_classic(base_size = 7, base_family = fam) +
  theme(axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7), axis.line = element_line(linewidth = 0.3),
        axis.ticks = element_line(linewidth = 0.3),
        plot.caption = element_text(size = 5, hjust = 0))
dev_pdf <- pdf
ggsave("figure.pdf", p, width = 89, height = 70, units = "mm", device = dev_pdf)
ggsave("figure.png", p, width = 89, height = 70, units = "mm", dpi = 300, device = function(filename, ...) png(filename, ..., type = "quartz"))
cat("saved\n")
