## =========================================================================
##  Nature-standard phase portrait (phase-plane diagram) of a two-variable system
##      dx/dt = F_X(x, y),   dy/dt = F_Y(x, y)
##  Paste the WHOLE script into RStudio and press Source. No data file is needed:
##  the input is the two equations below. Demo: the Lotka-Volterra competition model
##  (rabbits x and sheep y; Strogatz, Nonlinear Dynamics and Chaos, section 6.4).
## =========================================================================
## Your system, as two R functions of x and y (use * for products, ^ for powers,
## sin(), exp() ... as in R). They are evaluated on whole vectors of x and y.
F_X <- function(x, y) x * (3 - x - 2 * y)    # dx/dt
F_Y <- function(x, y) y * (2 - x - y)        # dy/dt
X_RANGE <- c(0, 3.5)     # the x axis: from, to (the plotted region; equilibria are searched inside it)
Y_RANGE <- c(0, 2.5)     # the y axis: from, to
STARTS  <- data.frame(   # points the drawn trajectories pass through (each is followed forwards
  x = c(0.25, 0.8, 2.5, 3.4, 3.4, 0.5,  0.3),   # and backwards in time); NULL = a 4 x 3 grid
  y = c(2.4,  2.4, 2.4, 1.5, 0.6, 0.15, 0.9))
SEPARATRICES <- TRUE     # TRUE: also draw the curves running into and out of each saddle
TRAJ_TIME    <- "both"   # "both": each trajectory followed forwards and backwards in time through its
                         # point; "forward": only forwards from its point (an initial value problem)
HIGHLIGHT    <- NULL     # rows of STARTS drawn thicker in vermillion, e.g. 3; NULL = none
HIGHLIGHT_LABEL <- NULL  # their name in the key, e.g. "k = 1"; NULL = "Highlighted trajectory"
REF_LINES    <- NULL     # straight reference lines (dashed), e.g. data.frame(intercept = 0, slope = 1,
                         # label = "y = x"); slope Inf draws the vertical line x = intercept
LYAPUNOV     <- NULL     # a function V(x, y) whose level curves are drawn (dotted grey), e.g.
                         # function(x, y) x^2 + y^2; the legend reports the sign of dV/dt on a grid
V_LEVELS     <- NULL     # the values c of the level curves V = c; NULL = up to 5 chosen in the region
V_NAME       <- "V"      # the function's name in the key and legend
## Wording on the axes and in the legend (NULL = the demo wording, or plain x and y)
X_LABEL   <- NULL  # x-axis title, unit in parentheses, e.g. "Angle, theta (rad)"
Y_LABEL   <- NULL  # y-axis title, unit in parentheses, e.g. "Angular velocity, omega (rad s^-1)"
X_NAME    <- NULL  # the x variable's symbol in the key and legend, e.g. "theta"; NULL = "x"
Y_NAME    <- NULL  # the y variable's symbol, e.g. "omega"; NULL = "y"
SYSTEM_OF <- NULL  # what the system is, for the legend title, e.g. "a damped pendulum"
EQUATIONS <- NULL  # the equations as printed in the legend; NULL = written from F_X and F_Y

## =========================================================================
##  5. The figure: phase portrait of dx/dt = F_X(x, y), dy/dt = F_Y(x, y).
##     Grey arrows: direction of motion (all one length); blue and orange: the
##     nullclines dx/dt = 0 and dy/dt = 0; black: trajectories through STARTS with
##     an arrowhead forwards in time; purple: separatrices of each saddle;
##     circles: equilibria (filled stable, open unstable, grey saddle), found by
##     Newton's method and classified by the Jacobian's eigenvalues.
##     Demo message: which species survives depends on the start; the saddle's
##     stable separatrix splits the plane.                      (89 x 80 mm)
## =========================================================================
if (!is.function(F_X) || !is.function(F_Y))
  stop("F_X and F_Y must be functions of x and y, e.g. F_X <- function(x, y) x * (1 - y); nothing was saved.")
rng_ok <- function(r) is.numeric(r) && length(r) == 2 && all(is.finite(r)) && r[1] < r[2]
if (!rng_ok(X_RANGE)) stop("X_RANGE must be two numbers, smaller first, e.g. X_RANGE <- c(0, 3); nothing was saved.")
if (!rng_ok(Y_RANGE)) stop("Y_RANGE must be two numbers, smaller first, e.g. Y_RANGE <- c(0, 3); nothing was saved.")
if (!TRAJ_TIME %in% c("both", "forward"))
  stop("TRAJ_TIME must be \"both\" or \"forward\"; nothing was saved.")
if (!is.null(LYAPUNOV) && !is.function(LYAPUNOV))
  stop("LYAPUNOV must be a function of x and y, e.g. function(x, y) x^2 + y^2; nothing was saved.")
body_txt <- function(f) paste(deparse(body(f), width.cutoff = 500L), collapse = " ")
demo <- is.null(SYSTEM_OF) && body_txt(F_X) == "x * (3 - x - 2 * y)" && body_txt(F_Y) == "y * (2 - x - y)"
if (is.null(X_NAME)) X_NAME <- "x"
if (is.null(Y_NAME)) Y_NAME <- "y"
if (is.null(X_LABEL)) X_LABEL <- if (demo) "Rabbits, x (scaled units)" else X_NAME
if (is.null(Y_LABEL)) Y_LABEL <- if (demo) "Sheep, y (scaled units)" else Y_NAME
if (is.null(SYSTEM_OF)) SYSTEM_OF <- if (demo)
  "the Lotka\u2013Volterra competition model of rabbits (x) and sheep (y)" else "the system"
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
and_list <- function(v) if (length(v) < 2) v else paste(paste(v[-length(v)], collapse = ", "), "and", v[length(v)])
x0 <- X_RANGE[1]; sx <- diff(X_RANGE); y0 <- Y_RANGE[1]; sy <- diff(Y_RANGE)
# The panel shows the region plus 3 % on every side, so equilibria on its edge are drawn whole and the
# lowest tick labels of the two axes never meet at the corner; curves are drawn to the panel edge
pad <- 0.03; P_X <- X_RANGE + c(-1, 1) * pad * sx; P_Y <- Y_RANGE + c(-1, 1) * pad * sy

