## =========================================================================
##  Nature-standard slope field (direction field) of a first-order differential equation
##      dy/dt = F_Y(t, y)
##  with solution curves, and for an autonomous equation (F_Y depends on y only) its
##  equilibrium solutions and phase line. Paste the WHOLE script into RStudio and press
##  Source. No data file is needed: the input is the equation below. Demo: logistic growth
##  with a threshold (Boyce, DiPrima and Meade, Elementary Differential Equations, section 2.5).
## =========================================================================
## Your equation, as an R function of t and y (use * for products, ^ for powers, exp() ... as
## in R). It is evaluated on whole vectors of t and y.
F_Y <- function(t, y) -y * (1 - y) * (1 - y / 3)    # dy/dt
T_RANGE <- c(0, 4)       # the horizontal axis: from, to
Y_RANGE <- c(0, 4)       # the vertical axis: from, to (equilibria are searched inside it)
STARTS  <- data.frame(   # initial values (t0, y0) of the drawn solutions
  t = 0, y = c(0.3, 0.8, 0.95, 1.05, 1.3, 2, 3.9))   # NULL = 7 values of y at the left edge
SOL_TIME <- "forward"    # "forward": each solution followed forwards in t from its initial value
                         # (t >= t0); "both": also backwards (for initial values inside the panel)
PHASE_LINE <- TRUE       # for an autonomous equation: draw its phase line beside the panel
## Wording on the axes and in the legend (NULL = the demo wording, or plain t and y)
X_LABEL     <- NULL  # horizontal axis title, unit in parentheses, e.g. "Time, t (years)"
Y_LABEL     <- NULL  # vertical axis title, unit in parentheses, e.g. "Population, y (thousands)"
T_NAME      <- NULL  # the independent variable's symbol in the key and legend; NULL = "t"
Y_NAME      <- NULL  # the unknown function's symbol; NULL = "y"
EQUATION_OF <- NULL  # what the equation describes, for the legend title, e.g. "Newton's law of cooling"
EQUATION    <- NULL  # the equation as printed in the legend; NULL = written from F

## =========================================================================
##  5. The figure: slope field of dy/dt = F_Y(t, y). Short grey segments: the slope at
##     each grid point (all one length); black: solutions through the initial values in
##     STARTS. For an autonomous equation (F_Y depends on y only): blue lines are the
##     equilibrium solutions, and the phase line beside the panel shows where y rises
##     or falls, with each equilibrium filled (stable), open (unstable) or grey
##     (semi-stable).
##     Demo message: populations below the threshold die out; above it they approach
##     the carrying capacity.                                     (89 x 75 mm)
## =========================================================================
if (!is.function(F_Y))
  stop("D2F-E1001: ", "F_Y must be a function of t and y, e.g. F_Y <- function(t, y) t - y; nothing was saved.")
rng_ok <- function(r) is.numeric(r) && length(r) == 2 && all(is.finite(r)) && r[1] < r[2]
if (!rng_ok(T_RANGE)) stop("D2F-E1001: ", "T_RANGE must be two numbers, smaller first, e.g. T_RANGE <- c(0, 5); nothing was saved.")
if (!rng_ok(Y_RANGE)) stop("D2F-E1001: ", "Y_RANGE must be two numbers, smaller first, e.g. Y_RANGE <- c(0, 3); nothing was saved.")
if (!SOL_TIME %in% c("both", "forward")) stop("D2F-E1001: ", "SOL_TIME must be \"both\" or \"forward\"; nothing was saved.")
body_txt <- function(f) paste(deparse(body(f), width.cutoff = 500L), collapse = " ")
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
and_list <- function(v) if (length(v) < 2) v else paste(paste(v[-length(v)], collapse = ", "), "and", v[length(v)])
num <- function(v, d = 3) true_minus(as.character(signif(ifelse(abs(v) < 1e-9, 0, v), d)))
demo <- is.null(EQUATION_OF) && body_txt(F_Y) == "-y * (1 - y) * (1 - y/3)"
if (is.null(T_NAME)) T_NAME <- "t"
if (is.null(Y_NAME)) Y_NAME <- "y"
if (is.null(X_LABEL)) X_LABEL <- if (demo) "Time, t (scaled units)" else T_NAME
if (is.null(Y_LABEL)) Y_LABEL <- if (demo) "Population, y (scaled units)" else Y_NAME
if (is.null(EQUATION_OF)) EQUATION_OF <- if (demo)
  "logistic growth with a threshold (threshold 1, carrying capacity 3)" else "the equation"
