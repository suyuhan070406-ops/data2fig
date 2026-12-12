## =========================================================================
##  Nature-standard compartment-model figure of an epidemic (SIR or SEIR)
##  Paste the WHOLE script into RStudio and press Source. No data file is needed: the
##  input is the model and its parameters below. a, the compartment diagram with its rates;
##  b, the course of the epidemic (share of the population in each compartment over time).
##  Demo: an SEIR model with illustrative influenza-like parameters (R0 = 2.5); not fitted
##  to any outbreak.
## =========================================================================
MODEL     <- "SEIR"     # "SIR" or "SEIR" (with a latent, exposed stage)
N_POP     <- 1e6        # population size
BETA      <- 2.5 / 3    # transmission rate per day (contacts x probability of infection)
SIGMA     <- 1 / 2      # SEIR only: 1 / mean latent period, per day
GAMMA     <- 1 / 3      # recovery rate: 1 / mean infectious period, per day
I0        <- 10         # infectious people at the start
E0        <- 0          # exposed people at the start (SEIR)
IMMUNE0   <- 0          # share of the population immune at the start (0 to 1), e.g. 0.3 after vaccination
DAYS      <- 120        # length of the simulation, in days
DISEASE   <- NULL       # what is modelled, for the legend, e.g. "an influenza-like infection"

## =========================================================================
##  5. The figure: a, the compartment diagram (boxes coloured as the curves, each
##     flow labelled with its rate); b, the share of the population in each
##     compartment over time, from the model's equations solved by the
##     fourth-order Runge-Kutta method (step at most 0.05 day). The legend gives R0, the
##     early doubling time, the peak and the final size.
##     Demo message: with R0 = 2.5, the epidemic peaks after about seven weeks and
##     infects most of the population.                         (89 x 80 mm)
## =========================================================================
if (!MODEL %in% c("SIR", "SEIR")) stop("D2F-E1001: ", "MODEL must be \"SIR\" or \"SEIR\"; nothing was saved.")
pos <- function(v) is.numeric(v) && length(v) == 1 && is.finite(v) && v > 0
for (nm in c("N_POP", "BETA", "GAMMA", "DAYS")) if (!pos(get(nm))) stop("D2F-E1001: ", nm, " must be one positive number; nothing was saved.")
nonneg <- function(v) is.numeric(v) && length(v) == 1 && is.finite(v) && v >= 0
for (nm in c("I0", "E0")) if (!nonneg(get(nm))) stop("D2F-E3001: ", nm, " must be one number, 0 or more; nothing was saved.")
if (MODEL == "SIR" && E0 > 0) { message("E0 is ignored: an SIR model has no exposed compartment."); E0 <- 0 }
if (I0 + E0 <= 0) stop("D2F-E1001: ", "Start with at least one infectious (I0) or, in SEIR, exposed (E0) person; nothing was saved.")
if (MODEL == "SEIR" && !pos(SIGMA)) stop("D2F-E1001: ", "SIGMA must be one positive number for an SEIR model; nothing was saved.")
if (!is.numeric(IMMUNE0) || IMMUNE0 < 0 || IMMUNE0 >= 1) stop("D2F-E1001: ", "IMMUNE0 must be a share from 0 to below 1; nothing was saved.")
if (I0 + E0 + IMMUNE0 * N_POP >= N_POP) stop("D2F-E1001: ", "I0, E0 and IMMUNE0 leave nobody susceptible; nothing was saved.")
demo <- is.null(DISEASE) && MODEL == "SEIR" && isTRUE(all.equal(c(BETA, SIGMA, GAMMA), c(2.5 / 3, 1 / 2, 1 / 3)))
if (is.null(DISEASE)) DISEASE <- if (demo) "an influenza-like infection (illustrative parameters)" else "the infection"
library(patchwork)
seir <- MODEL == "SEIR"
comp <- if (seir) c("S", "E", "I", "R") else c("S", "I", "R")
cname <- c(S = "Susceptible", E = "Exposed", I = "Infectious", R = "Recovered")[comp]
ccol <- c(S = nature_pal[["blue"]], E = nature_pal[["orange"]], I = nature_pal[["vermillion"]], R = nature_pal[["purple"]])[comp]

