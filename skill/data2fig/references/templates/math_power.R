## =========================================================================
##  Nature-standard power curve: statistical power against sample size, one curve per
##  effect size, with the sample size each needs to reach the target power.
##  Paste the WHOLE script into RStudio and press Source. No data file is needed.
##  Demo: a two-group comparison with a two-sample t-test at a two-sided 5% level, for
##  small, medium and large standardised effects (Cohen's d = 0.2, 0.5, 0.8).
## =========================================================================
TEST    <- "t_two"           # "t_two": two independent groups, t-test; "t_paired": paired or one-sample
                             # t-test; "prop_two": two proportions (normal approximation)
EFFECTS <- c(0.2, 0.5, 0.8)  # t tests: standardised difference d = difference / SD;
                             # "prop_two": the proportion in group 2 (group 1 is P1)
P1      <- 0.3               # "prop_two" only: the proportion in group 1
ALPHA   <- 0.05              # significance level
SIDED   <- 2                 # 2: two-sided test; 1: one-sided
N_RANGE <- c(2, 150)         # sample size axis: from, to (per group for two groups, pairs if paired)
TARGET_POWER <- 0.8          # the power to reach (dashed line)
CONTEXT <- NULL              # what is compared, for the legend, e.g. "systolic blood pressure on two diets"

## =========================================================================
##  5. The figure: power against sample size, from R's power.t.test (exact, noncentral
##     t distribution) or power.prop.test (normal approximation). The key gives each
##     effect size and the sample size it needs for TARGET_POWER (filled circle).
##     Demo message: a medium effect needs 64 per group, a small one about 400.
##                                                              (89 x 70 mm)
## =========================================================================
if (!TEST %in% c("t_two", "t_paired", "prop_two")) stop("D2F-E1001: ", "TEST must be \"t_two\", \"t_paired\" or \"prop_two\"; nothing was saved.")
if (!is.numeric(EFFECTS) || !length(EFFECTS) || length(EFFECTS) > 6 || any(!is.finite(EFFECTS))) stop("D2F-E1001: ", "EFFECTS must be 1 to 6 numbers; nothing was saved.")
if (anyDuplicated(EFFECTS)) stop("D2F-E1001: ", "EFFECTS has a value twice; nothing was saved.")
if (TEST != "prop_two" && any(EFFECTS <= 0)) stop("D2F-E1001: ", "For a t-test each effect d must be above 0; nothing was saved.")
if (TEST == "prop_two" && (!is.numeric(P1) || length(P1) != 1 || P1 <= 0 || P1 >= 1 || any(EFFECTS <= 0 | EFFECTS >= 1 | EFFECTS == P1)))
  stop("D2F-E1001: ", "For \"prop_two\" P1 and every effect must be proportions between 0 and 1, each effect different from P1; nothing was saved.")
if (!is.numeric(ALPHA) || length(ALPHA) != 1 || ALPHA <= 0 || ALPHA >= 0.5) stop("D2F-E1001: ", "ALPHA must be one number between 0 and 0.5; nothing was saved.")
if (!SIDED %in% c(1, 2)) stop("D2F-E1001: ", "SIDED must be 1 or 2; nothing was saved.")
if (!is.numeric(TARGET_POWER) || length(TARGET_POWER) != 1 || TARGET_POWER <= ALPHA || TARGET_POWER >= 1) stop("D2F-E1001: ", "TARGET_POWER must be between ALPHA and 1; nothing was saved.")
if (!is.numeric(N_RANGE) || length(N_RANGE) != 2 || any(!is.finite(N_RANGE))) stop("D2F-E1001: ", "N_RANGE must be two numbers; nothing was saved.")
N_RANGE <- round(N_RANGE)
if (N_RANGE[1] < 2 || N_RANGE[2] < N_RANGE[1] + 3) stop("D2F-E3001: ", "N_RANGE must be two increasing whole numbers, the first at least 2; nothing was saved.")
alt <- if (SIDED == 2) "two.sided" else "one.sided"
pw <- function(n, e) if (TEST == "prop_two") stats::power.prop.test(n = n, p1 = P1, p2 = e, sig.level = ALPHA, alternative = alt, strict = TRUE)$power else
  stats::power.t.test(n = n, delta = e, sd = 1, sig.level = ALPHA, type = if (TEST == "t_two") "two.sample" else "paired", alternative = alt, strict = TRUE)$power
need <- function(e) ceiling(if (TEST == "prop_two") stats::power.prop.test(power = TARGET_POWER, p1 = P1, p2 = e, sig.level = ALPHA, alternative = alt, strict = TRUE)$n else
  stats::power.t.test(power = TARGET_POWER, delta = e, sd = 1, sig.level = ALPHA, type = if (TEST == "t_two") "two.sample" else "paired", alternative = alt, strict = TRUE)$n)