t0 <- T_RANGE[1]; st <- diff(T_RANGE); y0 <- Y_RANGE[1]; sy <- diff(Y_RANGE)
# The panel shows the region plus 3 % on every side, so the lowest tick labels never meet
pad <- 0.03; P_T <- T_RANGE + c(-1, 1) * pad * st; P_Y <- Y_RANGE + c(-1, 1) * pad * sy

## ---- 5a. Evaluate the equation (vectorised if it allows it, else point by point) -
ev <- function(f, t, y) {
  one <- function(a, b) {                                   # one point
    r <- tryCatch(suppressWarnings(f(a, b)), error = function(e)
      stop("D2F-E1001: ", "F_Y gives an error at (", signif(a, 4), ", ", signif(b, 4), "): ", conditionMessage(e),
           ". Check the equation at the top of the script; nothing was saved."))
    if (length(r) != 1L) stop("D2F-E1001: ", "F_Y must give one number for one point; it gave ", length(r), "; nothing was saved.")
    r
  }
  v <- tryCatch(suppressWarnings(f(t, y)), error = function(e) NULL)
  # not vectorised (it uses if(), min(), max() ..., or gives one number for many points): one point at a time
  if (!is.null(v) && length(v) == length(t) && length(t) > 2L) {
    # a function such as min(1, x) - y returns the right length but is not taken point by point:
    # spot-check three points one at a time
    k <- unique(c(1L, (length(t) + 1L) %/% 2L, length(t)))
    vk <- suppressWarnings(as.numeric(v[k])); ok1 <- vapply(k, function(i) {
      r <- tryCatch(suppressWarnings(as.numeric(f(t[i], y[i]))), error = function(e) NA_real_)
      length(r) == 1L && ((is.na(r) && is.na(vk[match(i, k)])) || isTRUE(all.equal(r, vk[match(i, k)])))
    }, TRUE)
    if (!all(ok1)) v <- NULL
  }
  if (is.null(v) || length(v) != length(t) || (length(t) > 1L && !is.numeric(v) && !is.logical(v)))
    v <- mapply(one, t, y)
  v <- suppressWarnings(as.numeric(v)); v[!is.finite(v)] <- NA; v
}
ng <- 240
gt <- seq(P_T[1], P_T[2], length.out = ng); gy <- seq(P_Y[1], P_Y[2], length.out = ng)
gv <- ev(F_Y, rep(gt, ng), rep(gy, each = ng))
inside_g <- rep(gt, ng) >= t0 & rep(gt, ng) <= t0 + st & rep(gy, each = ng) >= y0 & rep(gy, each = ng) <= y0 + sy
if (all(is.na(gv[inside_g])))
  stop("D2F-E1001: ", "F_Y gives no finite value anywhere in T_RANGE x Y_RANGE; nothing was saved.")
n_bad <- sum(is.na(gv[inside_g])); n_in_g <- sum(inside_g)
scale_f <- stats::median(abs(gv[inside_g]), na.rm = TRUE)
if (!is.finite(scale_f) || scale_f == 0) scale_f <- max(abs(gv[inside_g]), na.rm = TRUE)
if (scale_f == 0) stop("D2F-E1001: ", "F_Y is 0 everywhere in the region: every constant is a solution and there is no field to draw; ",
                       "nothing was saved.")