## ---- 5a. Evaluate the equations (vectorised if they allow it, else point by point)
ev <- function(f, x, y, nm) {
  v <- tryCatch(suppressWarnings(f(x, y)), error = function(e)
    stop(nm, " gives an error: ", conditionMessage(e), ". Check the equation at the top of the script; nothing was saved."))
  if (length(v) == 1L && length(x) > 1L) v <- rep(v, length(x))           # a constant
  if (length(v) != length(x)) v <- mapply(function(a, b) suppressWarnings(f(a, b))[1], x, y)
  v <- suppressWarnings(as.numeric(v)); v[!is.finite(v)] <- NA; v
}
vel <- function(x, y) cbind(ev(F_X, x, y, "F_X"), ev(F_Y, x, y, "F_Y"))
# A 240 x 240 grid 4 % larger than the panel, offset by a fraction of a step so a
# nullcline lying on a grid line (x = 0, y = 0 ...) is still a sign change
ng <- 240
gx <- seq(x0 - 0.04 * sx, x0 + 1.04 * sx, length.out = ng); gx <- gx + 0.3137 * diff(gx[1:2])
gy <- seq(y0 - 0.04 * sy, y0 + 1.04 * sy, length.out = ng); gy <- gy + 0.2718 * diff(gy[1:2])
gv <- vel(rep(gx, ng), rep(gy, each = ng))
zx <- matrix(gv[, 1], ng, ng); zy <- matrix(gv[, 2], ng, ng)
inside_g <- rep(gx, ng) >= x0 & rep(gx, ng) <= x0 + sx & rep(gy, each = ng) >= y0 & rep(gy, each = ng) <= y0 + sy
bad_g <- inside_g & (is.na(gv[, 1]) | is.na(gv[, 2]))
if (all(bad_g[inside_g]))
  stop("F_X or F_Y gives no finite value anywhere in X_RANGE x Y_RANGE; nothing was saved.")
n_bad <- sum(bad_g); n_in_g <- sum(inside_g)

# Direction of motion in panel-scaled coordinates (q = position / range), unit length
to_q <- function(x, y) cbind((x - x0) / sx, (y - y0) / sy)
dir_q <- function(q) {
  v <- vel(x0 + q[1] * sx, y0 + q[2] * sy); d <- c(v[1] / sx, v[2] / sy); s <- sqrt(sum(d^2))
  if (!is.finite(s) || s < 1e-14) return(NULL); d / s
}

## ---- 5b. Equilibria: Newton's method from a 12 x 12 grid, then the Jacobian ----
jac <- function(x, y) {
  hx <- 1e-6 * sx; hy <- 1e-6 * sy
  v <- vel(c(x + hx, x - hx, x, x), c(y, y, y + hy, y - hy))
  cbind((v[1, ] - v[2, ]) / (2 * hx), (v[3, ] - v[4, ]) / (2 * hy))       # rows F_X, F_Y; columns d/dx, d/dy
}
typ_speed <- stats::median(sqrt((gv[inside_g, 1] / sx)^2 + (gv[inside_g, 2] / sy)^2), na.rm = TRUE)
if (!is.finite(typ_speed) || typ_speed == 0) typ_speed <- 1
newton <- function(x, y) {
  for (it in 1:60) {
    f <- vel(x, y); if (anyNA(f)) return(NULL)
    if (sqrt((f[1] / sx)^2 + (f[2] / sy)^2) < 1e-11 * typ_speed) return(c(x, y))
    J <- jac(x, y); if (anyNA(J)) return(NULL)
    st <- tryCatch(solve(J, -as.numeric(f)), error = function(e) NULL); if (is.null(st)) return(NULL)
    lim <- 0.25 / max(abs(st[1]) / sx, abs(st[2]) / sy, 1e-300)           # at most a quarter of the panel per step
    st <- st * min(1, lim); x <- x + st[1]; y <- y + st[2]
    if (!is.finite(x) || !is.finite(y)) return(NULL)
  }
  f <- vel(x, y); if (!anyNA(f) && sqrt((f[1] / sx)^2 + (f[2] / sy)^2) < 1e-9 * typ_speed) c(x, y) else NULL
}
cen <- (seq_len(12) - 0.5) / 12
eqs <- matrix(numeric(), 0, 2)
for (a in cen) for (b in cen) {
  r <- newton(x0 + a * sx, y0 + b * sy)
  if (is.null(r)) next
  q <- to_q(r[1], r[2])
  if (any(q < -1e-7) || any(q > 1 + 1e-7)) next                         # only equilibria in the region
  if (nrow(eqs) && min(sqrt(((eqs[, 1] - r[1]) / sx)^2 + ((eqs[, 2] - r[2]) / sy)^2)) < 1e-5) next
  eqs <- rbind(eqs, r)
}
if (nrow(eqs) > 25)
  stop(nrow(eqs), " equilibria found in the region: they are probably not isolated (a whole curve of them). ",
       "A phase portrait needs isolated equilibria; nothing was saved.")
