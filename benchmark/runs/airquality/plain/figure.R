library(ggplot2)
d <- read.csv("airquality.csv")
d <- d[complete.cases(d$ozone_ppb, d$temp_f), ]
fit <- lm(ozone_ppb ~ temp_f, data = d)
r2 <- summary(fit)$r.squared
dir.create("output", showWarnings = FALSE)
p <- ggplot(d, aes(temp_f, ozone_ppb)) +
  geom_point(size = 0.9, alpha = 0.7, colour = "#0072B2", stroke = 0) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "#D55E00",
              fill = "#D55E00", alpha = 0.2, linewidth = 0.5) +
  annotate("text", x = 57, y = 168, hjust = 0, size = 5 / .pt,
           label = sprintf("italic(R)^2 == %.2f", r2), parse = TRUE) +
  labs(x = "Temperature (°F)", y = "Ozone (ppb)") +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(axis.line = element_line(linewidth = 0.25),
        axis.ticks = element_line(linewidth = 0.25),
        text = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"))
w <- 89 / 25.4; h <- 70 / 25.4
ggsave("output/figure.pdf", p, width = w, height = h, device = "pdf")
ggsave("output/figure.png", p, width = w, height = h, dpi = 600)
