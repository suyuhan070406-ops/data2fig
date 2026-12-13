library(ggplot2)
d <- read.csv("cats.csv")
d$sex <- factor(d$sex, levels = c("F", "M"), labels = c("Female", "Male"))
dir.create("output", showWarnings = FALSE)

cols <- c(Female = "#D55E00", Male = "#0072B2")
shp  <- c(Female = 16, Male = 17)

p <- ggplot(d, aes(body_kg, heart_g, colour = sex, shape = sex, fill = sex)) +
  geom_point(size = 1.1, alpha = 0.75, stroke = 0.3) +
  geom_smooth(method = "lm", formula = y ~ x, linewidth = 0.5, alpha = 0.15, colour = NA) +
  geom_smooth(method = "lm", formula = y ~ x, linewidth = 0.5, se = FALSE) +
  scale_colour_manual(values = cols) + scale_fill_manual(values = cols) +
  scale_shape_manual(values = shp) +
  labs(x = "Body weight (kg)", y = "Heart weight (g)", colour = NULL, shape = NULL, fill = NULL) +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(text = element_text(size = 7, colour = "black"),
        axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7),
        axis.line = element_line(linewidth = 0.25),
        axis.ticks = element_line(linewidth = 0.25),
        legend.text = element_text(size = 6),
        legend.position = c(0.2, 0.9),
        legend.key.size = unit(3, "mm"),
        legend.background = element_blank(),
        plot.margin = margin(3, 3, 3, 3))

w <- 89 / 25.4; h <- 70 / 25.4
pdf("output/figure.pdf", width = w, height = h, family = "Helvetica")
print(p); invisible(dev.off())
ragg::agg_png("output/figure.png", width = w, height = h, units = "in", res = 600)
print(p); invisible(dev.off())
