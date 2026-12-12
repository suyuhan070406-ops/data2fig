## =========================================================================
##  Nature-standard figure of gene-expression noise by stochastic simulation
##  (Gillespie's algorithm). Paste the WHOLE script into RStudio and press Source.
##  No data file is needed. a, the reaction scheme with its rates; b, protein copy
##  number in single cells over time (grey) against the deterministic average (black);
##  c, the spread of copy numbers once the cells have settled, with the theoretical
##  distribution. Demo: illustrative rates for one bacterial gene (not data): mRNA is
##  made in rare bursts and each copy is translated many times, so proteins vary far
##  more from cell to cell than a Poisson process would give.
## =========================================================================
MODEL  <- "two_stage"  # "two_stage": gene -> mRNA -> protein; "birth_death": protein made and lost directly
K_M    <- 0.2          # two_stage: mRNA made per TIME_UNIT
G_M    <- 0.1          # two_stage: mRNA decay rate per TIME_UNIT (mean mRNA lifetime 1/G_M)
K_P    <- 2            # proteins made per mRNA per TIME_UNIT (birth_death: per cell per TIME_UNIT)
G_P    <- 0.01         # protein loss rate per TIME_UNIT (decay plus dilution)
N_RUNS <- 30           # simulated cells (1 to 100)
T_END  <- 1000         # simulated time
TIME_UNIT <- "min"
SEED   <- 20261207     # random seed: the same seed gives the same figure
GENE   <- NULL         # the gene or protein, for the legend; NULL = "a protein"

## =========================================================================
##  5. The figure: exact stochastic simulation of gene expression (Gillespie's direct
##     method, one run per cell, starting with no mRNA or protein). a, reaction scheme;
##     b, protein copy number per cell over time with the deterministic average;
##     c, copy numbers pooled over the second half of the run against theory
##     (Poisson for birth_death; negative binomial with the exact mean and Fano factor
##     for two_stage). Demo message: bursty translation makes protein noise far larger
##     than Poisson.                                           (183 x 78 mm)
## =========================================================================
library(patchwork)
if (!MODEL %in% c("two_stage", "birth_death")) stop("D2F-E1001: ", "MODEL must be \"two_stage\" or \"birth_death\"; nothing was saved.")
pos <- function(v) is.numeric(v) && length(v) == 1 && is.finite(v) && v > 0
for (nm in c("K_P", "G_P", "T_END")) if (!pos(get(nm))) stop("D2F-E1001: ", nm, " must be one positive number; nothing was saved.")
if (MODEL == "two_stage") for (nm in c("K_M", "G_M")) if (!pos(get(nm))) stop("D2F-E1001: ", nm, " must be one positive number; nothing was saved.")
if (!is.numeric(N_RUNS) || length(N_RUNS) != 1 || N_RUNS < 1 || N_RUNS > 100 || N_RUNS != round(N_RUNS)) stop("D2F-E1001: ", "N_RUNS must be a whole number from 1 to 100; nothing was saved.")
two <- MODEL == "two_stage"
mu <- if (two) K_M * K_P / (G_M * G_P) else K_P / G_P               # stationary mean protein number
fano <- if (two) 1 + K_P / (G_M + G_P) else 1                        # exact stationary Fano factor
ev <- N_RUNS * T_END * (if (two) 2 * K_M + 2 * K_P * K_M / G_M else 2 * K_P)   # expected reactions at steady state
if (ev > 5e6) stop("D2F-E1001: ", "About ", format(round(ev), big.mark = ","), " reactions would be simulated (limit 5 million); shorten T_END or N_RUNS; nothing was saved.")
demo <- is.null(GENE) && two && isTRUE(all.equal(c(K_M, G_M, K_P, G_P), c(0.2, 0.1, 2, 0.01)))
if (is.null(GENE)) GENE <- if (demo) "a protein of one bacterial gene (illustrative rates, not data)" else "a protein"
num <- function(v, d = 3) format(signif(v, d), scientific = FALSE, drop0trailing = TRUE, trim = TRUE)