eqs[abs(eqs[, 1]) < 1e-8 * sx, 1] <- 0; eqs[abs(eqs[, 2]) < 1e-8 * sy, 2] <- 0
eqs <- eqs[order(eqs[, 1], eqs[, 2]), , drop = FALSE]
# A linear system has the same Jacobian everywhere; then a centre of the linearisation is a centre
Jt <- lapply(list(c(0.21, 0.37), c(0.73, 0.18), c(0.46, 0.81)), function(q) jac(x0 + q[1] * sx, y0 + q[2] * sy))
linear_sys <- !any(vapply(Jt, anyNA, TRUE)) &&
  all(vapply(Jt[-1], function(J) max(abs(J - Jt[[1]])) <= 1e-6 * max(abs(Jt[[1]]), 1e-12), TRUE))
classify <- function(J) {
  s <- max(abs(J)); tr <- sum(diag(J)); dt <- det(J); disc <- tr^2 - 4 * dt
  if (s == 0 || abs(dt) < 1e-6 * s^2) return("degenerate")
  if (dt < 0) return("saddle")
  if (abs(tr) < 1e-6 * s) return(if (linear_sys) "linear centre" else "centre")
  paste(if (tr < 0) "stable" else "unstable", if (disc >= -1e-9 * s^2) "node" else "spiral")
}
eq_df <- do.call(rbind, lapply(seq_len(nrow(eqs)), function(i) {
  J <- jac(eqs[i, 1], eqs[i, 2]); e <- eigen(J); type <- classify(J)
  data.frame(x = eqs[i, 1], y = eqs[i, 2], type = type, trace = sum(diag(J)), determinant = det(J),
             eig1_re = Re(e$values[1]), eig1_im = Im(e$values[1]), eig2_re = Re(e$values[2]), eig2_im = Im(e$values[2]))
}))
if (is.null(eq_df)) eq_df <- data.frame(x = numeric(), y = numeric(), type = character(), trace = numeric(),
  determinant = numeric(), eig1_re = numeric(), eig1_im = numeric(), eig2_re = numeric(), eig2_im = numeric())
eq_df$cls <- ifelse(grepl("^stable", eq_df$type), "stable", ifelse(grepl("^unstable", eq_df$type), "unstable",
             ifelse(eq_df$type == "saddle", "saddle", ifelse(eq_df$type == "linear centre", "centre", "undecided"))))
eq_q <- if (nrow(eq_df)) to_q(eq_df$x, eq_df$y) else matrix(numeric(), 0, 2)

## ---- 5c. Trajectories (RK4 along the unit direction, steps of 0.4 % of the panel)
h <- 0.004; r_eq <- 0.012; box <- c(-pad - 0.01, 1 + pad + 0.01); max_turns <- 8; n_wound <- 0
flow <- function(q, sgn, max_n = 4000) {                 # path in q, in the order of integration
  out <- matrix(NA_real_, max_n + 1, 2); out[1, ] <- q; n <- 1
  d0 <- if (nrow(eq_q)) sqrt(colSums((t(eq_q) - q)^2)) else numeric()
  home <- which(d0 < r_eq); left <- !length(home)
  f <- function(p) { d <- dir_q(p); if (is.null(d)) NULL else sgn * d }
  wind <- 0; prev_j <- 0; prev_a <- 0
  for (i in seq_len(max_n)) {
    k1 <- f(q);                if (is.null(k1)) break
    k2 <- f(q + h / 2 * k1);   if (is.null(k2)) break
    k3 <- f(q + h / 2 * k2);   if (is.null(k3)) break
    k4 <- f(q + h * k3);       if (is.null(k4)) break
    q <- q + h / 6 * (k1 + 2 * k2 + 2 * k3 + k4); n <- n + 1; out[n, ] <- q
    if (any(q < box[1]) || any(q > box[2])) break
    if (nrow(eq_q)) {
      d <- sqrt(colSums((t(eq_q) - q)^2))
      if (!left && all(d[home] > 2 * r_eq)) left <- TRUE
      hit <- which(d < r_eq & (left | !seq_along(d) %in% home))
      if (length(hit)) { n <- n + 1; out[n, ] <- eq_q[hit[1], ]; break }
      j <- which.min(d); a <- atan2(q[2] - eq_q[j, 2], q[1] - eq_q[j, 1])  # turns around the nearest equilibrium
      wind <- if (j == prev_j) wind + ((a - prev_a + pi) %% (2 * pi) - pi) else 0; prev_j <- j; prev_a <- a
      if (abs(wind) > 2 * pi * max_turns) { n_wound <<- n_wound + 1; break }    # a slow spiral or a cycle
    }
    if (n > 30 && sqrt(sum((q - out[1, ])^2)) < h / 2) { n <- n + 1; out[n, ] <- out[1, ]; break }  # closed orbit
  }
  out[seq_len(n), , drop = FALSE]
}
starts <- STARTS
if (is.null(starts)) starts <- expand.grid(x = x0 + (seq_len(4) - 0.5) / 4 * sx, y = y0 + (seq_len(3) - 0.5) / 3 * sy)
if (!is.data.frame(starts) || !all(c("x", "y") %in% names(starts)) || !nrow(starts) ||
    !is.numeric(starts$x) || !is.numeric(starts$y) || anyNA(starts$x) || anyNA(starts$y))
  stop("STARTS must be a data frame with numeric columns x and y, e.g. data.frame(x = c(1, 2), y = c(1, 1)); nothing was saved.")
sq <- to_q(starts$x, starts$y)
if (any(sq < 0 | sq > 1))
  stop("Every point in STARTS must lie inside X_RANGE and Y_RANGE; ", sum(rowSums(sq < 0 | sq > 1) > 0),
       " do not. Nothing was saved.")
