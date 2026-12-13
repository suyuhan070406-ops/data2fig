# Choices: Kaplan-Meier curves by treatment (survival + ggplot2 + patchwork; survminer not needed).
# Log-rank P from survdiff (chi-square, 1 df). Nature style: 89 mm single column, Arial (fallback
# Helvetica) 5-7 pt, Okabe-Ito colour-blind-safe palette, vector PDF (base pdf device, editable text) + 300 dpi PNG.
# Shaded 95% CI (log-log), censor ticks, number-at-risk table aligned under the curves, x in days.
suppressPackageStartupMessages({library(survival); library(ggplot2); library(patchwork)})

d <- read.csv("veteran.csv")
d <- d[complete.cases(d[, c("treatment", "days", "died")]), ]
d$treatment <- factor(d$treatment)
lv <- levels(d$treatment)
fit <- survfit(Surv(days, died) ~ treatment, data = d, conf.type = "log-log")
lr <- survdiff(Surv(days, died) ~ treatment, data = d)
p <- pchisq(lr$chisq, df = length(lr$n) - 1, lower.tail = FALSE)
ptxt <- if (p < 0.001) "Log-rank P < 0.001" else sprintf("Log-rank P = %.3f", p)

cols <- setNames(c("#0072B2", "#D55E00", "#009E73", "#CC79A7")[seq_along(lv)], lv)
labs_n <- setNames(sprintf("%s (n = %d)", lv, as.integer(table(d$treatment))), lv)

fam <- "Helvetica"  # Arial-metric standard PDF font; cairo_pdf is unavailable here (missing X11 libs)
base <- 6
th <- theme_classic(base_size = base, base_family = fam) +
  theme(axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        axis.text = element_text(size = 5, colour = "black"),
        axis.title = element_text(size = 6), legend.text = element_text(size = 5),
        legend.key.size = unit(2.5, "mm"), plot.margin = margin(2, 3, 1, 1, "mm"))

s <- summary(fit, censored = TRUE)
sd_ <- data.frame(t = s$time, surv = s$surv, lo = s$lower, hi = s$upper,
                  n.censor = s$n.censor, g = sub("^treatment=", "", as.character(s$strata)))
# add time 0
st0 <- data.frame(t = 0, surv = 1, lo = 1, hi = 1, n.censor = 0, g = lv)
sd_ <- rbind(st0, sd_); sd_$g <- factor(sd_$g, levels = lv)
cens <- sd_[sd_$n.censor > 0, ]

xmax <- 1000; brk <- seq(0, xmax, 200)
p1 <- ggplot(sd_[sd_$t <= xmax, ], aes(t, surv, colour = g, fill = g)) +
  geom_step(linewidth = 0.5) +
  geom_point(data = cens, shape = 3, size = 0.8, stroke = 0.25, show.legend = FALSE) +
  scale_colour_manual(values = cols, labels = labs_n, name = NULL) +
  scale_fill_manual(values = cols, guide = "none") +
  annotate("text", x = xmax, y = 1.0, label = ptxt, hjust = 1, vjust = 1, size = 5 / .pt, family = fam) +
  scale_x_continuous(breaks = brk, limits = c(0, xmax), expand = c(0.01, 0)) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), expand = c(0.01, 0)) +
  labs(x = NULL, y = "Survival probability") + th +
  theme(legend.position = c(0.98, 0.85), legend.justification = c(1, 1),
        legend.background = element_blank(), axis.text.x = element_blank(),
        axis.ticks.x = element_blank(), axis.line.x = element_line(linewidth = 0.25))
rib <- do.call(rbind, lapply(split(sd_, sd_$g), function(x) {
  x <- x[order(x$t), ]; n <- nrow(x)
  data.frame(t = c(rep(x$t, each = 2)[-1], max(x$t)), lo = rep(x$lo, each = 2), hi = rep(x$hi, each = 2), g = x$g[1])
}))
rib <- rib[!is.na(rib$lo), ]
rib$t <- pmin(rib$t, xmax)
p1$layers <- c(geom_ribbon(data = rib, aes(x = t, ymin = lo, ymax = hi, fill = g), inherit.aes = FALSE, alpha = 0.15), p1$layers)

# risk table
tt <- brk
rt <- do.call(rbind, lapply(lv, function(g) {
  x <- d[d$treatment == g, ]
  data.frame(t = tt, n = sapply(tt, function(u) sum(x$days >= u)), g = g)
}))
rt$g <- factor(rt$g, levels = rev(lv))
p2 <- ggplot(rt, aes(t, g, label = n, colour = g)) +
  geom_text(size = 5 / .pt, family = fam, show.legend = FALSE) +
  scale_colour_manual(values = cols) +
  scale_x_continuous(breaks = brk, limits = c(0, xmax), expand = c(0.01, 0)) +
  labs(x = "Time since randomisation (days)", y = NULL, title = "Number at risk") + th +
  theme(plot.title = element_text(size = 5, hjust = 0, margin = margin(0, 0, 0, 0)),
        axis.line.y = element_blank(), axis.ticks.y = element_blank(),
        axis.text.y = element_text(colour = "black"))

fig <- p1 / p2 + plot_layout(heights = c(4, 1))
w <- 89 / 25.4; h <- 80 / 25.4
ggsave("figure.pdf", fig, width = w, height = h, device = function(file, width, height, ...) pdf(file, width = width, height = height, useDingbats = FALSE))
ggsave("figure.png", fig, width = w, height = h, dpi = 300, device = ragg::agg_png)
cat(ptxt, "\nSaved figure.pdf and figure.png\n")
