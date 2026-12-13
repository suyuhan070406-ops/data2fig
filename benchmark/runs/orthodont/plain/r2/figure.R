# Choices (made without asking):
# - Question: do boys and girls differ in distance_mm? Data are repeated measures (4 ages per child),
#   so the unit of analysis is the child: per-subject mean distance, compared with Welch t-test
#   (two-sided) plus Wilcoxon rank-sum as a robustness check; effect size = mean difference with 95% CI.
# - Panel a: per-child means (points) + mean +/- 95% CI by sex, with p-value bracket.
# - Panel b: distance over age, mean +/- s.e.m. by sex, to show the pattern behind the summary.
# - Nature style: 183 mm wide (double column), Arial/Helvetica 7 pt text, colour-blind-safe
#   Okabe-Ito colours, no gridlines, panel letters bold lowercase. Saved as PDF and PNG.
library(ggplot2)

d <- read.csv("orthodont.csv", stringsAsFactors = FALSE)
d$sex <- factor(d$sex, levels = c("Female", "Male"))
stopifnot(!anyNA(d$distance_mm))

# per-child means
s <- aggregate(distance_mm ~ subject + sex, data = d, FUN = mean)
tt <- t.test(distance_mm ~ sex, data = s)
wt <- suppressWarnings(wilcox.test(distance_mm ~ sex, data = s, exact = FALSE))
diffm <- unname(tt$estimate[2] - tt$estimate[1])
n <- table(s$sex)
cat(sprintf("Male-Female diff = %.2f mm, 95%% CI %.2f to %.2f, Welch t(%.1f) = %.2f, p = %.4f; Wilcoxon p = %.4f; n = %d F, %d M\n",
            diffm, -tt$conf.int[2], -tt$conf.int[1], tt$parameter, -tt$statistic, tt$p.value, wt$p.value, n[1], n[2]))

pfmt <- if (tt$p.value < 0.001) "P < 0.001" else sprintf("P = %.3f", tt$p.value)
cols <- c(Female = "#D55E00", Male = "#0072B2")

base <- 7
th <- theme_classic(base_size = base, base_family = "Helvetica") +
  theme(text = element_text(size = base, colour = "black"),
        axis.text = element_text(size = base, colour = "black"),
        axis.title = element_text(size = base),
        axis.line = element_line(linewidth = 0.25), axis.ticks = element_line(linewidth = 0.25),
        legend.position = "none", plot.tag = element_text(size = 8, face = "bold"),
        plot.margin = margin(4, 4, 2, 2))

# summary per sex (mean, 95% CI over children)
sm <- do.call(rbind, lapply(split(s, s$sex), function(g) {
  m <- mean(g$distance_mm); se <- sd(g$distance_mm) / sqrt(nrow(g))
  q <- qt(0.975, nrow(g) - 1)
  data.frame(sex = g$sex[1], m = m, lo = m - q * se, hi = m + q * se)
}))
ytop <- max(s$distance_mm) + 1.5

pa <- ggplot(s, aes(sex, distance_mm, colour = sex)) +
  geom_point(position = position_jitter(width = 0.12, height = 0, seed = 1), size = 1.1, alpha = 0.7, stroke = 0) +
  geom_errorbar(data = sm, aes(y = m, ymin = lo, ymax = hi), width = 0.2, linewidth = 0.4, colour = "black") +
  geom_point(data = sm, aes(y = m), shape = 95, size = 5, colour = "black") +
  annotate("segment", x = 1, xend = 2, y = ytop, yend = ytop, linewidth = 0.3) +
  annotate("text", x = 1.5, y = ytop + 0.3, label = pfmt, size = base / .pt, vjust = 0, family = "Helvetica") +
  scale_colour_manual(values = cols) +
  scale_x_discrete(labels = c(paste0("Girls\n(n = ", n[1], ")"), paste0("Boys\n(n = ", n[2], ")"))) +
  scale_y_continuous(limits = c(NA, ytop + 1.6)) +
  labs(x = NULL, y = "Mean distance per child (mm)", tag = "a") + th

ag <- aggregate(distance_mm ~ age_years + sex, data = d,
                FUN = function(x) c(m = mean(x), se = sd(x) / sqrt(length(x))))
ag <- data.frame(age_years = ag$age_years, sex = ag$sex, m = ag$distance_mm[, "m"], se = ag$distance_mm[, "se"])
pb <- ggplot(ag, aes(age_years, m, colour = sex, group = sex)) +
  geom_line(linewidth = 0.4) +
  geom_errorbar(aes(ymin = m - se, ymax = m + se), width = 0.2, linewidth = 0.3) +
  geom_point(size = 1.2) +
  annotate("text", x = 14.15, y = ag$m[ag$age_years == 14 & ag$sex == "Male"], label = "Boys", hjust = 0, size = base / .pt, colour = cols[["Male"]], family = "Helvetica") +
  annotate("text", x = 14.15, y = ag$m[ag$age_years == 14 & ag$sex == "Female"], label = "Girls", hjust = 0, size = base / .pt, colour = cols[["Female"]], family = "Helvetica") +
  scale_colour_manual(values = cols) +
  scale_x_continuous(breaks = c(8, 10, 12, 14), expand = expansion(add = c(0.3, 0.2))) +
  coord_cartesian(xlim = c(7.7, 15), clip = "off") +
  labs(x = "Age (years)", y = "Distance (mm)", tag = "b") + th +
  theme(plot.margin = margin(4, 14, 2, 2))

# combine side by side without extra packages
library(grid)
w <- 183 / 25.4; h <- 70 / 25.4
draw <- function() {
  grid.newpage()
  pushViewport(viewport(layout = grid.layout(1, 2, widths = unit(c(0.4, 0.6), "npc"))))
  print(pa, vp = viewport(layout.pos.row = 1, layout.pos.col = 1), newpage = FALSE)
  print(pb, vp = viewport(layout.pos.row = 1, layout.pos.col = 2), newpage = FALSE)
}
pdf("figure.pdf", width = w, height = h, family = "Helvetica"); draw(); invisible(dev.off())
png("figure.png", width = w, height = h, units = "in", res = 300); draw(); invisible(dev.off())
stopifnot(file.exists("figure.pdf"), file.exists("figure.png"))
cat("saved figure.pdf and figure.png\n")
