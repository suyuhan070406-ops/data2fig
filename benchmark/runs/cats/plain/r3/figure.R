# Choices: Nature single column = 89 mm wide (height 80 mm); Arial/Helvetica 7 pt text
# (5-7 pt range); scatter of heart weight (g) vs body weight (kg), coloured by sex with
# colour-blind-safe Okabe-Ito colours plus different point shapes; per-sex linear fits
# (no SE band); saved as editable PDF (cairo_pdf) and 300 dpi PNG. No title (caption goes in legend text).
library(ggplot2)
d <- read.csv("cats.csv")
d$sex <- factor(d$sex, levels = c("F", "M"), labels = c("Female", "Male"))
d <- d[complete.cases(d$body_kg, d$heart_g, d$sex), ]
fam <- "Helvetica"  # Arial-metric standard PDF font, always available
p <- ggplot(d, aes(body_kg, heart_g, colour = sex, shape = sex)) +
  geom_point(size = 1.2, alpha = 0.85, stroke = 0.4) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.5) +
  scale_colour_manual(values = c(Female = "#D55E00", Male = "#0072B2")) +
  scale_shape_manual(values = c(Female = 16, Male = 17)) +
  labs(x = "Body weight (kg)", y = "Heart weight (g)", colour = NULL, shape = NULL) +
  theme_classic(base_size = 7, base_family = fam) +
  theme(text = element_text(size = 7, family = fam),
        axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7),
        axis.line = element_line(linewidth = 0.25),
        axis.ticks = element_line(linewidth = 0.25),
        legend.position = c(0.15, 0.9),
        legend.text = element_text(size = 6),
        legend.key.size = unit(3, "mm"),
        legend.background = element_blank())
w <- 89 / 25.4; h <- 80 / 25.4
dev_pdf <- pdf
ggsave("figure.pdf", p, width = w, height = h, device = dev_pdf)
png("figure.png", width = w, height = h, units = "in", res = 300); print(p); invisible(dev.off())
