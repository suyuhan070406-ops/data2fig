
## Broken on purpose: three series in the tab10 default colours, whose orange and green
## look the same to red-green colour-blind readers. Must be blocked.
d <- data.frame(dose = rep(c(0.1, 1, 10, 100), 3), drug = rep(c("A", "B", "C"), each = 4),
                resp = c(5, 20, 60, 90, 3, 15, 50, 85, 2, 8, 30, 70))
p <- ggplot(d, aes(dose, resp, colour = drug)) + geom_line(linewidth = pt_line(0.5)) +
  geom_point(size = 0.8, shape = 16) +
  scale_colour_manual(values = c(A = "#1F77B4", B = "#FF7F0E", C = "#2CA02C"), name = "Drug") +
  scale_x_log10() + labs(x = "Dose (uM)", y = "Response (%)") + theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_orange_green", 89, 60)
