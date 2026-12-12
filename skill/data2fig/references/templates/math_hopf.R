## =========================================================================
##  Nature-standard figure of a Hopf bifurcation in a two-variable system
##      dx/dt = F_X(x, y, mu),   dy/dt = F_Y(x, y, mu)
##  Paste the WHOLE script into RStudio and press Source. No data file is needed.
##  a, the equilibrium against the parameter mu (solid stable, dashed unstable) and,
##  where the equilibrium is unstable, the highest and lowest x on the stable limit
##  cycle that surrounds it; the Hopf points, where oscillation starts, are marked.
##  b, the phase plane at one value of mu: nullclines, a trajectory winding out onto
##  the limit cycle. c, x and y against time at that value: sustained oscillation.
##  Demo: Sel'kov's model of glycolysis (Strogatz, Nonlinear Dynamics and Chaos,
##  section 7.3) with a = 0.08: ADP x and F6P y oscillate for a middle range of the
##  input flux b, and are steady when it is low or high.
## =========================================================================
## Your system, as two R functions of x, y and the parameter mu (evaluated on whole vectors)
F_X <- function(x, y, mu) -x + 0.08 * y + x^2 * y     # dx/dt
F_Y <- function(x, y, mu) mu - 0.08 * y - x^2 * y     # dy/dt
MU_RANGE <- c(0.2, 1.2)   # the parameter axis of panel a: from, to
MU_SHOW  <- 0.6           # the parameter value shown in panels b and c
X_RANGE  <- c(0, 3)       # the region searched for equilibria and drawn in b: x from, to
Y_RANGE  <- c(0, 3)       #                                                  y from, to
T_END    <- 100           # the time span of panel c
## Wording (NULL = the demo wording, or plain mu, x and y)
MU_LABEL  <- NULL  # axis title of the parameter, unit in parentheses, e.g. "Input flux, b (scaled units)"
X_LABEL   <- NULL  # axis title of x, e.g. "ADP, x (scaled units)"
Y_LABEL   <- NULL  # axis title of y
T_LABEL   <- NULL  # axis title of time, e.g. "Time (min)"
MU_NAME   <- NULL  # the parameter's symbol in the legend, e.g. "b"
X_NAME    <- NULL  # short names of x and y for the key and legend, e.g. "ADP"
Y_NAME    <- NULL
SYSTEM_OF <- NULL  # what the system is, for the legend title, e.g. "Sel'kov's model of glycolysis"
EQUATION  <- NULL  # the equations as printed in the legend; NULL = written from F_X and F_Y

## =========================================================================
##  5. The figure: a Hopf bifurcation. Equilibria by Newton's method from a 7 x 7 grid
##     of starting points at each of 161 values of mu; stability from the eigenvalues of
##     the Jacobian (central differences); limit cycles by fourth-order Runge-Kutta
##     integration from just beside each unstable equilibrium at 41 values of mu.
##     a, bifurcation diagram; b, phase plane at MU_SHOW; c, time course at MU_SHOW.
##     Demo message: glycolysis oscillates only for a middle range of input flux.
##                                                              (183 x 66 mm)
## =========================================================================
library(patchwork)
for (nm in c("F_X", "F_Y")) if (!is.function(get(nm))) stop("D2F-E1001: ", nm, " must be a function of x, y and mu; nothing was saved.")
rng_ok <- function(r) is.numeric(r) && length(r) == 2 && all(is.finite(r)) && r[2] > r[1]
for (nm in c("MU_RANGE", "X_RANGE", "Y_RANGE")) if (!rng_ok(get(nm))) stop("D2F-E1001: ", nm, " must be two increasing numbers (from, to); nothing was saved.")
if (!is.numeric(MU_SHOW) || length(MU_SHOW) != 1 || !is.finite(MU_SHOW) || MU_SHOW < MU_RANGE[1] || MU_SHOW > MU_RANGE[2])
  stop("D2F-E1001: ", "MU_SHOW must be one value inside MU_RANGE; nothing was saved.")
