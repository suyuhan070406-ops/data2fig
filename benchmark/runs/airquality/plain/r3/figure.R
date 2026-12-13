# Choices: Nature single column = 89 mm wide; Arial-like sans (Helvetica fallback), 7 pt text, 5 pt ticks.
# Ozone (ppb, y) vs temperature (F, x); NA rows dropped; OLS line with 95% CI band (lm).
# Colourblind-safe colours (Okabe-Ito). Output: figure.pdf (vector) and figure.png (300 dpi).
library(ggplot2)
d <- read.csv("airquality.csv")
d <- d[complete.cases(d$ozone_ppb, d$temp_f), ]
p <- ggplot(d, aes(temp_f, ozone_ppb)) +
  geom_point(size = 0.8, alpha = 0.7, colour = "#0072B2", stroke = 0) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "#D55E00", fill = "#D55E00",
              alpha = 0.2, linewidth = 0.5) +
  labs(x = "Temperature (°F)", y = "Ozone (ppb)") +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7),
        axis.line = element_line(linewidth = 0.25),
        axis.ticks = element_line(linewidth = 0.25))
w <- 89 / 25.4; h <- 70 / 25.4
ggsave("figure.pdf", p, width = w, height = h)
ggsave("figure.png", p, width = w, height = h, dpi = 300)
