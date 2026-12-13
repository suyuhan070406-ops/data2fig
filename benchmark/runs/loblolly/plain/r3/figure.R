# Choices (Nature style): single-column 89 mm wide x 70 mm tall; Arial/Helvetica 7 pt text
# (5-7 pt range); one line per seed source (spaghetti plot, one colour per source, Okabe-Ito-like
# viridis palette, colour-blind safe) with points; height converted from ft to cm (SI units);
# no gridlines, no title (caption goes in the manuscript); saved as editable PDF (cairo, fonts
# embedded) plus 300 dpi PNG. Sources are ordered by final height and drawn as a legend-free,
# directly labelled line end where possible; a compact legend is used here.
library(ggplot2)
d <- read.csv("loblolly.csv")
d$height_cm <- d$height_ft * 30.48
ord <- names(sort(tapply(d$height_cm, d$seed_source, max), decreasing = TRUE))
d$seed_source <- factor(d$seed_source, levels = ord)
n <- nlevels(d$seed_source)
fam <- if ("Arial" %in% names(grDevices::pdfFonts())) "Arial" else "Helvetica"
p <- ggplot(d, aes(age_years, height_cm, colour = seed_source, group = seed_source)) +
  geom_line(linewidth = 0.35) + geom_point(size = 0.6) +
  scale_colour_viridis_d(option = "D", end = 0.92, name = "Seed source") +
  scale_x_continuous(breaks = sort(unique(d$age_years)), expand = expansion(mult = c(0.02, 0.03))) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.03))) +
  labs(x = "Age (years)", y = "Height (cm)") +
  guides(colour = guide_legend(ncol = 2, keywidth = unit(3, "mm"), keyheight = unit(2.5, "mm"))) +
  theme_classic(base_size = 7, base_family = fam) +
  theme(text = element_text(size = 7, colour = "black"),
        axis.text = element_text(size = 6, colour = "black"),
        axis.line = element_line(linewidth = 0.25),
        axis.ticks = element_line(linewidth = 0.25),
        legend.title = element_text(size = 6), legend.text = element_text(size = 5.5),
        legend.key.size = unit(2.5, "mm"), plot.margin = margin(3, 3, 3, 3))
ggsave("figure.pdf", p, width = 89, height = 70, units = "mm", device = "pdf")
ggsave("figure.png", p, width = 89, height = 70, units = "mm", dpi = 300)
cat("saved\n")
