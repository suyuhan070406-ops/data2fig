# Choices: Nature single column = 89 mm wide (3.5 in), 90 mm tall; Arial/Helvetica 7 pt text (5 pt min);
# Okabe-Ito colourblind-safe palette; points coloured by type; one linear fit (lm) per type
# with SE band omitted for clarity; saved as editable PDF (pdf device) plus 300 dpi PNG.
# Price in thousand USD (as in the data).
library(ggplot2)
d <- read.csv("cars93.csv")
d$type <- factor(d$type)
pal <- setNames(c("#0072B2","#E69F00","#009E73","#D55E00","#CC79A7","#56B4E9","#000000")[seq_len(nlevels(d$type))], levels(d$type))
fam <- "sans"  # sans = Arial/Helvetica-like system default
p <- ggplot(d, aes(horsepower, price_usd_k, colour = type)) +
  geom_point(size = 1, alpha = 0.8, stroke = 0) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.5, formula = y ~ x) +
  scale_colour_manual(values = pal, name = "Vehicle type") +
  labs(x = "Horsepower", y = "Price (thousand USD)") +
  theme_classic(base_size = 7, base_family = fam) +
  theme(axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        text = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"),
        legend.title = element_text(size = 6), legend.text = element_text(size = 6),
        legend.key.size = unit(3, "mm"), legend.position = "bottom") +
  guides(colour = guide_legend(nrow = 2))
w <- 89/25.4; h <- 80/25.4
ggsave("figure.pdf", p, width = w, height = h, device = "pdf")
ggsave("figure.png", p, width = w, height = h, dpi = 300)
