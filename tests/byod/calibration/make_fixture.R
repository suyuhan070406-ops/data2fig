## Synthetic test data for the calibration template (not data): 400 made-up patients whose
## predicted risks are too extreme (an overfitted model) and stay below about 40%, with two
## rows that must be excluded (a missing risk and a non-numeric outcome).
set.seed(20261207)
n <- 400; lp_true <- rnorm(n, -2, 0.7); died <- rbinom(n, 1, plogis(lp_true))
risk <- signif(plogis(-2.2 + 1.6 * (lp_true + 2)), 6)             # slope about 1/1.6 against the truth
d <- data.frame(`patient id` = sprintf("P%03d", seq_len(n)), risk = risk, died = as.character(died), check.names = FALSE)
d$risk[7] <- NA; d$died[11] <- "unknown"
write.csv(d, "test_overfit.csv", row.names = FALSE)
