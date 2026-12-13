# Choices: Nature single column = 89 mm wide (height 80 mm); 6 pt text (Helvetica/Arial-like sans),
# 7 pt axis titles; points = daily observations (rows with NA dropped); line = OLS fit with 95% CI band;
# colour-blind-safe Okabe-Ito colours; saved as editable PDF (vector) and 300 dpi PNG.
library(ggplot2)
d <- read.csv("airquality.csv")
d <- d[complete.cases(d$ozone_ppb, d$temp_f), ]
fit <- lm(ozone_ppb ~ temp_f, data = d)
r2 <- summary(fit)$r.squared
lab <- sprintf("n = %d, R² = %.2f", nrow(d), r2)
p <- ggplot(d, aes(temp_f, ozone_ppb)) +
  geom_point(size = 0.9, alpha = 0.7, colour = "#0072B2", stroke = 0) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "#D55E00", fill = "#D55E00",
              alpha = 0.2, linewidth = 0.5) +
  annotate("text", x = min(d$temp_f), y = max(d$ozone_ppb), label = lab,
           hjust = 0, vjust = 1, size = 6 / .pt) +
  labs(x = "Temperature (°F)", y = "Ozone (ppb)") +
  theme_classic(base_size = 6, base_family = "sans") +
  theme(axis.title = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"),
        axis.line = element_line(linewidth = 0.35), axis.ticks = element_line(linewidth = 0.35))
w <- 89 / 25.4; h <- 80 / 25.4
ggsave("figure.pdf", p, width = w, height = h, device = "pdf")
ggsave("figure.png", p, width = w, height = h, dpi = 300)
stopifnot(file.exists("figure.pdf"), file.exists("figure.png"))
