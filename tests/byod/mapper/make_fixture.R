# Makes a SYNTHETIC test point cloud for the mapper template. Not data: 400 points on a noisy
# circle in three features (Mapper with the PC1 lens must show one loop), 3 missing values.
set.seed(20261207)
th <- runif(400, 0, 2 * pi)
d <- data.frame(id = sprintf("p%03d", 1:400), g1 = cos(th) + rnorm(400, 0, 0.06), g2 = sin(th) + rnorm(400, 0, 0.06),
                g3 = rnorm(400, 0, 0.06), angle = round(th, 4))
d$g1[c(7, 99)] <- NA; d$angle[250] <- NA
write.csv(d, "test_circle.csv", row.names = FALSE)
# two well-separated Gaussian clouds with sparse tails (Mapper must show 2 main pieces)
set.seed(20261208)
two <- data.frame(u = c(rnorm(200, 0, 0.5), rnorm(200, 6, 0.5)), v = c(rnorm(200, 0, 0.5), rnorm(200, 0, 0.5)))
write.csv(two, "test_two_clouds.csv", row.names = FALSE)
