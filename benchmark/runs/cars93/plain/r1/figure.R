# Choices: Nature single column = 89 mm wide; 7 pt Arial-like sans text (Helvetica fallback);
# Okabe-Ito colour-blind-safe palette; one OLS line per vehicle type (colour-matched)
# plus no CI ribbon for clarity; points small and semi-transparent; PDF (editable text) output.
library(ggplot2)
d <- read.csv("cars93.csv")
d$type <- factor(d$type)
pal <- c("#0072B2","#E69F00","#009E73","#D55E00","#CC79A7","#56B4E9","#000000")[seq_len(nlevels(d$type))]
p <- ggplot(d, aes(horsepower, price_usd_k, colour = type)) +
  geom_point(size = 0.9, alpha = 0.8, stroke = 0) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 0.5) +
  scale_colour_manual(values = pal, name = "Vehicle type") +
  labs(x = "Horsepower (hp)", y = "Price (US$ thousand)") +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        legend.key.size = unit(3, "mm"), legend.title = element_text(size = 7),
        legend.text = element_text(size = 6), text = element_text(size = 7))
ggsave("figure.pdf", p, width = 89, height = 70, units = "mm", device = "pdf")
ggsave("figure.png", p, width = 89, height = 70, units = "mm", dpi = 300, device = "png")
