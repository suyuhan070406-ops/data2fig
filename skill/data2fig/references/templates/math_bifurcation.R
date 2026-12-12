## =========================================================================
##  Nature-standard bifurcation diagram of a one-dimensional system
##      dx/dt = F(x, mu)
##  Paste the WHOLE script into RStudio and press Source. No data file is needed: the
##  input is the equation below. The equilibria are traced over mu, stable ones drawn
##  solid and unstable ones dashed; the bifurcation points (saddle-node, transcritical,
##  pitchfork) are found and named. Demo: a gene that activates its own transcription,
##  driven by a signal s (Strogatz, Nonlinear Dynamics and Chaos, exercise 3.7.4):
##  above a threshold signal the gene switches on, and stays on when the signal is removed.
## =========================================================================
F_X <- function(x, mu) mu + x^2 / (1 + x^2) - 0.4 * x   # dx/dt, a function of x and the parameter mu
MU_RANGE <- c(0, 0.08)     # the parameter axis (horizontal): from, to
X_RANGE  <- c(0, 3)        # the state axis (vertical): from, to (equilibria are searched inside it)
SHOW_FLOW <- TRUE          # TRUE: grey arrows show whether x rises or falls at each point of a grid
## Wording (NULL = the demo wording, or plain mu and x)
MU_LABEL  <- NULL  # horizontal axis title, unit in parentheses, e.g. "Signal, s (scaled units)"
X_LABEL   <- NULL  # vertical axis title, unit in parentheses, e.g. "Protein, x (scaled units)"
MU_NAME   <- NULL  # the parameter's symbol in the legend, e.g. "s"; NULL = "mu" written as the Greek letter
X_NAME    <- NULL  # the state's symbol, e.g. "x"
SYSTEM_OF <- NULL  # what the system is, for the legend title, e.g. "a self-activating gene"
EQUATION  <- NULL  # the equation as printed in the legend; NULL = written from F_X

## =========================================================================
##  5. The figure: bifurcation diagram of dx/dt = F_X(x, mu). For each mu on a fine
##     grid, every equilibrium in X_RANGE is found (sign changes refined by uniroot,
##     touching zeros by optimize) and classified by the sign of dF/dx; equilibria are
##     joined into branches across mu; bifurcation points are solved for exactly
##     (F = 0 and dF/dx = 0 by Newton's method in x and mu) and classified.
##     Demo message: the gene switches on above a threshold signal and stays on
##     when the signal falls back (bistability and hysteresis).   (89 x 70 mm)
## =========================================================================
if (!is.function(F_X)) stop("D2F-E1001: ", "F_X must be a function of x and mu, e.g. function(x, mu) mu * x - x^3; nothing was saved.")
rng_ok <- function(r) is.numeric(r) && length(r) == 2 && all(is.finite(r)) && r[1] < r[2]
if (!rng_ok(MU_RANGE)) stop("D2F-E1001: ", "MU_RANGE must be two numbers, smaller first; nothing was saved.")
if (!rng_ok(X_RANGE)) stop("D2F-E1001: ", "X_RANGE must be two numbers, smaller first; nothing was saved.")
body_txt <- function(f) paste(deparse(body(f), width.cutoff = 500L), collapse = " ")
demo <- is.null(SYSTEM_OF) && body_txt(F_X) == "mu + x^2/(1 + x^2) - 0.4 * x"
if (is.null(MU_NAME)) MU_NAME <- if (demo) "s" else "\u03bc"
if (is.null(X_NAME)) X_NAME <- "x"
if (is.null(MU_LABEL)) MU_LABEL <- if (demo) "Signal, s (scaled units)" else paste0("Parameter, ", MU_NAME)
if (is.null(X_LABEL)) X_LABEL <- if (demo) "Protein, x (scaled units)" else paste0("Equilibrium, ", X_NAME)
if (is.null(SYSTEM_OF)) SYSTEM_OF <- if (demo) "a gene that activates its own transcription, driven by a signal s" else "the system"
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
and_list <- function(v) if (length(v) < 2) v else paste(paste(v[-length(v)], collapse = ", "), "and", v[length(v)])
num <- function(v, d = 3) true_minus(as.character(signif(ifelse(abs(v) < 1e-9 * max(1, abs(v)), 0, v), d)))
m0 <- MU_RANGE[1]; sm <- diff(MU_RANGE); x0 <- X_RANGE[1]; sx <- diff(X_RANGE)
pad <- 0.03; P_MU <- MU_RANGE + c(-1, 1) * pad * sm; P_X <- X_RANGE + c(-1, 1) * pad * sx

