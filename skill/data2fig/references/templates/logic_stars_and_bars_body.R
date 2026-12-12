## =========================================================================
##  5. The figure: stars and bars, n identical items in k bins: one
##     arrangement as stars and bars, its 0/1 string and the bin sizes it
##     gives, and the number of arrangements C(n + k - 1, k - 1)
##     (89 mm wide; 29 mm tall for n = 7, k = 3)
##     Message: an arrangement is fixed by where its k - 1 bars stand among the
##     n + k - 1 positions, so 7 items go into 3 bins in C(9, 2) = 36 ways (the
##     whole-number solutions of x1 + x2 + x3 = 7 with every xi >= 0).
##     The script builds the string, decodes it back into bin sizes, computes the
##     count and checks it by dynamic programming. Edit N, K and COUNTS to redraw.
## =========================================================================
N <- 7                  # n, the number of identical items (stars): a whole number >= 0
K <- 3                  # k, the number of distinguishable bins: a whole number >= 1
COUNTS <- c(3, 0, 4)    # the arrangement drawn: items in bins 1, ..., k (they sum to n);
                        # NULL spreads the items as evenly as possible
WIDTH_MM <- 89          # Nature: 89 (single column) or 183 (double column) for long strings;
                        # document mode: any width up to 110 (it prints x 1.5, at most 165 mm)
# Homework or report size: TARGET <- "document" above the kit (or here) prints the figure
# with 8-11 pt text and every length x 1.5; without it the figure is drawn for Nature.

whole <- function(v, lo) is.numeric(v) && length(v) == 1 && !is.na(v) && v == round(v) && v >= lo
if (!whole(N, 0)) stop("D2F-E1001: ", "N must be one whole number >= 0 (the number of identical items).")
if (!whole(K, 1)) stop("D2F-E1001: ", "K must be one whole number >= 1 (the number of bins).")
N <- as.integer(N); K <- as.integer(K)
if (is.null(COUNTS)) COUNTS <- N %/% K + as.integer(seq_len(K) > K - N %% K)
if (!is.numeric(COUNTS) || length(COUNTS) != K || anyNA(COUNTS) || any(COUNTS < 0) ||
    any(COUNTS != round(COUNTS)) || sum(COUNTS) != N)
  stop("D2F-E1001: ", sprintf("COUNTS must be %d whole numbers >= 0 that sum to N = %d, e.g. COUNTS <- c(%s), or NULL.",
               K, N, paste(N %/% K + as.integer(seq_len(K) > K - N %% K), collapse = ", ")))
COUNTS <- as.integer(COUNTS)
# widths: Nature 89 or 183 mm; document mode any design width that prints within the text
# width (DOC_WIDTH_MM, default 165 mm: designs up to 110 mm). W_MAX is the widest allowed.
spec_now <- fig_spec(); doc_mode <- spec_now$target == "document"
W_MAX <- if (doc_mode) floor(spec_now$max_width_mm / spec_now$zoom) else max(NATURE$width_mm)
if (doc_mode) {
  if (!is.numeric(WIDTH_MM) || length(WIDTH_MM) != 1 || is.na(WIDTH_MM) || WIDTH_MM <= 0)
    stop("D2F-E1001: ", sprintf("WIDTH_MM must be one number, the design width in mm (in document mode up to %g).", W_MAX))
  if (WIDTH_MM > W_MAX)
    stop("D2F-E4003: ", sprintf(paste0("In document mode a %g mm design prints %g mm wide (x %g), more than the %g mm text ",
                        "width (DOC_WIDTH_MM): use WIDTH_MM <- %g (any width up to %g mm works)."),
                 WIDTH_MM, WIDTH_MM * spec_now$zoom, spec_now$zoom, spec_now$max_width_mm, W_MAX, W_MAX))
} else if (!is.numeric(WIDTH_MM) || length(WIDTH_MM) != 1 || !WIDTH_MM %in% NATURE$width_mm)
  stop("D2F-E1001: ", "WIDTH_MM must be 89 or 183 (with TARGET <- \"document\": any width up to ",
       floor(DOC$width_mm / DOC$scale), ").")

## ---- the arrangement, its 0/1 string, and back -----------------------------------
# bin i gives COUNTS[i] stars; a bar closes every bin but the last
sym <- unlist(lapply(seq_len(K), function(i) c(rep("star", COUNTS[i]), if (i < K) "bar")))
if (is.null(sym)) sym <- character()
L <- length(sym)                                       # positions: n + k - 1
bits <- as.integer(sym == "bar")                       # star 0, bar 1
bin_of <- 1L + cumsum(bits) - bits                     # bars to the left, plus one
decoded <- tabulate(bin_of[sym == "star"], nbins = K)  # read the bin sizes back off the string
stopifnot(L == N + K - 1, sum(bits) == K - 1, identical(decoded, COUNTS))
bar_pos <- which(bits == 1)

