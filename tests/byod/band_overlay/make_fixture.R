# Makes SYNTHETIC test fixtures for the band_overlay template. Not data: smooth made-up
# curves plus seeded random noise. Run from this folder: Rscript make_fixture.R
set.seed(20261206)
angle <- seq(0, 360, by = 5); th <- angle * pi / 180
riders <- sprintf("R%02d", 1:8)
rows <- list()
for (r in riders) {
  a <- rnorm(1, 1, 0.12); ph <- rnorm(1, 0, 0.12)          # each rider: own size and timing
  eff   <- a * (250 * sin(th + ph) + 60 * sin(2 * th)) - 30
  ineff <- a * (90 * cos(th + ph) + 40) + 20 * sin(3 * th)
  total <- sqrt(eff^2 + ineff^2)                            # magnitude: never negative
  for (s in c("effective", "ineffective", "total")) {
    v <- switch(s, effective = eff, ineffective = ineff, total = total) + rnorm(length(th), 0, 12)
    rows[[length(rows) + 1]] <- data.frame(rider = r, component = s, crank_deg = angle, force_N = round(v, 1))
  }
}
d <- do.call(rbind, rows)
d$force_N[c(17, 400, 1201)] <- NA                           # three missing values
write.csv(d, "test_pedal_force.csv", row.names = FALSE)
# five components: one more curve than the template allows (must stop)
d5 <- rbind(d, transform(d[d$component == "effective", ], component = "left"),
               transform(d[d$component == "ineffective", ], component = "right"))
write.csv(d5, "test_five_curves.csv", row.names = FALSE)
