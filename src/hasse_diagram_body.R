## =========================================================================
##  5. The figure: Hasse diagram of the divisors of N ordered by
##     divisibility, with one maximal chain  (89 mm wide; 58 mm tall for N = 60)
##     Message: every cover multiplies by one prime, so the divisors stack in
##     ranks by their number of prime factors and every maximal chain has the
##     same number of steps (4 for N = 60).
##     The script finds the divisors, the cover relation and the ranks, orders
##     each row for the fewest line crossings, and sizes the layout from the
##     rows and the label widths. Edit `N` (an integer >= 2) to redraw.
## =========================================================================
N <- 60
if (length(N) != 1 || N != round(N) || N < 2)
  stop("D2F-E1001: ", "N must be one integer >= 2 (the divisors of 1 are a single point)")

## ---- divisors, prime exponents, ranks ---------------------------------------------
divs <- which(N %% seq_len(N) == 0)
factorise <- function(n) {                             # trial division
  p <- integer(); m <- n; d <- 2L
  while (m > 1) { while (m %% d == 0) { p <- c(p, d); m <- m %/% d }; d <- d + 1L }
  p
}
primes <- unique(factorise(N))
expo <- t(sapply(divs, function(d) sapply(primes, function(p) sum(factorise(d) == p))))
expo <- matrix(expo, nrow = length(divs), dimnames = list(divs, primes))
rank_of <- setNames(rowSums(expo), divs)               # prime factors with multiplicity

## ---- cover relation from the definition -------------------------------------------
# a covers b: b | a, b != a, and no divisor c with b | c, c | a, c different from both
dv <- function(b, a) a %% b == 0
covers <- do.call(rbind, lapply(divs, function(a) {
  low <- Filter(function(b) b != a && dv(b, a) &&
                  !any(sapply(divs, function(c) c != a && c != b && dv(b, c) && dv(c, a))), divs)
  if (length(low)) data.frame(lower = low, upper = a)
}))

## ---- check 1: brute-force transitive reduction of strict divisibility --------------
D <- outer(divs, divs, function(b, a) a %% b == 0 & a != b)     # D[i, j]: divs[i] | divs[j]
red <- D & !((D %*% D) > 0)                                       # drop pairs with a step between
key <- function(lo, up) paste(lo, up)
stopifnot(setequal(key(covers$lower, covers$upper),
                   key(divs[row(red)[red]], divs[col(red)[red]])))
## ---- check 2: a covers b exactly when a / b is prime, one rank apart -----------------
stopifnot((covers$upper / covers$lower) %in% primes,
          rank_of[as.character(covers$upper)] == rank_of[as.character(covers$lower)] + 1)

## ---- check 3: counts known for a product of chains (exponents e_i) -----------------
e_N <- expo[as.character(N), ]
stopifnot(length(divs) == prod(e_N + 1),
          nrow(covers) == sum(sapply(seq_along(e_N), function(i) e_N[i] * prod(e_N[-i] + 1))))

## ---- maximal chains: count by dynamic programming, take the smallest one ------------
nchain <- setNames(rep(0, length(divs)), divs); nchain["1"] <- 1
for (d in divs[order(rank_of)]) for (a in covers$upper[covers$lower == d])
  nchain[as.character(a)] <- nchain[as.character(a)] + nchain[as.character(d)]
n_chains <- unname(nchain[as.character(N)])
stopifnot(n_chains == factorial(sum(expo[as.character(N), ])) /
                      prod(factorial(expo[as.character(N), ])))   # multinomial coefficient
chain <- 1
while (tail(chain, 1) != N) chain <- c(chain, min(covers$upper[covers$lower == tail(chain, 1)]))

## ---- row orders: candidates from the prime exponents, fewest crossings kept ----------
levels_ <- sort(unique(rank_of))
crossings <- function(pos) {                           # pos: named position within its row
  lo <- pos[as.character(covers$lower)]; up <- pos[as.character(covers$upper)]
  r <- rank_of[as.character(covers$lower)]; n <- 0
  for (k in levels_) {
    i <- which(r == k); if (length(i) < 2) next
    s <- outer(lo[i], lo[i], "-") * outer(up[i], up[i], "-")
    n <- n + sum(s[upper.tri(s)] < 0)                  # straight lines between two rows cross
  }                                                    # exactly when their order is inverted
  n
}
pos_from <- function(ord_list) unlist(lapply(ord_list, function(v) setNames(seq_along(v), v)))
perms <- function(v) if (length(v) <= 1) list(v) else
  do.call(c, lapply(seq_along(v), function(i) lapply(perms(v[-i]), function(p) c(v[i], p))))
prime_orders <- perms(seq_along(primes))
cand <- lapply(prime_orders, function(po) lapply(levels_, function(k) {
  d <- divs[rank_of == k]; e <- expo[as.character(d), po, drop = FALSE]
  d[do.call(order, as.data.frame(e))]                  # lexicographic on the exponents
}))
cand_x <- sapply(cand, function(cl) crossings(pos_from(cl)))
best <- which.min(cand_x); rows <- cand[[best]]; n_cross <- cand_x[best]
# second way: try every order of every row, when feasible, for the true minimum
n_total <- prod(factorial(table(rank_of)))             # counted before any list is built
if (n_total <= 2e5) {
  row_perms <- lapply(levels_, function(k) perms(divs[rank_of == k]))
  grid_ <- expand.grid(lapply(row_perms, seq_along))
  pick <- function(g) Map(function(p, j) p[[j]], row_perms, g)
  all_x <- apply(grid_, 1, function(g) crossings(pos_from(pick(g))))
  min_x <- min(all_x)
  if (min_x < n_cross) { rows <- pick(unlist(grid_[which.min(all_x), ])); n_cross <- min_x }
} else min_x <- NA
wide <- which(lengths(rows) > 1)[1]                    # mirror (same crossings) so that the
if (!is.na(wide) && is.unsorted(rows[[wide]])) rows <- lapply(rows, rev)   # first wide row ascends