## ---- the count, two ways ------------------------------------------------------------
n_arr <- choose(N + K - 1, K - 1)                      # choose the k - 1 bar positions
# dynamic programming: f[m + 1] = ways to put m items into the bins so far (one bin: 1 way)
f <- rep(1, N + 1)
for (b in seq_len(K - 1)) f <- cumsum(f)
if (f[N + 1] != n_arr) stop("D2F-E9002: ", "The count by dynamic programming differs from the binomial coefficient.")
fmt <- function(v) format(v, big.mark = ",", scientific = FALSE, trim = TRUE)
cat(sprintf("Stars and bars: n = %d, k = %d, %d positions, %s arrangement%s.\n", N, K, L, fmt(n_arr),
            if (n_arr == 1) "" else "s"))

## ---- layout on the mm canvas (computed from the canvas width) -----------------------
ink <- nature_pal[["ink"]]; signal <- nature_pal[["blue"]]
W <- WIDTH_MM; EDGE <- 1.5; GAP <- 2.5; PT <- NATURE$text_pt; PT_S <- NATURE$small_pt
plain <- function(s) gsub("<[^>]+>|[*]", "", s)        # rich text without its markup
rich_w <- function(s, pt) text_width_mm(plain(s), pt)
it <- function(s) paste0("*", s, "*")
minus <- " \u2212 "
row_lab <- c("Position", "Stars and bars", "0/1 string", "Bin sizes", "Arrangements")
lab_w <- max(text_width_mm(row_lab, PT_S))
# the count: C(n + k - 1, k - 1) = C(9, 2) = 36, with stacked binomials
binom_top <- c(paste0(it("n"), " + ", it("k"), minus, "1"), as.character(N + K - 1))
binom_bot <- c(paste0(it("k"), minus, "1"), as.character(K - 1))
BB <- 0.6; BP <- 0.55                                  # bracket bulge, bracket-to-entry gap (mm)
binom_w <- vapply(1:2, function(i) max(rich_w(c(binom_top[i], binom_bot[i]), PT_S)), 1) + 2 * (BB + BP)
eq_txt <- c("=", "=", fmt(n_arr))
eq_w <- text_width_mm(eq_txt, PT) + c(1.8, 1.8, 0)       # 0.9 mm either side of "="
eq_total <- sum(binom_w) + sum(eq_w)

U_at <- function(w) min(7, (w - 2 * EDGE - lab_w - GAP) / (L + 1))
U <- U_at(W)                                           # one position (mm)
need_u <- max(3.3, text_width_mm(as.character(max(L, 1)), PT_S) + 1)
if (U < need_u)
  stop("D2F-E1001: ", sprintf("n + k - 1 = %d positions do not fit in a %g mm wide figure: %s.", L, W,
               if (W < W_MAX && U_at(W_MAX) >= need_u) sprintf("use WIDTH_MM <- %g or smaller N and K", W_MAX) else
                 "use smaller N and K"))
box_w <- (L + 1) * U                                   # walls one position beyond the ends
CW <- max(box_w, eq_total)                             # content column
if (lab_w + GAP + CW > W - 2 * EDGE)
  stop("D2F-E4003: ", "The count does not fit beside the row labels: ",
       if (W < W_MAX && lab_w + GAP + eq_total <= W_MAX - 2 * EDGE) sprintf("use WIDTH_MM <- %g.", W_MAX) else
         "use smaller N and K.")
M <- (W - lab_w - GAP - CW) / 2                        # equal side margins
x0 <- M + lab_w + GAP                                  # left edge of the content column
xp <- function(p) x0 + (CW - box_w) / 2 + p * U        # position p (walls at 0 and L + 1)

# bin sizes: one line (x1 = 3) where the labels have room, else two lines (x1 over 3)
lo <- c(0, bar_pos); hi <- c(bar_pos, L + 1)
bins <- data.frame(bin = seq_len(K), items = COUNTS, x = xp((lo + hi) / 2),
                   first_star = ifelse(COUNTS > 0, lo + 1, NA), last_star = ifelse(COUNTS > 0, hi - 1, NA))
