# Makes SYNTHETIC test fixtures for the tda_persistence template. Not data: points sampled from
# simple shapes with noise, to check that the template finds the loops and the void it should.
set.seed(20261207)
# two loops of different size side by side (2 features, micrometres), 600 points, 4 missing values
a <- runif(360, 0, 2 * pi); b <- runif(240, 0, 2 * pi)
two <- data.frame(id = sprintf("p%03d", 1:600),
                  x_um = c(10 * cos(a), 26 + 6 * cos(b)) + rnorm(600, 0, 0.6),
                  y_um = c(10 * sin(a), 6 * sin(b)) + rnorm(600, 0, 0.6))
two$x_um[c(5, 77)] <- NA; two$y_um[c(300, 511)] <- NA
write.csv(two, "test_two_loops.csv", row.names = FALSE)
# a sphere in three features (one void, H2), 150 points
u <- matrix(rnorm(450), 150); u <- u / sqrt(rowSums(u^2))
sph <- data.frame(id = sprintf("s%03d", 1:150), f1 = u[, 1] + rnorm(150, 0, 0.03), f2 = u[, 2] + rnorm(150, 0, 0.03),
                  f3 = u[, 3] + rnorm(150, 0, 0.03), shell = ifelse(u[, 3] > 0, "upper", "lower"))
write.csv(sph, "test_sphere.csv", row.names = FALSE)
