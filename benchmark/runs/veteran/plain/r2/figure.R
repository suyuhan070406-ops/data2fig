# Choices: Kaplan-Meier by treatment (survival + ggplot2; survminer not needed).
# Nature style: single column 89 mm wide x 75 mm, Arial (fallback sans) 6-7 pt text,
# Okabe-Ito colourblind-safe colours, direct line labels + legend, censor ticks,
# 95% CI ribbons, log-rank P (survdiff, chi-square) annotated, time axis in days,
# number-at-risk table below the curves. Output: figure.pdf (vector) and figure.png (300 dpi).
suppressPackageStartupMessages({library(survival); library(ggplot2); library(patchwork)})

d <- read.csv("veteran.csv")
d$treatment <- factor(d$treatment)
fit <- survfit(Surv(days, died) ~ treatment, data = d)
lr  <- survdiff(Surv(days, died) ~ treatment, data = d)
p   <- pchisq(lr$chisq, length(lr$n) - 1, lower.tail = FALSE)
ptxt <- if (p < 0.001) "Log-rank P < 0.001" else sprintf("Log-rank P = %.2f", p)

lv <- levels(d$treatment)
cols <- setNames(c("#0072B2", "#D55E00", "#009E73", "#CC79A7")[seq_along(lv)], lv)
fam <- "Helvetica"  # Arial-metric sans; cairo (cairo_pdf) unavailable here so base pdf() is used

s <- summary(fit, censored = TRUE)
sd <- data.frame(time = s$time, surv = s$surv, lo = s$lower, hi = s$upper,
                 n.censor = s$n.censor, treatment = sub("treatment=", "", s$strata))
z <- do.call(rbind, lapply(lv, function(g) rbind(
  data.frame(time = 0, surv = 1, lo = 1, hi = 1, n.censor = 0, treatment = g), sd[sd$treatment == g, ])))
z$treatment <- factor(z$treatment, levels = lv)
cens <- z[z$n.censor > 0, ]

xmax <- 1000; brk <- seq(0, xmax, 200)
th <- theme_classic(base_size = 6, base_family = fam) +
  theme(axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7), legend.text = element_text(size = 6),
        legend.title = element_blank(), legend.position = "top",
        legend.key.size = unit(3, "mm"), legend.margin = margin(0, 0, 0, 0),
        axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25))

p1 <- ggplot(z, aes(time, surv, colour = treatment, fill = treatment)) +
  geom_ribbon(aes(ymin = lo, ymax = hi), stat = "identity", alpha = 0.15, colour = NA) +
  geom_step(linewidth = 0.5) +
  geom_point(data = cens, shape = 3, size = 1, stroke = 0.3, show.legend = FALSE) +
  annotate("text", x = xmax, y = 0.95, label = ptxt, hjust = 1, size = 6 / .pt, family = fam) +
  scale_colour_manual(values = cols) + scale_fill_manual(values = cols) +
  scale_x_continuous(breaks = brk, limits = c(0, xmax), expand = c(0.01, 0)) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), expand = c(0.01, 0)) +
  labs(x = NULL, y = "Survival probability") + th +
  theme(axis.text.x = element_blank(), axis.ticks.x = element_blank(), axis.line.x = element_blank())

# number at risk
rk <- do.call(rbind, lapply(lv, function(g) {
  dd <- d[d$treatment == g, ]
  data.frame(time = brk, treatment = g, n = sapply(brk, function(t) sum(dd$days >= t)))
}))
rk$treatment <- factor(rk$treatment, levels = rev(lv))
p2 <- ggplot(rk, aes(time, treatment, label = n, colour = treatment)) +
  geom_text(size = 6 / .pt, family = fam, show.legend = FALSE) +
  scale_colour_manual(values = cols) +
  scale_x_continuous(breaks = brk, limits = c(0, xmax), expand = c(0.01, 0)) +
  labs(x = "Time since randomisation (days)", y = NULL, title = "Number at risk") + th +
  theme(plot.title = element_text(size = 6, hjust = 0, face = "plain"),
        axis.line.y = element_blank(), axis.ticks.y = element_blank())

fig <- p1 / p2 + plot_layout(heights = c(4, 1))
w <- 89 / 25.4; h <- 80 / 25.4
grDevices::pdf("figure.pdf", width = w, height = h, useDingbats = FALSE); print(fig); invisible(dev.off())
ragg::agg_png("figure.png", width = w, height = h, units = "in", res = 300); print(fig); invisible(dev.off())
cat("saved figure.pdf / figure.png;", ptxt, "\n")
