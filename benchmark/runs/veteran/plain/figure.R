# Kaplan-Meier curves by treatment with log-rank P value (veteran lung cancer trial)
suppressPackageStartupMessages({library(survival); library(ggplot2); library(patchwork)})

d <- read.csv("veteran.csv")
d$treatment <- factor(d$treatment, levels = c("standard", "test"),
                      labels = c("Standard", "Test"))
fit <- survfit(Surv(days, died) ~ treatment, data = d)
lr  <- survdiff(Surv(days, died) ~ treatment, data = d)
p   <- 1 - pchisq(lr$chisq, length(lr$n) - 1)
ptxt <- if (p < 0.001) "Log-rank P < 0.001" else sprintf("Log-rank P = %.2f", p)

cols <- c(Standard = "#0072B2", Test = "#D55E00")
fs <- 7  # pt
base_theme <- theme_classic(base_size = fs, base_family = "Helvetica") +
  theme(axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        text = element_text(size = fs), axis.text = element_text(size = fs, colour = "black"),
        legend.key.size = unit(3, "mm"))

s <- summary(fit, censored = TRUE)
sd <- data.frame(time = s$time, surv = s$surv, lo = s$lower, hi = s$upper,
                 cens = s$n.event == 0,
                 treatment = factor(sub("treatment=", "", as.character(s$strata)),
                                    levels = levels(d$treatment)))
z <- do.call(rbind, lapply(split(sd, sd$treatment), function(x)
  rbind(data.frame(time = 0, surv = 1, lo = 1, hi = 1, cens = FALSE, treatment = x$treatment[1]), x)))

xmax <- 600; brk <- seq(0, xmax, 100)
p1 <- ggplot(z, aes(time, surv, colour = treatment, fill = treatment)) +
  geom_step(linewidth = 0.5) +
  geom_point(data = subset(z, cens), shape = 3, size = 1, stroke = 0.3, show.legend = FALSE) +
  annotate("text", x = xmax, y = 0.95, label = ptxt, hjust = 1, size = fs / .pt) +
  scale_colour_manual(values = cols) +
  scale_x_continuous(breaks = brk, expand = c(0.01, 0)) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), expand = c(0.01, 0)) +
  coord_cartesian(xlim = c(0, xmax), clip = "off") +
  labs(x = NULL, y = "Survival probability", colour = NULL) +
  base_theme + theme(legend.position = c(0.8, 0.75), legend.background = element_blank(),
                     axis.text.x = element_blank(), axis.ticks.x = element_blank(),
                     axis.line.x = element_blank())
p1 <- p1 + theme(legend.position = "inside", legend.position.inside = c(0.8, 0.72))

# number at risk
rk <- do.call(rbind, lapply(levels(d$treatment), function(g) {
  dd <- d[d$treatment == g, ]
  data.frame(time = brk, n = sapply(brk, function(t) sum(dd$days >= t)), treatment = g)
}))
rk$treatment <- factor(rk$treatment, levels = rev(levels(d$treatment)))
p2 <- ggplot(rk, aes(time, treatment, label = n, colour = treatment)) +
  geom_text(size = fs / .pt) +
  scale_colour_manual(values = cols, guide = "none") +
  scale_x_continuous(breaks = brk, expand = c(0.01, 0)) +
  coord_cartesian(xlim = c(0, xmax), clip = "off") +
  labs(x = "Time since randomization (days)", y = NULL, title = "Number at risk") +
  base_theme + theme(plot.title = element_text(size = fs, hjust = 0, face = "plain"),
                     axis.line.y = element_blank(), axis.ticks.y = element_blank())

fig <- p1 / p2 + plot_layout(heights = c(4, 1))
dir.create("output", showWarnings = FALSE)
w <- 89 / 25.4; h <- 75 / 25.4
ggsave("output/figure.pdf", fig, width = w, height = h, device = "pdf")
ggsave("output/figure.png", fig, width = w, height = h, dpi = 600, device = ragg::agg_png)
