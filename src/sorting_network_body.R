## =========================================================================
##  5. The figure: Batcher's odd-even merge sorting network for 8 inputs,
##     with one input traced through it                (183 x 70 mm canvas)
##     Message: 19 comparators in 6 parallel layers sort any 8 values; the
##     numbers on the wires show where every value sits after each layer.
##     Edit `N` (a power of 2) and `INPUT` to redraw.
## =========================================================================
N <- 8
INPUT <- c(5, 2, 7, 1, 8, 3, 6, 4)          # values entering wire 1 (top) to wire N (bottom)
ink <- nature_pal[["ink"]]; signal <- nature_pal[["blue"]]
stopifnot(N >= 2, bitwAnd(N, N - 1) == 0, length(INPUT) == N)

## ---- Batcher's odd-even merge network (iterative form, Knuth 5.3.4) ---------------
# For merge size p = 1, 2, 4, ... and distance k = p, p/2, ..., 1, compare wires
# i + j and i + j + k when both lie in the same block of 2p wires.
batcher <- function(n) {
  out <- list(); p <- 1; stage <- 0L; step <- 0L
  while (p < n) {
    stage <- stage + 1L; k <- p
    while (k >= 1) {
      step <- step + 1L; j <- k %% p
      while (j < n - k) {
        for (i in seq_len(min(k, n - j - k)) - 1)
          if ((i + j) %/% (2 * p) == (i + j + k) %/% (2 * p))
            out[[length(out) + 1]] <- c(stage, step, i + j + 1, i + j + k + 1)   # wires 1..n
        j <- j + 2 * k
      }
      k <- k %/% 2
    }
    p <- p * 2
  }
  setNames(as.data.frame(do.call(rbind, out)), c("stage", "layer", "top", "bottom"))
}
cmp <- batcher(N)
# each (p, k) step is one parallel layer: no wire may appear twice in a layer
for (l in unique(cmp$layer)) {
  w <- unlist(cmp[cmp$layer == l, c("top", "bottom")])
  if (anyDuplicated(w)) stop("D2F-E2005: ", "Layer ", l, " uses a wire twice: its comparators cannot act at once.")
}
# depth = longest chain of comparators sharing a wire (each runs one step after the last
# comparator on either of its wires); the layering is optimal when it uses this many layers
last <- integer(N)
for (r in seq_len(nrow(cmp))) last[c(cmp$top[r], cmp$bottom[r])] <- max(last[c(cmp$top[r], cmp$bottom[r])]) + 1L
depth <- max(last)
if (max(cmp$layer) != depth) stop("D2F-E9002: ", "The layering uses ", max(cmp$layer), " layers; the depth is ", depth, ".")
cmp <- cmp[order(cmp$layer, cmp$top), ]
# comparators of one layer whose spans overlap are drawn side by side in sub-columns
cmp$col <- 0L
for (r in seq_len(nrow(cmp))) {
  same <- cmp[seq_len(r - 1), ][cmp$layer[seq_len(r - 1)] == cmp$layer[r], ]
  c0 <- 1L
  while (any(same$col == c0 & same$top <= cmp$bottom[r] & same$bottom >= cmp$top[r])) c0 <- c0 + 1L
  cmp$col[r] <- c0
}
L <- max(cmp$layer); t <- log2(N)
n_formula <- (t^2 - t + 4) * 2^(t - 2) - 1           # Batcher's comparator count for n = 2^t
if (nrow(cmp) != n_formula || L != t * (t + 1) / 2)
  stop("D2F-E9002: ", "Network size differs from Batcher's formulas: ", nrow(cmp), " comparators, depth ", L)