if (!is.numeric(T_END) || length(T_END) != 1 || !is.finite(T_END) || T_END <= 0) stop("D2F-E1001: ", "T_END must be one positive number; nothing was saved.")
sx <- diff(X_RANGE); sy <- diff(Y_RANGE)
fx <- function(x, y, mu) F_X(x, y, mu) + 0 * x                   # + 0 * x: a constant becomes a vector
fy <- function(x, y, mu) F_Y(x, y, mu) + 0 * x
tst <- tryCatch(suppressWarnings(c(fx(X_RANGE[1] + c(0.3, 0.6) * sx, Y_RANGE[1] + c(0.4, 0.7) * sy, rep(MU_SHOW, 2)),
                                   fy(X_RANGE[1] + c(0.3, 0.6) * sx, Y_RANGE[1] + c(0.4, 0.7) * sy, rep(MU_SHOW, 2)))), error = function(e) NULL)
if (length(tst) != 4) stop("D2F-E1001: ", "F_X and F_Y must work on whole vectors of x, y and mu (use ifelse(), not if()); nothing was saved.")
demo <- is.null(SYSTEM_OF) && identical(deparse(body(F_X)), "-x + 0.08 * y + x^2 * y") && identical(deparse(body(F_Y)), "mu - 0.08 * y - x^2 * y")
if (is.null(SYSTEM_OF)) SYSTEM_OF <- if (demo) "Sel'kov's model of glycolysis (a = 0.08)" else "the system"
if (is.null(MU_NAME)) MU_NAME <- if (demo) "b" else "\u03bc"
if (is.null(X_NAME)) X_NAME <- if (demo) "ADP, x" else "x"
if (is.null(Y_NAME)) Y_NAME <- if (demo) "F6P, y" else "y"
if (is.null(MU_LABEL)) MU_LABEL <- if (demo) "Input flux, b (scaled units)" else paste0("Parameter, ", MU_NAME)
if (is.null(X_LABEL)) X_LABEL <- if (demo) "ADP, x (scaled units)" else "x"
if (is.null(Y_LABEL)) Y_LABEL <- if (demo) "F6P, y (scaled units)" else "y"
if (is.null(T_LABEL)) T_LABEL <- if (demo) "Time (scaled units)" else "Time"
V_LABEL <- if (demo) "Concentration (scaled units)" else "Value"
if (is.null(EQUATION)) EQUATION <- if (demo) "dx/dt = \u2212x + ay + x\u00b2y, dy/dt = b \u2212 ay \u2212 x\u00b2y" else
  paste0("dx/dt = ", paste(deparse(body(F_X)), collapse = " "), ", dy/dt = ", paste(deparse(body(F_Y)), collapse = " "))
num <- function(v, d = 3) sub("^-", "\u2212", as.character(signif(v, d)))

## ---- 5a. Equilibria and their stability over mu -----------------------------------------------
jac <- function(x, y, mu) { hx <- 1e-6 * sx; hy <- 1e-6 * sy
  list(a = (fx(x + hx, y, mu) - fx(x - hx, y, mu)) / (2 * hx), b = (fx(x, y + hy, mu) - fx(x, y - hy, mu)) / (2 * hy),
       c = (fy(x + hx, y, mu) - fy(x - hx, y, mu)) / (2 * hx), d = (fy(x, y + hy, mu) - fy(x, y - hy, mu)) / (2 * hy)) }
