## =========================================================================
##  5. The figure: every partition of {1, ..., n} into k blocks, each drawn as
##     a row of boxes (one box per block), with the Stirling number S(n, k) and
##     the Bell number B_n          (89 mm wide; 36 mm tall for n = 4, k = 2)
##     Message: {1, 2, 3, 4} splits into 2 blocks in S(4, 2) = 7 ways: 4 is alone
##     (S(3, 1) = 1 way) or joins one of the 2 blocks of a partition of {1, 2, 3}
##     (2 x S(3, 2) = 6 ways); over any number of blocks there are B_4 = 15.
##     The script lists the partitions (restricted growth strings), computes
##     S(n, k) by the recurrence and B_n by the Bell triangle, checks them against
##     each other, and stops if the drawing would not fit. Edit N, K to redraw.
## =========================================================================
N <- 4                       # the set {1, ..., n}: n a whole number >= 1
K <- 2                       # the number of blocks: a whole number from 1 to n
GROUP_BY <- "recurrence"     # "recurrence": by where n goes (alone, or into one of the k
                             # blocks); "sizes": by the block sizes (e.g. 3 + 1 and 2 + 2)
SHOW_BELL <- TRUE            # also give the Bell number B_n = S(n, 1) + ... + S(n, n)
WIDTH_MM <- 89               # Nature: 89 (single column) or 183 (double column) for many partitions;
                             # document mode: any width up to 110 (it prints x 1.5, at most 165 mm)
# Homework or report size: TARGET <- "document" above the kit (or here) prints the figure
# with 8-11 pt text and every length x 1.5; without it the figure is drawn for Nature.

whole <- function(v, lo) is.numeric(v) && length(v) == 1 && !is.na(v) && v == round(v) && v >= lo
if (!whole(N, 1))
  stop("D2F-E2005: ", "N must be one whole number >= 1: the set is {1, ..., N}. (The empty set, N = 0, has ",
       "one partition, into 0 blocks: there is nothing to draw.)")
if (N > 20) stop("D2F-E4003: ", "N must be at most 20: larger Stirling and Bell numbers pass the exact range of R numbers ",
                 "(and their partitions would not fit on a page anyway).")
if (!whole(K, 1) || K > N)
  stop("D2F-E1001: ", sprintf("K must be a whole number from 1 to N = %d: a set of %d elements has no partition into %s blocks.",
               N, N, format(K)))
N <- as.integer(N); K <- as.integer(K)
if (!GROUP_BY %in% c("recurrence", "sizes")) stop("D2F-E1001: ", 'GROUP_BY must be "recurrence" or "sizes".')
# sizes: Nature 89 or 183 mm wide and at most 170 mm tall; document mode any design that
# prints within the page (DOC_WIDTH_MM, default 165 mm, and 230 mm: designs up to 110 x 153 mm)
spec_now <- fig_spec(); doc_mode <- spec_now$target == "document"
W_MAX <- if (doc_mode) floor(spec_now$max_width_mm / spec_now$zoom) else max(NATURE$width_mm)
H_MAX <- if (doc_mode) floor(spec_now$max_height_mm / spec_now$zoom) else NATURE$max_height_mm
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

## ---- Stirling numbers of the second kind (recurrence) and Bell numbers ---------------
S <- matrix(0, N + 1, N + 1)                       # S[i + 1, j + 1] = S(i, j)
S[1, 1] <- 1
for (i in seq_len(N)) for (j in seq_len(i)) S[i + 1, j + 1] <- j * S[i, j + 1] + S[i, j]
Snk <- function(i, j) if (i < 0 || j < 0) 0 else S[i + 1, j + 1]
s_nk <- Snk(N, K)
bell <- sum(S[N + 1, ])
tri <- 1                                           # Bell triangle: a second way to B_n
for (i in seq_len(N)) { nxt <- tail(tri, 1); for (v in tri) nxt <- c(nxt, tail(nxt, 1) + v); tri <- nxt }
if (tri[1] != bell) stop("D2F-E9002: ", "The Bell triangle and the sum of Stirling numbers disagree.")