## ---- 5a. Simulate ----------------------------------------------------------------------------------
tg <- seq(0, T_END, length.out = 501); ng <- length(tg)
ssa <- function() {
  m <- 0; p <- 0; t <- 0; gi <- 1; out <- matrix(NA_real_, ng, 2)
  repeat {
    a <- if (two) c(K_M, G_M * m, K_P * m, G_P * p) else c(0, 0, K_P, G_P * p)
    a0 <- sum(a); tau <- if (a0 > 0) -log(stats::runif(1)) / a0 else Inf
    while (gi <= ng && tg[gi] < t + tau) { out[gi, ] <- c(m, p); gi <- gi + 1 }
    if (gi > ng) break
    t <- t + tau; r <- stats::runif(1) * a0; cs <- cumsum(a); j <- which(r < cs)[1]
    if (j == 1) m <- m + 1 else if (j == 2) m <- m - 1 else if (j == 3) p <- p + 1 else p <- p - 1
  }
  out
}
set.seed(SEED)
runs <- lapply(seq_len(N_RUNS), function(i) ssa())
traj <- do.call(rbind, lapply(seq_len(N_RUNS), function(i) data.frame(cell = i, time = tg, mRNA = runs[[i]][, 1], protein = runs[[i]][, 2])))
det_p <- if (two) { h <- T_END / 20000; p <- 0; out <- numeric(ng); out[1] <- 0; tt <- 0; k <- 2          # RK4 on dp/dt = K_P m(t) - G_P p
  mt <- function(t) K_M / G_M * (1 - exp(-G_M * t)); f <- function(t, p) K_P * mt(t) - G_P * p
  for (s in seq_len(20000)) { k1 <- f(tt, p); k2 <- f(tt + h / 2, p + h / 2 * k1); k3 <- f(tt + h / 2, p + h / 2 * k2); k4 <- f(tt + h, p + h * k3)
    p <- p + h / 6 * (k1 + 2 * k2 + 2 * k3 + k4); tt <- tt + h; while (k <= ng && tg[k] <= tt + 1e-9) { out[k] <- p; k <- k + 1 } }
  out } else K_P / G_P * (1 - exp(-G_P * tg))
settle_t <- 4 / min(G_P, if (two) G_M else Inf)                      # about 98% of the way to steady state
late <- traj[traj$time >= T_END / 2, ]
m_sim <- mean(late$protein); v_sim <- stats::var(late$protein); fano_sim <- v_sim / m_sim
settled <- T_END / 2 >= settle_t

