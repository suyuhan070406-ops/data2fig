## Must PASS: a two-panel data figure in document mode (TARGET <- "document") at the
## widest design the page allows (110 x 52 mm, printed 165 x 78 mm with 9-10 pt text).
## Written in Nature units like every other script. It uses what document mode must
## enlarge: theme_nature(), outlined points (pt_stroke), lines (pt_line), a legend
## key, an axis title with md_sup() in element_markdown(), a P value from p_rich() in
## geom_richtext(), a fixed-width panel (plot_layout widths in mm) and panel letters
## from plot_annotation(). a, fuel economy against weight, one least-squares line per
## number of cylinders; b, weight by transmission, every car shown, Welch t-test.
## R mode and SQL mode (the runner sets MODE) must give identical source data and SVG.
MODE   <- "r"        # "r" or "sql"
TARGET <- "document"
library(patchwork)
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = "https://cloud.r-project.org")
ink <- nature_pal[["ink"]]
W <- 110; H <- 52

input <- data.frame(model = rownames(datasets::mtcars), datasets::mtcars, row.names = NULL)
if (MODE == "sql") {                                     # tonnes and km per litre in SQL
  con <- duck_raw(input)
  cars <- DBI::dbGetQuery(con, "
    SELECT model, cyl, am, wt * 0.45359237 AS wt_t, mpg * 1.609344 / 3.785411784 AS kml
    FROM raw_data ORDER BY model")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {                                                 # the same in R
  cars <- input[order(input$model, method = "radix"), c("model", "cyl", "am")]
  cars$wt_t <- input$wt[order(input$model, method = "radix")] * 0.45359237
  cars$kml <- input$mpg[order(input$model, method = "radix")] * 1.609344 / 3.785411784
  rownames(cars) <- NULL
}
src <- cars
cars$cyl <- factor(cars$cyl, levels = c(4, 6, 8), labels = c("4 cylinders", "6 cylinders", "8 cylinders"))
cars$trans <- factor(ifelse(cars$am == 1, "Manual", "Automatic"), c("Automatic", "Manual"))
message(sprintf("[%s mode] rows read: %d; used: %d; no missing values", toupper(MODE), nrow(input), nrow(cars)))

## ---- a: fuel economy against weight, one line per group -------------------
cols <- setNames(unname(nature_pal[c("blue", "orange", "green")]), levels(cars$cyl))
shade <- function(col, amount = 0.35) { m <- grDevices::col2rgb(col) / 255; grDevices::rgb(t(m * (1 - amount))) }
fits <- do.call(rbind, lapply(levels(cars$cyl), function(g) {
  d <- cars[cars$cyl == g, ]; m <- lm(kml ~ wt_t, d)
  x <- seq(min(d$wt_t), max(d$wt_t), length.out = 30)
  data.frame(cyl = g, wt_t = x, kml = predict(m, data.frame(wt_t = x)))
}))
fits$cyl <- factor(fits$cyl, levels(cars$cyl))
ax_x <- nice_axis(cars$wt_t); ax_y <- nice_axis(c(cars$kml, fits$kml))
p_a <- ggplot(cars, aes(wt_t, kml)) +
  geom_line(data = fits, aes(colour = cyl), linewidth = pt_line(0.5), show.legend = FALSE) +
  geom_point(aes(fill = cyl), shape = 21, size = 1.3, stroke = pt_stroke(0.3), colour = ink) +
  scale_colour_manual(values = sapply(cols, shade), guide = "none") +
  scale_fill_manual(values = cols, name = NULL) +
  scale_x_continuous(breaks = ax_x$breaks, limits = ax_x$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
  labs(x = "Weight (t)", y = paste0("Fuel economy (km L", md_sup("\u22121"), ")")) +
  theme_nature() +
  theme(axis.title.y = ggtext::element_markdown(), legend.position = "top", legend.justification = "left", legend.margin = margin(0, 0, 0, 0),
        legend.box.spacing = unit(0.5, "mm"), legend.key.spacing.x = unit(2, "mm"),
        plot.margin = margin(1, 3, 1, 1, "mm"))

## ---- b: weight by transmission, every car shown ------------------------------
tt <- t.test(wt_t ~ trans, data = cars)                  # Welch, two-sided
cars$xpos <- as.integer(cars$trans)
cars <- cars[order(cars$trans, cars$wt_t), ]
bin <- 0.04 * diff(range(cars$wt_t))                     # points closer than this sit side by side
cars$off <- ave(cars$wt_t, cars$trans, FUN = function(v) {   # sideways only, never along y
  k <- floor((v - min(v)) / bin); o <- ave(v, k, FUN = seq_along); n <- ave(v, k, FUN = length)
  (o - (n + 1) / 2) * 0.08
})
summ <- aggregate(wt_t ~ trans, cars, function(v) c(m = mean(v), se = sd(v) / sqrt(length(v))))
summ <- data.frame(trans = summ$trans, x = as.integer(summ$trans), m = summ$wt_t[, "m"], se = summ$wt_t[, "se"])
ax_b <- nice_axis(c(cars$wt_t, 0), include_zero = TRUE)
top <- max(ax_b$breaks)
y_br <- max(cars$wt_t) + 0.06 * top
ax_b <- nice_axis(c(cars$wt_t, 0, y_br + 0.12 * top), include_zero = TRUE)
p_b <- ggplot(cars, aes(xpos + off, wt_t)) +
  geom_point(shape = 21, size = 1.2, stroke = pt_stroke(0.3), colour = ink, fill = nature_pal[["grey_light"]]) +
  geom_errorbar(data = summ, aes(x = x + 0.32, ymin = m - se, ymax = m + se), inherit.aes = FALSE,
                width = 0.1, linewidth = pt_line(0.5), colour = ink) +
  geom_point(data = summ, aes(x = x + 0.32, y = m), inherit.aes = FALSE, size = 1.4, colour = ink) +
  annotate("segment", x = 1, xend = 2, y = y_br, yend = y_br, linewidth = pt_line(0.5), colour = ink) +
  ggtext::geom_richtext(data = data.frame(x = 1.5, y = y_br, lab = p_rich(tt$p.value, prefix = "Welch *P* = ")),
                        aes(x, y, label = lab), inherit.aes = FALSE, vjust = 0, nudge_y = 0.015 * top,
                        size = pt_text(NATURE$small_pt), family = FONT, colour = ink, fill = NA,
                        label.colour = NA, label.padding = grid::unit(0, "pt")) +
  scale_x_continuous(breaks = 1:2, labels = levels(cars$trans), limits = c(0.5, 2.6), expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_b$breaks, limits = ax_b$limits, expand = c(0, 0)) +
  labs(x = NULL, y = "Weight (t)") +
  theme_nature() +
  theme(plot.margin = margin(1, 1, 1, 2, "mm"))

fig <- p_a + p_b + plot_layout(widths = unit(c(1, 30), c("null", "mm"))) +
  plot_annotation(tag_levels = "a") &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
nature_check(list(p_a, p_b), W, H)
name <- paste0("doc_plot_", MODE)
save_nature(fig, name, W, H)
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
