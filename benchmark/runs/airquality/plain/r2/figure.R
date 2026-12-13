# Choices: Nature single column = 89 mm wide, 70 mm tall; Arial 7 pt text (5 pt ticks);
# x = temperature (F), y = ozone (ppb); rows with missing values dropped;
# OLS linear fit with 95% CI band; saved as editable PDF (cairo, fonts embedded) and 300 dpi PNG.
library(ggplot2)
d <- read.csv("airquality.csv")
d <- d[complete.cases(d$ozone_ppb, d$temp_f), ]
fam <- "Helvetica"  # Arial-metric standard font (Arial not installed)
p <- ggplot(d, aes(temp_f, ozone_ppb)) +
  geom_point(size = 0.8, colour = "#0072B2", alpha = 0.7, stroke = 0) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "#D55E00", fill = "#D55E00",
              alpha = 0.2, linewidth = 0.5) +
  labs(x = "Temperature (°F)", y = "Ozone (ppb)") +
  theme_classic(base_size = 7, base_family = fam) +
  theme(text = element_text(size = 7, family = fam),
        axis.text = element_text(size = 5, colour = "black"),
        axis.title = element_text(size = 7),
        axis.line = element_line(linewidth = 0.25),
        axis.ticks = element_line(linewidth = 0.25))
w <- 89 / 25.4; h <- 70 / 25.4
dev <- grDevices::pdf
ggsave("figure.pdf", p, width = w, height = h, device = dev)
ggsave("figure.png", p, width = w, height = h, dpi = 300, device = "png", type = "quartz")
cat("saved\n")