## ---- layout sizes first, so a drawing that cannot fit stops before the listing --------
ink <- nature_pal[["ink"]]; signal <- nature_pal[["blue"]]
PT <- NATURE$text_pt; PT_S <- NATURE$small_pt
EDGE <- 1.5; PADX <- 0.5; BGAP <- 1.2; BH <- 4.6; R_BOX <- 0.7
CGAP <- 3.5; SETGAP <- 2.5; RGAP <- 1.8; HDR <- 3.4; GGAP <- 1.6; EQ <- 3.6
lab_w <- text_width_mm(as.character(N), PT)
R_HI <- max(1.3, lab_w / 2 + 0.45)                 # shaded disc behind n (recurrence)
EW <- max(lab_w + 1.1, if (GROUP_BY == "recurrence") 2 * R_HI + 0.25 else 0)   # element pitch
BH <- max(BH, 2 * R_HI + 0.6)                      # the disc stays inside its box
card_w <- N * EW + K * 2 * PADX + (K - 1) * BGAP
n_sizes_groups <- function(n, k) {                 # number of block-size types (integer partitions)
  cnt <- function(n, k, mx) if (k == 0) as.numeric(n == 0) else
    sum(vapply(seq_len(min(n, mx)), function(s) cnt(n - s, k - 1, s), 1))
  cnt(n, k, n)
}
group_counts <- if (GROUP_BY == "recurrence") c(Snk(N - 1, K - 1), K * Snk(N - 1, K)) else NULL
# recurrence: in the group where n joins a block, the k partitions made from one partition
# of {1, ..., n - 1} sit side by side, with a wider gap (SETGAP more) after every k cards
# (sk = k); when k cards do not fit on one row, no sets are marked (sk = 1)
row_w <- function(c, sk = 1) c * card_w + (c - 1) * CGAP + (sk > 1) * (ceiling(c / sk) - 1) * SETGAP
col_x <- function(c, sk = 1) c * (card_w + CGAP) + (sk > 1) * (c %/% sk) * SETGAP   # c from 0
fit_cols <- function(W, sk = 1) max(c(0, which(vapply(seq_len(200), row_w, 1, sk = sk) <= W - 2 * EDGE)))
layout_h <- function(W) {                          # columns per group and height needed at width W
  c1 <- fit_cols(W)
  if (c1 < 1) return(list(h = Inf, cpr = c(0, 0), sk = c(1, 1)))
  sk2 <- if (GROUP_BY == "recurrence" && K > 1 && fit_cols(W, K) >= K) K else 1L
  c2 <- if (sk2 > 1) sk2 * (fit_cols(W, sk2) %/% sk2) else c1     # whole sets of k per row
  rows <- if (GROUP_BY == "recurrence") ceiling(group_counts / c(c1, c2)) else
    ceiling(s_nk / c1) + n_sizes_groups(N, K) - 1                   # at most one ragged row per type
  ng <- if (GROUP_BY == "recurrence") sum(group_counts > 0) else n_sizes_groups(N, K)
  list(h = 2 * EDGE + ng * (HDR + GGAP) - GGAP + sum(rows) * (BH + RGAP) - RGAP * ng +
         EQ * (1 + SHOW_BELL) + 1.2, cpr = c(c1, c2), sk = c(1L, sk2))
}
lay <- layout_h(WIDTH_MM)
if (lay$cpr[1] < 1) {
  stop("D2F-E1001: ", sprintf(paste0("One partition of {1, ..., %d} into %d blocks is %.0f mm wide, more than the %g mm figure ",
                      "allows: %s"), N, K, card_w, WIDTH_MM,
               if (WIDTH_MM < W_MAX && layout_h(W_MAX)$cpr[1] >= 1) sprintf("set WIDTH_MM <- %g.", W_MAX) else
                 "choose a smaller n."))
}
if (lay$h > H_MAX) {
  wide <- layout_h(W_MAX)
  stop("D2F-E1001: ", sprintf("S(%d, %d) = %s partitions need about %.0f mm of height at %g mm wide (max %g mm%s): %s",
               N, K, format(s_nk, big.mark = ","), lay$h, WIDTH_MM, H_MAX,
               if (doc_mode) sprintf(", which prints %g mm tall in document mode", H_MAX * spec_now$zoom) else "",
               if (WIDTH_MM < W_MAX && wide$h <= H_MAX) sprintf("set WIDTH_MM <- %g.", W_MAX) else
                 "choose a smaller n (or k nearer 1 or n)."))
}