newton <- function(x, y, mu, iter = 60) {
  for (it in seq_len(iter)) { f1 <- fx(x, y, mu); f2 <- fy(x, y, mu); J <- jac(x, y, mu); dt <- J$a * J$d - J$b * J$c
    dx <- (J$d * f1 - J$b * f2) / dt; dy <- (-J$c * f1 + J$a * f2) / dt
    dx[!is.finite(dx)] <- 0; dy[!is.finite(dy)] <- 0; x <- x - dx; y <- y - dy }
  list(x = x, y = y)
}
equilibria <- function(mus) {
  g <- expand.grid(i = 1:7, j = 1:7, k = seq_along(mus))
  r <- suppressWarnings(newton(X_RANGE[1] + (g$i - 0.5) / 7 * sx, Y_RANGE[1] + (g$j - 0.5) / 7 * sy, mus[g$k]))
  mu <- mus[g$k]
  ok <- suppressWarnings(is.finite(r$x) & is.finite(r$y) & abs(fx(r$x, r$y, mu)) < 1e-8 * (1 + sx) & abs(fy(r$x, r$y, mu)) < 1e-8 * (1 + sy) &
        r$x >= X_RANGE[1] - 1e-9 * sx & r$x <= X_RANGE[2] + 1e-9 * sx & r$y >= Y_RANGE[1] - 1e-9 * sy & r$y <= Y_RANGE[2] + 1e-9 * sy)
  ok[is.na(ok)] <- FALSE
  e <- data.frame(k = g$k[ok], mu = mu[ok], x = r$x[ok], y = r$y[ok])
  e <- e[!duplicated(data.frame(e$k, round(e$x / sx, 4), round(e$y / sy, 4))), ]
  J <- suppressWarnings(jac(e$x, e$y, e$mu)); e$trace <- J$a + J$d; e$det <- J$a * J$d - J$b * J$c
  e$stable <- e$trace < 0 & e$det > 0
  e[order(e$k, e$x, e$y), ]
}
mus <- seq(MU_RANGE[1], MU_RANGE[2], length.out = 161)
eq <- equilibria(mus)
if (!nrow(eq)) stop("D2F-E2005: ", "No equilibrium was found inside X_RANGE and Y_RANGE for any mu in MU_RANGE; nothing was saved.")
tr_at <- function(m, x0, y0) { r <- newton(x0, y0, m, 30); J <- jac(r$x, r$y, m); J$a + J$d }
seg <- list(); hopf <- list()
for (k in seq_len(length(mus) - 1)) { A <- eq[eq$k == k, ]; B <- eq[eq$k == k + 1, ]
  if (!nrow(A) || !nrow(B)) next
  for (j in seq_len(nrow(B))) { d <- sqrt(((A$x - B$x[j]) / sx)^2 + ((A$y - B$y[j]) / sy)^2); i <- which.min(d)
    if (d[i] > 0.05) next                                         # not the same branch
    a <- A[i, ]; b <- B[j, ]
    if (a$stable == b$stable) { seg[[length(seg) + 1]] <- data.frame(mu = a$mu, x = a$x, mu2 = b$mu, x2 = b$x, stable = a$stable); next }
    is_hopf <- a$det > 0 && b$det > 0 && sign(a$trace) != sign(b$trace)
    mm <- if (is_hopf) tryCatch(stats::uniroot(function(m) tr_at(m, a$x, a$y), c(a$mu, b$mu), tol = 1e-10)$root, error = function(e) NA) else NA
    if (is.na(mm)) mm <- a$mu + (if (a$det > 0 && b$det > 0) a$trace / (a$trace - b$trace) else 0.5) * (b$mu - a$mu)
    f <- (mm - a$mu) / (b$mu - a$mu); xm <- a$x + f * (b$x - a$x); ym <- a$y + f * (b$y - a$y)
    seg[[length(seg) + 1]] <- data.frame(mu = c(a$mu, mm), x = c(a$x, xm), mu2 = c(mm, b$mu), x2 = c(xm, b$x), stable = c(a$stable, b$stable))
    if (is_hopf) { r <- newton(xm, ym, mm, 30); J <- jac(r$x, r$y, mm)
      hopf[[length(hopf) + 1]] <- data.frame(mu = mm, x = r$x, y = r$y, omega = sqrt(J$a * J$d - J$b * J$c), stable_below = a$stable) }
  } }
seg <- do.call(rbind, seg); hopf <- if (length(hopf)) do.call(rbind, hopf) else NULL
if (!is.null(hopf)) for (v in c("mu", "x", "y")) hopf[[v]][abs(hopf[[v]]) < 1e-9 * max(abs(c(MU_RANGE, X_RANGE, Y_RANGE)))] <- 0   # 9e-12 is 0

