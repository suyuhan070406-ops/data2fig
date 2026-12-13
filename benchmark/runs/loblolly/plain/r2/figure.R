# Choices: loblolly.csv = height (ft) vs age (yr) for 14 seed sources, one tree per source/age.
# Height converted to metres (SI). One small panel per seed source (14 lines are not
# distinguishable by colour), shared axes, ordered by final height. Single colour (Okabe-Ito blue).
# Nature style: 183 mm wide (double column), Arial/Helvetica 7 pt text, 5 pt ticks, no gridlines/title.
# Saved as figure.pdf (vector) and figure.png (300 dpi).
library(ggplot2)
d <- read.csv("loblolly.csv")
d$height_m <- d$height_ft * 0.3048
ord <- tapply(d$height_m, d$seed_source, max)
d$seed_source <- factor(d$seed_source, levels = names(sort(ord)))
fam <- "Helvetica"  # Arial-metric standard PDF font; cairo not available here
p <- ggplot(d, aes(age_years, height_m)) +
  geom_line(colour = "#0072B2", linewidth = 0.4) +
  geom_point(colour = "#0072B2", size = 0.7) +
  facet_wrap(~seed_source, nrow = 3) +
  scale_x_continuous(breaks = c(5, 15, 25)) +
  labs(x = "Age (years)", y = "Height (m)") +
  theme_classic(base_size = 7, base_family = fam) +
  theme(strip.background = element_blank(),
        strip.text = element_text(size = 7, face = "bold"),
        axis.text = element_text(size = 5, colour = "black"),
        axis.title = element_text(size = 7),
        axis.line = element_line(linewidth = 0.25),
        axis.ticks = element_line(linewidth = 0.25))
w <- 183/25.4; h <- 100/25.4
ggsave("figure.pdf", p, width = w, height = h, device = "pdf")
if (requireNamespace("ragg", quietly = TRUE)) ggsave("figure.png", p, width = w, height = h, dpi = 300, device = ragg::agg_png)