## ---- every partition, as a restricted growth string ---------------------------------
# a[i] = the block of element i; blocks are numbered by their smallest element, so
# a[1] = 1 and a[i] <= max(a[1..i-1]) + 1. Listed in lexicographic order.
rgs_all <- function(n, k) {
  out <- list()
  rec <- function(a, m) {
    i <- length(a)
    if (i == n) { if (m == k) out[[length(out) + 1]] <<- a; return(invisible()) }
    if (m + (n - i) < k) return(invisible())       # too few elements left to open k blocks
    for (b in seq_len(min(m + 1, k))) rec(c(a, b), max(m, b))
  }
  rec(1L, 1L)
  do.call(rbind, out)
}
P <- rgs_all(N, K)
if (nrow(P) != s_nk) stop("D2F-E9002: ", "The listing and the recurrence disagree on S(n, k).")
blocks <- lapply(seq_len(nrow(P)), function(r) split(seq_len(N), P[r, ]))
block_txt <- vapply(blocks, function(b) paste0("{", vapply(b, paste, "", collapse = ", "), "}", collapse = ", "), "")
sizes <- t(apply(P, 1, function(a) sort(tabulate(a, K), decreasing = TRUE)))
if (K == 1) sizes <- matrix(sizes, ncol = 1)
type <- apply(sizes, 1, paste, collapse = " + ")

## ---- groups -----------------------------------------------------------------------------
it <- function(s) paste0("*", s, "*")
S_rich <- function(i, j) paste0(it("S"), "(", i, ", ", j, ")")
times <- " \u00d7 "
if (GROUP_BY == "recurrence") {
  alone <- if (N == 1) TRUE else P[, N] > apply(P[, -N, drop = FALSE], 1, max)
  grp <- ifelse(alone, 1L, 2L)
  if (sum(alone) != Snk(N - 1, K - 1) || sum(!alone) != K * Snk(N - 1, K))
    stop("D2F-E9001: ", "The listing does not split as S(n - 1, k - 1) + k S(n - 1, k).")
  grp_lab <- c(paste0("{", N, "} is a block: ", S_rich(N - 1, K - 1), " = ", Snk(N - 1, K - 1)),
               paste0(N, if (K == 1) " joins the only block: " else paste0(" joins one of the ", K, " blocks: "),
                      K, times, S_rich(N - 1, K), " = ", K * Snk(N - 1, K)))
  eq1 <- paste0(S_rich(N, K), " = ", S_rich(N - 1, K - 1), " + ", K, times, S_rich(N - 1, K), " = ",
                Snk(N - 1, K - 1), " + ", K, times, Snk(N - 1, K), " = ", s_nk)
} else {
  types <- unique(type[do.call(order, c(lapply(seq_len(K), function(j) -sizes[, j])))])
  grp <- match(type, types)
  fac <- function(v) prod(factorial(v))
  by_formula <- vapply(types, function(t) { s <- as.integer(strsplit(t, " \\+ ")[[1]])
    factorial(N) / (fac(s) * fac(table(s))) }, 1)
  if (!all(by_formula == tabulate(grp, length(types))))
    stop("D2F-E9002: ", "The listing disagrees with n! / (product of size! x product of multiplicity!).")
  grp_lab <- paste0("Block sizes ", types, ": ", by_formula, " partition", ifelse(by_formula == 1, "", "s"))
  eq1 <- paste0(S_rich(N, K), " = ", if (length(types) > 1) paste0(paste(by_formula, collapse = " + "), " = "), s_nk)
}
big <- function(v) format(v, big.mark = ",", scientific = FALSE, trim = TRUE)
B_rich <- paste0(it("B"), md_sub(N))
eq2_all <- if (N == 1) paste0(B_rich, " = ", S_rich(1, 1), " = 1") else {
  terms <- if (N <= 3) paste(vapply(seq_len(N), function(j) S_rich(N, j), ""), collapse = " + ") else
    paste0(S_rich(N, 1), " + \u2026 + ", S_rich(N, N))
  vals <- paste(big(S[N + 1, 2:(N + 1)]), collapse = " + ")
  c(paste0(B_rich, " = ", terms, " = ", vals, " = ", big(bell)),     # longest first: the first that
    paste0(B_rich, " = ", vals, " = ", big(bell)),                   # fits the width is drawn
    paste0(B_rich, " = ", terms, " = ", big(bell)))
}
ord <- order(grp, seq_len(nrow(P)))                # lexicographic within a group
lex_all <- identical(ord, seq_len(nrow(P)))        # TRUE when the grouping keeps the overall order
P <- P[ord, , drop = FALSE]; blocks <- blocks[ord]; grp <- grp[ord]; block_txt <- block_txt[ord]
type <- type[ord]
cat(sprintf("Partitions of {1..%d} into %d blocks: S(%d, %d) = %s; Bell number B_%d = %s.\n",
            N, K, N, K, format(s_nk, big.mark = ","), N, format(bell, big.mark = ",")))

