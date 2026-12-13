# Choices: Nature single column = 89 mm wide, 70 mm high; Helvetica/Arial-like sans, 7 pt text (5-7 pt range);
# x = body weight (kg), y = heart weight (g); colour = sex using colour-blind-safe Okabe-Ito palette
# plus distinct point shapes; per-sex linear fits with 95% CI; saved as vector PDF (figure.pdf) and 300 dpi PNG.
library(ggplot2)
d <- read.csv("cats.csv")
d$sex <- factor(d$sex, levels = c("F", "M"), labels = c("Female", "Male"))
cols <- c(Female = "#D55E00", Male = "#0072B2")
p <- ggplot(d, aes(body_kg, heart_g, colour = sex, fill = sex, shape = sex)) +
  geom_point(size = 1.2, alpha = 0.8, stroke = 0.3) +
  geom_smooth(method = "lm", formula = y ~ x, linewidth = 0.5, alpha = 0.15, colour = NA) +
  geom_smooth(method = "lm", formula = y ~ x, linewidth = 0.5, se = FALSE) +
  scale_colour_manual(values = cols) + scale_fill_manual(values = cols) +
  scale_shape_manual(values = c(16, 17)) +
  labs(x = "Body weight (kg)", y = "Heart weight (g)", colour = NULL, fill = NULL, shape = NULL) +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(text = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"),
        axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        legend.position = c(0.18, 0.88), legend.key.size = unit(3, "mm"),
        legend.text = element_text(size = 6), legend.background = element_blank())
ggsave("figure.pdf", p, width = 89, height = 70, units = "mm", device = "pdf")
ggsave("figure.png", p, width = 89, height = 70, units = "mm", dpi = 300)