## ---- 5a. Evaluate F (vectorised if it allows it, else point by point) -------------
ev <- function(x, mu) {
  one <- function(a, b) {
    r <- tryCatch(suppressWarnings(F_X(a, b)), error = function(e)
      stop("D2F-E1001: ", "F_X gives an error at x = ", signif(a, 4), ", mu = ", signif(b, 4), ": ", conditionMessage(e), "; nothing was saved."))
    if (length(r) != 1L) stop("D2F-E1001: ", "F_X must give one number for one point; nothing was saved.")
    r
  }
  n <- max(length(x), length(mu)); x <- rep_len(x, n); mu <- rep_len(mu, n)
  v <- tryCatch(suppressWarnings(F_X(x, mu)), error = function(e) NULL)
  if (!is.null(v) && length(v) == n && n > 2L) {                 # spot-check three points one at a time
    k <- unique(c(1L, (n + 1L) %/% 2L, n))
    ok <- vapply(k, function(i) { r <- tryCatch(suppressWarnings(as.numeric(F_X(x[i], mu[i]))), error = function(e) NA_real_)
      length(r) == 1L && ((is.na(r) && is.na(v[i])) || isTRUE(all.equal(r, as.numeric(v[i])))) }, TRUE)
    if (!all(ok)) v <- NULL
  }
  if (is.null(v) || length(v) != n) v <- mapply(one, x, mu)
  v <- suppressWarnings(as.numeric(v)); v[!is.finite(v)] <- NA; v
}
hx <- 1e-6 * sx; hm <- 1e-6 * sm
Fx <- function(x, mu) (ev(x + hx, mu) - ev(x - hx, mu)) / (2 * hx)
Fm <- function(x, mu) (ev(x, mu + hm) - ev(x, mu - hm)) / (2 * hm)
Fxx <- function(x, mu) (ev(x + 1e3 * hx, mu) - 2 * ev(x, mu) + ev(x - 1e3 * hx, mu)) / (1e3 * hx)^2
gv <- ev(rep(seq(x0, x0 + sx, length.out = 200), 200), rep(seq(m0, m0 + sm, length.out = 200), each = 200))
if (all(is.na(gv))) stop("D2F-E1001: ", "F_X gives no finite value in X_RANGE x MU_RANGE; nothing was saved.")
scale_f <- stats::median(abs(gv), na.rm = TRUE); if (!is.finite(scale_f) || scale_f == 0) scale_f <- max(abs(gv), na.rm = TRUE)
if (!is.finite(scale_f) || scale_f == 0) stop("D2F-E1001: ", "F_X is 0 everywhere in the region; nothing was saved.")

## ---- 5b. Equilibria for each mu, their stability, and branches ----------------------
NMU <- 401; mus <- seq(m0, m0 + sm, length.out = NMU)
xs <- seq(x0, x0 + sx, length.out = 1601)
roots_at <- function(mu) {
  f1 <- function(x) ev(x, rep(mu, length(x)))
  fv <- f1(xs); ok <- is.finite(fv); big <- max(abs(fv), na.rm = TRUE)
  r <- xs[ok & abs(fv) <= 1e-12 * big]
  sc <- which(ok[-1] & ok[-length(fv)] & sign(fv[-1]) * sign(fv[-length(fv)]) < 0)
  for (i in sc) r <- c(r, stats::uniroot(f1, xs[c(i, i + 1)], tol = 1e-12 * sx)$root)
  af <- ifelse(ok, abs(fv), Inf); lm <- which(diff(sign(diff(af))) > 0) + 1
  for (i in lm) { o <- stats::optimize(function(x) abs(f1(x)), xs[c(i - 1, i + 1)], tol = 1e-12 * sx)
    if (o$objective <= 1e-9 * big) r <- c(r, o$minimum) }
  r <- r[vapply(r, function(z) { v <- f1(z); is.finite(v) && abs(v) <= 1e-6 * max(big, 1e-300) }, TRUE)]   # not a pole
  if (!length(r)) return(numeric(0))                           # (an empty vector indexed by TRUE gives NA)
  r <- sort(r); r[c(TRUE, diff(r) > 1e-6 * sx)]
}
eqs <- do.call(rbind, lapply(seq_along(mus), function(i) { r <- roots_at(mus[i])
  if (length(r)) data.frame(i = i, mu = mus[i], x = r) else NULL }))