## ---- run the network --------------------------------------------------------------
run_layer <- function(M, cm) {               # M: one input per row; smaller value to the upper wire
  for (r in seq_len(nrow(cm))) {
    a <- M[, cm$top[r]]; b <- M[, cm$bottom[r]]
    M[, cm$top[r]] <- pmin(a, b); M[, cm$bottom[r]] <- pmax(a, b)
  }
  M
}
trace <- matrix(INPUT, nrow = 1)             # row l + 1: values on the wires after layer l
cmp$value_top_in <- NA; cmp$value_bottom_in <- NA
for (l in seq_len(L)) {
  idx <- which(cmp$layer == l); v <- trace[l, ]
  cmp$value_top_in[idx] <- v[cmp$top[idx]]; cmp$value_bottom_in[idx] <- v[cmp$bottom[idx]]
  trace <- rbind(trace, run_layer(matrix(v, nrow = 1), cmp[idx, ]))
}
cmp$swapped <- cmp$value_top_in > cmp$value_bottom_in
if (is.unsorted(trace[L + 1, ])) stop("D2F-E2005: ", "The traced input is not sorted at the output.")
# zero-one principle: a comparator network sorts every input iff it sorts all 2^N inputs of 0s and 1s
B <- as.matrix(expand.grid(rep(list(0:1), N)))
is_sorted <- function(M) rowSums(M[, -N, drop = FALSE] > M[, -1, drop = FALSE]) == 0
n_sorted <- sum(is_sorted(B))
for (l in seq_len(L)) { B <- run_layer(B, cmp[cmp$layer == l, ]); n_sorted <- c(n_sorted, sum(is_sorted(B))) }
if (n_sorted[L + 1] != 2^N) stop("D2F-E9002: ", "Zero-one test failed: the network leaves some 0-1 inputs unsorted.")
cat(sprintf("Batcher network, n = %d: %d comparators, depth %d; sorts all %d inputs of 0s and 1s.\n",
            N, nrow(cmp), L, 2^N))

## ---- layout on the mm canvas (computed from the canvas size) ----------------------
W <- 183; DY <- 6.5; PT_V <- 6; PT_IO <- 7
nsub <- as.vector(tapply(cmp$col, cmp$layer, max))
x_in <- 8; x_out <- W - x_in                    # input and output columns, equal side margins
ratio <- 0.55                                   # sub-column spacing / value-to-comparator gap
g <- (x_out - x_in) / (2 * L + ratio * sum(nsub - 1)); s <- ratio * g
xv <- x_in; xc <- list()                        # value columns and comparator sub-columns
for (l in seq_len(L)) {
  xc[[l]] <- xv[l] + g + s * (seq_len(nsub[l]) - 1)
  xv <- c(xv, max(xc[[l]]) + g)
}
cmp$x <- mapply(function(l, c) xc[[l]][c], cmp$layer, cmp$col)
y_cnt <- 6.4; y_bot <- y_cnt + 4.8; y_top <- y_bot + (N - 1) * DY
wy <- function(w) y_bot + (N - w) * DY
H <- ceiling(y_top + 13)

vals <- expand.grid(wire = seq_len(N), col = seq_len(L + 1))
vals$value <- trace[cbind(vals$col, vals$wire)]
vals$pt <- ifelse(vals$col %in% c(1, L + 1), PT_IO, PT_V)
vals$x <- xv[vals$col]; vals$y <- wy(vals$wire)
vals$half <- text_width_mm(as.character(vals$value), vals$pt) / 2 + 0.9   # gap left in the wire
wires <- do.call(rbind, lapply(seq_len(N), function(w) {
  d <- vals[vals$wire == w, ]; d <- d[order(d$col), ]
  data.frame(x = d$x[-(L + 1)] + d$half[-(L + 1)], xend = d$x[-1] - d$half[-1], y = d$y[1])
}))
cmp$colour <- ifelse(cmp$swapped, signal, ink)
dots <- data.frame(x = rep(cmp$x, 2), y = wy(c(cmp$top, cmp$bottom)), colour = rep(cmp$colour, 2))
# merge stages: bracket over the layers of each stage
stg <- do.call(rbind, lapply(split(cmp, cmp$stage), function(d)
  data.frame(stage = d$stage[1], x0 = min(d$x) - 0.3 * g, x1 = max(d$x) + 0.3 * g)))