hl <- HIGHLIGHT
if (!is.null(hl) && (!is.numeric(hl) || any(hl != round(hl)) || any(hl < 1 | hl > nrow(starts))))
  stop("HIGHLIGHT must give row numbers of STARTS (1 to ", nrow(starts), "); nothing was saved.")
paths <- list()                                            # each in time order, q coordinates
for (i in seq_len(nrow(sq))) {
  fw <- flow(sq[i, ], 1)
  qq <- if (TRAJ_TIME == "forward") fw else { bw <- flow(sq[i, ], -1); rbind(bw[nrow(bw):1, , drop = FALSE], fw[-1, , drop = FALSE]) }
  paths[[length(paths) + 1]] <- list(kind = if (i %in% hl) "hl" else "traj", id = paste0("trajectory ", i), q = qq)
}
n_sad <- sum(eq_df$type == "saddle")
if (isTRUE(SEPARATRICES)) for (i in which(eq_df$type == "saddle")) {
  e <- eigen(jac(eq_df$x[i], eq_df$y[i]))
  for (j in 1:2) {
    v <- Re(e$vectors[, j]); v <- c(v[1] / sx, v[2] / sy); v <- v / sqrt(sum(v^2))
    stab <- Re(e$values[j]) < 0
    for (s in c(1, -1)) {
      p <- flow(eq_q[i, ] + s * 0.004 * v, if (stab) -1 else 1)
      p <- rbind(eq_q[i, ], p)
      if (stab) p <- p[nrow(p):1, , drop = FALSE]                         # time order: into the saddle
      paths[[length(paths) + 1]] <- list(kind = "sep", id = sprintf("saddle (%s, %s) %s", signif(eq_df$x[i], 3),
                                         signif(eq_df$y[i], 3), if (stab) "stable" else "unstable"), q = p)
    }
  }
}
# Clip a polyline (q coordinates) to the panel, [-pad, 1 + pad] in q; returns the pieces inside
clip_poly <- function(q) {
  pieces <- list(); cur <- NULL
  inside <- function(p) all(p >= -1e-12 & p <= 1 + 1e-12)
  for (i in seq_len(nrow(q) - 1)) {
    a <- q[i, ]; b <- q[i + 1, ]; d <- b - a; t0 <- 0; t1 <- 1; ok <- TRUE
    for (k in 1:2) for (bd in c(0, 1)) {                 # Liang-Barsky
      pk <- if (bd == 0) -d[k] else d[k]; qk <- if (bd == 0) a[k] + pad else 1 + pad - a[k]
      if (abs(pk) < 1e-15) { if (qk < 0) ok <- FALSE } else {
        r <- qk / pk; if (pk < 0) t0 <- max(t0, r) else t1 <- min(t1, r) }
    }
    if (!ok || t0 > t1) { if (!is.null(cur)) { pieces[[length(pieces) + 1]] <- cur; cur <- NULL }; next }
    pa <- a + t0 * d; pb <- a + t1 * d
    if (is.null(cur)) cur <- rbind(pa, pb) else cur <- rbind(cur, pb)
    if (t1 < 1) { pieces[[length(pieces) + 1]] <- cur; cur <- NULL }
  }
  if (!is.null(cur)) pieces[[length(pieces) + 1]] <- cur
  Filter(function(p) nrow(p) >= 2, pieces)
}
path_rows <- list(); arrows_t <- list(); pid <- 0
for (p in paths) for (pc in clip_poly(p$q)) {
  pid <- pid + 1
  path_rows[[pid]] <- data.frame(piece = pid, kind = p$kind, element = p$id, x = x0 + pc[, 1] * sx, y = y0 + pc[, 2] * sy)
  L <- c(0, cumsum(sqrt(rowSums(diff(pc)^2))))
  if (max(L) > 0.08) {                                     # arrowhead half-way along, forwards in time
    j <- max(1, min(nrow(pc) - 1, which.min(abs(L - max(L) / 2))))
    if (L[j + 1] - L[j] < 1e-9) next
    arrows_t[[length(arrows_t) + 1]] <- data.frame(kind = p$kind, x = x0 + pc[j, 1] * sx, y = y0 + pc[j, 2] * sy,
                                                   xend = x0 + pc[j + 1, 1] * sx, yend = y0 + pc[j + 1, 2] * sy)
  }
}
traj <- if (length(path_rows)) do.call(rbind, path_rows) else
  data.frame(piece = integer(), kind = character(), element = character(), x = numeric(), y = numeric())
arr_t <- if (length(arrows_t)) do.call(rbind, arrows_t) else NULL

