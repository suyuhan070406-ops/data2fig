library(ggplot2)
d <- read.csv("loblolly.csv", colClasses = c(seed_source = "character"))
d$height_m <- d$height_ft * 0.3048
# order sources by final height
fin <- tapply(d$height_m, d$seed_source, max)
d$seed_source <- factor(d$seed_source, levels = names(sort(fin, decreasing = TRUE)))
n <- nlevels(d$seed_source)
cols <- colorRampPalette(c("#CC79A7","#D55E00","#E69F00","#009E73","#56B4E9","#0072B2"))(n)

p <- ggplot(d, aes(age_years, height_m, group = seed_source, colour = seed_source)) +
  geom_line(linewidth = 0.35) +
  geom_point(size = 0.7) +
  scale_colour_manual(values = cols, name = "Seed source") +
  scale_x_continuous(breaks = c(3, 5, 10, 15, 20, 25), expand = expansion(mult = c(0.03, 0.05))) +
  labs(x = "Age (years)", y = "Height (m)") +
  guides(colour = guide_legend(ncol = 1, keywidth = unit(3, "mm"), keyheight = unit(2.6, "mm"))) +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(
    axis.line = element_line(linewidth = 0.25),
    axis.ticks = element_line(linewidth = 0.25),
    axis.text = element_text(size = 6, colour = "black"),
    axis.title = element_text(size = 7),
    legend.title = element_text(size = 6),
    legend.text = element_text(size = 5.5),
    legend.key.size = unit(2.6, "mm"),
    plot.margin = margin(3, 3, 3, 3)
  )

dir.create("output", showWarnings = FALSE)
w <- 89 / 25.4; h <- 70 / 25.4
ggsave("output/figure.pdf", p, width = w, height = h, device = "pdf")
ggsave("output/figure.png", p, width = w, height = h, dpi = 600, device = ragg::agg_png)