size_in <- 2^(stg$stage - 1)
stg$label <- paste0("Merge ", size_in, " + ", size_in)
y_lay <- y_top + 4.4; y_br <- y_top + 8.4
lay_x <- sapply(xc, mean)

fig_net <- nature_canvas(W, H) +
  annotate("segment", x = wires$x, xend = wires$xend, y = wires$y, yend = wires$y,
           colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5)) +
  geom_segment(data = cmp, aes(x = x, xend = x, y = wy(top), yend = wy(bottom), colour = colour),
               linewidth = pt_line(0.75)) +
  geom_point(data = dots, aes(x, y, colour = colour, fill = colour), shape = 21, size = 1.3,
             stroke = pt_stroke(0.5)) +
  scale_colour_identity() + scale_fill_identity() +
  mm_text(vals$x, vals$y, vals$value, pt = vals$pt) +
  mm_text(c(x_in, lay_x, x_out), y_lay, c("Input", paste("Layer", seq_len(L)), "Output"), pt = PT_V) +
  annotate("segment", x = c(stg$x0, stg$x0, stg$x1), xend = c(stg$x1, stg$x0, stg$x1),
           y = y_br, yend = rep(c(y_br, y_br - 1.2, y_br - 1.2), each = nrow(stg)),
           colour = ink, linewidth = pt_line(0.5)) +
  mm_text((stg$x0 + stg$x1) / 2, y_br + 1.3, stg$label, vjust = 0) +
  mm_text(xv, y_cnt, n_sorted, pt = PT_V) +
  mm_text((x_in + x_out) / 2, y_cnt - 4, paste0("0\u20131 inputs already sorted (of ", 2^N, ")"),
          pt = PT_V)

nature_check(fig_net, W, H)
save_nature(fig_net, "fig_sorting_network", W, H)
write_csv_utf8(data.frame(comparator = seq_len(nrow(cmp)), stage = cmp$stage, layer = cmp$layer,
                          sub_column = cmp$col, wire_top = cmp$top, wire_bottom = cmp$bottom,
                          value_top_in = cmp$value_top_in, value_bottom_in = cmp$value_bottom_in,
                          swapped = cmp$swapped),
               file.path("nature_figures", "fig_sorting_network_source_data_comparators.csv"), row.names = FALSE)
write_csv_utf8(setNames(data.frame(seq_len(N), t(trace)), c("wire", "input", paste0("after_layer_", seq_len(L)))),
               file.path("nature_figures", "fig_sorting_network_source_data_trace.csv"), row.names = FALSE)
write_csv_utf8(data.frame(point = c("input", paste0("after_layer_", seq_len(L))),
                          sorted_zero_one_inputs = n_sorted, of = 2^N),
               file.path("nature_figures", "fig_sorting_network_source_data_zero_one.csv"), row.names = FALSE)
write_text(paste0("Fig. | Batcher's odd\u2013even merge sorting network for ", N, " inputs: ",
  nrow(cmp), " comparators in ", L, " parallel layers. Grey lines, wires; vertical bars, comparators, ",
  "each of which sends the smaller of its two values to the upper wire. The numbers on the wires trace ",
  "the input ", paste(INPUT, collapse = " "), " (top to bottom) through the network after each layer; ",
  "blue comparators exchanged their two values for this input (", sum(cmp$swapped), " of ", nrow(cmp),
  "), black ones left them in place. Comparators of one layer act at the same time and are drawn side ",
  "by side where their wires overlap. Brackets mark the ", max(cmp$stage), " merge stages, each merging ",
  "sorted runs into runs twice as long. Bottom row, the number of the ", 2^N, " inputs made of 0s and 1s ",
  "that are already sorted at each point; all ", 2^N, " are sorted at the output, so by the zero\u2013one ",
  "principle the network sorts every input of ", N, " values."),
  file.path("nature_figures", "fig_sorting_network_legend.txt"))
if (interactive()) print(fig_net)