## ---- 5a. Solve the model (RK4) ----------------------------------------------------------
deriv <- function(y) {                                          # y = S, E, I, R (E = 0 in SIR)
  inf <- BETA * y[1] * y[3] / N_POP
  if (seir) c(-inf, inf - SIGMA * y[2], SIGMA * y[2] - GAMMA * y[3], GAMMA * y[3])
  else c(-inf, 0, inf - GAMMA * y[3], GAMMA * y[3])
}
nt <- ceiling(DAYS / min(0.05, 0.05 / max(BETA, GAMMA, if (seir) SIGMA else 0)))   # step at most 0.05 day, finer for fast rates
if (nt > 2e6) stop("D2F-E1001: ", "The rates are too fast for DAYS (over 2 million steps); shorten DAYS; nothing was saved.")
dt <- DAYS / nt; y <- c(N_POP * (1 - IMMUNE0) - I0 - E0, if (seir) E0 else 0, I0, N_POP * IMMUNE0)
out <- matrix(NA_real_, nt + 1, 4); out[1, ] <- y
for (k in seq_len(nt)) {
  k1 <- deriv(y); k2 <- deriv(y + dt / 2 * k1); k3 <- deriv(y + dt / 2 * k2); k4 <- deriv(y + dt * k3)
  y <- y + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4); out[k + 1, ] <- y
}
tt <- (0:nt) * dt
traj <- data.frame(day = tt, S = out[, 1], E = out[, 2], I = out[, 3], R = out[, 4])
R0 <- BETA / GAMMA; Reff0 <- R0 * traj$S[1] / N_POP
r_growth <- if (seir) { a <- 1; b <- SIGMA + GAMMA; c0 <- SIGMA * GAMMA - SIGMA * BETA * traj$S[1] / N_POP   # (r+s)(r+g) = s b S0/N
  (-b + sqrt(b^2 - 4 * a * c0)) / 2 } else BETA * traj$S[1] / N_POP - GAMMA
ipk <- which.max(traj$I); peak_day <- traj$day[ipk]; peak_share <- traj$I[ipk] / N_POP
infected_total <- (traj$R[nrow(traj)] + traj$I[nrow(traj)] + traj$E[nrow(traj)] - N_POP * IMMUNE0) / N_POP
still_going <- traj$I[nrow(traj)] / N_POP > 1e-4
s0 <- traj$S[1] / N_POP
i0 <- (I0 + E0) / N_POP                                         # final size: s_end = s0 exp(-R0 (s0 + i0 - s_end))
s_end <- stats::uniroot(function(s) s - s0 * exp(-R0 * (s0 + i0 - s)), c(0, s0), tol = 1e-12)$root
z_inf <- s0 + i0 - s_end
rising <- ipk == nrow(traj)
hit <- if (R0 > 1) 1 - 1 / R0 else NA

## ---- 5b. Draw --------------------------------------------------------------------------------
W <- 89; HA <- 20; HB <- 60
pt <- NATURE$small_pt
bw <- vapply(cname, function(s) max(text_width_mm(s, pt), text_width_mm("S", NATURE$text_pt, bold = TRUE)) + 4, 0)
gap <- (W - 4 - sum(bw)) / (length(comp) - 1)
bx <- 2 + cumsum(c(0, head(bw, -1) + gap)) + bw / 2; by <- 8; bh <- 10
rates <- if (seir) c("\u03b2SI/N", "\u03c3E", "\u03b3I") else c("\u03b2SI/N", "\u03b3I")
boxes <- round_boxes(bx, rep(by, length(bx)), bw, bh)
p_a <- nature_canvas(W, HA) +
  annotate("polygon", x = boxes$x, y = boxes$y, group = boxes$id, fill = rep(tint(unname(ccol), 0.75), table(boxes$id)),
           colour = rep(unname(ccol), table(boxes$id)), linewidth = pt_line(0.75))