## ---- 5b. Autonomous? Then equilibria (zeros of F_Y in y) and their stability ------
ys <- seq(y0, y0 + sy, length.out = 401)
ts <- t0 + c(0.05, 0.37, 0.71, 0.96) * st
fy <- sapply(ts, function(tt) ev(F_Y, rep(tt, length(ys)), ys))
fin <- rowSums(is.finite(fy)) == ncol(fy)                 # compare only where F_Y is defined
autonomous <- sum(fin) >= 20 && max(abs(fy[fin, ] - fy[fin, 1])) <= 1e-9 * max(abs(fy[fin, ]), 1e-300)
# zeros in y of F_Y(t_k, y): sign changes refined by uniroot, touching zeros by optimize; a "root" where
# |F_Y| stays large is a pole (1/y), not a zero, and is left out
zeros_at <- function(tk) {
  f1 <- function(y) ev(F_Y, rep(tk, length(y)), y)
  yy <- seq(y0, y0 + sy, length.out = 4001); fv <- f1(yy); big <- max(abs(fv), na.rm = TRUE)
  ok <- is.finite(fv); roots <- yy[ok & abs(fv) <= 1e-10 * big]
  sc <- which(ok[-1] & ok[-length(fv)] & sign(fv[-1]) * sign(fv[-length(fv)]) < 0)
  for (i in sc) roots <- c(roots, stats::uniroot(f1, yy[c(i, i + 1)], tol = 1e-12 * sy)$root)
  af <- ifelse(ok, abs(fv), Inf)
  lm <- which(diff(sign(diff(af))) > 0) + 1
  for (i in lm) {
    o <- stats::optimize(function(y) abs(f1(y)), yy[c(i - 1, i + 1)], tol = 1e-12 * sy)
    if (o$objective <= 1e-8 * big) roots <- c(roots, o$minimum)
  }
  roots <- roots[vapply(roots, function(r) { v <- f1(r); is.finite(v) && abs(v) <= 1e-6 * big }, TRUE)]
  if (!length(roots)) return(numeric(0))                       # (an empty vector indexed by TRUE gives NA)
  roots <- sort(roots); roots[c(TRUE, diff(roots) > 1e-6 * sy)]
}
eqs <- data.frame(y = numeric(), type = character())
consts <- numeric()                                           # constant solutions of a t-dependent equation
if (autonomous) {
  f1 <- function(y) ev(F_Y, rep(ts[1], length(y)), y)
  roots <- zeros_at(ts[1])
  if (length(roots) > 20)
    stop("D2F-E2005: ", length(roots), " equilibria found in Y_RANGE: they are probably not isolated; nothing was saved.")
  roots[abs(roots) < 1e-8 * sy] <- 0
  if (length(roots)) {
    # look just below and above each root: closer than any neighbouring root, where F_Y is defined
    gap <- diff(c(-Inf, roots, Inf)); d <- pmin(1e-3 * sy, gap[-length(gap)] / 4, gap[-1] / 4)
    lo <- f1(roots - d); hi <- f1(roots + d)
    type <- ifelse(is.na(lo) & !is.na(hi), ifelse(hi < 0, "stable", "unstable"),
            ifelse(is.na(hi) & !is.na(lo), ifelse(lo > 0, "stable", "unstable"),
            ifelse(lo > 0 & hi < 0, "stable", ifelse(lo < 0 & hi > 0, "unstable", "semi-stable"))))
    side <- ifelse(is.na(lo) & !is.na(hi), "above", ifelse(is.na(hi) & !is.na(lo), "below", ""))
    keep <- !is.na(type)
    eqs <- data.frame(y = roots, type = type, side = side, F_below = lo, F_above = hi)[keep, ]
  }
} else {
  r1 <- zeros_at(ts[1])                                      # y = c with F_Y(t, c) = 0 at every sampled t
  consts <- r1[vapply(r1, function(r) all(abs(ev(F_Y, ts, rep(r, length(ts)))) <= 1e-8 * max(abs(fy), na.rm = TRUE)), TRUE)]
  consts[abs(consts) < 1e-8 * sy] <- 0
}