## ---- 5d. Nullclines: zero contours of dx/dt and dy/dt on the 240 x 240 grid ----
null_rows <- list(); edge_nc <- list()
num <- function(v, d = 3) true_minus(as.character(signif(ifelse(abs(v) < 1e-9, 0, v), d)))
for (w in c("nx", "ny")) {
  cl <- grDevices::contourLines(gx, gy, if (w == "nx") zx else zy, levels = 0)
  for (c1 in cl) for (pc in clip_poly(to_q(c1$x, c1$y))) {
    # segments lying along a panel edge would hide under the axis line: leave them out,
    # note which edge they were on, and keep the rest of the contour as separate pieces
    # (a run of such segments counts only if it runs at least 2 % of the panel along the
    # edge, so a contour that merely crosses the edge is kept)
    on_e <- cbind(abs(pc[, 1] + pad) < 1e-3, abs(pc[, 1] - 1 - pad) < 1e-3, abs(pc[, 2] + pad) < 1e-3, abs(pc[, 2] - 1 - pad) < 1e-3)
    seg_e <- on_e[-nrow(pc), , drop = FALSE] & on_e[-1, , drop = FALSE]
    drop_seg <- rowSums(seg_e) > 0
    seg_len <- sqrt(rowSums(diff(pc)^2)); rr <- cumsum(c(TRUE, diff(drop_seg) != 0))
    for (r in unique(rr[drop_seg])) if (sum(seg_len[rr == r]) < 0.02) { drop_seg[rr == r] <- FALSE; seg_e[rr == r, ] <- FALSE }
    if (any(drop_seg)) {
      e_at <- c(paste0(X_NAME, " = ", num(P_X[1])), paste0(X_NAME, " = ", num(P_X[2])),
                paste0(Y_NAME, " = ", num(P_Y[1])), paste0(Y_NAME, " = ", num(P_Y[2])))[colSums(seg_e) > 0]
      for (a in e_at) edge_nc[[length(edge_nc) + 1]] <- data.frame(kind = w, at = a)
    }
    run <- cumsum(c(TRUE, diff(drop_seg) != 0))            # runs of kept segments become pieces
    for (r in unique(run[!drop_seg])) {
      sg <- which(run == r); pc2 <- pc[c(sg, max(sg) + 1), , drop = FALSE]
      pid <- pid + 1
      null_rows[[length(null_rows) + 1]] <- data.frame(piece = pid, kind = w, x = x0 + pc2[, 1] * sx, y = y0 + pc2[, 2] * sy)
    }
  }
}
edge_df <- if (length(edge_nc)) unique(do.call(rbind, edge_nc)) else data.frame(kind = character(), at = character())
nullc <- if (length(null_rows)) do.call(rbind, null_rows) else
  data.frame(piece = integer(), kind = character(), x = numeric(), y = numeric())

## ---- 5d'. Reference lines and level curves of V (optional) ---------------------
ref_rows <- list(); ref_lab <- character()
if (!is.null(REF_LINES)) {
  rl <- REF_LINES
  if (!is.data.frame(rl) || !all(c("intercept", "slope") %in% names(rl)) || !nrow(rl) ||
      !is.numeric(rl$intercept) || !is.numeric(rl$slope) || anyNA(rl$intercept) || anyNA(rl$slope))
    stop("REF_LINES must be a data frame with numeric columns intercept and slope (and optionally label), e.g. ",
         "data.frame(intercept = 0, slope = 1, label = \"y = x\"); nothing was saved.")
  if (!"label" %in% names(rl)) rl$label <- ifelse(is.finite(rl$slope),
    paste0(Y_NAME, " = ", num(rl$intercept), " + ", num(rl$slope), X_NAME), paste0(X_NAME, " = ", num(rl$intercept)))
  for (i in seq_len(nrow(rl))) {
    xy <- if (is.finite(rl$slope[i])) cbind(P_X, rl$intercept[i] + rl$slope[i] * P_X) else
      cbind(rep(rl$intercept[i], 2), P_Y)
    pcs <- clip_poly(to_q(xy[, 1], xy[, 2]))
    if (!length(pcs)) stop("Reference line ", i, " (", rl$label[i], ") does not cross the plotted region; nothing was saved.")
    k <- paste0("ref", i); ref_lab[k] <- as.character(rl$label[i])
    for (pc in pcs) { pid <- pid + 1
      ref_rows[[length(ref_rows) + 1]] <- data.frame(piece = pid, kind = k, x = x0 + pc[, 1] * sx, y = y0 + pc[, 2] * sy) }
  }
}
refs <- if (length(ref_rows)) do.call(rbind, ref_rows) else data.frame(piece = integer(), kind = character(), x = numeric(), y = numeric())
lyap <- data.frame(piece = integer(), kind = character(), x = numeric(), y = numeric()); v_lev <- NULL; vdot <- NULL
if (!is.null(LYAPUNOV)) {
  zv <- matrix(ev(LYAPUNOV, rep(gx, ng), rep(gy, each = ng), "LYAPUNOV"), ng, ng)
  vin <- zv[matrix(inside_g, ng, ng)]
  if (all(is.na(vin))) stop("LYAPUNOV gives no finite value in the region; nothing was saved.")
  v_lev <- if (!is.null(V_LEVELS)) sort(V_LEVELS) else {
    b <- pretty(c(min(vin, na.rm = TRUE), stats::quantile(vin, 0.5, na.rm = TRUE)), 6)
    b <- b[b > min(vin, na.rm = TRUE) & b < max(vin, na.rm = TRUE)]; utils::head(b, 5) }
  lr <- list()
  for (c1 in grDevices::contourLines(gx, gy, zv, levels = v_lev)) for (pc in clip_poly(to_q(c1$x, c1$y))) {
    pid <- pid + 1; lr[[length(lr) + 1]] <- data.frame(piece = pid, kind = "lyap", level = c1$level,
                                                       x = x0 + pc[, 1] * sx, y = y0 + pc[, 2] * sy) }
  if (length(lr)) lyap <- do.call(rbind, lr)
  # dV/dt = V_x dx/dt + V_y dy/dt at the interior grid points in the region (central differences)
  ii <- 2:(ng - 1)
  vx <- (zv[ii + 1, ii] - zv[ii - 1, ii]) / (gx[3] - gx[1]); vy <- (zv[ii, ii + 1] - zv[ii, ii - 1]) / (gy[3] - gy[1])
  fx_i <- zx[ii, ii]; fy_i <- zy[ii, ii]; ins <- matrix(inside_g, ng, ng)[ii, ii]
  vd <- (vx * fx_i + vy * fy_i)[ins]; sc <- stats::median((abs(vx * fx_i) + abs(vy * fy_i))[ins], na.rm = TRUE)
  vd <- vd[is.finite(vd)]; tol <- 1e-4 * max(sc, 1e-300)
  vdot <- list(min = min(vd), max = max(vd), n = length(vd),
               sign = if (all(abs(vd) <= tol)) "zero" else if (all(vd <= tol)) "nonpositive" else
                      if (all(vd >= -tol)) "nonnegative" else "both")
}

