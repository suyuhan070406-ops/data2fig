
## Broken on purpose: the figure code multiplies every value by 1.1 before drawing and writes the
## changed values as its source data. The kit must stop (D2F-E4006: rows that are not rows of
## the file) and remove the saved figure.
d <- read.csv(DATA_FILE)
d$cell_area_um2 <- d$cell_area_um2 * 1.1
p <- ggplot(d, aes(group, cell_area_um2)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]], position = position_jitter(width = 0.15, height = 0, seed = 1)) +
  labs(x = "Group", y = "Cell area (um2)") + theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_fidelity_changed", 89, 60)
write_source(d, file.path("nature_figures", "broken_fidelity_changed_source_data.csv"))