## ---- 5c. Solutions (RK4 along the unit direction in panel-scaled units) ----------
to_q <- function(t, y) cbind((t - t0) / st, (y - y0) / sy)
dir_q <- function(q) {
  v <- ev(F_Y, t0 + q[1] * st, y0 + q[2] * sy); d <- c(1 / st, v / sy); s <- sqrt(sum(d^2))
  if (!is.finite(s)) return(NULL); d / s
}
h <- 0.004; box <- c(-pad - 0.01, 1 + pad + 0.01); n_jump <- 0
flow <- function(q, sgn, max_n = 4000) {
  out <- matrix(NA_real_, max_n + 1, 2); out[1, ] <- q; n <- 1
  f <- function(p) { d <- dir_q(p); if (is.null(d)) NULL else sgn * d }
  for (i in seq_len(max_n)) {
    k1 <- f(q);                if (is.null(k1)) break
    k2 <- f(q + h / 2 * k1);   if (is.null(k2)) break
    k3 <- f(q + h / 2 * k2);   if (is.null(k3)) break
    k4 <- f(q + h * k3);       if (is.null(k4)) break
    if (sum(k1 * k4) < 0.5) {                               # the slope jumps within one step: a pole
      if (is.finite(v <- ev(F_Y, t0 + q[1] * st, y0 + q[2] * sy)) && abs(v) > 10 * scale_f) n_jump <<- n_jump + 1
      break
    }
    q <- q + h / 6 * (k1 + 2 * k2 + 2 * k3 + k4); n <- n + 1; out[n, ] <- q
    if (any(q < box[1]) || any(q > box[2])) break
  }
  out[seq_len(n), , drop = FALSE]
}
starts <- STARTS
if (is.null(starts)) starts <- data.frame(t = t0, y = y0 + (seq_len(7) - 0.5) / 7 * sy)
if (!is.data.frame(starts) || !all(c("t", "y") %in% names(starts)) || !nrow(starts) ||
    !is.numeric(starts$t) || !is.numeric(starts$y) || anyNA(starts$t) || anyNA(starts$y))
  stop("D2F-E1001: ", "STARTS must be a data frame with numeric columns t and y, e.g. data.frame(t = 0, y = c(1, 2)); nothing was saved.")
sq <- to_q(starts$t, starts$y)
if (any(sq < -1e-9 | sq > 1 + 1e-9))
  stop("D2F-E2005: ", "Every initial value in STARTS must lie inside T_RANGE and Y_RANGE; ", sum(rowSums(sq < -1e-9 | sq > 1 + 1e-9) > 0),
       " do not; nothing was saved.")
clip_poly <- function(q) {                                  # pieces inside the panel, [-pad, 1 + pad] in q
  pieces <- list(); cur <- NULL
  for (i in seq_len(nrow(q) - 1)) {
    a <- q[i, ]; b <- q[i + 1, ]; d <- b - a; s0 <- 0; s1 <- 1; ok <- TRUE
    for (k in 1:2) for (bd in c(0, 1)) {                 # Liang-Barsky
      pk <- if (bd == 0) -d[k] else d[k]; qk <- if (bd == 0) a[k] + pad else 1 + pad - a[k]
      if (abs(pk) < 1e-15) { if (qk < 0) ok <- FALSE } else {
        r <- qk / pk; if (pk < 0) s0 <- max(s0, r) else s1 <- min(s1, r) }
    }
    if (!ok || s0 > s1) { if (!is.null(cur)) { pieces[[length(pieces) + 1]] <- cur; cur <- NULL }; next }
    pa <- a + s0 * d; pb <- a + s1 * d
    if (is.null(cur)) cur <- rbind(pa, pb) else cur <- rbind(cur, pb)
    if (s1 < 1) { pieces[[length(pieces) + 1]] <- cur; cur <- NULL }
  }
  if (!is.null(cur)) pieces[[length(pieces) + 1]] <- cur
  Filter(function(p) nrow(p) >= 2, pieces)
}
sol_rows <- list(); pid <- 0
for (i in seq_len(nrow(sq))) {
  fw <- flow(sq[i, ], 1)
  qq <- if (SOL_TIME == "forward") fw else { bw <- flow(sq[i, ], -1); rbind(bw[nrow(bw):1, , drop = FALSE], fw[-1, , drop = FALSE]) }
  for (pc in clip_poly(qq)) { pid <- pid + 1
    sol_rows[[pid]] <- data.frame(piece = pid, solution = i, t = t0 + pc[, 1] * st, y = y0 + pc[, 2] * sy) }
}
sols <- if (length(sol_rows)) do.call(rbind, sol_rows) else data.frame(piece = integer(), solution = integer(), t = numeric(), y = numeric())

