# Assumptions/choices:
# - Unit of analysis = plant (12 plants; 7 uptake measurements per plant are
#   pseudo-replicates), so uptake is averaged per plant across CO2 concentrations.
# - Test: Welch two-sample t-test on plant means (chilled vs nonchilled), n = 6 vs 6.
#   Wilcoxon would have limited power at n=6; Welch does not assume equal variance.
# - Figure: points per plant (jittered) + mean +/- 95% CI, Nature style:
#   single column 89 mm wide, Arial 7 pt text, colour-blind-safe Okabe-Ito colours,
#   significance bracket with exact p value. Saved as PDF (editable text) and PNG.
library(ggplot2)
d <- read.csv("co2.csv")
p <- aggregate(uptake ~ plant + treatment, data = d, FUN = mean)
p$treatment <- factor(p$treatment, levels = c("nonchilled", "chilled"),
                      labels = c("Non-chilled", "Chilled"))
tt <- t.test(uptake ~ treatment, data = p)
cat("Welch t-test: t =", tt$statistic, " df =", tt$parameter, " p =", tt$p.value, "\n")
ptxt <- if (tt$p.value < 0.001) "P < 0.001" else sprintf("P = %.3f", tt$p.value)
lab <- sprintf("Welch t-test, %s", ptxt)

s <- do.call(rbind, lapply(split(p, p$treatment), function(x) {
  m <- mean(x$uptake); se <- sd(x$uptake)/sqrt(nrow(x)); h <- qt(.975, nrow(x)-1)*se
  data.frame(treatment = x$treatment[1], m = m, lo = m-h, hi = m+h, n = nrow(x))
}))
ytop <- max(p$uptake) * 1.08
cols <- c("Non-chilled" = "#0072B2", "Chilled" = "#D55E00")
set.seed(1)
g <- ggplot() +
  geom_jitter(data = p, aes(treatment, uptake, colour = treatment),
              width = 0.1, height = 0, size = 1.2, alpha = 0.8) +
  geom_errorbar(data = s, aes(treatment, ymin = lo, ymax = hi), width = 0.2, linewidth = 0.35) +
  geom_point(data = s, aes(treatment, m), shape = 95, size = 6) +
  annotate("segment", x = 1, xend = 2, y = ytop, yend = ytop, linewidth = 0.35) +
  annotate("text", x = 1.5, y = ytop, label = lab, vjust = -0.5, size = 7/.pt, family = "Helvetica") +
  scale_colour_manual(values = cols, guide = "none") +
  scale_x_discrete(labels = function(x) paste0(x, "\n(n = ", s$n[match(x, s$treatment)], " plants)")) +
  scale_y_continuous(limits = c(0, ytop * 1.1), expand = c(0, 0)) +
  labs(x = NULL, y = expression("CO"[2]~"uptake ("*mu*"mol m"^-2*" s"^-1*")")) +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(axis.line = element_line(linewidth = 0.35), axis.ticks = element_line(linewidth = 0.35),
        text = element_text(size = 7), axis.text = element_text(size = 7, colour = "black"))
ggsave("figure.pdf", g, width = 89, height = 70, units = "mm", device = "pdf")
ggsave("figure.png", g, width = 89, height = 70, units = "mm", dpi = 300, type = "quartz")
