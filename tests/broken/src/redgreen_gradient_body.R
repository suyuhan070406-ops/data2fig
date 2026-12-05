
## Broken on purpose: a green-black-red heatmap scale. Must be blocked.
z <- expand.grid(gene = paste0("G", 1:8), sample = paste0("S", 1:6))
z$z <- sin(seq_len(nrow(z)))
p <- ggplot(z, aes(sample, gene, fill = z)) + geom_tile() +
  scale_fill_gradient2(low = "green", mid = "black", high = "red", name = "z-score") +
  scale_x_discrete(expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  labs(x = NULL, y = NULL) + theme_nature() +
  theme(axis.line = element_blank(), axis.ticks = element_blank())
nature_check(p, 89, 60)
save_nature(p, "broken_redgreen_gradient", 89, 60)
