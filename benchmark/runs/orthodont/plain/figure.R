library(ggplot2)
d <- read.csv("orthodont.csv", stringsAsFactors = FALSE)
d$sex <- factor(d$sex, levels = c("Female", "Male"))
dir.create("output", showWarnings = FALSE)

# Subject-level means (4 repeated measures per child -> avoid pseudo-replication)
sm <- aggregate(distance_mm ~ subject + sex, d, mean)
tt <- t.test(distance_mm ~ sex, data = sm)
wt <- wilcox.test(distance_mm ~ sex, data = sm, exact = FALSE)
n <- table(sm$sex)
ptxt <- if (tt$p.value < 0.001) "P < 0.001" else sprintf("P = %.3f", tt$p.value)
message(sprintf("Welch t = %.2f, df = %.1f, p = %.4g; Wilcoxon p = %.4g; diff = %.2f mm",
                tt$statistic, tt$parameter, tt$p.value, wt$p.value,
                diff(rev(tt$estimate))))

cols <- c(Female = "#D55E00", Male = "#0072B2")
base <- 6
th <- theme_classic(base_size = base, base_family = "sans") +
  theme(axis.line = element_line(linewidth = 0.25),
        axis.ticks = element_line(linewidth = 0.25),
        axis.text = element_text(size = 6, colour = "black"),
        axis.title = element_text(size = 7),
        legend.position = "none",
        plot.title = element_text(size = 8, face = "bold", hjust = 0))

# a: trajectories
ms <- aggregate(distance_mm ~ sex + age_years, d, mean)
pa <- ggplot(d, aes(age_years, distance_mm, colour = sex)) +
  geom_line(aes(group = subject), linewidth = 0.2, alpha = 0.35) +
  geom_line(data = ms, linewidth = 0.9) +
  geom_point(data = ms, size = 1.6) +
  scale_colour_manual(values = cols) +
  scale_x_continuous(breaks = c(8, 10, 12, 14)) +
  annotate("text", x = 8, y = 31.5, label = "Male", colour = cols["Male"], size = 2.5, hjust = 0, fontface = "bold") +
  annotate("text", x = 8, y = 18.8, label = "Female", colour = cols["Female"], size = 2.5, hjust = 0, fontface = "bold") +
  labs(x = "Age (years)", y = "Distance (mm)", title = "a") + th

# b: subject means
ytop <- max(sm$distance_mm) + 1.2
pb <- ggplot(sm, aes(sex, distance_mm)) +
  geom_boxplot(aes(colour = sex), width = 0.45, outlier.shape = NA, linewidth = 0.3, fill = NA) +
  geom_jitter(aes(colour = sex), width = 0.12, size = 1, alpha = 0.8) +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 2, fill = "white", colour = "black", stroke = 0.4) +
  annotate("segment", x = 1, xend = 2, y = ytop, yend = ytop, linewidth = 0.25) +
  annotate("text", x = 1.5, y = ytop + 0.2, label = ptxt, size = 2.5, vjust = 0) +
  scale_colour_manual(values = cols) +
  scale_x_discrete(labels = c(paste0("Female\n(n = ", n[1], ")"), paste0("Male\n(n = ", n[2], ")"))) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.12))) +
  labs(x = NULL, y = "Mean distance per child (mm)", title = "b") + th

save_fig <- function(file, dev) {
  w <- 120 / 25.4; h <- 70 / 25.4
  # patchwork-free side-by-side layout via grid
  if (dev == "pdf") grDevices::pdf(file, width = w, height = h, family = "Helvetica")
  else ragg::agg_png(file, width = w, height = h, units = "in", res = 600)
  grid::grid.newpage()
  grid::pushViewport(grid::viewport(layout = grid::grid.layout(1, 2, widths = grid::unit(c(1.15, 1), "null"))))
  print(pa, vp = grid::viewport(layout.pos.col = 1))
  print(pb, vp = grid::viewport(layout.pos.col = 2))
  grDevices::dev.off()
}
save_fig("output/figure.pdf", "pdf")
save_fig("output/figure.png", "png")