if (is.null(eqs) || !nrow(eqs)) stop("D2F-E2005: ", "No equilibrium lies in X_RANGE for any mu in MU_RANGE; widen the ranges; nothing was saved.")
if (max(table(eqs$i)) > 12) stop("D2F-E2005: ", "More than 12 equilibria at one mu: they are probably not isolated (a whole interval of ",
                                 "equilibria); nothing was saved.")
eqs$fx <- Fx(eqs$x, eqs$mu)
sx_tol <- 1e-6 * scale_f / sx
eqs$stab <- ifelse(eqs$fx < -sx_tol, "stable", ifelse(eqs$fx > sx_tol, "unstable", "neutral"))
# join equilibria at neighbouring mu into branches (nearest x, within 6 % of the x range)
eqs$branch <- NA_integer_; nb <- 0
prev <- NULL
for (i in seq_len(NMU)) {
  cur <- which(eqs$i == i)
  if (length(cur) && length(prev)) {
    d <- outer(eqs$x[cur], eqs$x[prev], function(a, b) abs(a - b))
    used <- rep(FALSE, length(prev))
    for (k in order(apply(d, 1, min))) {
      dk <- ifelse(used, Inf, d[k, ]); j <- which.min(dk)       # nearest equilibrium not yet taken
      if (length(j) && is.finite(dk[j]) && dk[j] < 0.06 * sx) { eqs$branch[cur[k]] <- eqs$branch[prev[j]]; used[j] <- TRUE }
    }
  }
  for (k in cur[is.na(eqs$branch[cur])]) { nb <- nb + 1; eqs$branch[k] <- nb }
  prev <- cur
}
# pieces of one stability along each branch (drawn as separate lines)
eqs <- eqs[order(eqs$branch, eqs$i), ]
eqs$piece <- cumsum(c(TRUE, diff(eqs$branch) != 0 | eqs$stab[-1] != eqs$stab[-nrow(eqs)]))