## ---- 5d. Draw (segments sized in mm of the final panel; phase line beside it) -----
W <- 89; H <- 75
pl <- autonomous && isTRUE(PHASE_LINE) && nrow(eqs) > 0
has_eq <- (autonomous && nrow(eqs) > 0) || length(consts) > 0
eq_lab <- c(stable = "Stable equilibrium", unstable = "Unstable equilibrium", "semi-stable" = "Semi-stable equilibrium")
eq_fill <- c(stable = nature_pal[["ink"]], unstable = "white", "semi-stable" = nature_pal[["grey_mid"]])
k_eq <- intersect(names(eq_lab), unique(eqs$type))
key_lab <- c(sol = "Solution", eqline = if (autonomous) "Equilibrium solution" else "Constant solution")
key_col <- c(sol = nature_pal[["ink"]], eqline = nature_pal[["blue"]])
k_lines <- c(if (nrow(sols)) "sol", if (has_eq) "eqline")
brk <- function(r) { b <- pretty(r, 5); b[b >= r[1] - 1e-9 * diff(r) & b <= r[2] + 1e-9 * diff(r)] }
eq_lines <- if (has_eq) data.frame(kind = "eqline", x = P_T[1], xend = P_T[2], y = if (autonomous) eqs$y else consts) else NULL
make_fig <- function(field = NULL, pl_df = NULL) {
  right <- if (pl) 7 else right_mm
  ggplot() +
    (if (!is.null(field)) geom_segment(data = field, aes(x = xs, y = ys, xend = xe, yend = ye),
       colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.35))) +
    (if (has_eq) geom_segment(data = eq_lines, aes(x = x, xend = xend, y = y, yend = y, colour = kind),
                              linewidth = pt_line(0.75))) +
    (if (nrow(sols)) geom_path(data = transform(sols, kind = "sol"), aes(t, y, group = piece, colour = kind),
                               linewidth = pt_line(0.5))) +
    (if (!is.null(pl_df)) geom_segment(data = pl_df$axis, aes(x = x, xend = x, y = y, yend = yend),
                                       colour = nature_pal[["ink"]], linewidth = pt_line(0.5))) +
    (if (!is.null(pl_df) && nrow(pl_df$arrows)) geom_segment(data = pl_df$arrows, aes(x = x, xend = x, y = y, yend = yend),
       colour = nature_pal[["ink"]], linewidth = pt_line(0.5),
       arrow = grid::arrow(length = grid::unit(1.1, "mm"), type = "closed", angle = 25))) +
    (if (!is.null(pl_df)) geom_point(data = pl_df$points, aes(x, y, fill = type), shape = 21,
                                     colour = nature_pal[["ink"]], size = 1.5, stroke = pt_stroke(0.5))) +
    scale_colour_manual(values = key_col[k_lines], breaks = k_lines, labels = key_lab[k_lines], name = NULL) +
    (if (length(k_eq) && pl) scale_fill_manual(values = eq_fill[k_eq], breaks = k_eq, labels = eq_lab[k_eq], name = NULL)) +
    scale_x_continuous(breaks = brk(T_RANGE), labels = label_minus(), expand = c(0, 0)) +
    scale_y_continuous(breaks = brk(Y_RANGE), labels = label_minus(), expand = c(0, 0)) +
    coord_cartesian(xlim = P_T, ylim = P_Y, expand = FALSE, clip = "off") +
    labs(x = X_LABEL, y = Y_LABEL) +
    guides(colour = guide_legend(order = 1, nrow = 1, override.aes = list(linewidth = pt_line(0.75))),
           fill = guide_legend(order = 2, nrow = 1)) +
    theme_nature() +
    theme(legend.position = "top", legend.box = "vertical", legend.margin = margin(0, 0, 0, 0),
          legend.box.spacing = grid::unit(1, "mm"), legend.spacing.y = grid::unit(0.3, "mm"),
          legend.key.width = grid::unit(4, "mm"), legend.key.height = grid::unit(2.6, "mm"),
          legend.justification = "left", legend.box.just = "left",
          plot.margin = margin(1, right, 1, 1, "mm"))
}
bx <- brk(T_RANGE); xl <- format(bx, trim = TRUE)
right_mm <- max(2.5, text_width_mm(xl[length(xl)], NATURE$small_pt) / 2 - (P_T[2] - bx[length(bx)]) / diff(P_T) * 70 + 0.8)
fig <- make_fig()
ps <- panel_size_mm(fig, W, H); pw <- ps$width_mm[1]; ph <- ps$height_mm[1]
pst <- diff(P_T); psy <- diff(P_Y)
nax <- max(6, round(pw / 4.5)); nay <- max(6, round(ph / 4.5)); L_mm <- 2.2   # one segment per ~4.5 mm
fx_pts <- expand.grid(t = P_T[1] + (seq_len(nax) - 0.5) / nax * pst, y = P_Y[1] + (seq_len(nay) - 0.5) / nay * psy)
fv <- ev(F_Y, fx_pts$t, fx_pts$y)
dmm <- cbind(pw / pst, fv * ph / psy); dl <- sqrt(rowSums(dmm^2)); ok <- is.finite(dl)
field <- data.frame(xs = fx_pts$t - dmm[, 1] / dl * L_mm / 2 * pst / pw, ys = fx_pts$y - dmm[, 2] / dl * L_mm / 2 * psy / ph,
                    xe = fx_pts$t + dmm[, 1] / dl * L_mm / 2 * pst / pw, ye = fx_pts$y + dmm[, 2] / dl * L_mm / 2 * psy / ph)[ok, ]