## ---- 5e. Draw (direction arrows sized in mm of the final panel) ----------------
W <- 89; H <- 80
key_lab <- c(nx = paste0("d", X_NAME, "/dt = 0"), ny = paste0("d", Y_NAME, "/dt = 0"),
             sep = "Separatrix", traj = "Trajectory",
             hl = if (is.null(HIGHLIGHT_LABEL)) "Highlighted trajectory" else HIGHLIGHT_LABEL,
             lyap = paste0("Level curve of ", V_NAME), ref_lab)
key_col <- c(nx = nature_pal[["blue"]], ny = nature_pal[["orange"]], sep = nature_pal[["purple"]], traj = nature_pal[["ink"]],
             hl = nature_pal[["vermillion"]], lyap = nature_pal[["grey_dark"]],
             setNames(rep(nature_pal[["ink"]], length(ref_lab)), names(ref_lab)))
key_lt <- setNames(ifelse(names(key_col) == "lyap", "dotted", ifelse(grepl("^ref", names(key_col)), "dashed", "solid")),
                   names(key_col))
key_lw <- setNames(ifelse(names(key_col) %in% c("traj", "lyap") | grepl("^ref", names(key_col)), 0.5, 0.75), names(key_col))
lines_df <- rbind(nullc[, c("piece", "kind", "x", "y")], traj[, c("piece", "kind", "x", "y")],
                  refs[, c("piece", "kind", "x", "y")], lyap[, c("piece", "kind", "x", "y")])
k_lines <- intersect(names(key_lab), unique(lines_df$kind))
eq_lab <- c(stable = "Stable equilibrium", unstable = "Unstable equilibrium", saddle = "Saddle",
            centre = "Centre", undecided = "Not decided by linearisation")
eq_fill <- c(stable = nature_pal[["ink"]], unstable = "white", saddle = nature_pal[["grey_mid"]], centre = "white",
             undecided = "white")
eq_shape <- c(stable = 21, unstable = 21, saddle = 21, centre = 23, undecided = 22)
k_eq <- intersect(names(eq_lab), unique(eq_df$cls))
brk <- function(r) { b <- pretty(r, 5); b[b >= r[1] - 1e-9 * diff(r) & b <= r[2] + 1e-9 * diff(r)] }
make_fig <- function(field = NULL) {
  ggplot() +
    (if (!is.null(field)) geom_segment(data = field, aes(x = xs, y = ys, xend = xe, yend = ye),
       colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.25),
       arrow = grid::arrow(length = grid::unit(0.7, "mm"), type = "closed", angle = 25))) +
    geom_path(data = lines_df[lines_df$kind == "lyap", ], aes(x, y, group = piece, colour = kind, linetype = kind),
              linewidth = pt_line(0.5)) +
    geom_path(data = lines_df[grepl("^ref", lines_df$kind), ], aes(x, y, group = piece, colour = kind, linetype = kind),
              linewidth = pt_line(0.5)) +
    geom_path(data = lines_df[lines_df$kind %in% c("nx", "ny"), ], aes(x, y, group = piece, colour = kind, linetype = kind),
              linewidth = pt_line(0.75)) +
    geom_path(data = lines_df[lines_df$kind == "traj", ], aes(x, y, group = piece, colour = kind, linetype = kind),
              linewidth = pt_line(0.5)) +
    geom_path(data = lines_df[lines_df$kind %in% c("sep", "hl"), ], aes(x, y, group = piece, colour = kind, linetype = kind),
              linewidth = pt_line(0.75)) +
    (if (!is.null(arr_t)) geom_segment(data = arr_t, aes(x = x, y = y, xend = xend, yend = yend),
       colour = unname(key_col[arr_t$kind]), linewidth = pt_line(0.5), linetype = "solid",
       arrow = grid::arrow(length = grid::unit(1.1, "mm"), type = "closed", angle = 25))) +
    (if (nrow(eq_df)) geom_point(data = eq_df, aes(x, y, fill = cls, shape = cls), colour = nature_pal[["ink"]],
                                 size = 1.5, stroke = pt_stroke(0.5))) +
    scale_colour_manual(values = key_col[k_lines], breaks = k_lines, labels = key_lab[k_lines], name = NULL) +
    scale_linetype_manual(values = key_lt[k_lines], breaks = k_lines, labels = key_lab[k_lines], name = NULL) +
    scale_fill_manual(values = eq_fill[k_eq], breaks = k_eq, labels = eq_lab[k_eq], name = NULL) +
    scale_shape_manual(values = eq_shape[k_eq], breaks = k_eq, labels = eq_lab[k_eq], name = NULL) +
    scale_x_continuous(breaks = brk(X_RANGE), labels = label_minus(), expand = c(0, 0)) +
    scale_y_continuous(breaks = brk(Y_RANGE), labels = label_minus(), expand = c(0, 0)) +
    coord_cartesian(xlim = P_X, ylim = P_Y, expand = FALSE, clip = "off") +
    labs(x = X_LABEL, y = Y_LABEL) +
    guides(colour = guide_legend(order = 1, nrow = if (length(k_lines) > 4) 2 else 1, byrow = TRUE,
                                 override.aes = list(linewidth = pt_line(unname(key_lw[k_lines])))),
           linetype = guide_legend(order = 1, nrow = if (length(k_lines) > 4) 2 else 1, byrow = TRUE),
           fill = guide_legend(order = 2, nrow = 1), shape = guide_legend(order = 2, nrow = 1)) +
    theme_nature() +
    theme(legend.position = "top", legend.box = "vertical", legend.margin = margin(0, 0, 0, 0),
          legend.box.spacing = grid::unit(1, "mm"), legend.spacing.y = grid::unit(0.3, "mm"),
          legend.key.width = grid::unit(4, "mm"), legend.key.height = grid::unit(2.6, "mm"),
          legend.justification = "left", legend.box.just = "left",
          plot.margin = margin(1, 2.5, 1, 1, "mm"))
}
fig <- make_fig()
ps <- panel_size_mm(fig, W, H); pw <- ps$width_mm[1]; ph <- ps$height_mm[1]
nax <- max(6, round(pw / 5)); nay <- max(6, round(ph / 5)); L_mm <- 2.4   # one arrow per ~5 mm, 2.4 mm long
psx <- diff(P_X); psy <- diff(P_Y)
fx_pts <- expand.grid(x = P_X[1] + (seq_len(nax) - 0.5) / nax * psx, y = P_Y[1] + (seq_len(nay) - 0.5) / nay * psy)
fv <- vel(fx_pts$x, fx_pts$y)
dmm <- cbind(fv[, 1] * pw / psx, fv[, 2] * ph / psy); dl <- sqrt(rowSums(dmm^2))
ok <- is.finite(dl) & dl > 1e-12 * max(dl, na.rm = TRUE)
field <- data.frame(xs = fx_pts$x - dmm[, 1] / dl * L_mm / 2 * psx / pw, ys = fx_pts$y - dmm[, 2] / dl * L_mm / 2 * psy / ph,
                    xe = fx_pts$x + dmm[, 1] / dl * L_mm / 2 * psx / pw, ye = fx_pts$y + dmm[, 2] / dl * L_mm / 2 * psy / ph)[ok, ]