## ---- 5c. Bifurcation points: F = 0 and dF/dx = 0, solved in (x, mu) ----------------
cand <- list()
for (b in unique(eqs$branch)) {
  e <- eqs[eqs$branch == b, ]
  if (nrow(e) >= 2) {
    ch <- which(sign(e$fx[-1]) != sign(e$fx[-nrow(e)]))            # dF/dx changes sign along the branch
    for (k in ch) cand[[length(cand) + 1]] <- c(e$x[k], e$mu[k])
  }
  for (k in c(1, nrow(e))) if (e$i[k] > 1 && e$i[k] < NMU)          # a branch that ends inside the range: a fold
    cand[[length(cand) + 1]] <- c(e$x[k], e$mu[k])
}
newton2 <- function(x, mu) {
  for (it in 1:60) {
    g <- c(ev(x, mu), Fx(x, mu)); if (anyNA(g)) return(NULL)
    if (abs(g[1]) < 1e-11 * scale_f && abs(g[2]) < 1e-7 * scale_f / sx) return(c(x, mu))
    J <- rbind(c(Fx(x, mu), Fm(x, mu)), c(Fxx(x, mu), (Fx(x, mu + 1e3 * hm) - Fx(x, mu - 1e3 * hm)) / (2e3 * hm)))
    st <- tryCatch(solve(J, -g), error = function(e) NULL); if (is.null(st) || anyNA(st)) return(NULL)
    st <- st * min(1, 0.05 / max(abs(st[1]) / sx, abs(st[2]) / sm, 1e-300)); x <- x + st[1]; mu <- mu + st[2]
  }
  g <- c(ev(x, mu), Fx(x, mu)); if (!anyNA(g) && abs(g[1]) < 1e-8 * scale_f && abs(g[2]) < 1e-4 * scale_f / sx) c(x, mu) else NULL
}
# typical sizes of dF/dmu and d2F/dx2 over the region, to judge "zero" relative to the system itself
gm_ <- seq(m0, m0 + sm, length.out = 25); gx_ <- seq(x0, x0 + sx, length.out = 25); gg <- expand.grid(x = gx_, mu = gm_)
typ_fm <- stats::median(abs(Fm(gg$x, gg$mu)), na.rm = TRUE); typ_fxx <- stats::median(abs(Fxx(gg$x, gg$mu)), na.rm = TRUE)
if (!is.finite(typ_fm) || typ_fm == 0) typ_fm <- scale_f / sm
if (!is.finite(typ_fxx) || typ_fxx == 0) typ_fxx <- scale_f / sx^2
resid <- function(x, mu) abs(ev(x, mu)) / scale_f + abs(Fx(x, mu)) * sx / scale_f
bif <- data.frame(x = numeric(), mu = numeric(), type = character())
for (c0 in cand) {
  r <- newton2(c0[1], c0[2]); if (is.null(r)) next
  # Newton converges slowly at a degenerate point (pitchfork, transcritical): try the nearby round values
  rr <- c(round(r[1] / (1e-3 * sx)) * 1e-3 * sx, round(r[2] / (1e-3 * sm)) * 1e-3 * sm)
  for (cand2 in list(rr, c(rr[1], r[2]), c(r[1], rr[2]))) if (isTRUE(resid(cand2[1], cand2[2]) <= resid(r[1], r[2]) + 1e-9)) { r <- cand2; break }
  if (r[1] < x0 - 1e-9 * sx || r[1] > x0 + sx + 1e-9 * sx || r[2] < m0 - 1e-9 * sm || r[2] > m0 + sm + 1e-9 * sm) next
  if (nrow(bif) && min(abs(bif$x - r[1]) / sx + abs(bif$mu - r[2]) / sm) < 2e-3) next
  fm <- Fm(r[1], r[2]); fxx <- Fxx(r[1], r[2])
  if (abs(fm) > 1e-3 * typ_fm) {                                 # a fold needs F_xx != 0 and creates or destroys a pair
    dm <- 0.01 * sm; n_lo <- length(roots_at(r[2] - dm)); n_hi <- length(roots_at(r[2] + dm))
    if (abs(fxx) <= 1e-3 * typ_fxx || n_lo == n_hi) next          # not a bifurcation (e.g. mu - x^3 at 0)
  }
  type <- if (abs(fm) > 1e-3 * typ_fm) "saddle-node (fold)" else if (abs(fxx) > 1e-3 * typ_fxx) "transcritical" else "pitchfork"
  if (type == "pitchfork") {                                     # super- or subcritical: stability of the new branches
    fxxx <- (ev(r[1] + 2e3 * hx, r[2]) - 2 * ev(r[1] + 1e3 * hx, r[2]) + 2 * ev(r[1] - 1e3 * hx, r[2]) - ev(r[1] - 2e3 * hx, r[2])) / (2 * (1e3 * hx)^3)
    type <- if (fxxx < 0) "supercritical pitchfork" else "subcritical pitchfork"
  }
  bif <- rbind(bif, data.frame(x = r[1], mu = r[2], type = type))
}
bif$x[abs(bif$x) < 1e-7 * sx] <- 0; bif$mu[abs(bif$mu) < 1e-7 * sm] <- 0
bif <- bif[order(bif$mu, bif$x), ]
# parameter ranges with two or more stable equilibria (bistability)
nstab <- tapply(eqs$stab == "stable", eqs$i, sum); nstab <- nstab[as.character(seq_len(NMU))]; nstab[is.na(nstab)] <- 0
multi <- as.vector(nstab >= 2); runs <- rle(multi); ends <- cumsum(runs$lengths); starts <- ends - runs$lengths + 1
bistable <- data.frame(from = mus[starts[runs$values]], to = mus[ends[runs$values]])