lab1 <- paste0(it("x"), md_sub(bins$bin), " = ", bins$items)
w1 <- rich_w(lab1, PT)
fits <- function(w) all(diff(bins$x) >= (head(w, -1) + w[-1]) / 2 + 1) &&
  bins$x[1] - w[1] / 2 >= M + lab_w + 0.8 && bins$x[K] + w[K] / 2 <= W - EDGE
one_line <- fits(w1)
if (!one_line) {
  w2 <- pmax(rich_w(paste0("x", bins$bin), PT), text_width_mm(as.character(bins$items), PT))
  if (!fits(w2)) stop("D2F-E1001: ", "The bin labels do not fit: ",
                      if (W < W_MAX) sprintf("use WIDTH_MM <- %g or fewer bins.", W_MAX) else "use fewer bins.")
}

# vertical layout, measured down from the top and then flipped
BOX_H <- 6
t_pos <- EDGE + 1.1                                    # position numbers
t_ct  <- t_pos + 2.4; t_cb <- t_ct + BOX_H             # container top and bottom
t_bit <- t_cb + 3.1                                    # 0/1 string
t_bin <- t_bit + if (one_line) 4.2 else 4.6            # bin sizes (first line)
t_eq  <- t_bin + if (one_line) 5.6 else 8.8            # centre of the count row
H <- ceiling(t_eq + 3.2 + EDGE)
yt <- function(t) H - t
y_mid <- yt((t_ct + t_cb) / 2)

## ---- shapes ----------------------------------------------------------------------
star_df <- function(cx, cy, r, id) {                   # five-pointed star, point up
  a <- pi / 2 + (0:9) * pi / 5; rr <- rep(c(r, 0.45 * r), 5)
  data.frame(x = cx + rr * cos(a), y = cy + rr * sin(a), id = id)
}
R_STAR <- min(1.3, 0.4 * U)
stars <- do.call(rbind, c(list(data.frame(x = numeric(), y = numeric(), id = integer())),
                          lapply(which(sym == "star"), function(p) star_df(xp(p), y_mid, R_STAR, p))))
# binomial coefficient: two stacked entries between curved brackets (drawn, not glyphs)
binom_layers <- function(xl, y, top, bot, w) {
  t <- seq(-1, 1, length.out = 40); hh <- 3.0
  left  <- data.frame(x = xl + BB * t^2, y = y + t * hh)
  right <- data.frame(x = xl + w - BB * t^2, y = y + t * hh)
  list(annotate("path", x = left$x, y = left$y, colour = ink, linewidth = pt_line(0.5)),
       annotate("path", x = right$x, y = right$y, colour = ink, linewidth = pt_line(0.5)),
       mm_rich(xl + w / 2, y + 1.45, top, pt = PT_S),
       mm_rich(xl + w / 2, y - 1.45, bot, pt = PT_S))
}
x_eq <- x0 + (CW - eq_total) / 2
eq_x <- x_eq + cumsum(c(0, binom_w[1], eq_w[1], binom_w[2], eq_w[2]))   # left edge of each piece
y_eq <- yt(t_eq)

## ---- draw ------------------------------------------------------------------------
keep_lab <- if (L > 0) 1:5 else 2:5                   # no positions: no "Position" label
wall_x <- c(xp(0), xp(0), xp(L + 1), xp(L + 1)); wall_y <- yt(c(t_ct, t_cb, t_cb, t_ct))
fig_sb <- nature_canvas(W, H) +
  annotate("path", x = wall_x, y = wall_y, colour = nature_pal[["grey_mid"]],
           linewidth = pt_line(0.5), linejoin = "mitre") +
  mm_text(M, yt(c(t_pos, (t_ct + t_cb) / 2, t_bit, t_bin + if (one_line) 0 else 1.45, t_eq)[keep_lab]),
          row_lab[keep_lab], pt = PT_S, hjust = 0)
if (nrow(stars))
  fig_sb <- fig_sb + geom_polygon(data = stars, aes(x, y, group = id), fill = signal, colour = NA)
if (length(bar_pos))
  fig_sb <- fig_sb + annotate("segment", x = xp(bar_pos), xend = xp(bar_pos), y = yt(t_cb),
                              yend = yt(t_ct), colour = ink, linewidth = pt_line(1))
if (L > 0) {
  fig_sb <- fig_sb + mm_text(xp(seq_len(L)), yt(t_pos), seq_len(L), pt = PT_S) +
    mm_text(xp(seq_len(L)), yt(t_bit), bits, pt = PT)
} else {                                               # n = 0 and k = 1: the empty string
  fig_sb <- fig_sb + mm_text(xp(0.5), yt(t_bit), "\u03b5", pt = PT, fontface = "italic")
}
fig_sb <- fig_sb +
  if (one_line) mm_rich(bins$x, yt(t_bin), lab1, pt = PT) else
    list(mm_rich(bins$x, yt(t_bin), paste0(it("x"), md_sub(bins$bin)), pt = PT),
         mm_text(bins$x, yt(t_bin + 2.9), bins$items, pt = PT))