## ---- 5b. Draw ----------------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; HA <- 22; HB <- if (doc) 70 else 58; pt <- NATURE$small_pt
lab <- if (two) c("Gene", "mRNA", "Protein") else c("Gene", "Protein")
bw <- text_width_mm(lab, NATURE$text_pt) + 8; bh <- 7; by <- 13
bx <- W * (if (two) c(0.14, 0.5, 0.86) else c(0.25, 0.75))
by <- 14; boxes <- round_boxes(bx, rep(by, length(bx)), bw, bh)
p_a <- nature_canvas(W, HA) +
  annotate("polygon", x = boxes$x, y = boxes$y, group = boxes$id, fill = rep(tint(c(nature_pal[["grey_mid"]], if (two) nature_pal[["orange"]], nature_pal[["blue"]]), 0.75), table(boxes$id)),
           colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
  mm_text(bx, by, lab, pt = NATURE$text_pt) +
  mm_text(1, HA - 1, "a", pt = NATURE$tag_pt, fontface = "bold", hjust = 0, vjust = 1)
arrow_r <- function(x0, x1, y, what, rate) { hd <- arrow_head(x1, y, 0, len = 1.3, width = 1.1)      # rate above, process below
  list(annotate("segment", x = x0, xend = x1 - 1.2, y = y, yend = y, colour = nature_pal[["ink"]], linewidth = pt_line(0.5)),
       annotate("polygon", x = hd$x, y = hd$y, fill = nature_pal[["ink"]], colour = NA), mm_text((x0 + x1) / 2, y + 2.2, rate, pt = pt),
       mm_text((x0 + x1) / 2, y - 2.2, what, pt = pt)) }
arrow_d <- function(x, txt, left = FALSE) { hd <- arrow_head(x, 2.2, -90, len = 1.3, width = 1.1)
  list(annotate("segment", x = x, xend = x, y = by - bh / 2 - 0.6, yend = 3.4, colour = nature_pal[["ink"]], linewidth = pt_line(0.5)),
       annotate("polygon", x = hd$x, y = hd$y, fill = nature_pal[["ink"]], colour = NA),
       mm_text(x + if (left) -1.6 else 1.6, 4.2, txt, pt = pt, hjust = if (left) 1 else 0)) }
ru <- paste0(" per ", TIME_UNIT)
if (two) {
  p_a <- p_a + arrow_r(bx[1] + bw[1] / 2 + 0.6, bx[2] - bw[2] / 2 - 0.6, by, "transcription", paste0(num(K_M), ru)) +
    arrow_r(bx[2] + bw[2] / 2 + 0.6, bx[3] - bw[3] / 2 - 0.6, by, "translation", paste0(num(K_P), " per mRNA", ru)) +
    arrow_d(bx[2], paste0("decay, ", num(G_M), ru)) + arrow_d(bx[3], paste0("loss, ", num(G_P), ru), left = TRUE)
} else p_a <- p_a + arrow_r(bx[1] + bw[1] / 2 + 0.6, bx[2] - bw[2] / 2 - 0.6, by, "synthesis", paste0(num(K_P), ru)) + arrow_d(bx[2], paste0("loss, ", num(G_P), ru), left = TRUE)
binw <- max(1, diff(pretty(c(0, max(late$protein)), 25))[1]); edges <- seq(0, ceiling((max(late$protein) + 1) / binw) * binw, by = binw)
ax_t <- nice_axis(c(0, T_END), include_zero = TRUE); ax_p <- nice_axis(c(0, traj$protein, det_p, max(edges)), include_zero = TRUE)
p_b <- ggplot(traj, aes(time, protein, group = cell)) +
  geom_step(colour = nature_pal[["grey_light"]], linewidth = pt_line(0.25)) +
  geom_step(data = traj[traj$cell == 1, ], colour = nature_pal[["blue"]], linewidth = pt_line(0.5)) +
  annotate("line", x = tg, y = det_p, colour = nature_pal[["ink"]], linewidth = pt_line(0.75)) +
  scale_x_continuous(breaks = ax_t$breaks[ax_t$breaks <= T_END], limits = c(0, T_END), expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_p$breaks, limits = ax_p$limits, expand = c(0, 0)) +
  labs(x = paste0("Time (", TIME_UNIT, ")"), y = "Protein molecules per cell") + theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
h <- graphics::hist(late$protein, breaks = edges - 0.5, plot = FALSE, right = FALSE)
hist_df <- data.frame(mid = h$mids + 0.5 - binw / 2 + (binw - 1) / 2, share = 100 * h$counts / sum(h$counts))
kk <- 0:max(edges); pmf <- if (two) stats::dnbinom(kk, size = mu / (fano - 1), mu = mu) else stats::dpois(kk, mu)
th <- data.frame(mid = hist_df$mid, share = 100 * vapply(seq_len(nrow(hist_df)), function(i) sum(pmf[kk >= edges[i] & kk < edges[i + 1]]), 0))
ax_s <- nice_axis(c(0, hist_df$share, th$share), include_zero = TRUE, n = 3)
y_lo <- min(ax_p$limits[1], min(hist_df$mid[hist_df$share > 0]) - binw / 2)      # a bar at 0 copies reaches below 0
if (y_lo < ax_p$limits[1]) { ax_p$limits[1] <- y_lo; p_b <- p_b + scale_y_continuous(breaks = ax_p$breaks, limits = ax_p$limits, expand = c(0, 0)) }
p_c <- ggplot() + geom_col(data = hist_df[hist_df$share > 0, ], aes(share, mid), orientation = "y", width = binw * 0.9, fill = tint(nature_pal[["blue"]], 0.5)) +
  geom_path(data = th, aes(share, mid), colour = nature_pal[["vermillion"]], linewidth = pt_line(0.75)) +
  scale_y_continuous(breaks = ax_p$breaks, limits = ax_p$limits, expand = c(0, 0)) +
  scale_x_continuous(breaks = ax_s$breaks, limits = ax_s$limits, expand = c(0, 0)) +
  labs(x = "Share of samples (%)", y = "Protein molecules per cell") + theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
p_b <- p_b + labs(tag = "b") + theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
p_c <- p_c + labs(tag = "c") + theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
fig <- free(p_a) / (p_b | p_c) + plot_layout(heights = grid::unit(c(HA, 1), c("mm", "null")))
fig[[2]] <- fig[[2]] + plot_layout(widths = c(3, 1.2))
H <- HA + HB

## ---- 5c. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_gillespie_", MODEL)
nature_check(list(p_a, p_b, p_c), W, H)
save_nature(fig, name, W, H)
write_source(if (two) traj else traj[, c("cell", "time", "protein")], file.path("nature_figures", paste0(name, "_source_data_trajectories.csv")))
write_source(data.frame(time = tg, deterministic_protein = det_p), file.path("nature_figures", paste0(name, "_source_data_deterministic.csv")))
legend_txt <- paste0("Fig. | Noise in the expression of ", GENE, ", by exact stochastic simulation (Gillespie's direct method) of ", N_RUNS,
  if (N_RUNS == 1) " cell" else " cells", ", each starting with no mRNA or protein. ",
  "a, Reactions and their rates", if (two) paste0(": each mRNA is translated about ", num(K_P / G_M), " times in its mean lifetime of ", num(1 / G_M), " ", TIME_UNIT, ", so proteins are made in bursts") else "", ". ",
  "b, Protein molecules per cell over time (grey; one cell in blue) and the deterministic average from the rate equations (black). ",
  "c, Copy numbers pooled over the second half of the run (every cell at ", ng %/% 2 + 1, " evenly spaced times; bins of ", binw, ") against the theoretical steady state (vermillion): ",
  if (two) "a negative binomial with the exact mean and Fano factor of the two-stage model (Shahrezaei and Swain, 2008; accurate when mRNA decays much faster than protein)" else "a Poisson distribution",
  ". Simulated mean ", num(m_sim), " and Fano factor (variance/mean) ", num(fano_sim), "; theory ", num(mu), " and ", num(fano),
  if (two) paste0(" (Fano 1 + translation rate/(mRNA decay + protein loss)), ", if (fano > 2) paste0("about ", round(fano), " times the Poisson value, the signature of bursty expression") else "close to the Poisson value", ".") else " (Poisson).",
  if (!settled) paste0(" The second half starts before the cells settle (about ", num(settle_t), " ", TIME_UNIT, "), so the spread there is not yet the steady state.") else "",
  " Samples within a cell are correlated in time, so the simulated numbers vary with SEED; more cells or a longer run narrows that.")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