## ---- 5b. Stable limit cycles, by integration from beside each unstable equilibrium -------------
rk4 <- function(x, y, mu, h) {
  k1x <- fx(x, y, mu); k1y <- fy(x, y, mu)
  k2x <- fx(x + h / 2 * k1x, y + h / 2 * k1y, mu); k2y <- fy(x + h / 2 * k1x, y + h / 2 * k1y, mu)
  k3x <- fx(x + h / 2 * k2x, y + h / 2 * k2y, mu); k3y <- fy(x + h / 2 * k2x, y + h / 2 * k2y, mu)
  k4x <- fx(x + h * k3x, y + h * k3y, mu); k4y <- fy(x + h * k3x, y + h * k3y, mu)
  list(x = x + h / 6 * (k1x + 2 * k2x + 2 * k3x + k4x), y = y + h / 6 * (k1y + 2 * k2y + 2 * k3y + k4y))
}
far <- function(x, y) !is.finite(x) | !is.finite(y) | abs(x - mean(X_RANGE)) > 20 * sx | abs(y - mean(Y_RANGE)) > 20 * sy
mus_c <- sort(unique(round(c(seq(MU_RANGE[1], MU_RANGE[2], length.out = 41), MU_SHOW), 10)))   # round: 0.6 and 0.6000000000000001 are one value
eqc <- equilibria(mus_c); src <- eqc[!eqc$stable & eqc$det > 0, ]   # unstable foci and nodes (not saddles)
settle <- function(mu, x0, y0, trace, det, n_st = 30000) {         # run every start at once; measure the last quarter
  lam <- abs(trace) / 2 + sqrt(pmax(trace^2 / 4 - det, 0)); p_lin <- 2 * pi / sqrt(pmax(det, 1e-12))
  h <- min(min(p_lin) / 60, 0.2 / max(lam, 1e-12)); xs <- x0 + 0.01 * sx; ys <- y0; X <- matrix(NA_real_, n_st, length(mu))
  for (s in seq_len(n_st)) { r <- suppressWarnings(rk4(xs, ys, mu, h)); bad <- far(r$x, r$y); xs <- r$x; ys <- r$y
    xs[bad] <- NA; ys[bad] <- NA; X[s, ] <- xs }
  w1 <- (n_st / 2 + 1):(3 * n_st / 4); w2 <- (3 * n_st / 4 + 1):n_st
  do.call(rbind, lapply(seq_along(mu), function(k) { a1 <- range(X[w1, k]); a2 <- range(X[w2, k])
    out <- data.frame(mu = mu[k], x_min = a2[1], x_max = a2[2], period = NA_real_, state = "cycle")
    if (anyNA(c(a1, a2))) { out$state <- "escaped"; return(out) }
    amp <- diff(a2); if (amp < 1e-3 * sx) { out$state <- "rest"; return(out) }
    if (abs(amp - diff(a1)) > 0.02 * amp) { out$state <- "unsettled"; return(out) }
    v <- X[w2, k] - mean(a2); up <- which(head(v, -1) < 0 & tail(v, -1) >= 0)
    if (length(up) < 3) { out$state <- "unsettled"; return(out) }
    out$period <- mean(diff(up)) * h; out }))
}
cyc <- data.frame(mu = numeric(), x_min = numeric(), x_max = numeric(), period = numeric())
n_unsettled <- 0
if (nrow(src)) { st <- settle(src$mu, src$x, src$y, src$trace, src$det); n_unsettled <- sum(st$state == "unsettled")
  cyc <- st[st$state == "cycle", c("mu", "x_min", "x_max", "period")]
  cyc <- cyc[!duplicated(round(cyc[, c("mu", "x_min", "x_max")], 6)), ] }
## supercritical: on the unstable side the cycle shrinks to zero amplitude (about as the square root of the distance)
kind <- if (is.null(hopf)) character() else {
  d <- c(0.04, 0.01) * diff(MU_RANGE); tests <- expand.grid(i = seq_len(nrow(hopf)), j = 1:2)
  m <- hopf$mu[tests$i] + ifelse(hopf$stable_below[tests$i], 1, -1) * d[tests$j]
  inr <- m >= MU_RANGE[1] & m <= MU_RANGE[2]; amp <- rep(NA_real_, nrow(tests))
  if (any(inr)) { r <- newton(hopf$x[tests$i[inr]], hopf$y[tests$i[inr]], m[inr], 30); J <- jac(r$x, r$y, m[inr])
    st <- settle(m[inr], r$x, r$y, J$a + J$d, J$a * J$d - J$b * J$c, 40000)
    amp[inr] <- ifelse(st$state == "cycle", st$x_max - st$x_min, ifelse(st$state == "rest", 0, NA)) }
  vapply(seq_len(nrow(hopf)), function(i) { a4 <- amp[tests$i == i & tests$j == 1]; a1 <- amp[tests$i == i & tests$j == 2]
    if (anyNA(c(a4, a1))) "unknown" else if (a4 > 0 && a1 > 0 && a1 / a4 < 0.75) "super" else if (a1 > 0) "sub" else "none" }, "") }