for (i in seq_along(comp)) {
  p_a <- p_a + mm_text(bx[i], by + 1.6, comp[i], pt = NATURE$text_pt, fontface = "bold") + mm_text(bx[i], by - 1.9, cname[i], pt = pt)
  if (i < length(comp)) {
    x0 <- bx[i] + bw[i] / 2 + 0.6; x1 <- bx[i + 1] - bw[i + 1] / 2 - 0.6
    hd <- arrow_head(x1, by, 0, len = 1.3, width = 1.1)
    p_a <- p_a + annotate("segment", x = x0, xend = x1 - 1.2, y = by, yend = by, colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
      annotate("polygon", x = hd$x, y = hd$y, fill = nature_pal[["ink"]], colour = NA) +
      mm_text((x0 + x1) / 2, by + bh / 2 + 2.2, rates[i], pt = pt)
  }
}
long <- do.call(rbind, lapply(comp, function(cn) data.frame(day = traj$day, comp = cn, share = 100 * traj[[cn]] / N_POP)))
long$comp <- factor(long$comp, levels = comp, labels = paste0(comp, ", ", tolower(cname)))
lab_col <- setNames(unname(ccol), levels(long$comp))
br_x <- pretty(c(0, DAYS), 5); br_x <- br_x[br_x <= DAYS]
p_b <- ggplot(long, aes(day, share, colour = comp)) +
  geom_line(linewidth = pt_line(0.75)) +
  annotate("point", x = peak_day, y = 100 * peak_share, shape = 21, size = 1.4, fill = "white", colour = nature_pal[["ink"]], stroke = pt_stroke(0.5)) +
  scale_colour_manual(values = lab_col, name = NULL) +
  scale_x_continuous(breaks = br_x, limits = c(0, DAYS), expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(0, 100, 25), limits = c(0, 100), expand = c(0, 0)) +
  coord_cartesian(clip = "off") +
  labs(x = "Time (days)", y = "Share of the population (%)") +
  theme_nature() + theme(legend.position = "top", legend.margin = margin(0, 0, 0, 0), legend.key.width = grid::unit(4, "mm"),
                         plot.margin = margin(1, 3, 1, 1, "mm"))
p_a <- p_a + mm_text(1, HA - 1, "a", pt = NATURE$tag_pt, fontface = "bold", hjust = 0, vjust = 1)
p_b <- p_b + labs(tag = "b") + theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
fig <- free(p_a) / p_b + plot_layout(heights = grid::unit(c(HA, 1), c("mm", "null")))
H <- HA + HB

## ---- 5c. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_epidemic_", tolower(MODEL))
nature_check(list(p_a, p_b), W, H)
save_nature(fig, name, W, H)
keep <- unique(pmin(nrow(traj), round(seq(0, DAYS, by = 0.25) / dt) + 1))   # about every quarter day
out_src <- traj[keep, c("day", comp)]; out_src$day <- round(out_src$day, 6)
write_source(out_src, file.path("nature_figures", paste0(name, "_source_data.csv")))
num <- function(v, d = 3) as.character(signif(v, d))
pc <- function(v) paste0(num(100 * v, 3), "%")
legend_txt <- paste0("Fig. | ", MODEL, " model of ", DISEASE, ". ",
  "a, Compartments and flows: ", paste0(comp, " (", tolower(cname), ")", collapse = ", "),
  "; transmission \u03b2 = ", num(BETA), " per day", if (seir) paste0(", latent period 1/\u03c3 = ", num(1 / SIGMA), " days") else "",
  ", infectious period 1/\u03b3 = ", num(1 / GAMMA), " days; N = ", format(N_POP, big.mark = ",", scientific = FALSE), ". ",
  "b, Share of the population in each compartment, from the model's differential equations solved by the fourth-order ",
  "Runge\u2013Kutta method (step ", num(dt), " days), starting from ", format(I0, big.mark = ","), " infectious",
  if (seir && E0 > 0) paste0(" and ", format(E0, big.mark = ","), " exposed") else "", " people",
  if (IMMUNE0 > 0) paste0(" with ", pc(IMMUNE0), " immune") else "", ". ",
  "Basic reproduction number R0 = \u03b2/\u03b3 = ", num(R0), if (IMMUNE0 > 0) paste0(" (effective at the start ", num(Reff0), ")") else "", "; ",
  if (r_growth > 0) paste0("early growth rate ", num(r_growth), " per day (doubling time ", num(log(2) / r_growth), " days); ") else
    "the infection does not grow (effective R below 1); ",
  if (rising) paste0("the infectious share was still rising at the end, ", pc(peak_share), " on day ", num(peak_day), " (open circle), so its peak lies later; by day ") else
    paste0("the infectious share peaks at ", pc(peak_share), " on day ", num(peak_day), " (open circle); by day "), num(DAYS), ", ",
  pc(infected_total), " of the population had been infected",
  if (still_going) " and the epidemic was still going" else "", "; the final-size relation (initial cases included) gives ", pc(z_inf), " in the end. ",
  if (!is.na(hit)) paste0("Herd-immunity threshold 1 \u2212 1/R0 = ", pc(hit), ". ") else "",
  "A deterministic model of a well-mixed population; it shows the shape of an epidemic for these parameters and is not a forecast.")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
