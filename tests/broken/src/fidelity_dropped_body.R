
## Broken on purpose: the figure code quietly leaves out the 13 cells above 150 um2 and writes
## the remaining rows as its source data. The kit compares that table with the file on its own
## and must stop (D2F-E4006, data fidelity) and remove the saved figure.
d <- read.csv(DATA_FILE)
d <- d[d$cell_area_um2 <= 150, ]
p <- ggplot(d, aes(group, cell_area_um2)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]], position = position_jitter(width = 0.15, height = 0, seed = 1)) +
  labs(x = "Group", y = "Cell area (um2)") + theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_fidelity_dropped", 89, 60)
write_source(d, file.path("nature_figures", "broken_fidelity_dropped_source_data.csv"))