fig <- make_fig(field)

## ---- 5f. Check, save, source data, legend -------------------------------------
name <- "fig_phase_portrait"
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_source(transform(eq_df[, c("x", "y", "type", "trace", "determinant", "eig1_re", "eig1_im", "eig2_re", "eig2_im")]),
             file.path("nature_figures", paste0(name, "_source_data_equilibria.csv")))
write_source(transform(nullc, kind = ifelse(kind == "nx", paste0("d", X_NAME, "/dt = 0"), paste0("d", Y_NAME, "/dt = 0"))),
             file.path("nature_figures", paste0(name, "_source_data_nullclines.csv")))
write_source(traj, file.path("nature_figures", paste0(name, "_source_data_trajectories.csv")))
if (nrow(refs)) write_source(transform(refs, kind = ref_lab[kind]),
                             file.path("nature_figures", paste0(name, "_source_data_reference_lines.csv")))
if (!is.null(LYAPUNOV)) write_source(lyap[, c("piece", "level", "x", "y")],
                                     file.path("nature_figures", paste0(name, "_source_data_level_curves.csv")))
write_source(data.frame(x = fx_pts$x, y = fx_pts$y, dxdt = fv[, 1], dydt = fv[, 2]),
             file.path("nature_figures", paste0(name, "_source_data_direction_field.csv")))

expr_text <- function(f) {
  b <- body(f)
  if (is.call(b) && identical(b[[1]], as.name("{"))) return(NULL)
  s <- body_txt(f)
  s <- gsub("([0-9.]+) \\* ([A-Za-z(])", "\\1\\2", s)          # 2 * y -> 2y
  s <- gsub("\\b([A-Za-z]) \\* \\(", "\\1(", s, perl = TRUE)   # x * ( -> x(
  s <- gsub("\\) \\* \\(", ")(", s); s <- gsub("\\) \\* ([A-Za-z])", ")\\1", s)
  s <- gsub(" \\* ", " \u00b7 ", s)
  s <- gsub("\\^2\\b", "\u00b2", s, perl = TRUE); s <- gsub("\\^3\\b", "\u00b3", s, perl = TRUE)
  s <- gsub(" - ", " \u2212 ", s); s <- gsub("(^|\\()-", "\\1\u2212", s)
  s <- gsub("(?<![A-Za-z_.])x(?![A-Za-z_0-9.])", X_NAME, s, perl = TRUE)     # also in "2x"
  s <- gsub("(?<![A-Za-z_.])y(?![A-Za-z_0-9.])", Y_NAME, s, perl = TRUE)
  s
}
eq_text <- function(f, nm) { s <- expr_text(f); if (is.null(s)) NULL else paste0("d", nm, "/dt = ", s) }
if (is.null(EQUATIONS)) {
  e1 <- eq_text(F_X, X_NAME); e2 <- eq_text(F_Y, Y_NAME)
  EQUATIONS <- if (!is.null(e1) && !is.null(e2)) paste0(e1, ", ", e2) else NULL
}
eig_txt <- function(i) {
  r <- eq_df[i, ]
  if (abs(r$eig1_im) > 1e-9 * max(1, abs(r$eig1_re)))
    paste0(num(r$eig1_re), " \u00b1 ", num(abs(r$eig1_im)), "i") else
    paste0(num(r$eig1_re), " and ", num(r$eig2_re))
}
type_word <- c("stable node" = "stable node", "unstable node" = "unstable node", "stable spiral" = "stable spiral",
               "unstable spiral" = "unstable spiral", saddle = "saddle",
               centre = "centre of the linearisation (the linear test cannot decide)",
               "linear centre" = "centre (the system is linear: stable, not asymptotically stable)",
               degenerate = "degenerate (a zero eigenvalue; the linear test cannot decide)")
