## ---- test settings: a rainbow colour scale must still be refused ----
my_plot <- local({
  ggplot(faithfuld, aes(waiting, eruptions, fill = density)) + geom_raster() + scale_fill_gradientn(colours = rainbow(7))
})
