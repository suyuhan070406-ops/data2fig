# Nature-style figure: CO2 uptake, chilled vs nonchilled plants
d <- read.csv("co2.csv", stringsAsFactors = FALSE)
dir.create("output", showWarnings = FALSE)

# Unit of analysis = plant (7 repeated CO2 concentrations per plant), n = 6 per group
pm <- aggregate(uptake ~ plant + treatment + origin, data = d, FUN = mean)
pm$treatment <- factor(pm$treatment, levels = c("nonchilled", "chilled"))
tt <- t.test(uptake ~ treatment, data = pm)  # Welch
wt <- suppressWarnings(wilcox.test(uptake ~ treatment, data = pm, exact = TRUE))
p <- tt$p.value
ptxt <- if (p < 0.001) "P < 0.001" else sprintf("P = %.3f", p)
cat(sprintf("Welch t = %.2f, df = %.1f, %s; Wilcoxon P = %.3f\n",
            tt$statistic, tt$parameter, ptxt, wt$p.value))

cols <- c(nonchilled = "#0072B2", chilled = "#D55E00")
pch  <- c(Quebec = 16, Mississippi = 17)

draw <- function() {
  par(mar = c(3.2, 3.4, 1.2, 0.8), mgp = c(2.1, 0.6, 0), tcl = -0.25,
      family = "sans", cex = 1, ps = 7, lwd = 0.5, las = 1, bty = "l")
  plot(NA, xlim = c(0.5, 2.5), ylim = c(0, 45), xaxt = "n", xlab = "",
       ylab = expression("CO"[2]*" uptake (" * mu * "mol m"^-2 * " s"^-1 * ")"))
  axis(1, at = 1:2, labels = c("Nonchilled", "Chilled"), lwd = 0.5)
  set.seed(1)
  for (i in 1:2) {
    g <- levels(pm$treatment)[i]
    s <- pm[pm$treatment == g, ]
    m <- mean(s$uptake); se <- sd(s$uptake) / sqrt(nrow(s))
    x <- i + runif(nrow(s), -0.12, 0.12)
    points(x, s$uptake, pch = pch[s$origin], col = cols[g], cex = 0.9)
    segments(i - 0.25, m, i + 0.25, m, lwd = 1)
    segments(i, m - se, i, m + se, lwd = 1)
    segments(i - 0.08, c(m - se, m + se), i + 0.08, c(m - se, m + se), lwd = 1)
  }
  segments(1, 42, 2, 42, lwd = 0.5)
  segments(c(1, 2), 42, c(1, 2), 41, lwd = 0.5)
  text(1.5, 43.5, ptxt, cex = 1)
  legend("bottomleft", legend = c("Quebec", "Mississippi"), pch = pch, bty = "n",
         pt.cex = 0.9, cex = 1, title = "Origin", title.adj = 0, col = "grey30")
  mtext("n = 6 plants per group", side = 1, line = 2.1, cex = 0.85, adj = 1, col = "grey30")
}

w <- 89 / 25.4; h <- 70 / 25.4
pdf("output/figure.pdf", width = w, height = h, family = "Helvetica"); draw(); dev.off()
png("output/figure.png", width = w, height = h, units = "in", res = 600); draw(); dev.off()
