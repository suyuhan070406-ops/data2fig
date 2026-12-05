
## Must PASS: compliant figures that the first redesign wrongly blocked or crashed on
## (red team round 2, 9 November): a, volcano plot labelling only its top hits with
## ifelse(sig, gene, NA) (labels set beside their points: the text-over-marks audit
## caught a label first drawn over a neighbouring point), threshold lines, text sized in pt; b, boxed axes drawn by
## panel.border with inward ticks; c, dot plot with separators between groups on a
## discrete axis and reference lines at 0, 0.5 and 1.
library(patchwork)
set.seed(3)
v <- data.frame(gene = paste0("g", 1:400), lfc = stats::rnorm(400, sd = 1.2))
v$p <- 10^-(abs(v$lfc) * stats::runif(400, 0.5, 2.5))
v$class <- ifelse(v$p < 1e-4 & v$lfc > 1, "Up", ifelse(v$p < 1e-4 & v$lfc < -1, "Down", "NS"))
top <- c(v$gene[which.max(v$lfc * (v$class == "Up"))], v$gene[which.min(v$lfc * (v$class == "Down"))])
v$lab <- ifelse(v$gene %in% top, v$gene, NA)
p_a <- ggplot(v, aes(lfc, -log10(p), colour = class)) +
  geom_point(size = 0.5, shape = 16, alpha = 0.7) +
  geom_vline(xintercept = c(-1, 1), linetype = "dashed", linewidth = pt_line(0.25), colour = nature_pal[["grey_mid"]]) +
  geom_text(aes(label = lab, hjust = ifelse(lfc < 0, 1.25, -0.25)), size = 6, size.unit = "pt",
            family = FONT, colour = nature_pal[["ink"]]) +
  scale_colour_manual(values = c(Up = nature_pal[["vermillion"]], Down = nature_pal[["blue"]],
                                 NS = nature_pal[["grey_light"]]), guide = "none") +
  scale_x_continuous(limits = c(-5, 5), breaks = c(-4, -2, 0, 2, 4)) +
  scale_y_continuous(limits = c(0, 15), breaks = c(0, 5, 10, 15)) +
  labs(x = "Fold change (log2)", y = "P value (-log10)") + theme_nature()
r <- data.frame(t = seq(10, 300, 10)); r$rho <- 2 + 0.03 * r$t + stats::rnorm(nrow(r), sd = 0.2)
p_b <- ggplot(r, aes(t, rho)) + geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  scale_x_continuous(limits = c(0, 310), breaks = c(0, 100, 200, 300), expand = c(0, 0)) +
  scale_y_continuous(limits = c(0, 12), breaks = c(0, 4, 8, 12), expand = c(0, 0)) +
  labs(x = "Temperature (K)", y = "Resistivity (mOhm cm)") + theme_nature() +
  theme(axis.line = element_blank(), axis.ticks.length = unit(-1, "mm"),
        panel.border = element_rect(fill = NA, colour = nature_pal[["ink"]], linewidth = pt_line(0.5)),
        axis.text.x = element_text(margin = margin(t = 2, unit = "mm")),
        axis.text.y = element_text(margin = margin(r = 2, unit = "mm")))
g <- data.frame(group = factor(rep(c("WT", "KO1", "KO2", "KO3"), each = 6), c("WT", "KO1", "KO2", "KO3")))
g$act <- pmin(pmax(stats::rnorm(24, rep(c(0.9, 0.55, 0.5, 0.2), each = 6), 0.08), 0.02), 0.98)
p_c <- ggplot(g, aes(group, act)) +
  geom_hline(yintercept = c(0, 0.5, 1), linetype = "dashed", linewidth = pt_line(0.25), colour = nature_pal[["grey_mid"]]) +
  geom_vline(xintercept = 1.5, linewidth = pt_line(0.25), colour = nature_pal[["grey_dark"]]) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]], position = position_jitter(width = 0.15, seed = 1)) +
  scale_y_continuous(limits = c(0, 1.02), breaks = c(0, 0.5, 1), expand = c(0, 0)) +
  labs(x = NULL, y = "Normalized activity") + theme_nature()
fig <- p_a + p_b + p_c + plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
nature_check(list(p_a, p_b, p_c), 183, 55)
save_nature(fig, "edge_tricky_real", 183, 55)
