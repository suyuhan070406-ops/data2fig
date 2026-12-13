# Choices: Nature single column = 89 mm wide; Helvetica (Arial-metric) sans, 7 pt text (5 pt min);
# change = weight_after - weight_before (lb); every patient shown as a point (beeswarm),
# with mean +/- 95% CI overlaid; Welch one-way ANOVA (unequal variances) as omnibus test,
# plus Holm-adjusted pairwise Welch t-tests shown as brackets; colour-blind-safe Okabe-Ito palette;
# saved as PDF (editable text, cairo) and 600 dpi PNG.
suppressPackageStartupMessages({library(ggplot2); library(ggbeeswarm)})
d <- read.csv("anorexia.csv")
d$change <- d$weight_after_lb - d$weight_before_lb
d$therapy <- factor(d$therapy, levels = c("Cont","CBT","FT"),
                    labels = c("Control","CBT","Family\ntherapy"))
n <- table(d$therapy)
lab <- paste0(levels(d$therapy), "\n(n = ", n, ")")
d$x <- factor(d$therapy, labels = lab)

w <- oneway.test(change ~ therapy, d)
pw <- pairwise.t.test(d$change, d$therapy, pool.sd = FALSE, p.adjust.method = "holm")$p.value
fp <- function(p) if (p < 0.001) "P < 0.001" else paste0("P = ", formatC(p, format = "f", digits = 3))
pairs <- data.frame(a = c(1,1,2), b = c(2,3,3),
  p = c(pw["CBT","Control"], pw["Family\ntherapy","Control"], pw["Family\ntherapy","CBT"]))
ymax <- max(d$change)
pairs$y <- ymax + c(2, 5.5, 9)
pairs$lab <- sapply(pairs$p, fp)
cat(sprintf("Welch ANOVA: F = %.2f, df = %.1f, %.1f, %s\n", w$statistic, w$parameter[1], w$parameter[2], fp(w$p.value)))
print(pairs)

sm <- do.call(rbind, lapply(split(d, d$x), function(g) {
  m <- mean(g$change); se <- sd(g$change)/sqrt(nrow(g)); q <- qt(.975, nrow(g)-1)
  data.frame(x = g$x[1], m = m, lo = m - q*se, hi = m + q*se)
}))
cols <- c("#7F7F7F", "#0072B2", "#D55E00")

p <- ggplot(d, aes(x, change)) +
  geom_hline(yintercept = 0, linewidth = 0.25, linetype = "dashed", colour = "grey40") +
  geom_beeswarm(aes(colour = x), size = 0.9, cex = 2.2, alpha = 0.85) +
  geom_errorbar(data = sm, aes(y = m, ymin = lo, ymax = hi), width = 0.25, linewidth = 0.4) +
  geom_point(data = sm, aes(y = m), shape = 95, size = 5) +
  geom_segment(data = pairs, aes(x = a, xend = b, y = y, yend = y), linewidth = 0.3, inherit.aes = FALSE) +
  geom_text(data = pairs, aes(x = (a+b)/2, y = y + 0.6, label = lab), size = 5/.pt*1.0, vjust = 0, inherit.aes = FALSE) +
  scale_colour_manual(values = cols, guide = "none") +
  scale_y_continuous(expand = expansion(mult = c(0.03, 0.02))) +
  labs(x = NULL, y = "Weight change (lb)\n(after − before)",
       caption = sprintf("Welch ANOVA: F(%.0f, %.1f) = %.2f, %s. Bars: mean ± 95%% CI.\nBrackets: Holm-adjusted Welch t-tests.",
                         w$parameter[1], w$parameter[2], w$statistic, fp(w$p.value))) +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(text = element_text(size = 7, colour = "black"),
        axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7),
        plot.caption = element_text(size = 5.5, hjust = 0, lineheight = 1),
        plot.caption.position = "plot",
        axis.line = element_line(linewidth = 0.3), axis.ticks = element_line(linewidth = 0.3),
        plot.margin = margin(3, 3, 3, 3))

ggsave("figure.pdf", p, width = 89, height = 80, units = "mm", device = grDevices::pdf, useDingbats = FALSE)
ggsave("figure.png", p, width = 89, height = 80, units = "mm", dpi = 600, device = ragg::agg_png)
stopifnot(file.exists("figure.pdf"), file.exists("figure.png"))
cat("saved\n")