ns <- seq(N_RANGE[1], N_RANGE[2])
curves <- do.call(rbind, lapply(EFFECTS, function(e) data.frame(effect = e, n = ns, power = vapply(ns, pw, 0, e = e))))
n_need <- vapply(EFFECTS, need, 0)
unit_n <- if (TEST == "t_paired") "pairs" else "per group"
ename <- function(e) if (TEST == "prop_two") paste0(P1, " vs ", e) else paste0("d = ", e)
fn <- function(v) format(v, scientific = FALSE, big.mark = ",", trim = TRUE)
key <- paste0(vapply(EFFECTS, ename, ""), " (n = ", fn(n_need), ")")
curves$key <- factor(key[match(curves$effect, EFFECTS)], levels = key)
hit <- data.frame(n = n_need, power = TARGET_POWER, key = factor(key, levels = key))[n_need <= N_RANGE[2] & n_need >= N_RANGE[1], ]
cols <- setNames(unname(nature_pal[c("blue", "orange", "vermillion", "green", "purple", "sky")])[seq_along(EFFECTS)], key)
demo <- TEST == "t_two" && identical(EFFECTS, c(0.2, 0.5, 0.8)) && is.null(CONTEXT)

## ---- 5a. Draw ----------------------------------------------------------------------------------
W <- 89; H <- 70
bx <- pretty(N_RANGE); bx <- bx[bx >= N_RANGE[1] & bx <= N_RANGE[2]]
if (N_RANGE[1] < min(bx)) bx <- sort(unique(c(bx, if (min(bx) - N_RANGE[1] > 0.04 * diff(N_RANGE)) N_RANGE[1])))
fig <- ggplot(curves, aes(n, 100 * power, colour = key)) +
  geom_hline(yintercept = 100 * TARGET_POWER, colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5), linetype = "22") +
  geom_line(linewidth = pt_line(0.75)) +
  geom_point(data = hit, aes(n, 100 * power), size = 1.4, shape = 16, show.legend = FALSE) +
  scale_colour_manual(values = cols, name = NULL) +
  scale_x_continuous(breaks = bx, limits = N_RANGE, expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(0, 100, 20), limits = c(0, 100), expand = c(0, 0)) +
  coord_cartesian(clip = "off") +
  labs(x = paste0("Sample size (", if (TEST == "t_paired") "pairs" else "per group", ")"), y = "Power (%)") +
  theme_nature() + theme(legend.position = "top", legend.direction = "vertical", legend.margin = margin(0, 0, 0, 0),
                         legend.key.height = grid::unit(2.6, "mm"), legend.key.width = grid::unit(4, "mm"), plot.margin = margin(1, 3, 1, 1, "mm"))

## ---- 5b. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_power_", TEST)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_source(curves[, c("effect", "n", "power")], file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(data.frame(effect = EFFECTS, n_needed = n_need, unit = unit_n), file.path("nature_figures", paste0(name, "_source_data_needed.csv")))
pc <- function(v) paste0(signif(100 * v, 3), "%")
test_txt <- switch(TEST, t_two = "a two-sample t-test (equal group sizes and standard deviations)", t_paired = "a paired (or one-sample) t-test",
                   prop_two = paste0("a comparison of two proportions (group 1: ", P1, ")"))
beyond <- n_need > N_RANGE[2]
legend_txt <- paste0("Fig. | Statistical power against sample size for ", test_txt, if (!is.null(CONTEXT)) paste0(", ", CONTEXT) else "",
  ", at a ", if (SIDED == 2) "two" else "one", "-sided significance level of ", ALPHA, ". ",
  "Each curve is one assumed effect", if (TEST == "prop_two") " (the proportion in group 2)" else ", the standardised difference d (difference in means divided by the standard deviation)",
  "; the dashed line is the target power of ", pc(TARGET_POWER), ", and the filled circles and the key give the smallest ",
  if (TEST == "t_paired") "number of pairs" else "sample size per group", " that reaches it: ", paste0(vapply(EFFECTS, ename, ""), ", ", fn(n_need), collapse = "; "),
  if (TEST != "t_paired") paste0(" (total ", paste(fn(2 * n_need), collapse = ", "), ")") else "", ". ",
  if (any(beyond)) paste0("For ", paste(vapply(EFFECTS[beyond], ename, ""), collapse = " and "), " that size lies beyond the axis. ") else "",
  if (any(below <- n_need < N_RANGE[1])) paste0("For ", paste(vapply(EFFECTS[below], ename, ""), collapse = " and "), " it lies below the start of the axis. ") else "",
  if (any(n_need > 10000)) "Sample sizes above 10,000 per group usually mean the assumed effect is too small to study this way. " else "",
  "Power from R's ", if (TEST == "prop_two") "power.prop.test (normal approximation)" else "power.t.test (exact noncentral t distribution)", ". ",
  if (demo) "d = 0.2, 0.5 and 0.8 are Cohen's conventional small, medium and large effects. " else "",
  "Power depends on the effect assumed; justify it from earlier data or as the smallest effect that would matter.")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