## ---- 5d. Draw -----------------------------------------------------------------------------
W <- 89; H <- 70
flow <- NULL
if (isTRUE(SHOW_FLOW)) {                                          # grey arrows: up where F > 0, down where F < 0
  gm <- seq(m0, m0 + sm, length.out = 14)[-c(1, 14)]; gxs <- seq(x0, x0 + sx, length.out = 12)[-c(1, 12)]
  fl <- expand.grid(mu = gm, x = gxs); fl$f <- ev(fl$x, fl$mu)
  d_e <- vapply(seq_len(nrow(fl)), function(k) { e <- eqs[abs(eqs$mu - fl$mu[k]) <= sm / (NMU - 1), ]
    if (nrow(e)) min(abs(e$x - fl$x[k])) else Inf }, 0)
  d_b <- vapply(seq_len(nrow(fl)), function(k) if (nrow(bif)) min(abs(bif$mu - fl$mu[k]) / sm + abs(bif$x - fl$x[k]) / sx) else Inf, 0)
  fl <- fl[is.finite(fl$f) & fl$f != 0 & d_e > 0.05 * sx & d_b > 0.06, ]       # none on a branch or a bifurcation marker
  if (nrow(fl)) flow <- data.frame(mu = fl$mu, y0 = fl$x - sign(fl$f) * 0.025 * sx, y1 = fl$x + sign(fl$f) * 0.025 * sx)
}
brk <- function(r) { b <- pretty(r, 5); b[b >= r[1] - 1e-9 * diff(r) & b <= r[2] + 1e-9 * diff(r)] }
lt <- c(stable = "solid", unstable = "22", neutral = "dotted")
lab <- c(stable = "Stable equilibrium", unstable = "Unstable equilibrium", neutral = "Neutral (dF/dx = 0)")
nr <- rle(paste(eqs$branch, eqs$stab)); show_neutral <- any(grepl("neutral$", nr$values) & nr$lengths >= 2)   # lone points sit at bifurcations
k_st <- intersect(names(lab), unique(eqs$stab[eqs$stab != "neutral" | show_neutral]))
fig <- ggplot() +
  (if (!is.null(flow)) geom_segment(data = flow, aes(x = mu, xend = mu, y = y0, yend = y1), colour = nature_pal[["grey_mid"]],
     linewidth = pt_line(0.25), arrow = grid::arrow(length = grid::unit(0.7, "mm"), type = "closed", angle = 25))) +
  geom_path(data = eqs[eqs$stab != "neutral" | show_neutral, ], aes(mu, x, group = piece, linetype = stab), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
  (if (nrow(bif)) geom_point(data = transform(bif, what = "Bifurcation point"), aes(mu, x, shape = what), size = 1.6,
     fill = "white", colour = nature_pal[["ink"]], stroke = pt_stroke(0.5))) +
  scale_linetype_manual(values = lt[k_st], breaks = k_st, labels = lab[k_st], name = NULL) +
  scale_shape_manual(values = c("Bifurcation point" = 21), name = NULL) +
  scale_x_continuous(breaks = brk(MU_RANGE), labels = label_minus(), expand = c(0, 0)) +
  scale_y_continuous(breaks = brk(X_RANGE), labels = label_minus(), expand = c(0, 0)) +
  coord_cartesian(xlim = P_MU, ylim = P_X, expand = FALSE, clip = "off") +
  guides(linetype = guide_legend(order = 1, override.aes = list(colour = nature_pal[["blue"]], linewidth = pt_line(0.75))),
         shape = guide_legend(order = 2)) +
  labs(x = MU_LABEL, y = X_LABEL) +
  theme_nature() + theme(legend.position = "top", legend.box = "vertical", legend.spacing.y = grid::unit(0.3, "mm"),
                         legend.margin = margin(0, 0, 0, 0), legend.key.width = grid::unit(5, "mm"), legend.box.just = "left",
                         legend.justification = "left", plot.margin = margin(1, 3, 1, 1, "mm"))

## ---- 5e. Check, save, source data, legend ---------------------------------------------------
name <- "fig_bifurcation"
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_source(data.frame(mu = eqs$mu, x = eqs$x, dFdx = eqs$fx, stability = eqs$stab, branch = eqs$branch),
             file.path("nature_figures", paste0(name, "_source_data_equilibria.csv")))
write_source(bif, file.path("nature_figures", paste0(name, "_source_data_bifurcations.csv")))
expr_text <- function(f) {
  b <- body(f); if (is.call(b) && identical(b[[1]], as.name("{"))) return(NULL)
  s <- body_txt(f)
  s <- gsub("\\^2(?![0-9.])", "\u00b2", s, perl = TRUE); s <- gsub("\\^3(?![0-9.])", "\u00b3", s, perl = TRUE)
  s <- gsub("\\^4(?![0-9.])", "\u2074", s, perl = TRUE); s <- gsub("\\^5(?![0-9.])", "\u2075", s, perl = TRUE)
  s <- gsub("([0-9.]+) \\* ([A-Za-z(])", "\\1\\2", s); s <- gsub("([\u00b2\u00b3\u2074\u2075]) \\* ([A-Za-z(])", "\\1\\2", s)
  s <- gsub("\\b([A-Za-z]) \\* \\(", "\\1(", s, perl = TRUE); s <- gsub("\\) \\* ([A-Za-z(])", ")\\1", s)
  s <- gsub(" \\* ", " \u00b7 ", s); s <- gsub(" - ", " \u2212 ", s); s <- gsub("(^|\\()-", "\\1\u2212", s)
  s <- gsub("(?<![A-Za-z_.])mu(?![A-Za-z_0-9.])", MU_NAME, s, perl = TRUE)
  s <- gsub("(?<![A-Za-z_.])x(?![A-Za-z_0-9.(])", X_NAME, s, perl = TRUE)
  s
}
if (is.null(EQUATION)) { e <- expr_text(F_X); EQUATION <- if (!is.null(e)) paste0("d", X_NAME, "/dt = ", e) else NULL }
bif_txt <- if (nrow(bif)) paste0(if (nrow(bif) == 1) "Bifurcation point (open circle): " else "Bifurcation points (open circles): ",
  paste0(bif$type, " at ", MU_NAME, " = ", num(bif$mu), ", ", X_NAME, " = ", num(bif$x), collapse = "; "), ". ") else
  "No bifurcation point lies in the plotted range. "
step <- sm / (NMU - 1)
snap <- function(v) { if (!nrow(bif)) return(v); j <- which.min(abs(bif$mu - v)); if (abs(bif$mu[j] - v) <= 2.5 * step) bif$mu[j] else v }
if (nrow(bistable)) { bistable$from <- vapply(bistable$from, snap, 0); bistable$to <- vapply(bistable$to, snap, 0) }
fold_mu <- bif$mu[grepl("saddle-node", bif$type)]
hyst <- nrow(bistable) && any(vapply(c(bistable$from, bistable$to), function(v) any(abs(fold_mu - v) <= 1e-9 * sm), TRUE))
bis_txt <- if (nrow(bistable)) paste0("For ", paste0(num(bistable$from), " \u2264 ", MU_NAME, " \u2264 ", num(bistable$to), collapse = " and "),
  " two or more stable equilibria coexist (bistability): which one the system settles at depends on where it starts",
  if (hyst) ", so moving the parameter across the fold and back gives hysteresis" else "", ". ") else ""
legend_txt <- paste0("Fig. | Bifurcation diagram of ", SYSTEM_OF, ". ", if (!is.null(EQUATION)) paste0(EQUATION, ". ") else "",
  "Blue lines: the equilibria (d", X_NAME, "/dt = 0) at each ", MU_NAME, "; solid where stable (\u2202F/\u2202", X_NAME, " < 0), dashed where ",
  "unstable (\u2202F/\u2202", X_NAME, " > 0)", if (show_neutral) "; dotted where \u2202F/\u2202x is 0 (the linear test cannot decide)" else "", ". ",
  if (!is.null(flow)) paste0("Grey arrows: whether ", X_NAME, " rises or falls at that point. ") else "",
  bif_txt, bis_txt,
  "Computed in R: equilibria at ", NMU, " values of ", MU_NAME, " as the zeros of F on a grid of 1,601 values of ", X_NAME,
  ", refined numerically; stability from the sign of \u2202F/\u2202", X_NAME, "; bifurcation points by Newton's method on F = 0 and ",
  "\u2202F/\u2202", X_NAME, " = 0, classified by \u2202F/\u2202", MU_NAME, " and the higher derivatives in ", X_NAME, ".",
  if (demo) " Model: Strogatz, Nonlinear Dynamics and Chaos (2nd edn, 2015), exercise 3.7.4 (scaled units)." else "")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
