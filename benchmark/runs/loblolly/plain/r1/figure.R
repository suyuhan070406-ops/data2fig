# Choices: Nature single-column width (89 mm), Arial/Helvetica 7 pt text (5 pt min),
# one line+point per seed source (14 sources in a viridis-type sequential palette, since
# seed source is an ID), height converted ft -> m is NOT done: kept in original ft units.
# Saved as editable PDF (pdf device) plus 300 dpi PNG. Seed source ordered by numeric value.
library(ggplot2)
d <- read.csv("loblolly.csv", stringsAsFactors = FALSE)
d$seed_source <- factor(d$seed_source, levels = sort(unique(as.numeric(d$seed_source))))
n <- nlevels(d$seed_source)
p <- ggplot(d, aes(age_years, height_ft, group = seed_source, colour = seed_source)) +
  geom_line(linewidth = 0.35) + geom_point(size = 0.7) +
  scale_colour_viridis_d(option = "turbo", name = "Seed source") +
  scale_x_continuous(breaks = unique(d$age_years)) +
  labs(x = "Age (years)", y = "Height (ft)") +
  guides(colour = guide_legend(ncol = 2, keywidth = 0.4, keyheight = 0.4)) +
  theme_classic(base_size = 7, base_family = "Helvetica") +
  theme(text = element_text(size = 7), axis.text = element_text(size = 6, colour = "black"),
        legend.text = element_text(size = 5.5), legend.title = element_text(size = 6),
        axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25))
w <- 89/25.4; h <- 70/25.4
ggsave("figure.pdf", p, width = w, height = h, device = "pdf")
ggsave("figure.png", p, width = w, height = h, dpi = 300)
