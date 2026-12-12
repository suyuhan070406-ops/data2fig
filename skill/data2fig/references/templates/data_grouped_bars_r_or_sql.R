## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's warpbreaks data)
## Your CSV: one row per observation, with at least these three columns
VALUE_COL  <- "breaks"   # the measured value: numbers, in the unit named in VALUE_LABEL
X_COL      <- "tension"  # grouping along the x axis: text or whole numbers, 2 to 8 groups
FILL_COL   <- "wool"     # second grouping, one bar each within an x group (bar fill): 2 to 4 groups
                         # every x group x fill group combination needs at least 2 rows
X_ORDER    <- NULL       # x groups left to right, as coded, e.g. c("L", "M", "H"); NULL = order of first appearance
FILL_ORDER <- NULL       # fill groups left to right within each x group; NULL = order of first appearance
SHOW_POINTS <- NA        # TRUE = draw every observation (stop if they do not fit), FALSE = bars only,
                         # NA = draw them when they fit side by side inside the bars
## Wording on the axes, key and legend (NULL = the demo wording, or names from your CSV)
X_NAMES     <- NULL      # display names of the x groups, e.g. c(L = "Low", M = "Medium"); NULL = the codes
FILL_NAMES  <- NULL      # display names of the fill groups, e.g. c(A = "Control"); NULL = the codes
VALUE_LABEL <- NULL      # y-axis title with its unit, e.g. "Highway fuel economy (miles per gallon)"
X_LABEL     <- NULL      # x-axis title, e.g. "Drive train"
FILL_LABEL  <- NULL      # key title, what the fill groups are, e.g. "Model year"
ROW_NOUN    <- NULL      # what one row is, plural, e.g. "cars"
UNIT_COL    <- NULL      # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent


