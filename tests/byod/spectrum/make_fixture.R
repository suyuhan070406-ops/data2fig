## Synthetic test signals for the spectrum template (not data): 20 s at 250 Hz, a 7 Hz rhythm and a
## 50 Hz mains line in noise; the second file has one missing value, which leaves a gap and must stop.
set.seed(20261207)
t <- seq(0, 20 - 1 / 250, by = 1 / 250)
v <- round(0.4 * sin(2 * pi * 7 * t) + 0.1 * sin(2 * pi * 50 * t) + stats::rnorm(length(t), 0, 0.2), 5)
d <- data.frame(`t (s)` = round(t, 6), `signal mV` = v, check.names = FALSE)
write.csv(d, "test_tremor.csv", row.names = FALSE)
d$`signal mV`[1001] <- NA
write.csv(d, "test_gap.csv", row.names = FALSE)
