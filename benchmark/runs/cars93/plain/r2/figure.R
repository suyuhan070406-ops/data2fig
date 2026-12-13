# Choices: Nature single column = 89 mm wide (3.50 in), 70 mm tall; Arial/Helvetica 7 pt text (5-7 pt range);
# colour-blind-safe Okabe-Ito palette for vehicle type; one linear fit (lm) per overall data
# (single black dashed line with 95% CI band) to keep the figure simple; saved as PDF (vector) + 300 dpi PNG.
library(ggplot2)
d <- read.csv("cars93.csv")
d$type <- factor(d$type)
pal <- c("#0072B2","#E69F00","#009E73","#CC79A7","#56B4E9","#D55E00","#999999","#000000")[seq_along(levels(d$type))]
p <- ggplot(d, aes(horsepower, price_usd_k)) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "black", fill = "grey80",
              linewidth = 0.5, linetype = "dashed", alpha = 0.5) +
  geom_point(aes(colour = type), size = 1.2, alpha = 0.85, stroke = 0) +
  scale_colour_manual(values = pal, name = "Vehicle type") +
  labs(x = "Horsepower", y = "Price (US$ thousand)") +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        text = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"),
        legend.title = element_text(size = 6), legend.text = element_text(size = 6),
        legend.key.size = unit(3, "mm"), legend.position = "bottom") +
  guides(colour = guide_legend(nrow = 1, override.aes = list(size = 1.5)))
ggsave("figure.pdf", p, width = 89, height = 70, units = "mm")
ggsave("figure.png", p, width = 89, height = 70, units = "mm", dpi = 300)
