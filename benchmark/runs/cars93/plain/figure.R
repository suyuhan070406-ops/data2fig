library(ggplot2)

d <- read.csv("cars93.csv")
d$type <- factor(d$type)

pal <- c("#0072B2", "#E69F00", "#009E73", "#CC79A7", "#D55E00", "#56B4E9", "#000000")[seq_len(nlevels(d$type))]
names(pal) <- levels(d$type)

fit <- lm(price_usd_k ~ horsepower, data = d)
r2 <- summary(fit)$r.squared

base <- 7
p <- ggplot(d, aes(horsepower, price_usd_k)) +
  geom_point(aes(colour = type), size = 1, alpha = 0.85, stroke = 0) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "black", fill = "grey70",
              linewidth = 0.5, alpha = 0.3) +
  annotate("text", x = min(d$horsepower), y = max(d$price_usd_k),
           label = sprintf("italic(R)^2 == %.2f", r2), parse = TRUE,
           hjust = 0, vjust = 1, size = 5 / .pt) +
  scale_colour_manual(values = pal, name = NULL) +
  labs(x = "Horsepower", y = "Price (US$ thousand)") +
  guides(colour = guide_legend(nrow = 1, override.aes = list(size = 1.5, alpha = 1))) +
  theme_classic(base_size = base, base_family = "Helvetica") +
  theme(
    text = element_text(size = 6),
    axis.text = element_text(size = 6, colour = "black"),
    axis.title = element_text(size = 7),
    legend.text = element_text(size = 6),
    legend.position = "top",
    legend.key.size = unit(3, "mm"),
    legend.margin = margin(0, 0, 0, 0),
    legend.box.margin = margin(0, 0, -2, 0),
    legend.spacing.x = unit(0.5, "mm"),
    axis.line = element_line(linewidth = 0.25),
    axis.ticks = element_line(linewidth = 0.25),
    plot.margin = margin(2, 3, 2, 2)
  )

dir.create("output", showWarnings = FALSE)
w <- 89 / 25.4; h <- 70 / 25.4
ggsave("output/figure.pdf", p, width = w, height = h, device = grDevices::pdf)
ggsave("output/figure.png", p, width = w, height = h, dpi = 600, device = ragg::agg_png)
