# Choices: repeated measures (4 ages/subject) -> compare sexes on per-subject mean
# distance_mm (independent units), Welch t-test + Wilcoxon check, Cohen's d, 95% CI.
# Panel a: subject means (points) + mean +/- 95% CI; panel b: mean +/- SE by age.
# Nature style: 183 mm wide, Helvetica/Arial ~6 pt, colour-blind-safe Okabe-Ito, PDF output.
d <- read.csv("orthodont.csv")
sm <- aggregate(distance_mm ~ subject + sex, d, mean)
f <- sm$distance_mm[sm$sex == "Female"]; m <- sm$distance_mm[sm$sex == "Male"]
tt <- t.test(m, f); wt <- suppressWarnings(wilcox.test(m, f))
sp <- sqrt(((length(m)-1)*var(m)+(length(f)-1)*var(f))/(length(m)+length(f)-2))
dd <- (mean(m)-mean(f))/sp
cat(sprintf("Welch t=%.2f df=%.1f p=%.4f; diff=%.2f [%.2f,%.2f]; Wilcoxon p=%.4f; d=%.2f\n",
  tt$statistic, tt$parameter, tt$p.value, diff(rev(tt$estimate)), tt$conf.int[1], tt$conf.int[2], wt$p.value, dd))
col <- c(Female = "#D55E00", Male = "#0072B2")
ptxt <- if (tt$p.value < 0.001) "P < 0.001" else sprintf("P = %.3f", tt$p.value)
set.seed(1)
pdf("figure.pdf", width = 183/25.4, height = 70/25.4, family = "Helvetica", useDingbats = FALSE)
op <- par(mfrow = c(1, 2), mar = c(3.2, 3.4, 1.6, 0.6), mgp = c(1.9, 0.5, 0), ps = 6,
          cex = 1, tcl = -0.25, lwd = 0.5, las = 1, bty = "l")
# a
plot(NA, xlim = c(0.4, 2.6), ylim = c(16, 31), xaxt = "n", xlab = "", ylab = "Mean distance per subject (mm)")
axis(1, 1:2, c(sprintf("Girls\n(n = %d)", length(f)), sprintf("Boys\n(n = %d)", length(m))), tick = TRUE, padj = 0.5)
for (i in 1:2) {
  v <- list(f, m)[[i]]; cl <- col[i]
  points(i + runif(length(v), -0.18, 0.18) - 0.0, v, pch = 16, cex = 0.7, col = adjustcolor(cl, 0.6))
  ci <- mean(v) + c(-1, 1) * qt(0.975, length(v)-1) * sd(v)/sqrt(length(v))
  segments(i + 0.3, ci[1], i + 0.3, ci[2], lwd = 1, col = "black")
  points(i + 0.3, mean(v), pch = 21, bg = "white", col = "black", cex = 0.9, lwd = 0.8)
}
segments(1, 29.2, 2, 29.2, lwd = 0.5); segments(c(1,2), 29.2, c(1,2), 28.7, lwd = 0.5)
text(1.5, 29.6, ptxt, cex = 1)
mtext("a", 3, 0.5, adj = -0.2, font = 2, cex = 8/6)
mtext(sprintf("Welch t-test on subject means; diff = %.1f mm (95%% CI %.1f to %.1f)", diff(rev(tt$estimate)), tt$conf.int[1], tt$conf.int[2]),
      3, 0.1, cex = 0.85, adj = 0)
# b
ag <- aggregate(distance_mm ~ sex + age_years, d, function(x) c(m = mean(x), se = sd(x)/sqrt(length(x))))
plot(NA, xlim = c(7.5, 14.5), ylim = c(20, 30), xaxt = "n", xlab = "Age (years)", ylab = "Distance (mm)")
axis(1, c(8, 10, 12, 14))
for (s in c("Female", "Male")) {
  a <- ag[ag$sex == s, ]; x <- a$age_years + ifelse(s == "Male", 0.1, -0.1)
  segments(x, a$distance_mm[, "m"] - a$distance_mm[, "se"], x, a$distance_mm[, "m"] + a$distance_mm[, "se"], col = col[s], lwd = 0.6)
  lines(x, a$distance_mm[, "m"], col = col[s], lwd = 1)
  points(x, a$distance_mm[, "m"], pch = 16, col = col[s], cex = 0.8)
}
text(8, 29.3, "Boys", col = col["Male"], adj = 0, cex = 1); text(8, 28, "Girls", col = col["Female"], adj = 0, cex = 1)
mtext("b", 3, 0.5, adj = -0.2, font = 2, cex = 8/6)
mtext("Mean ± s.e.m. by age", 3, 0.1, cex = 0.85, adj = 0)
dev.off()
stopifnot(file.exists("figure.pdf"))
