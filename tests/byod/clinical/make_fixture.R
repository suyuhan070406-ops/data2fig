## Synthetic test files for the waterfall/swimmer template (not data): 12 patients with a given best response,
## and a copy with one patient entered twice, which must stop.
set.seed(20261207)
d <- data.frame(id = sprintf("S%02d", 1:12), pct = c(-100, -72, -45, -31, -10, 0, 5, 12, 19, 25, 48, -20),
                weeks = c(80, 66, 51, 40, 30, 22, 18, 14, 12, 8, 6, 26), on_drug = c(1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1),
                bor = c("CR", "PR", "PR", "PR", "SD", "SD", "SD", "SD", "SD", "PD", "PD", "PD"))
write.csv(d, "test_response.csv", row.names = FALSE)
write.csv(rbind(d, d[3, ]), "test_response_dup.csv", row.names = FALSE)
