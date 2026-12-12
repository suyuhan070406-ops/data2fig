
## Must PASS: the figure code leaves out the cells above 150 um2 but says so with exclude_rows(),
## so the data-fidelity check accepts the table and records the reason in the provenance file.
d <- read.csv(DATA_FILE)
keep <- d$cell_area_um2 <= 150
exclude_rows(sum(!keep), "cells above 150 um2 (outside the calibrated range)")
d <- d[keep, ]
p <- ggplot(d, aes(group, cell_area_um2)) +
  geom_point(size = 0.8, shape = 16, colour = nature_pal[["blue"]], position = position_jitter(width = 0.15, height = 0, seed = 1)) +
  labs(x = "Group", y = "Cell area (um2)") + theme_nature()
nature_check(p, 89, 60)
save_nature(p, "edge_fidelity_declared", 89, 60)
write_source(d, file.path("nature_figures", "edge_fidelity_declared_source_data.csv"))