## ---- 5c. The trajectory at MU_SHOW ----------------------------------------------------------------
es <- eqc[abs(eqc$mu - MU_SHOW) < 1e-12, ]
if (!nrow(es)) stop("D2F-E2005: ", "No equilibrium inside X_RANGE and Y_RANGE at MU_SHOW; nothing was saved.")
e0 <- es[order(es$stable, -es$det), ][1, ]                         # an unstable one if there is one
cyc_show <- cyc[abs(cyc$mu - MU_SHOW) < 1e-12, ]; has_cycle <- nrow(cyc_show) > 0
p_show <- if (has_cycle) cyc_show$period[1] else 2 * pi / sqrt(max(e0$det, 1e-12))
n_c <- min(2e5, max(4000, ceiling(60 * T_END / p_show))); hc <- T_END / n_c
x <- e0$x + (if (has_cycle || !e0$stable) 0.05 else 0.3) * sx; y <- e0$y
tc <- data.frame(t = 0, x = x, y = y); keep <- unique(round(seq(1, n_c, length.out = 3000)))
P <- matrix(NA_real_, n_c, 2)
for (s in seq_len(n_c)) { r <- suppressWarnings(rk4(x, y, MU_SHOW, hc)); x <- r$x; y <- r$y; if (far(x, y)) break; P[s, ] <- c(x, y) }
if (anyNA(P)) stop("D2F-E2005: ", "The trajectory at MU_SHOW leaves the region (or the equations give NaN); nothing was saved.")
tc <- rbind(tc, data.frame(t = keep * hc, x = P[keep, 1], y = P[keep, 2]))
d_end <- sqrt(((es$x - P[n_c, 1]) / sx)^2 + ((es$y - P[n_c, 2]) / sy)^2); k_end <- which.min(d_end)
end_txt <- if (d_end[k_end] < 0.01) { if (abs(es$x[k_end] - e0$x) < 1e-9 * sx && abs(es$y[k_end] - e0$y) < 1e-9 * sy) "returns to it" else
  paste0("moves to the stable equilibrium at (", num(es$x[k_end]), ", ", num(es$y[k_end]), ")") } else
  "keeps moving without settling within the time shown (no settled cycle was found here: a slow or stiff oscillation may need a longer run)"
if (has_cycle) {                                                    # run on for 30 periods, then keep one
  for (s in seq_len(ceiling(30 * p_show / hc))) { r <- rk4(x, y, MU_SHOW, hc); x <- r$x; y <- r$y }
  n1 <- ceiling(p_show / hc) + 2; C <- matrix(NA_real_, n1, 2)
  for (s in seq_len(n1)) { r <- rk4(x, y, MU_SHOW, hc); x <- r$x; y <- r$y; C[s, ] <- c(x, y) }
  loop <- data.frame(x = C[, 1], y = C[, 2])
}

## ---- 5d. Draw ----------------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; H <- if (doc) 140 else 66
inside <- function(r, n = 5) { b <- round(pretty(r, n), 10); b[b >= r[1] & b <= r[2]] }     # round: 1.2 + 2e-16 would fall off the axis
ax_mu <- list(breaks = inside(MU_RANGE), limits = MU_RANGE + c(-0.03, 0) * diff(MU_RANGE))   # a gap at the corner keeps the first labels apart
va <- c(seg$x, seg$x2, cyc$x_min, cyc$x_max); ax_a <- nice_axis(va, include_zero = min(va) >= 0 && min(va) < 0.25 * max(va))
seg$run <- NA_integer_; run <- 0L                                   # join the short pieces into lines, so dashes run on
for (i in seq_len(nrow(seg))) { prev <- which(abs(seg$mu2[seq_len(i - 1)] - seg$mu[i]) < 1e-12 & abs(seg$x2[seq_len(i - 1)] - seg$x[i]) < 1e-12 &
                                              seg$stable[seq_len(i - 1)] == seg$stable[i])
  seg$run[i] <- if (length(prev)) seg$run[prev[1]] else (run <- run + 1L) }