## ---- positions on the mm canvas (centred grid) -----------------------------------------
W <- WIDTH_MM
g_lay <- function(g) if (GROUP_BY == "recurrence") g else 1L   # which column setting a group uses
plain <- function(s) gsub("<[^>]+>|[*]", "", s)
fit_w <- function(s, pt) text_width_mm(plain(s), pt) <= W - 2 * EDGE
eq_pt <- if (fit_w(eq1, PT) && (!SHOW_BELL || any(fit_w(eq2_all, PT)))) PT else PT_S
eq2 <- eq2_all[fit_w(eq2_all, eq_pt)][1]
if (!fit_w(eq1, eq_pt) || (SHOW_BELL && is.na(eq2)))
  stop("D2F-E4003: ", "The count line does not fit: set ", if (W < W_MAX) sprintf("WIDTH_MM <- %g or ", W_MAX) else "",
       "SHOW_BELL <- FALSE.")
gsz <- tabulate(grp)
grid_w <- max(vapply(which(gsz > 0), function(g)
  row_w(min(lay$cpr[g_lay(g)], gsz[g]), lay$sk[g_lay(g)]), 1))
text_w <- max(text_width_mm(plain(c(grp_lab, eq1, if (SHOW_BELL) eq2)), c(rep(PT_S, length(grp_lab)), rep(eq_pt, 1 + SHOW_BELL))))
block_w <- max(grid_w, text_w)
x_left <- (W - block_w) / 2 + (block_w - grid_w) / 2 * (grid_w >= text_w)
x_text <- (W - block_w) / 2                       # headers and counts start here
t <- EDGE; cards <- list(); heads <- data.frame(t = numeric(), label = character())
for (g in sort(unique(grp))) {
  idx <- which(grp == g)
  heads[nrow(heads) + 1, ] <- list(t + HDR / 2, grp_lab[g])
  t <- t + HDR
  cp <- lay$cpr[g_lay(g)]
  col <- (seq_along(idx) - 1) %% cp; row <- (seq_along(idx) - 1) %/% cp
  cards[[length(cards) + 1]] <- data.frame(id = idx, x = x_left + col_x(col, lay$sk[g_lay(g)]),
                                           t = t + row * (BH + RGAP) + BH / 2)
  t <- t + (max(row) + 1) * (BH + RGAP) - RGAP + GGAP
}
cards <- do.call(rbind, cards)
t_eq <- t - GGAP + 1.2 + EQ / 2 + c(0, if (SHOW_BELL) EQ)
H <- ceiling(max(t_eq) + EQ / 2 + EDGE)
yt <- function(tt) H - tt

