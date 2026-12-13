# Choices: unit of analysis = plant (mean uptake across the 7 CO2 concentrations),
# avoiding pseudoreplication; Welch two-sample t-test on plant means (n=6 vs 6 ... see data);
# points = individual plants (shape by origin), bar = mean, error bar = 95% CI.
# Nature style: 89 mm wide, Arial/Helvetica 7 pt, colour-blind-safe Okabe-Ito colours, PDF output.
library(ggplot2)
d <- read.csv("co2.csv")
p <- aggregate(uptake ~ plant + origin + treatment, d, mean)
p$treatment <- factor(p$treatment, c("nonchilled", "chilled"))
tt <- t.test(uptake ~ treatment, data = p)
n <- table(p$treatment)
lab <- sprintf("Welch t-test, P = %s", formatC(tt$p.value, format = "f", digits = 3))
s <- do.call(rbind, lapply(levels(p$treatment), function(g) {
  x <- p$uptake[p$treatment == g]; ci <- qt(.975, length(x) - 1) * sd(x) / sqrt(length(x))
  data.frame(treatment = g, m = mean(x), lo = mean(x) - ci, hi = mean(x) + ci)
}))
s$treatment <- factor(s$treatment, levels(p$treatment))
ymax <- max(p$uptake) * 1.12
cols <- c(nonchilled = "#0072B2", chilled = "#D55E00")
g <- ggplot() +
  geom_col(data = s, aes(treatment, m, fill = treatment), width = .55, alpha = .35) +
  geom_errorbar(data = s, aes(treatment, ymin = lo, ymax = hi), width = .15, linewidth = .3) +
  geom_point(data = p, aes(treatment, uptake, colour = treatment, shape = origin),
             position = position_jitter(width = .08, height = 0, seed = 1), size = 1.6) +
  annotate("segment", x = 1, xend = 2, y = ymax * .95, yend = ymax * .95, linewidth = .3) +
  annotate("text", x = 1.5, y = ymax * .99, label = lab, size = 7 / .352778) +
  scale_fill_manual(values = cols) + scale_colour_manual(values = cols) +
  scale_x_discrete(labels = paste0(c("Non-chilled", "Chilled"), "\n(n = ", n, ")")) +
  scale_y_continuous(expand = c(0, 0), limits = c(0, ymax * 1.05)) +
  guides(fill = "none", colour = "none") +
  labs(x = NULL, y = expression("CO"[2]*" uptake (µmol m"^-2*" s"^-1*")"), shape = "Origin") +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(text = element_text(size = 7), axis.text = element_text(size = 7, colour = "black"),
        axis.line = element_line(linewidth = .3), axis.ticks = element_line(linewidth = .3),
        legend.position = "top", legend.key.size = unit(3, "mm"))
ggsave("figure.pdf", g, width = 89, height = 80, units = "mm")
ggsave("figure.png", g, width = 89, height = 80, units = "mm", dpi = 300)
print(tt)
