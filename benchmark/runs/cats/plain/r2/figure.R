# Choices: Nature single column = 89 mm wide, 70 mm tall; Helvetica/Arial-like sans, 7 pt text (5 pt min);
# scatter of heart weight (g) vs body weight (kg), colour by sex (Okabe-Ito, colour-blind safe) with
# per-sex linear fits; units on axes; saved as editable vector PDF (fonts not outlined) plus 300 dpi PNG.
library(ggplot2)
d <- read.csv("cats.csv")
d$sex <- factor(d$sex, levels = c("F", "M"), labels = c("Female", "Male"))
cols <- c(Female = "#D55E00", Male = "#0072B2")
p <- ggplot(d, aes(body_kg, heart_g, colour = sex, shape = sex)) +
  geom_point(size = 1.2, alpha = 0.8, stroke = 0.3) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.5) +
  scale_colour_manual(values = cols) +
  scale_shape_manual(values = c(Female = 16, Male = 17)) +
  labs(x = "Body weight (kg)", y = "Heart weight (g)", colour = NULL, shape = NULL) +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7),
        axis.line = element_line(linewidth = 0.25),
        axis.ticks = element_line(linewidth = 0.25),
        legend.text = element_text(size = 6),
        legend.position = c(0.15, 0.9),
        legend.key.size = unit(3, "mm"),
        legend.background = element_blank())
w <- 89 / 25.4; h <- 70 / 25.4
ggsave("figure.pdf", p, width = w, height = h, device = "pdf")
ggsave("figure.png", p, width = w, height = h, dpi = 300, device = "png")