## ---- boxes, element numbers and the shaded n ---------------------------------------
bx <- list(); el <- list()
for (r in seq_len(nrow(cards))) {
  b <- blocks[[cards$id[r]]]; x <- cards$x[r]
  for (j in seq_along(b)) {
    m <- length(b[[j]]); w <- m * EW + 2 * PADX
    bx[[length(bx) + 1]] <- data.frame(x = x + w / 2, y = yt(cards$t[r]), w = w, partition = cards$id[r], block = j)
    el[[length(el) + 1]] <- data.frame(x = x + PADX + EW * (seq_len(m) - 0.5), y = yt(cards$t[r]),
                                       element = b[[j]], partition = cards$id[r], block = j)
    x <- x + w + BGAP
  }
}
bx <- do.call(rbind, bx); el <- do.call(rbind, el)
poly <- round_boxes(bx$x, bx$y, bx$w, BH, r = R_BOX)
hi <- el[el$element == N, ]
discs <- do.call(rbind, lapply(seq_len(nrow(hi)), function(i) cbind(circle_df(hi$x[i], hi$y[i], R_HI), id = i)))

fig_sp <- nature_canvas(W, H) +
  geom_polygon(data = poly, aes(x, y, group = id), fill = nature_pal[["grey_pale"]],
               colour = nature_pal[["grey_dark"]], linewidth = pt_line(0.5))
if (GROUP_BY == "recurrence")
  fig_sp <- fig_sp + geom_polygon(data = discs, aes(x, y, group = id), fill = tint(signal, 0.6), colour = NA)
fig_sp <- fig_sp +
  mm_text(el$x, el$y, el$element, pt = PT) +
  mm_rich(x_text, yt(heads$t), heads$label, pt = PT_S, hjust = 0) +
  mm_rich(x_text, yt(t_eq), c(eq1, if (SHOW_BELL) eq2), pt = eq_pt, hjust = 0)

nature_check(fig_sp, W, H)
save_nature(fig_sp, "fig_set_partitions", W, H)
src <- data.frame(partition = seq_len(nrow(P)), group = grp,
                  group_label = plain(grp_lab)[grp], blocks = block_txt, block_sizes = type,
                  # block numbers joined directly (1121), or by hyphens once they reach 10 (1-2-...-10)
                  restricted_growth_string = apply(P, 1, paste, collapse = if (K >= 10) "-" else ""))
write_source(src, file.path("nature_figures", "fig_set_partitions_source_data.csv"))
write_source(el[, c("partition", "block", "element")],
             file.path("nature_figures", "fig_set_partitions_source_data_elements.csv"))
txt <- function(v) format(v, scientific = FALSE, trim = TRUE)    # counts as text: exact digits
write_source(data.frame(n = N, k = seq_len(N), stirling_S_n_k = txt(S[N + 1, 2:(N + 1)]),
                        drawn = seq_len(N) == K, bell_number = txt(bell), bell_by_triangle = txt(tri[1])),
             file.path("nature_figures", "fig_set_partitions_source_data_counts.csv"))
n_of <- function(v, word) paste0(format(v, big.mark = ","), " ", word, if (v != 1) "s")
set_txt <- if (N <= 4) paste0("{", paste(seq_len(N), collapse = ", "), "}") else paste0("{1, 2, \u2026, ", N, "}")
sub_txt <- if (N <= 5) paste0("{", paste(seq_len(N - 1), collapse = ", "), "}") else paste0("{1, 2, \u2026, ", N - 1, "}")
mn <- "\u2212"; tm <- " \u00d7 "
a_ <- Snk(N - 1, K - 1); b_ <- Snk(N - 1, K)
hence_txt <- paste0("Hence S(", N, ", ", K, ") = S(", N - 1, ", ", K - 1, ") + ", K, " S(", N - 1, ", ", K, ") = ",
                    a_, " + ", K, tm, b_, " = ", s_nk, ". ")
