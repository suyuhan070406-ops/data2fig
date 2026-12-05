
## Must PASS: legitimate layouts that earlier versions of nature_check() wrongly blocked
## (red-team findings, 9 November). a, horizontal bars via coord_flip with the category
## axis line removed and bold significance letters; b, a z-score heatmap in RdBu; c, an
## embedding coloured with viridis next to it, a faint red band and a bold "n" header.
library(patchwork)
set.seed(1)
bars <- data.frame(group = c("Control", "Drug A", "Drug B", "Drug C"),
                   mean = c(4.1, 4.6, 7.9, 11.2), letter = c("a", "a", "b", "c"))
p_a <- ggplot(bars, aes(group, mean)) +
  geom_col(width = 0.6, fill = nature_pal[["blue"]]) +
  geom_text(aes(label = letter), hjust = -0.6, fontface = "bold", size = pt_text(6), family = FONT) +
  coord_flip(clip = "off") +
  scale_y_continuous(limits = c(0, 13), breaks = c(0, 4, 8, 12), expand = c(0, 0)) +
  labs(x = NULL, y = paste0("Tumour volume (mm", intToUtf8(179), ")")) +
  theme_nature() + theme(axis.line.y = element_blank(), axis.ticks.y = element_blank())
z <- expand.grid(gene = paste0("G", 1:6), sample = paste0("S", 1:5))
z$z <- round(stats::rnorm(nrow(z)), 2)
p_b <- ggplot(z, aes(sample, gene, fill = z)) + geom_tile() +
  scale_fill_distiller(palette = "RdBu", limits = c(-3, 3), name = "z-score") +
  scale_x_discrete(expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  labs(x = NULL, y = NULL) + theme_nature() +
  theme(axis.line = element_blank(), axis.ticks = element_blank(),
        legend.key.width = unit(2, "mm"), legend.key.height = unit(5, "mm"))
emb <- data.frame(d1 = stats::rnorm(120), d2 = stats::rnorm(120))
emb$score <- emb$d1 + stats::rnorm(120, sd = 0.5)
p_c <- ggplot(emb, aes(d1, d2)) +
  annotate("rect", xmin = -Inf, xmax = 0, ymin = -Inf, ymax = Inf, fill = "#CC3311", alpha = 0.08) +
  geom_point(aes(colour = score), size = 0.6, shape = 16) +
  annotate("text", x = 2.6, y = 3.1, label = "n", fontface = "bold", size = pt_text(6), family = FONT) +
  annotate("text", x = 2.6, y = 2.6, label = "120", size = pt_text(6), family = FONT) +
  scale_colour_viridis_c(direction = -1, end = 0.85, name = "Score") +
  scale_x_continuous(limits = c(-3.2, 3.2), breaks = c(-3, 0, 3)) +
  scale_y_continuous(limits = c(-3.2, 3.4), breaks = c(-3, 0, 3)) +
  labs(x = "UMAP 1", y = "UMAP 2") + theme_nature() +
  theme(legend.key.width = unit(2, "mm"), legend.key.height = unit(5, "mm"))
fig <- p_a + p_b + p_c + plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
nature_check(list(p_a, p_b, p_c), 183, 55)
save_nature(fig, "edge_tricky_layouts", 183, 55)
