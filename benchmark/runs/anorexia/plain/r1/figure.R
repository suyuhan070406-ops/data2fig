# Choices: Nature single column (89 mm wide, 80 mm high), 7 pt text (Helvetica/Arial-like sans).
# Outcome = weight_after_lb - weight_before_lb (lb). Every patient shown as a jittered point
# (colour-blind-safe Okabe-Ito palette), with median bar overlay.
# Test: Kruskal-Wallis across 3 therapies (robust, no normality assumption), plus
# pairwise Wilcoxon rank-sum tests with Holm correction, shown as brackets.
# Therapy codes: Cont = control, CBT = cognitive behavioural, FT = family therapy.
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv("anorexia.csv")
d$change <- d$weight_after_lb - d$weight_before_lb
d$therapy <- factor(d$therapy, levels = c("Cont", "CBT", "FT"),
                    labels = c("Control", "CBT", "Family\ntherapy"))
n <- table(d$therapy)
lv <- levels(d$therapy)
levels(d$therapy) <- paste0(gsub("\n", " ", lv), "\n(n = ", n, ")")
lv <- levels(d$therapy)
kw <- kruskal.test(change ~ therapy, data = d)
pw <- suppressWarnings(pairwise.wilcox.test(d$change, d$therapy, p.adjust.method = "holm", exact = FALSE))
fp <- function(p) if (p < 0.001) "P < 0.001" else paste0("P = ", formatC(p, format = "f", digits = 3))
ymax <- max(d$change)
br <- data.frame(x1 = c(1, 2, 1), x2 = c(2, 3, 3),
                 y = ymax + c(2, 2, 6.5),
                 lab = c(fp(pw$p.value["CBT"==0 | TRUE, 1][1]), NA, NA))
p12 <- pw$p.value[1, 1]; p13 <- pw$p.value[2, 1]; p23 <- pw$p.value[2, 2]
br$lab <- c(fp(p12), fp(p23), fp(p13))
cols <- c("#7F7F7F", "#0072B2", "#D55E00")
p <- ggplot(d, aes(therapy, change, colour = therapy)) +
  geom_hline(yintercept = 0, linewidth = 0.25, linetype = "dashed", colour = "grey50") +
  geom_jitter(width = 0.15, height = 0, size = 1.1, alpha = 0.85, stroke = 0) +
  stat_summary(fun = median, geom = "crossbar", width = 0.5, linewidth = 0.3, colour = "black",
               middle.linewidth = 0.3, fun.min = median, fun.max = median) +
  geom_segment(data = br, aes(x = x1, xend = x2, y = y, yend = y), inherit.aes = FALSE, linewidth = 0.25) +
  geom_text(data = br, aes(x = (x1 + x2) / 2, y = y + 0.8, label = lab), inherit.aes = FALSE,
            size = 5 / .pt, vjust = 0) +
  scale_colour_manual(values = cols, guide = "none") +
  scale_y_continuous(expand = expansion(mult = c(0.03, 0.02))) +
  coord_cartesian(ylim = c(min(d$change) - 1, ymax + 11)) +
  labs(x = NULL, y = "Weight change, after - before (lb)",
       subtitle = paste0("Kruskal-Wallis: chi-squared(", kw$parameter, ") = ",
                         formatC(kw$statistic, format = "f", digits = 2), ", ", fp(kw$p.value),
                         "\nPairwise Wilcoxon, Holm-adjusted; bar = median")) +
  theme_classic(base_size = 7, base_family = "sans") +
  theme(text = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7), plot.subtitle = element_text(size = 6, lineheight = 1),
        axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        plot.margin = margin(3, 3, 3, 3))
ggsave("figure.pdf", p, width = 89, height = 80, units = "mm", device = "pdf")
ggsave("figure.png", p, width = 89, height = 80, units = "mm", dpi = 600, device = "png")
cat("saved\n")