fig_sb <- fig_sb +
  binom_layers(eq_x[1], y_eq, binom_top[1], binom_bot[1], binom_w[1]) +
  binom_layers(eq_x[3], y_eq, binom_top[2], binom_bot[2], binom_w[2]) +
  mm_text(eq_x[c(2, 4)] + eq_w[1:2] / 2, y_eq, eq_txt[1:2], pt = PT) +
  mm_text(eq_x[5], y_eq, eq_txt[3], pt = PT, hjust = 0)

nature_check(fig_sb, W, H)
save_nature(fig_sb, "fig_stars_and_bars", W, H)
write_source(data.frame(position = seq_len(L), symbol = sym, bit = bits,
                        bin = ifelse(sym == "star", bin_of, NA),
                        bar_number = ifelse(sym == "bar", cumsum(bits), NA)),
             file.path("nature_figures", "fig_stars_and_bars_source_data.csv"))
write_source(bins[, c("bin", "items", "first_star", "last_star")],
             file.path("nature_figures", "fig_stars_and_bars_source_data_bins.csv"))
write_source(data.frame(n = N, k = K, positions = L, bars = K - 1,      # counts as text: exact digits
                        arrangements = format(n_arr, scientific = FALSE),
                        arrangements_by_dp = format(f[N + 1], scientific = FALSE)),
             file.path("nature_figures", "fig_stars_and_bars_source_data_count.csv"))
n_of <- function(v, word) paste0(v, " ", word, if (v != 1) "s")
ge <- "\u2265"; mn <- "\u2212"
sizes <- paste0("x", bins$bin, " = ", bins$items, collapse = ", ")
sum_txt <- if (K == 1) "x1" else if (K <= 4) paste0("x", seq_len(K), collapse = " + ") else
  paste0("x1 + x2 + \u2026 + x", K)
divide <- if (K == 1) "there is no bar, so the grey container is a single bin" else
  if (K == 2) "the bar divides the grey container into the 2 bins, left to right" else
  paste0("the bars divide the grey container into the ", K, " bins, left to right")
top_txt <- if (L == 0) "Top, the only arrangement: no stars and no bars, so the grey container is one empty bin. " else
  paste0("Top, ", if (n_arr == 1) "the only" else "one", " arrangement: ",
         if (N == 0) "no stars" else paste(n_of(N, "star"), "(blue)"), " and ",
         if (K == 1) "no bars" else paste(n_of(K - 1, "bar"), "(black)"), " in a row of ",
         n_of(L, "position"), " (numbered above); ", divide, ". ")
empty_txt <- if (any(COUNTS == 0) && K > 1)
  "; an empty bin shows as two adjacent bars, or as a bar at the start or end of the row" else ""
match_txt <- if (K == 1) "With a single bin there is no bar to place, so this is the only arrangement. " else
  if (K == 2) paste0("Reading the string from left to right gives the bin sizes back, so each arrangement matches ",
                     "exactly one string of ", n_of(N, "zero"), " and a single one, and is fixed by ",
                     if (L == 1) "the bar in the only position. " else
                       paste0("which of the ", n_of(L, "position"), " holds the bar. ")) else
  paste0("Reading the string from left to right gives the bin sizes back, so arrangements match ",
         "strings of ", n_of(N, "zero"), " and ", n_of(K - 1, "one"), " one to one, and each is fixed by which ",
         K - 1, " of the ", n_of(L, "position"), " hold", if (K - 1 == 1) "s" else "", " a bar. ")
write_text(paste0("Fig. | Stars and bars: ", n_of(N, "identical item"), " in ", n_of(K, "bin"), ". ",
  top_txt, "Below it, the 0/1 string of the arrangement (star 0, bar 1",
  if (L == 0) "; here the empty string \u03b5" else "", ") and the bin sizes it gives (", sizes, ")",
  empty_txt, ". ", match_txt,
  "Bottom, the number of arrangements, which is also the number of whole-number solutions of ",
  sum_txt, " = ", N, " with every xi ", ge, " 0: C(n + k ", mn, " 1, k ", mn, " 1) = C(", L, ", ", K - 1,
  ") = ", fmt(n_arr), " (checked by dynamic programming)."),
  file.path("nature_figures", "fig_stars_and_bars_legend.txt"))
if (interactive()) print(fig_sb)