pl_df <- NULL
if (pl) {
  xpl <- P_T[2] + 4 * pst / pw                                    # 4 mm right of the panel
  cuts <- c(P_Y[1], eqs$y, P_Y[2])
  mids <- (cuts[-1] + cuts[-length(cuts)]) / 2; span <- diff(cuts)
  fm <- ev(F_Y, rep(ts[1], length(mids)), mids)
  len <- pmin(span * 0.5, 2.5 * psy / ph)                         # arrows up to 2.5 mm long
  keep <- span > 3.2 * psy / ph & is.finite(fm) & fm != 0         # room for an arrowhead
  arrows_pl <- data.frame(x = xpl, y = mids - sign(fm) * len / 2, yend = mids + sign(fm) * len / 2)[keep, ]
  pl_df <- list(axis = data.frame(x = xpl, y = P_Y[1], yend = P_Y[2]), arrows = arrows_pl,
                points = data.frame(x = xpl, y = eqs$y, type = eqs$type))
}
fig <- make_fig(field, pl_df)

## ---- 5e. Check, save, source data, legend -------------------------------------
name <- "fig_slope_field"
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_source(data.frame(t = fx_pts$t, y = fx_pts$y, dydt = fv),
             file.path("nature_figures", paste0(name, "_source_data_slope_field.csv")))
write_source(sols, file.path("nature_figures", paste0(name, "_source_data_solutions.csv")))
if (has_eq) write_source(eqs, file.path("nature_figures", paste0(name, "_source_data_equilibria.csv")))

expr_text <- function(f) {
  b <- body(f)
  if (is.call(b) && identical(b[[1]], as.name("{"))) return(NULL)
  s <- body_txt(f)
  s <- gsub("\\^2(?![0-9.])", "\u00b2", s, perl = TRUE); s <- gsub("\\^3(?![0-9.])", "\u00b3", s, perl = TRUE)
  s <- gsub("([0-9.]+) \\* ([A-Za-z(])", "\\1\\2", s)
  s <- gsub("([\u00b2\u00b3]) \\* ([A-Za-z(])", "\\1\\2", s)     # x^2 * y -> x2y with a superscript          # 2 * y -> 2y
  s <- gsub("\\b([A-Za-z]) \\* \\(", "\\1(", s, perl = TRUE)   # y * ( -> y(
  s <- gsub("\\) \\* \\(", ")(", s); s <- gsub("\\) \\* ([A-Za-z])", ")\\1", s)
  s <- gsub(" \\* ", " \u00b7 ", s)
  s <- gsub(" - ", " \u2212 ", s); s <- gsub("(^|\\()-", "\\1\u2212", s)
  s <- gsub("(?<![A-Za-z_.])t(?![A-Za-z_0-9.(])", T_NAME, s, perl = TRUE)
  s <- gsub("(?<![A-Za-z_.])y(?![A-Za-z_0-9.(])", Y_NAME, s, perl = TRUE)
  s
}
if (is.null(EQUATION)) { e <- expr_text(F_Y); EQUATION <- if (!is.null(e)) paste0("d", Y_NAME, "/d", T_NAME, " = ", e) else NULL }
n_sol <- nrow(starts)
init_txt <- if (n_sol <= 8) paste0(" (", T_NAME, "\u2080, ", Y_NAME, "\u2080) = ",
  and_list(paste0("(", num(starts$t), ", ", num(starts$y), ")"))) else ""
