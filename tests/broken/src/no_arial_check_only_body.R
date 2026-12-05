## Without Arial and with DATA2FIG_CHECK_WITHOUT_ARIAL set, this figure (which passes every
## check with Arial) is checked in full: only the Font row and the PDF font audit fail, and
## save_nature() saves nothing.
cat("FIGURE SECTION REACHED\n")
d <- data.frame(x = datasets::faithful$waiting, y = datasets::faithful$eruptions)
p <- ggplot(d, aes(x, y)) +
  geom_point(size = 0.6, shape = 16, colour = nature_pal[["blue"]]) +
  labs(x = "Waiting time (min)", y = "Eruption length (min)") +
  theme_nature()
nature_check(p, 89, 60)
save_nature(p, "broken_no_arial_check_only", 89, 60)