## =========================================================================
##  5. The figure: grouped bars (mean and 95 % CI per group) with every
##     observation beside its error bar; two-way ANOVA with interaction and
##     the simple effects of the x grouping in the legend. Demo message: the
##     effect of loom tension on warp breaks differs by wool.     (89 x 60 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("beeswarm", quietly = TRUE))
  install.packages("beeswarm", repos = cran_repos())
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(breaks = datasets::warpbreaks$breaks, wool = as.character(datasets::warpbreaks$wool),
                      tension = as.character(datasets::warpbreaks$tension))
  VALUE_COL <- "breaks"; X_COL <- "tension"; FILL_COL <- "wool"
  if (is.null(X_ORDER))     X_ORDER     <- c("L", "M", "H")
  if (is.null(X_NAMES))     X_NAMES     <- c(L = "Low", M = "Medium", H = "High")
  if (is.null(VALUE_LABEL)) VALUE_LABEL <- "Warp breaks per loom"
  if (is.null(X_LABEL))     X_LABEL     <- "Loom tension"
  if (is.null(FILL_LABEL))  FILL_LABEL  <- "Wool"
  if (is.null(ROW_NOUN))    ROW_NOUN    <- "looms"
  message("Using the built-in demo data: datasets::warpbreaks")
} else message("Reading data from ", normalizePath(DATA_FILE))
DATA_FILE <- unit_guard(c(X_COL, FILL_COL), VALUE_COL)   # several rows per unit: n = units
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
lc1  <- function(s) if (grepl("^[A-Z][a-z]", s)) paste0(tolower(substring(s, 1, 1)), substring(s, 2)) else s
if (is.null(VALUE_LABEL)) VALUE_LABEL <- cap1(VALUE_COL)
if (is.null(X_LABEL))     X_LABEL     <- cap1(X_COL)
if (is.null(FILL_LABEL))  FILL_LABEL  <- cap1(FILL_COL)
if (is.null(ROW_NOUN))    ROW_NOUN    <- "observations"
if (X_COL == FILL_COL) stop("D2F-E1001: ", "X_COL and FILL_COL must be two different columns.")
VALUE_NAME <- sub("\\s*\\([^()]*\\)\\s*$", "", VALUE_LABEL)      # the y title without its unit
check_cols <- function(have) {
  miss <- setdiff(c(VALUE_COL, X_COL, FILL_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set VALUE_COL, X_COL and FILL_COL at the top.")
}
need_numeric <- function(ok) if (!ok)
  stop("D2F-E2002: ", "Column '", VALUE_COL, "' must hold numbers (VALUE_COL); it holds text.")
pick_levels <- function(first, ord, col, lo, hi, setting) {   # groups in drawing order
  if (!is.null(ord)) {
    ord <- as.character(ord)
    if (anyDuplicated(ord)) stop("D2F-E3001: ", setting, " names a group twice.")
    bad <- setdiff(ord, first)
    if (length(bad)) stop("D2F-E2001: ", setting, " names group(s) not found in column '", col, "': ", paste(bad, collapse = ", "),
                          ". The column holds: ", paste(head(first, 12), collapse = ", "))
    first <- ord
  }
  if (length(first) < lo || length(first) > hi)
    stop("D2F-E2001: ", "Column '", col, "' must hold ", lo, " to ", hi, " groups; it holds ", length(first), ": ",
         paste(head(first, 12), collapse = ", "), ". Set ", setting, " to the groups to show.")
  first
}

## ---- 5a. Read, count missing values and summarise (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  qs <- function(s) paste(vapply(s, function(v) as.character(DBI::dbQuoteString(con, v)), ""), collapse = ", ")
  DBI::dbExecute(con, sprintf("CREATE TABLE obs AS SELECT %s AS val, CAST(%s AS VARCHAR) AS xg,
    CAST(%s AS VARCHAR) AS fg FROM raw_data", qi(VALUE_COL), qi(X_COL), qi(FILL_COL)))   # a table keeps row order
  need_numeric(is.numeric(DBI::dbGetQuery(con, "SELECT val FROM obs LIMIT 0")$val))
  cnt <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(val) AS na_val,
    COUNT(*) - COUNT(xg) AS na_x, COUNT(*) - COUNT(fg) AS na_fill,
    SUM(CASE WHEN val IS NULL OR xg IS NULL OR fg IS NULL THEN 1 ELSE 0 END) AS na_any FROM obs")
  xl <- pick_levels(DBI::dbGetQuery(con, "SELECT xg FROM obs WHERE xg IS NOT NULL GROUP BY xg ORDER BY MIN(rowid)")$xg,
                    X_ORDER, X_COL, 2, 8, "X_ORDER")
  fl <- pick_levels(DBI::dbGetQuery(con, "SELECT fg FROM obs WHERE fg IS NOT NULL GROUP BY fg ORDER BY MIN(rowid)")$fg,
                    FILL_ORDER, FILL_COL, 2, 4, "FILL_ORDER")
  DBI::dbExecute(con, sprintf("CREATE VIEW used AS SELECT xg, fg, CAST(val AS DOUBLE) AS val FROM obs
    WHERE val IS NOT NULL AND xg IN (%s) AND fg IN (%s)", qs(xl), qs(fl)))
  pts <- DBI::dbGetQuery(con, "SELECT xg, fg, val FROM used")
  summ <- DBI::dbGetQuery(con, "SELECT xg, fg, COUNT(*) AS n, AVG(val) AS mean, STDDEV_SAMP(val) AS sd
    FROM used GROUP BY xg, fg")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  need_numeric(is.numeric(raw[[VALUE_COL]]) || all(is.na(raw[[VALUE_COL]])))
  obs <- data.frame(val = as.numeric(raw[[VALUE_COL]]), xg = as.character(raw[[X_COL]]),
                    fg = as.character(raw[[FILL_COL]]), stringsAsFactors = FALSE)
  cnt <- data.frame(n_in = nrow(obs), na_val = sum(is.na(obs$val)), na_x = sum(is.na(obs$xg)),
                    na_fill = sum(is.na(obs$fg)), na_any = sum(!complete.cases(obs)))
  xl <- pick_levels(unique(obs$xg[!is.na(obs$xg)]), X_ORDER, X_COL, 2, 8, "X_ORDER")
  fl <- pick_levels(unique(obs$fg[!is.na(obs$fg)]), FILL_ORDER, FILL_COL, 2, 4, "FILL_ORDER")
  pts <- obs[!is.na(obs$val) & obs$xg %in% xl & obs$fg %in% fl, c("xg", "fg", "val")]
  cells <- unique(pts[, c("xg", "fg")])
  summ <- do.call(rbind, lapply(seq_len(nrow(cells)), function(i) {
    v <- pts$val[pts$xg == cells$xg[i] & pts$fg == cells$fg[i]]
    data.frame(xg = cells$xg[i], fg = cells$fg[i], n = length(v), mean = mean(v), sd = sd(v))
  }))
}

## ---- 5b. Check the groups, summarise and test (identical in both modes) -----
pts$xi <- match(pts$xg, xl); pts$fi <- match(pts$fg, fl)
pts <- pts[order(pts$xi, pts$fi, pts$val), ]; rownames(pts) <- NULL
summ$xi <- match(summ$xg, xl); summ$fi <- match(summ$fg, fl); summ$n <- as.integer(summ$n)
summ <- summ[order(summ$xi, summ$fi), ]; rownames(summ) <- NULL
n_in <- as.integer(cnt$n_in); n_used <- nrow(pts); n_other <- n_in - as.integer(cnt$na_any) - n_used
message(sprintf(paste0("[%s mode] rows read: %d; missing %s in %d, %s in %d, %s in %d (%d rows miss at least one); ",
                       "%d rows in groups not shown; %d rows excluded in all; used: %d"),
                toupper(MODE), n_in, VALUE_COL, as.integer(cnt$na_val), X_COL, as.integer(cnt$na_x), FILL_COL,
                as.integer(cnt$na_fill), as.integer(cnt$na_any), n_other, n_in - n_used, n_used))
nx <- length(xl); nf <- length(fl)
full <- expand.grid(fi = seq_len(nf), xi = seq_len(nx))
full$n <- summ$n[match(paste(full$xi, full$fi), paste(summ$xi, summ$fi))]; full$n[is.na(full$n)] <- 0L
if (any(full$n < 2)) {
  k <- which(full$n < 2)[1]
  stop("D2F-E3001: ", "Every ", X_COL, " x ", FILL_COL, " combination needs at least 2 rows for a mean and its CI; ",
       X_COL, " = ", xl[full$xi[k]], ", ", FILL_COL, " = ", fl[full$fi[k]], " has ", full$n[k],
       ". Set X_ORDER / FILL_ORDER to leave sparse groups out.")
}
disp <- function(codes, nm, setting) {                    # display names for the codes
  if (is.null(nm)) return(codes)
  if (is.null(names(nm))) {
    if (length(nm) != length(codes)) stop("D2F-E3001: ", setting, " gives ", length(nm), " names for ", length(codes),
      " groups (", paste(codes, collapse = ", "), "); give one per group, or name them by code, e.g. c(L = \"Low\").")
    return(as.character(nm))
  }
  bad <- setdiff(names(nm), codes)
  if (length(bad)) stop("D2F-E2001: ", setting, " names code(s) not in the data: ", paste(bad, collapse = ", "),
                        ". The groups shown are: ", paste(codes, collapse = ", "))
  out <- codes; hit <- codes %in% names(nm); out[hit] <- unname(nm[codes[hit]]); out
}
xlab <- disp(xl, X_NAMES, "X_NAMES"); flab <- disp(fl, FILL_NAMES, "FILL_NAMES")
if (anyDuplicated(xlab) || anyDuplicated(flab)) stop("D2F-E1001: ", "X_NAMES and FILL_NAMES must give each group its own name.")
summ$half <- qt(0.975, summ$n - 1) * summ$sd / sqrt(summ$n)
summ$ci_low <- summ$mean - summ$half; summ$ci_high <- summ$mean + summ$half

# Two-way ANOVA with interaction, type II sums of squares (equal to type I when balanced)
pts$x_f <- factor(pts$xg, xl); pts$f_f <- factor(pts$fg, fl)
m_x <- lm(val ~ x_f, pts); m_f <- lm(val ~ f_f, pts); m_add <- lm(val ~ f_f + x_f, pts)
m_int <- lm(val ~ f_f * x_f, pts)
check_assumptions(m_int, groups = interaction(pts$f_f, pts$x_f), values = pts$val, what = "the two-way model")   # kit section 12
rss <- deviance(m_int); dfr <- df.residual(m_int)
if (dfr < 1 || !(rss > 0)) stop("D2F-E3001: ", "The values do not vary within groups, so the ANOVA cannot be computed.")
a_row <- function(term, ss, df) {
  f <- (ss / df) / (rss / dfr)
  data.frame(test = "two-way ANOVA with interaction, type II sums of squares", term = term, df1 = df,
             df2 = dfr, F = f, p = pf(f, df, dfr, lower.tail = FALSE), p_holm = NA_real_)
}
av <- rbind(a_row(X_COL, deviance(m_f) - deviance(m_add), nx - 1),
            a_row(FILL_COL, deviance(m_x) - deviance(m_add), nf - 1),
            a_row(paste0(X_COL, ":", FILL_COL), deviance(m_add) - rss, df.residual(m_add) - dfr))
# Simple effects: the x grouping within each fill group, Welch's one-way ANOVA (no equal-variance assumption)
se <- do.call(rbind, lapply(seq_len(nf), function(j) {
  d <- pts[pts$fi == j, ]
  o <- if (all(summ$sd[summ$fi == j] > 0)) oneway.test(val ~ x_f, data = d, var.equal = FALSE) else NULL
  data.frame(test = "Welch one-way ANOVA within one fill group", term = paste0(X_COL, " within ", FILL_COL, " = ", fl[j]),
             df1 = if (is.null(o)) NA_real_ else unname(o$parameter[1]),
             df2 = if (is.null(o)) NA_real_ else unname(o$parameter[2]),
             F = if (is.null(o)) NA_real_ else unname(o$statistic), p = if (is.null(o)) NA_real_ else o$p.value)
}))
se$p_holm <- p.adjust(se$p, "holm")

## ---- 5c. Draw: bars, error bar left of centre, points swarmed to its right --
fills <- c(nature_pal[["grey_light"]], tint(nature_pal[["blue"]], 0.45), tint(nature_pal[["orange"]], 0.3),
           nature_pal[["grey_mid"]])[seq_len(nf)]
bw <- 0.8 / nf                                                 # slot per fill group (x units)
summ$cx <- summ$xi + (summ$fi - (nf + 1) / 2) * bw
summ$fill_lab <- factor(flab[summ$fi], levels = flab)
XL <- c(0.5, nx + 0.5)
axis_for <- function(with_points)
  nice_axis(c(summ$mean, summ$ci_low, summ$ci_high, if (with_points) pts$val), include_zero = TRUE)
draw <- function(s, p = NULL, size = 1.1, cap = 0.1, ay) {
  ggplot() +
    geom_blank(data = data.frame(g = factor(xlab, levels = xlab)), aes(x = g)) +   # x is categorical
    geom_col(data = s, aes(cx, mean, fill = fill_lab), width = 0.88 * bw, position = "identity",
             colour = nature_pal[["ink"]], linewidth = pt_line(0.25)) +
    geom_errorbar(data = s, aes(x = ex, ymin = ci_low, ymax = ci_high), width = 2 * cap,
                  linewidth = pt_line(0.5), colour = nature_pal[["ink"]]) +
    (if (!is.null(p)) geom_point(data = p, aes(x_drawn, val), shape = 21, size = size, fill = "white",
                                 colour = nature_pal[["ink"]], stroke = pt_stroke(0.3))) +
    scale_fill_manual(values = fills, name = FILL_LABEL) +
    scale_x_discrete(limits = xlab) +                          # groups at 1..nx; bars and points beside them
    scale_y_continuous(breaks = ay$breaks, limits = ay$limits, expand = c(0, 0),
                       labels = scales::label_number(style_negative = "minus")) +
    coord_cartesian(xlim = XL, expand = FALSE, clip = "off") + # points at a limit are drawn whole
    labs(x = X_LABEL, y = VALUE_LABEL) +
    theme_nature() + theme(legend.position = "top", legend.justification = "left",
                           legend.key.size = unit(2.6, "mm"), legend.margin = margin(0, 0, 0, 0),
                           legend.box.spacing = unit(1, "mm"), plot.margin = margin(1, 1.5, 1, 1, "mm"))
}
ay <- axis_for(!isFALSE(SHOW_POINTS))
ps <- panel_size_mm(draw(transform(summ, ex = cx), ay = ay), 89, 60)
ux <- diff(XL) / ps$width_mm; uy <- diff(ay$limits) / ps$height_mm   # data units per mm
hb <- 0.44 * bw / ux                                           # half bar width (mm)
fits <- FALSE
if (!isFALSE(SHOW_POINTS)) for (size in c(1.1, 1.0, 0.85)) {   # point size (mm), centres 0.1 mm more apart
  cap_mm <- min(0.7, 0.2 * hb); e_mm <- -0.45 * hb             # error bar left of the bar centre
  x0_mm <- e_mm + cap_mm + 0.4 + size / 2                      # first point 0.4 mm right of the cap
  lim_mm <- hb - 0.3 - size / 2                                # last point 0.3 mm inside the bar edge
  if (x0_mm > lim_mm) next
  pts$x_drawn <- NA_real_
  for (k in seq_len(nrow(summ))) {
    j <- which(pts$xi == summ$xi[k] & pts$fi == summ$fi[k])
    pts$x_drawn[j] <- beeswarm::swarmx(rep(summ$cx[k] + x0_mm * ux, length(j)), pts$val[j],
                                       xsize = (size + 0.1) * ux, ysize = (size + 0.1) * uy, log = "",
                                       cex = 1, side = 1L, compact = TRUE)$x
  }
  rel_mm <- (pts$x_drawn - summ$cx[match(paste(pts$xi, pts$fi), paste(summ$xi, summ$fi))]) / ux
  if (fits <- max(rel_mm) <= lim_mm + 1e-9) break
}
if (isTRUE(SHOW_POINTS) && !fits)
  stop("D2F-E4003: ", "Too many ", ROW_NOUN, " per bar to show every point side by side at 89 mm; set SHOW_POINTS <- FALSE ",
       "or use a 183 mm figure.")
if (!fits) {
  if (is.na(SHOW_POINTS)) message("Points not drawn: too many per bar to show side by side at 89 mm.")
  pts$x_drawn <- NA_real_
  ay <- axis_for(FALSE); cap_mm <- min(0.7, 0.25 * hb); e_mm <- 0
}
summ$ex <- summ$cx + e_mm * ux
fig <- draw(summ, if (fits) pts, size, cap_mm * ux, ay)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_grouped_bars_", MODE)
nature_check(fig, 89, 60)
save_nature(fig, name, 89, 60)
src <- data.frame(x_group = pts$xg, fill_group = pts$fg, value = pts$val, x_drawn = pts$x_drawn)
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(data.frame(x_group = summ$xg, fill_group = summ$fg, x_name = xlab[summ$xi], fill_name = flab[summ$fi],
                        n = summ$n, mean = summ$mean, sd = summ$sd, ci_low = summ$ci_low, ci_high = summ$ci_high,
                        bar_x = summ$cx, errorbar_x = summ$ex),
             file.path("nature_figures", paste0(name, "_source_data_summary.csv")))
write_source(rbind(av, se), file.path("nature_figures", paste0(name, "_source_data_tests.csv")))
en <- "\u2013"
num <- function(v, d = 2) sub("^-", "\u2212", formatC(v, digits = d, format = "f"))
fdf <- function(v) if (abs(v - round(v)) < 1e-9) as.character(round(v)) else formatC(v, digits = 1, format = "f")
fstat <- function(r) sprintf("F(%s, %s) = %s, P = %s", fdf(r$df1), fdf(r$df2), num(r$F), fmt_p(r$p))
XN <- lc1(X_LABEL); FN <- lc1(FILL_LABEL); VN <- lc1(VALUE_NAME)
pX <- av$p[1]; pF <- av$p[2]; pI <- av$p[3]
title <- if (pI < 0.05) sprintf("The effect of %s on %s differs by %s.", XN, VN, FN) else
  if (pX < 0.05 && pF < 0.05) sprintf("%s and %s both affect %s.", X_LABEL, FN, VN) else
  if (pX < 0.05) sprintf("%s affects %s.", X_LABEL, VN) else
  if (pF < 0.05) sprintf("%s affects %s.", FILL_LABEL, VN) else
  sprintf("%s by %s and %s.", VALUE_NAME, XN, FN)
nn <- sort(unique(summ$n))
n_txt <- if (length(nn) == 1) sprintf("n = %d per bar", nn) else
  if (length(nn) == 2) sprintf("n = %d or %d per bar", nn[1], nn[2]) else
  sprintf("n = %d%s%d per bar; see source data", min(nn), en, max(nn))
se_txt <- paste(vapply(seq_len(nf), function(j)
  if (is.na(se$p[j])) sprintf("%s, not computable (no spread in a group)", flab[j])
  else sprintf("%s, F(%s, %s) = %s, adjusted P = %s", flab[j], fdf(se$df1[j]), fdf(se$df2[j]), num(se$F[j]),
               fmt_p(se$p_holm[j])), ""), collapse = "; ")
legend_txt <- paste0("Fig. | ", title, " ",
  sprintf("%s by %s and %s. Bars, means; bar fill, %s (key); error bars, 95%% confidence intervals (t distribution); ",
          VALUE_NAME, XN, FN, FN),
  if (fits) paste0("open circles, individual ", ROW_NOUN, ", spread sideways to the right of the error bar so ",
                   "each can be counted (their horizontal position carries no meaning); ") else "",
  n_txt, ". ",
  sprintf("Two-way ANOVA with interaction (type II sums of squares): %s %s; %s %s; interaction %s. ",
          XN, fstat(av[1, ]), FN, fstat(av[2, ]), fstat(av[3, ])),
  sprintf("Group s.d. ranged from %s to %s; as the ANOVA assumes equal variances, the effect of %s within each %s ",
          num(min(summ$sd)), num(max(summ$sd)), XN, FN),
  sprintf("was also tested with Welch's one-way ANOVA, which does not (Holm-adjusted across %d groups): %s.", nf, se_txt),
  if (n_in > n_used) sprintf(" %d of %d rows were left out (missing values in %d, groups not shown %d).",
                             n_in - n_used, n_in, as.integer(cnt$na_any), n_other) else "",
  if (demo) paste0(" Data: R dataset warpbreaks (Tippett, L. H. C. Technological Applications of Statistics, ",
                   "p. 106; Wiley, 1950).")
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