branch <- do.call(rbind, lapply(split(seg, seg$run), function(d) data.frame(run = d$run[1], stable = d$stable[1], mu = c(d$mu[1], d$mu2), x = c(d$x[1], d$x2))))
branch$type <- factor(ifelse(branch$stable, "stable", "unstable"), levels = c("stable", "unstable"))
cyc_long <- rbind(data.frame(mu = cyc$mu, x = cyc$x_min), data.frame(mu = cyc$mu, x = cyc$x_max))
p_a <- ggplot() +
  geom_vline(xintercept = MU_SHOW, colour = nature_pal[["grey_light"]], linewidth = pt_line(0.5), linetype = "dotted") +
  geom_path(data = branch, aes(mu, x, group = run, linetype = type), colour = nature_pal[["ink"]], linewidth = pt_line(0.75)) +
  scale_linetype_manual(values = c(stable = "solid", unstable = "22"), guide = "none") +
  (if (nrow(cyc_long)) geom_point(data = cyc_long, aes(mu, x), colour = nature_pal[["ink"]], size = 0.7, shape = 16)) +
  (if (!is.null(hopf)) geom_point(data = hopf, aes(mu, x), shape = 21, size = 1.6, fill = "white", colour = nature_pal[["vermillion"]], stroke = pt_stroke(0.75))) +
  scale_x_continuous(breaks = ax_mu$breaks, limits = ax_mu$limits, expand = c(0, 0), labels = label_minus()) +
  scale_y_continuous(breaks = ax_a$breaks, limits = ax_a$limits, expand = c(0, 0), labels = label_minus()) +
  coord_cartesian(clip = "off") + labs(x = MU_LABEL, y = X_LABEL) + theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
gx <- seq(X_RANGE[1], X_RANGE[2], length.out = 201); gy <- seq(Y_RANGE[1], Y_RANGE[2], length.out = 201)
gr <- expand.grid(x = gx, y = gy); gr$fx <- suppressWarnings(fx(gr$x, gr$y, MU_SHOW)); gr$fy <- suppressWarnings(fy(gr$x, gr$y, MU_SHOW))
bx <- inside(X_RANGE, if (doc) 3 else 5); byy <- inside(Y_RANGE, if (doc) 3 else 5)   # document text is larger
p_b <- ggplot() +
  geom_contour(data = gr, aes(x, y, z = fx), breaks = 0, colour = nature_pal[["blue"]], linewidth = pt_line(0.5)) +
  geom_contour(data = gr, aes(x, y, z = fy), breaks = 0, colour = nature_pal[["orange"]], linewidth = pt_line(0.5)) +
  geom_path(data = tc, aes(x, y), colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.25))
if (has_cycle) { kt <- which.max(loop$y); ia <- ((kt - 1 + 0:4) %% nrow(loop)) + 1
  p_b <- p_b + geom_path(data = loop, aes(x, y), colour = nature_pal[["ink"]], linewidth = pt_line(0.75)) +
    geom_path(data = loop[ia, ], aes(x, y), colour = nature_pal[["ink"]], linewidth = pt_line(0.75),
              arrow = grid::arrow(length = grid::unit(1.3, "mm"), type = "closed", angle = 25)) }
p_b <- p_b + annotate("point", x = es$x, y = es$y, shape = 21, size = 1.6, stroke = pt_stroke(0.75), colour = nature_pal[["ink"]],
                      fill = ifelse(es$stable, nature_pal[["ink"]], "white")) +
  scale_x_continuous(breaks = bx, labels = label_minus()) + scale_y_continuous(breaks = byy, labels = label_minus()) +
  coord_cartesian(xlim = X_RANGE, ylim = Y_RANGE, expand = FALSE) +
  labs(x = X_LABEL, y = Y_LABEL) + theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
tl <- rbind(data.frame(t = tc$t, v = tc$x, var = X_NAME), data.frame(t = tc$t, v = tc$y, var = Y_NAME))
tl$var <- factor(tl$var, levels = c(X_NAME, Y_NAME))
ax_t <- nice_axis(c(0, T_END), include_zero = TRUE); ax_v <- nice_axis(tl$v)
p_c <- ggplot(tl, aes(t, v, colour = var)) + geom_line(linewidth = pt_line(0.5)) +
  scale_colour_manual(values = setNames(c(nature_pal[["blue"]], nature_pal[["orange"]]), levels(tl$var)), name = NULL) +
  scale_x_continuous(breaks = ax_t$breaks[ax_t$breaks <= T_END], limits = c(0, T_END), expand = c(0, 0), labels = label_minus()) +
  scale_y_continuous(breaks = ax_v$breaks, limits = ax_v$limits, expand = c(0, 0), labels = label_minus()) +
  coord_cartesian(clip = "off") + labs(x = T_LABEL, y = V_LABEL) + theme_nature() +
  theme(legend.position = "top", legend.margin = margin(0, 0, 0, 0), legend.key.width = grid::unit(4, "mm"), plot.margin = margin(1, 3, 1, 1, "mm"))
