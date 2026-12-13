# Font: Helvetica (Arial metric-equivalent); cairo_pdf unavailable on this machine so base pdf device is used.
# Choices: Nature single-column (89 mm), Arial 7 pt text, colourblind-safe Okabe-Ito colours.
# Design: each plant is repeated over 7 CO2 concentrations (Quebec/Mississippi, 6 plants per
# cell), so the independent unit is the plant. I average uptake per plant across
# concentrations and compare treatments with Welch's t-test on plant means (n = 6 vs 6 per origin
# pooled: n = 12 per group). Individual plants are shown as points over box plots.
# Output: figure.pdf (editable text) and figure.png.
library(ggplot2)
d <- read.csv("co2.csv")
p <- aggregate(uptake ~ plant + treatment + origin, d, mean)
p$treatment <- factor(p$treatment, c("nonchilled", "chilled"))
tt <- t.test(uptake ~ treatment, data = p)
n <- table(p$treatment)
lab <- sprintf("Welch t-test, P = %s\nn = %d, %d plants", format.pval(tt$p.value, digits = 2, eps = 1e-4), n[1], n[2])
ymax <- max(p$uptake)
cols <- c(nonchilled = "#0072B2", chilled = "#D55E00")
g <- ggplot(p, aes(treatment, uptake, colour = treatment)) +
  geom_boxplot(width = 0.5, outlier.shape = NA, linewidth = 0.3, fill = NA) +
  geom_jitter(aes(shape = origin), width = 0.12, size = 1.4) +
  annotate("segment", x = 1, xend = 2, y = ymax * 1.08, yend = ymax * 1.08, linewidth = 0.3, colour = "black") +
  annotate("text", x = 1.5, y = ymax * 1.10, label = lab, size = 2.1, vjust = 0, lineheight = 0.95, colour = "black") +
  scale_colour_manual(values = cols, guide = "none") +
  scale_x_discrete(labels = c("Non-chilled", "Chilled")) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.2))) +
  labs(x = NULL, y = expression("Mean CO"[2]*" uptake (µmol m"^-2*" s"^-1*")"), shape = "Origin") +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(text = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"),
        axis.line = element_line(linewidth = 0.3), axis.ticks = element_line(linewidth = 0.3),
        legend.position = "bottom", legend.key.size = unit(3, "mm"), legend.text = element_text(size = 6))
ggsave("figure.pdf", g, width = 89, height = 80, units = "mm", device = "pdf")
ggsave("figure.png", g, width = 89, height = 80, units = "mm", dpi = 300, device = "png", type = "quartz")
