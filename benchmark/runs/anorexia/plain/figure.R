library(ggplot2)
library(ggbeeswarm)

d <- read.csv("anorexia.csv")
d$change <- d$weight_after_lb - d$weight_before_lb
d$therapy <- factor(d$therapy, levels = c("Cont", "CBT", "FT"),
                    labels = c("Control", "CBT", "Family\ntherapy"))
n <- table(d$therapy)
levels(d$therapy) <- paste0(levels(d$therapy), "\n(n = ", n, ")")

# Statistics: omnibus Kruskal-Wallis, pairwise Wilcoxon with Holm correction
kw <- kruskal.test(change ~ therapy, data = d)
pw <- suppressWarnings(pairwise.wilcox.test(d$change, d$therapy, p.adjust.method = "holm", exact = FALSE))
print(kw); print(pw)
fp <- function(p) if (p < 0.001) "P < 0.001" else paste0("P = ", formatC(p, format = "f", digits = 3))
lv <- levels(d$therapy)
pairs <- data.frame(a = c(1, 1, 2), b = c(2, 3, 3))
top <- max(d$change)
pairs$y <- top + c(2, 6.5, 2)
pairs$y[1] <- top + 2; pairs$y[3] <- top + 2; pairs$y[2] <- top + 6.5
pairs$lab <- mapply(function(i, j) fp(pw$p.value[lv[j], lv[i]]), pairs$a, pairs$b)
tick <- 0.8

cols <- c("#7F7F7F", "#0072B2", "#D55E00")
summ <- aggregate(change ~ therapy, d, function(x) c(m = mean(x), se = sd(x) / sqrt(length(x))))
summ <- data.frame(therapy = summ$therapy, m = summ$change[, "m"], se = summ$change[, "se"])

p <- ggplot(d, aes(therapy, change)) +
  geom_hline(yintercept = 0, linewidth = 0.25, linetype = "dashed", colour = "grey40") +
  geom_beeswarm(aes(colour = therapy), size = 1, alpha = 0.85, cex = 2.2, show.legend = FALSE) +
  geom_errorbar(data = summ, aes(x = therapy, ymin = m - se, ymax = m + se), width = 0.3, linewidth = 0.35, inherit.aes = FALSE) +
  geom_crossbar(data = summ, aes(x = therapy, y = m, ymin = m, ymax = m), width = 0.5, linewidth = 0.35, inherit.aes = FALSE) +
  geom_segment(data = pairs, aes(x = a, xend = b, y = y, yend = y), linewidth = 0.3, inherit.aes = FALSE) +
  geom_segment(data = pairs, aes(x = a, xend = a, y = y - tick, yend = y), linewidth = 0.3, inherit.aes = FALSE) +
  geom_segment(data = pairs, aes(x = b, xend = b, y = y - tick, yend = y), linewidth = 0.3, inherit.aes = FALSE) +
  geom_text(data = pairs, aes(x = (a + b) / 2, y = y + 0.4, label = lab), size = 5 * 25.4 / 72 * 0.9, vjust = 0, inherit.aes = FALSE) +
  scale_colour_manual(values = cols) +
  scale_y_continuous(expand = expansion(mult = c(0.03, 0.02))) +
  labs(x = NULL, y = "Weight change (lb)\n(after - before)") +
  annotate("text", x = 0.55, y = min(d$change) - 1, hjust = 0, vjust = 1, size = 5 * 25.4 / 72 * 0.9,
           label = paste0("Kruskal-Wallis ", fp(kw$p.value))) +
  coord_cartesian(clip = "off") +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(text = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7), axis.line = element_line(linewidth = 0.3),
        axis.ticks = element_line(linewidth = 0.3), plot.margin = margin(4, 4, 2, 2))

dir.create("output", showWarnings = FALSE)
w <- 89 / 25.4; h <- 80 / 25.4
ggsave("output/figure.pdf", p, width = w, height = h, device = "pdf")
ggsave("output/figure.png", p, width = w, height = h, dpi = 600, device = "png")
cat("saved\n")