## ---- layout: a column of rank labels plus the node rows, centred as one block ------
# Widths come from the measured labels and the widest row; the side margins are equal.
W <- 89; R <- 3.2; GAP <- 3; EDGE <- 1.5               # mm: label-to-node gap, least margin
rank_lab <- paste("Rank", levels_)
lab_w <- max(text_width_mm(rank_lab, NATURE$small_pt))
num_w <- max(text_width_mm(as.character(divs), NATURE$text_pt))
R <- max(R, num_w / 2 + 0.8)                           # the longest number fits in its circle
kmax <- max(lengths(rows))
avail <- W - 2 * EDGE - lab_w - GAP                    # width left for the widest row
DX <- if (kmax > 1) min(15, (avail - 2 * R) / (kmax - 1)) else 0
if (kmax > 1 && DX < 2 * R + 1.5) {                    # crowded row: smaller circles
  R <- (avail - 1.5 * (kmax - 1)) / (2 * kmax); DX <- 2 * R + 1.5
}
label_pt <- min(NATURE$text_pt, NATURE$text_pt * (2 * R - 1.6) / num_w)   # 0.8 mm clear each side
if (label_pt < NATURE$min_pt)
  stop("D2F-E4003: ", "N = ", N, " has ", kmax, " divisors in one rank: too many for a ", W, " mm column")
M <- (W - (lab_w + GAP + 2 * R + (kmax - 1) * DX)) / 2  # equal left and right margin
x0 <- M + lab_w + GAP + R + (kmax - 1) * DX / 2        # centre line of the node rows
DY <- min(12.1, (NATURE$max_height_mm - 2 * (R + 1.6)) / max(1, length(levels_) - 1))
H <- round(2 * (R + 1.6) + (length(levels_) - 1) * DY, 1)
nodes <- do.call(rbind, lapply(seq_along(rows), function(i) {
  v <- rows[[i]]; k <- length(v)
  data.frame(id = v, x = x0 + (seq_len(k) - (k + 1) / 2) * DX,
             y = R + 1.6 + (i - 1) * DY)
}))
nodes$label <- nodes$id
on_chain <- nodes$id %in% chain
nodes$fill <- ifelse(on_chain, tint(nature_pal[["blue"]], 0.8), "white")
step <- match(covers$lower, chain) + 1 == match(covers$upper, chain)   # consecutive on the chain
edges <- data.frame(from = covers$lower, to = covers$upper, highlight = step %in% TRUE)
row_y <- R + 1.6 + (seq_along(levels_) - 1) * DY
fig_hasse <- nature_canvas(W, H) +
  draw_graph(nodes, edges, r = R, label_pt = label_pt) +
  mm_text(M, row_y, rank_lab, pt = NATURE$small_pt, hjust = 0)

nature_check(fig_hasse, W, H)
save_nature(fig_hasse, "fig_hasse_diagram", W, H)
write_csv_utf8(data.frame(lower = covers$lower, upper = covers$upper,
                          prime_quotient = covers$upper / covers$lower,
                          lower_rank = rank_of[as.character(covers$lower)],
                          upper_rank = rank_of[as.character(covers$upper)],
                          on_highlighted_chain = edges$highlight),
               file.path("nature_figures", "fig_hasse_diagram_source_data.csv"), row.names = FALSE)
sup <- c("\u2070", "\u00b9", "\u00b2", "\u00b3", "\u2074", "\u2075", "\u2076", "\u2077",
         "\u2078", "\u2079")                         # superscript digits 0-9
fac <- paste(sapply(primes, function(p) { e <- expo[as.character(N), as.character(p)]
  if (e == 1) p else paste0(p, paste(sup[as.integer(strsplit(as.character(e), "")[[1]]) + 1],
                                     collapse = "")) }), collapse = " \u00d7 ")
n_of <- function(n, word) paste0(n, " ", word, if (n != 1) "s")
cross_txt <- if (is.na(min_x)) paste0("to reduce line crossings (", n_of(n_cross, "crossing"), ")") else
  if (n_cross == 0) "so that no lines cross" else
  paste0("to give the fewest line crossings possible (", n_cross, ")")
write_text(paste0("Fig. | Hasse diagram of the ", length(divs), " divisors of ", N, " = ", fac,
  ", ordered by divisibility. A line joins divisor b (lower) to divisor a (upper) when a covers b: b ",
  "divides a and no other divisor lies strictly between them, so a/b is always prime (",
  n_of(nrow(covers), "cover pair"), "). Rows are ranks, the number of prime factors counted with ",
  "multiplicity; within each row the divisors are ordered ", cross_txt, ". Blue, ",
  if (n_chains == 1) "the only maximal chain" else paste0("one of the ", n_chains, " maximal chains"),
  ": ", paste(chain, collapse = " | "), ", each dividing the next."),
  file.path("nature_figures", "fig_hasse_diagram_legend.txt"))
if (interactive()) print(fig_hasse)
