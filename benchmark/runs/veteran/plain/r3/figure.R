# Kaplan-Meier curves by treatment, log-rank P, Nature style.
# Choices: single-column width 89 mm x 80 mm; Arial (falls back to sans) 7 pt text;
# colour-blind-safe Okabe-Ito colours; 95% CI ribbons; log-rank test via survdiff;
# number-at-risk table under the plot; time in days; saved as PDF (cairo, editable text) and 600-dpi PNG.
suppressPackageStartupMessages({library(survival); library(ggplot2); library(patchwork)})
d <- read.csv("veteran.csv")
d$treatment <- factor(d$treatment)
lv <- levels(d$treatment)
fit <- survfit(Surv(days, died) ~ treatment, data = d)
lr <- survdiff(Surv(days, died) ~ treatment, data = d)
p <- pchisq(lr$chisq, df = length(lr$n) - 1, lower.tail = FALSE)
ptxt <- if (p < 0.001) "Log-rank P < 0.001" else sprintf("Log-rank P = %.2f", p)

s <- summary(fit, censored = TRUE)
sd <- data.frame(time = s$time, surv = s$surv, lo = s$lower, hi = s$upper,
                 n.censor = s$n.censor, treatment = sub("treatment=", "", as.character(s$strata)))
st <- do.call(rbind, lapply(lv, function(g) {
  x <- sd[sd$treatment == g, ]
  rbind(data.frame(time = 0, surv = 1, lo = 1, hi = 1, n.censor = 0, treatment = g), x)
}))
cols <- setNames(c("#0072B2", "#D55E00"), lv)
tmax <- 1000; brk <- seq(0, tmax, 200)
fam <- "Helvetica"  # Arial-equivalent built-in PDF font (cairo unavailable here)
base <- 7
th <- theme_classic(base_size = base, base_family = fam) +
  theme(axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        legend.position = "inside", legend.position.inside = c(0.98, 0.98),
        legend.justification = c(1, 1), legend.title = element_blank(),
        legend.key.size = unit(3, "mm"), legend.background = element_blank(),
        plot.margin = margin(2, 4, 2, 2))
p1 <- ggplot(st, aes(time, surv, colour = treatment, fill = treatment)) +
  geom_ribbon(aes(ymin = lo, ymax = hi), stat = "identity", alpha = 0.15, colour = NA) +
  geom_step(linewidth = 0.5) +
  geom_point(data = subset(st, n.censor > 0), shape = 3, size = 1, stroke = 0.3, show.legend = FALSE) +
  annotate("text", x = tmax * 0.98, y = 0.62, label = ptxt, hjust = 1, size = base / .pt, family = fam) +
  scale_colour_manual(values = cols) + scale_fill_manual(values = cols) +
  scale_x_continuous(breaks = brk, limits = c(0, tmax), expand = c(0.01, 0)) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), expand = c(0.01, 0)) +
  labs(x = NULL, y = "Survival probability") + th +
  coord_cartesian(clip = "off")
# number at risk
tab <- do.call(rbind, lapply(lv, function(g) {
  x <- d[d$treatment == g, ]
  data.frame(treatment = g, time = brk, n = sapply(brk, function(t) sum(x$days >= t)))
}))
tab$treatment <- factor(tab$treatment, levels = rev(lv))
p2 <- ggplot(tab, aes(time, treatment, label = n, colour = treatment)) +
  geom_text(size = base / .pt, family = fam) +
  scale_colour_manual(values = cols, guide = "none") +
  scale_x_continuous(breaks = brk, limits = c(0, tmax), expand = c(0.01, 0)) +
  labs(x = "Days since randomisation", y = NULL, title = "Number at risk") +
  theme_classic(base_size = base, base_family = fam) +
  theme(axis.line.y = element_blank(), axis.ticks.y = element_blank(),
        axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        plot.title = element_text(size = base, face = "plain", hjust = 0),
        plot.margin = margin(2, 4, 2, 2))
fig <- p1 / p2 + plot_layout(heights = c(4, 1))
w <- 89 / 25.4; h <- 80 / 25.4
pdf_dev <- pdf
ggsave("figure.pdf", fig, width = w, height = h, device = pdf_dev)
ggsave("figure.png", fig, width = w, height = h, dpi = 600, device = ragg::agg_png)
cat(ptxt, "\n")