grp_txt <- if (GROUP_BY == "recurrence") { if (N == 1) paste0("Shaded, element 1, a block of its own; the ",
  "other blocks form the empty partition of the empty set (S(0, 0) = 1). ") else if (s_nk == 1) paste0(
  "Shaded, ", N, ": ", if (a_ == 1) paste0("it is a block of its own and the other blocks form the only partition of ",
    sub_txt, " into ", n_of(K - 1, "block"), " (S(", N - 1, ", ", K - 1, ") = 1); it cannot join a block, as S(",
    N - 1, ", ", K, ") = 0. ") else paste0("it joins the only block of the only partition of ", sub_txt,
    " into 1 block (S(", N - 1, ", 1) = 1); it cannot be a block of its own, as S(", N - 1, ", 0) = 0. "),
  hence_txt) else paste0(
  "They are grouped by where ", N, " (shaded) goes. Either ", N, " is a block of its own and the other blocks ",
  "form one of the S(", N - 1, ", ", K - 1, ") = ", a_, " partitions of ", sub_txt, " into ", n_of(K - 1, "block"),
  ", or ", N, " is added to ", if (K == 1) "the only block" else paste0("one of the ", K, " blocks"), " of one of the S(",
  N - 1, ", ", K, ") = ", b_, " partitions of ", sub_txt, " into ", n_of(K, "block"), " (", K, tm, b_, " = ", K * b_,
  " way", if (K * b_ != 1) "s", if (lay$sk[2] > 1 && b_ > 1) paste0("; ", if (lay$cpr[2] == K) "each row" else paste0("each run of ", K,
    " neighbouring partitions, set apart by a wider gap,"), " comes from one partition of ", sub_txt) else "",
  "). ", if (a_ == 0) "The first case has no partitions here and is not drawn. " else "",
  if (b_ == 0) "The second case has no partitions here and is not drawn. " else "",
  hence_txt) } else if (s_nk == 1) paste0(
  "Its block sizes are ", types, ", and n!/(s1! s2! \u2026 m1! m2! \u2026), where m1, m2, \u2026 count the blocks of each ",
  "size, gives ", by_formula, " partition with these sizes. ") else paste0(
  "They are grouped by their block sizes: there are n!/(s1! s2! \u2026 m1! m2! \u2026) partitions with block sizes ",
  "s1, s2, \u2026, where m1, m2, \u2026 count the blocks of each size (", paste0(types, ": ", by_formula, collapse = "; "), "). ")
head_txt <- if (s_nk == 1) paste0("The only partition of ", set_txt, " into ", n_of(K, "block"), " (S(", N, ", ", K, ") = 1). ") else
  paste0("All ", n_of(s_nk, "partition"), " of ", set_txt, " into ", n_of(K, "block"), " (S(", N, ", ", K, ") = ",
         format(s_nk, big.mark = ","), "). ")
bell_txt <- if (!SHOW_BELL) "" else paste0("The Bell number B", N, " = ",
  if (N > 1) paste0(paste(big(S[N + 1, 2:(N + 1)]), collapse = " + "), " = ") else "", big(bell),
  " counts the partitions of ", set_txt, " into any number of blocks. ")
write_text(paste0("Fig. | ", head_txt,
  if (s_nk == 1) "Each grey box is one block" else "Each cluster of grey boxes is one partition and each box one block",
  " (blocks are non-empty, disjoint and together hold every element), with the blocks in order of their smallest element. ",
  if (s_nk > 1) paste0(if (lex_all) "Partitions appear" else
                         "Partitions are grouped as described next and appear, within each group,",
                       " in lexicographic order of their restricted growth strings (element i gets ",
                       "the number of its block). ") else "",
  grp_txt, bell_txt, "S(n, k) was computed by the recurrence S(n, k) = S(n ", mn, " 1, k ", mn, " 1) + k S(n ", mn,
  " 1, k) and checked against the listing", if (SHOW_BELL) paste0("; B", N, " against the Bell triangle") else "", "."),
  file.path("nature_figures", "fig_set_partitions_legend.txt"))
if (interactive()) print(fig_sp)
