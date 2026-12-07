# Makes a SYNTHETIC test point pattern for the spatial template. Not data: a clustered pattern
# (Thomas process: 20 parent points, about 10 offspring each, s.d. 12 um) in a 500 x 400 um field,
# with two missing coordinates and one point outside the field (for the must-stop test).
set.seed(20261207)
par <- cbind(runif(20, 0, 500), runif(20, 0, 400)); k <- rpois(20, 10)
pts <- do.call(rbind, lapply(seq_len(20), function(i) cbind(par[i, 1] + rnorm(k[i], 0, 12), par[i, 2] + rnorm(k[i], 0, 12))))
pts <- pts[pts[, 1] >= 0 & pts[, 1] <= 500 & pts[, 2] >= 0 & pts[, 2] <= 400, ]
d <- data.frame(cell = sprintf("c%03d", seq_len(nrow(pts))), x_um = round(pts[, 1], 2), y_um = round(pts[, 2], 2))
d$x_um[3] <- NA; d$y_um[17] <- NA
write.csv(d, "test_clustered.csv", row.names = FALSE)
write.csv(rbind(d, data.frame(cell = "out", x_um = 650, y_um = 10)), "test_outside.csv", row.names = FALSE)
# full-precision coordinates (Voronoi areas must still be found) and points on one line (must stop)
set.seed(20261208)
write.csv(data.frame(x = runif(60, 0, 1), y = runif(60, 0, 1)), "test_precise.csv", row.names = FALSE)
write.csv(data.frame(x = 1:12, y = 5), "test_line.csv", row.names = FALSE)