num_u <- function(v) { for (d in 3:8) { s <- num(v, d); if (!anyDuplicated(s)) return(s) }; num(v, 8) }
eq_txt <- if (autonomous && nrow(eqs)) paste0(if (nrow(eqs) > 1) "They are " else "It is ",
  paste(paste0(Y_NAME, " = ", num_u(eqs$y), ", ", eqs$type,
               ifelse(eqs$side == "", "", paste0(" (from ", eqs$side, "; d", Y_NAME, "/d", T_NAME, " is undefined on the other side)"))),
        collapse = "; "), ".") else ""
legend_txt <- paste0("Fig. | Slope field of ", EQUATION_OF, ". ",
  if (!is.null(EQUATION)) paste0(EQUATION, ". ") else "",
  "Short grey segments have the slope d", Y_NAME, "/d", T_NAME, " at each point of a grid of ", nax, " \u00d7 ", nay,
  " points; all have the same length. ",
  if (n_sol > 1) "Black curves: solutions through " else "Black curve: the solution through ",
  n_sol, " initial value", if (n_sol > 1) "s" else "", init_txt,
  if (SOL_TIME == "forward") paste0(", followed forwards in ", T_NAME) else paste0(", followed backwards and forwards in ", T_NAME),
  if (n_sol > 1) " until they leave the region. " else " until it leaves the region. ",
  if (autonomous) paste0("The equation does not depend on ", T_NAME, " (autonomous). ",
    if (has_eq) paste0("Blue lines: its equilibrium solutions, the constant solutions where d", Y_NAME, "/d", T_NAME,
      " = 0. ", eq_txt, " ",
      if (pl) paste0("Right of the panel, the phase line: arrows show whether ", Y_NAME, " increases or decreases between ",
        "equilibria; ", paste(c(stable = "filled circle, stable", unstable = "open circle, unstable",
                                "semi-stable" = "grey circle, semi-stable")[k_eq], collapse = "; "), ". ") else "")
    else paste0("No equilibrium lies in the plotted range of ", Y_NAME, ". ")) else
    paste0("The equation depends on ", T_NAME, ", so it has no phase line",
           if (length(consts)) paste0("; blue line", if (length(consts) > 1) "s" else "", ": the constant solution",
             if (length(consts) > 1) "s " else " ", and_list(paste0(Y_NAME, " = ", num_u(consts))),
             " (d", Y_NAME, "/d", T_NAME, " = 0 there for every ", T_NAME, ")") else "", ". "),
  "Computed in R: solutions by the fourth-order Runge\u2013Kutta method along the slope, in steps of 0.4% of the panel",
  if (autonomous) paste0("; equilibria as the zeros of d", Y_NAME, "/d", T_NAME, " on a 4,001-point grid of ", Y_NAME,
    ", refined numerically, with stability from the sign of d", Y_NAME, "/d", T_NAME, " just below and above each") else "",
  ".", if (n_jump) paste0(" Solutions stop where the slope jumps (a pole of d", Y_NAME, "/d", T_NAME, ").") else "",
  if (n_bad) paste0(" d", Y_NAME, "/d", T_NAME, " has no finite value at ", n_bad, " of the ", n_in_g,
                         " grid points in the region; nothing is drawn there.") else "",
  if (demo) " Model: Boyce, DiPrima and Meade, Elementary Differential Equations, section 2.5 (logistic growth with a threshold)." else "")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
