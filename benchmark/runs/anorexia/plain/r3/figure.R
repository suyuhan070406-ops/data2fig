# Choices: Nature single column (89 mm wide, 80 mm tall), 7 pt text (Arial if available, else sans).
# Outcome = weight_after_lb - weight_before_lb (lb). Every patient shown as a jittered point;
# boxplot (median/IQR) overlaid lightly, mean marked with a diamond. Colour-blind safe Okabe-Ito palette.
# Test: Kruskal-Wallis omnibus (robust, no normality assumption), pairwise Wilcoxon rank-sum
# with Holm correction; results shown in the figure (omnibus in subtitle, pairs as brackets).
library(ggplot2)
d <- read.csv("anorexia.csv")
d$change <- d$weight_after_lb - d$weight_before_lb
d$therapy <- factor(d$therapy, levels = c("Cont", "CBT", "FT"),
                    labels = c("Control", "CBT", "Family\ntherapy"))
n <- table(d$therapy)
lev <- levels(d$therapy)
levn <- paste0(gsub("\n", " ", lev), "\n(n = ", n, ")")
levn <- sub("Family therapy", "Family\ntherapy", levn)
d$grp <- factor(d$therapy, labels = levn)

kw <- kruskal.test(change ~ therapy, data = d)
pw <- suppressWarnings(pairwise.wilcox.test(d$change, d$therapy, p.adjust.method = "holm", exact = FALSE))
fmtp <- function(p) if (p < 0.001) "P < 0.001" else paste0("P = ", formatC(p, format = "f", digits = 3))
pairs <- list(c(1, 2), c(1, 3), c(2, 3))
top <- max(d$change)
br <- data.frame(x1 = sapply(pairs, `[`, 1), x2 = sapply(pairs, `[`, 2))
br$p <- mapply(function(a, b) pw$p.value[lev[b], lev[a]], br$x1, br$x2)
br$y <- top + c(2, 6.5, 11)
br$lab <- sapply(br$p, fmtp)
sub <- paste0("Kruskal-Wallis ", fmtp(kw$p.value), "; pairwise Wilcoxon, Holm-adjusted")

fam <- "Helvetica"
cols <- c("#7F7F7F", "#0072B2", "#D55E00")
set.seed(1)
p <- ggplot(d, aes(grp, change)) +
  geom_hline(yintercept = 0, linewidth = 0.25, linetype = "dashed", colour = "grey50") +
  geom_boxplot(aes(colour = grp), width = 0.5, outlier.shape = NA, fill = NA, linewidth = 0.35) +
  geom_jitter(aes(colour = grp), width = 0.13, height = 0, size = 0.9, alpha = 0.85, stroke = 0) +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 1.8, fill = "white", colour = "black", stroke = 0.4) +
  geom_segment(data = br, aes(x = x1, xend = x2, y = y, yend = y), inherit.aes = FALSE, linewidth = 0.3) +
  geom_text(data = br, aes(x = (x1 + x2) / 2, y = y + 0.4, label = lab), inherit.aes = FALSE,
            size = 5 / .pt * 1.0, vjust = 0, family = fam) +
  scale_colour_manual(values = cols, guide = "none") +
  scale_y_continuous(expand = expansion(mult = c(0.03, 0.02))) +
  labs(x = NULL, y = "Weight change (lb, after - before)", subtitle = sub) +
  theme_classic(base_size = 7, base_family = fam) +
  theme(text = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7), plot.subtitle = element_text(size = 5.5),
        axis.line = element_line(linewidth = 0.3), axis.ticks = element_line(linewidth = 0.3),
        plot.margin = margin(3, 3, 3, 3))
ggsave("figure.pdf", p, width = 89, height = 80, units = "mm", device = "pdf")
ggsave("figure.png", p, width = 89, height = 80, units = "mm", dpi = 600)
cat("saved\n")