fig <- (if (doc) p_a / (p_b + p_c) else p_a + p_b + p_c) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- 5e. Check, save, source data, legend --------------------------------------------------
name <- "fig_hopf"
nature_check(list(p_a, p_b, p_c), W, H)
save_nature(fig, name, W, H)
write_source(eq[, c("mu", "x", "y", "trace", "det", "stable")], file.path("nature_figures", paste0(name, "_source_data_equilibria.csv")))
write_source(cyc, file.path("nature_figures", paste0(name, "_source_data_cycles.csv")))
if (!is.null(hopf)) write_source(hopf[, c("mu", "x", "y", "omega")], file.path("nature_figures", paste0(name, "_source_data_hopf.csv")))
write_source(tc, file.path("nature_figures", paste0(name, "_source_data_trajectory.csv")))
hopf_txt <- if (is.null(hopf)) paste0("No Hopf bifurcation lies in this range of ", MU_NAME, ". ") else paste0(paste(vapply(seq_len(nrow(hopf)), function(i)
  paste0("At ", MU_NAME, " = ", num(hopf$mu[i]), " (open circle) a pair of complex eigenvalues of the Jacobian crosses the imaginary axis at \u00b1", num(hopf$omega[i]), "i: ",
         "the equilibrium is stable for ", MU_NAME, if (hopf$stable_below[i]) " below" else " above", " this value and unstable just", if (hopf$stable_below[i]) " above" else " below", " it, ",
         switch(kind[i],
           super = paste0("where a stable limit cycle grows from zero amplitude (a supercritical Hopf bifurcation; period at onset 2\u03c0/\u03c9 = ", num(2 * pi / hopf$omega[i]), ")."),
           sub = "but the stable cycle found next to it (1% of the parameter range away) does not shrink towards zero amplitude: the bifurcation is subcritical (oscillation starts at a finite amplitude), or the cycle grows too steeply to resolve here (as in a canard explosion).",
           none = "and no stable cycle is found next to it on the unstable side, so the bifurcation is probably subcritical.",
           "and simulation next to it did not settle, so its type is not stated.")), ""), collapse = " "), " ")
legend_txt <- paste0("Fig. | ", if (is.null(hopf)) "Stability of the equilibria of " else "Hopf bifurcation in ", SYSTEM_OF, ", ", EQUATION, ". ",
  "a, Equilibrium value of x against ", MU_NAME, " (solid, stable; dashed, unstable) and, where the equilibrium is unstable, the lowest and highest x on the ",
  "stable limit cycle (filled circles), from simulation; the dotted line marks ", MU_NAME, " = ", num(MU_SHOW), ", shown in b and c. ", hopf_txt,
  "b, Phase plane at ", MU_NAME, " = ", num(MU_SHOW), ": nullclines dx/dt = 0 (blue) and dy/dt = 0 (orange), crossing at the ", if (nrow(es) > 1) paste0(nrow(es), " equilibria") else "equilibrium", " (filled, stable; open, unstable); a trajectory started beside ",
  if (nrow(es) > 1) paste0("the one at (", num(e0$x), ", ", num(e0$y), ")") else "it", " (grey) ",
  if (has_cycle) paste0("winds out onto the limit cycle (black; the arrow gives the direction of motion), of period ", num(cyc_show$period[1]),
                        " with x from ", num(cyc_show$x_min[1]), " to ", num(cyc_show$x_max[1]), ". ") else paste0(end_txt, ". "),
  "c, ", X_NAME, " (blue) and ", Y_NAME, " (orange) against time from the same start: ", if (has_cycle) "a sustained oscillation. " else if (d_end[k_end] < 0.01) "they settle to a steady state. " else "they have not settled by the end. ",
  "Equilibria by Newton's method from a 7 \u00d7 7 grid of starts at each of 161 values of ", MU_NAME, ", stability from the eigenvalues of the Jacobian ",
  "(central differences); limit cycles by fourth-order Runge\u2013Kutta integration from beside each unstable equilibrium at ", length(mus_c), " values of ", MU_NAME,
  ", measured over the last quarter of the run", if (n_unsettled) paste0(" (", n_unsettled, if (n_unsettled == 1) " run" else " runs", " that had not settled left out)") else "",
  ". Equilibria are searched only inside the plotted ranges of x and y; unstable limit cycles are not found this way.")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
