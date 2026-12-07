# Makes a SYNTHETIC test data set for the pk template. Not data: 6 subjects given 300 mg by mouth,
# concentrations from a one-compartment model (ka 1.2/h, ke 0.15/h, V 40 L) with 10 % noise,
# two missing values, and one subject sampled too briefly for a terminal phase.
set.seed(20261207)
tt <- c(0, 0.5, 1, 2, 3, 4, 6, 8, 12, 24)
d <- do.call(rbind, lapply(1:6, function(i) { ka <- 1.2 * exp(rnorm(1, 0, 0.2)); ke <- 0.15 * exp(rnorm(1, 0, 0.2)); V <- 40 * exp(rnorm(1, 0, 0.15))
  t <- if (i == 6) tt[1:5] else tt
  data.frame(patient = sprintf("P%02d", i), hours = t, conc_ug_ml = round(300 / V * ka / (ka - ke) * (exp(-ke * t) - exp(-ka * t)) * exp(rnorm(length(t), 0, 0.1)), 3), dose_mg = 300) }))
d$conc_ug_ml[c(4, 27)] <- NA
write.csv(d, "test_oral.csv", row.names = FALSE)
