## Generates SYNTHETIC test fixtures for byod_xrd (not measured data).
args <- commandArgs(TRUE); out <- args[1]
set.seed(2212)
lam <- 1.5406; a <- 5.431
hkl <- list(c(1,1,1), c(2,2,0), c(3,1,1), c(4,0,0), c(3,3,1), c(4,2,2))
rel <- c(100, 55, 30, 6, 11, 12)
d <- vapply(hkl, function(v) a / sqrt(sum(v^2)), 0)
tt <- 2 * asin(lam / (2 * d)) * 180 / pi
x <- seq(20, 90, by = 0.02)
pv <- function(x, c, w, eta = 0.5) {
  g <- exp(-4 * log(2) * ((x - c) / w)^2); l <- 1 / (1 + 4 * ((x - c) / w)^2); eta * l + (1 - eta) * g }
sig <- 120 + 900 * exp(-(x - 20) / 12)
for (i in seq_along(tt)) sig <- sig + 8000 * rel[i] / 100 * pv(x, tt[i], 0.12 + 0.002 * tt[i])
y <- rpois(length(x), sig)
writeLines(c("# SYNTHETIC TEST FIXTURE - not measured data (data2fig byod_xrd test only)",
             "# 2theta(deg) intensity(counts)",
             sprintf("%.2f %d", x, y)), file.path(out, "test_pattern.xy"))
write.csv(data.frame(two_theta = sprintf("%.2f", x), counts = y), file.path(out, "test_pattern.csv"),
          row.names = FALSE, quote = FALSE)
lab <- vapply(hkl, paste, "", collapse = " ")
write.csv(data.frame(two_theta = sprintf("%.3f", tt), intensity = rel, hkl = paste0("(", lab, ")")),
          file.path(out, "test_peaklist.csv"), row.names = FALSE)
write.csv(data.frame(d = sprintf("%.4f", d), intensity = rel, hkl = vapply(hkl, paste, "", collapse = "")),
          file.path(out, "test_peaklist_d.csv"), row.names = FALSE)