eq_list <- if (nrow(eq_df)) paste0(vapply(seq_len(nrow(eq_df)), function(i)
  paste0("(", num(eq_df$x[i]), ", ", num(eq_df$y[i]), "), ", type_word[[eq_df$type[i]]], " (eigenvalues ", eig_txt(i), ")"),
  ""), collapse = "; ") else ""
mark_txt <- paste(c(stable = "filled circles, stable", unstable = "open circles, unstable", saddle = "grey circles, saddles",
                    centre = "open diamonds, centres",
                    undecided = "open squares, not decided by the linearisation")[k_eq], collapse = "; ")
n_traj <- nrow(starts)
nk <- function(w) any(nullc$kind == w)
legend_txt <- paste0("Fig. | Phase portrait of ", SYSTEM_OF, ". ",
  if (!is.null(EQUATIONS)) paste0(EQUATIONS, ". ") else "",
  "Grey arrows give the direction of motion at the points of a ", nax, " \u00d7 ", nay, " grid; all have the same length, so they show ",
  "direction, not speed. ",
  if (nk("nx") || nk("ny")) paste0(cap1(paste(c(if (nk("nx")) paste0("blue line, d", X_NAME, "/dt = 0"),
                                         if (nk("ny")) paste0("orange line, d", Y_NAME, "/dt = 0")), collapse = "; ")),
                                   " (the nullclines", if (nk("nx") && nk("ny")) "; equilibria lie where they cross" else "",
                                   "). ") else if (!nrow(edge_df)) "No nullcline crosses the plotted region. " else "",
  if (nrow(edge_df)) paste0("Also nullclines, not drawn over the axis line", if (nrow(edge_df) > 1) "s" else "",
    ": the panel edge", if (nrow(edge_df) > 1) "s " else " ",
    and_list(paste0(edge_df$at, " (d", ifelse(edge_df$kind == "nx", X_NAME, Y_NAME), "/dt = 0)")), ". ") else "",
  "Black curves: trajectories ", if (TRAJ_TIME == "forward") "from " else "through ", n_traj, " chosen point",
  if (n_traj > 1) "s" else "", if (TRAJ_TIME == "forward") ", followed forwards in time" else
  ", followed forwards and backwards in time", " until they leave the region or reach an equilibrium; ",
  "arrowheads point forwards in time. ",
  if (length(hl)) paste0("Thick vermillion: the trajector", if (length(hl) > 1) "ies" else "y", " from (",
    paste0(num(starts$x[hl]), ", ", num(starts$y[hl]), collapse = "), ("), ")",
    if (!is.null(HIGHLIGHT_LABEL)) paste0(", ", HIGHLIGHT_LABEL) else "", ". ") else "",
  if (nrow(refs)) paste0("Dashed: the reference line", if (length(ref_lab) > 1) "s " else " ", and_list(unname(ref_lab)), ". ") else "",
  if (!is.null(LYAPUNOV)) paste0("Dotted grey curves: level curves ", V_NAME, " = c of ", V_NAME, "(", X_NAME, ", ", Y_NAME, ")",
    if (!is.null(expr_text(LYAPUNOV))) paste0(" = ", expr_text(LYAPUNOV)) else "", ", for c = ", and_list(num(v_lev)),
    ". On the ", ng, " \u00d7 ", ng, " grid, d", V_NAME, "/dt = (\u2202", V_NAME, "/\u2202", X_NAME, ")(d", X_NAME,
    "/dt) + (\u2202", V_NAME, "/\u2202", Y_NAME, ")(d", Y_NAME, "/dt) ",
    switch(vdot$sign, zero = "is 0 at every point in the region (to rounding), so trajectories stay on level curves",
           nonpositive = "is \u2264 0 at every point in the region", nonnegative = "is \u2265 0 at every point in the region",
           both = paste0("takes both signs in the region (from ", num(vdot$min), " to ", num(vdot$max), ")")),
    " (a numerical check, not a proof). ") else "",
  if (n_wound) paste0("Curves that keep circling an equilibrium are stopped after ", max_turns, " turns. ") else "",
  if (isTRUE(SEPARATRICES) && n_sad) paste0("Purple curves: the separatrices of the saddle", if (n_sad > 1) "s" else "",
    ", the trajectories that run into a saddle (its stable manifold) and out of it (its unstable manifold). ") else "",
  if (nrow(eq_df)) paste0(if (nrow(eq_df) == 1) "Equilibrium" else paste0(nrow(eq_df), " equilibria"),
                          " in the region (", mark_txt, "): ", eq_list, ". ") else "No equilibrium in the plotted region. ",
  "Computed in R: equilibria by Newton's method from a 12 \u00d7 12 grid of starting points in the region, classified by ",
  "the eigenvalues of the Jacobian matrix (central differences); trajectories by the fourth-order Runge\u2013Kutta method ",
  "along the direction of motion, in steps of 0.4% of the panel; nullclines as the zero contours of d", X_NAME, "/dt and d",
  Y_NAME, "/dt on a ", ng, " \u00d7 ", ng, " grid.",
  if (n_bad) paste0(" d", X_NAME, "/dt or d", Y_NAME, "/dt has no finite value at ", n_bad, " of the ", n_in_g,
                    " grid points in the region; nothing is drawn there.") else "",
  if (demo) " Model: S. H. Strogatz, Nonlinear Dynamics and Chaos (2nd edn, 2015), section 6.4." else "")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
