## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's ChickWeight data)
## Your CSV: one row per measurement (long format), with these columns. Rows missing any
## of them are excluded and counted per column.
X_COL      <- "Time"    # x value: numbers (time, angle, distance ...), in the unit named in X_LABEL
SERIES_COL <- "Diet"    # which curve the row belongs to: text or whole numbers; 1 to 4 curves
Y_COL      <- "weight"  # measured value: numbers, in the unit named in Y_LABEL
ID_COL     <- "Chick"   # individual measured (animal, person, run): text or whole numbers;
                        # NULL = no such column (then no between-curve test is given)
BAND       <- "ci95"    # the shaded band: "ci95" (95 % confidence interval of the mean),
                        # "sd" (mean +/- standard deviation) or "sem" (mean +/- standard error)
SERIES_NAMES <- NULL    # names written at the end of each curve, in drawing order, e.g.
                        # c(eff = "Effective", ineff = "Ineffective", total = "Total");
                        # NULL = the values of SERIES_COL, sorted
## Wording on the axes and in the legend (NULL = the demo wording, or your column names)
X_LABEL      <- NULL  # x-axis title, unit in parentheses, e.g. "Crank angle (degrees)"
Y_LABEL      <- NULL  # y-axis title, unit in parentheses, e.g. "Pedal force (N)"
X_NOUN       <- NULL  # the x quantity in a sentence, e.g. "crank angle" (the legend writes
                      # "crank angle 180"); NULL = the x-axis title without its unit
SERIES_NOUN  <- NULL  # the curves, plural, for the legend, e.g. "force components"
IDS_NOUN     <- NULL  # the individuals, plural, e.g. "riders"
Y_FROM_ZERO  <- NULL  # TRUE: y axis starts at 0 (amounts such as weights); FALSE: fitted to the
                      # data; NULL: TRUE when every value is positive and close to 0
SHADE_X      <- NULL  # an x range shaded pale grey behind the curves, to point at the part the
                      # message is about, e.g. c(180, 360) for the upstroke; NULL = no shading
SHADE_LABEL  <- NULL  # the shaded range's name, written above the panel, e.g. "Upstroke";
                      # NULL = no name (the legend still gives the range)

## =========================================================================
##  5. The figure: up to four curves overlaid in one panel, each the mean at every
##     x with a translucent band (95 % CI, s.d. or s.e.m.), named at its right end
##     (no key); optionally one x range shaded and named (SHADE_X, SHADE_LABEL).
##     A one-way ANOVA at one x is given only when the curves are independent
##     groups of individuals.
##     Demo message: chicks on diet 3 grow fastest (four diets overlaid).
##                                                         (89 x 60 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!BAND %in% c("ci95", "sd", "sem"))
  stop("D2F-E1001: ", "BAND is \"", BAND, "\": set BAND <- \"ci95\", \"sd\" or \"sem\" at the top of the script; nothing was saved.")
demo <- is.null(DATA_FILE)
if (demo) {
  input <- as.data.frame(datasets::ChickWeight)[, c("weight", "Time", "Chick", "Diet")]
  input$Chick <- as.character(input$Chick); input$Diet <- as.character(input$Diet)
  X_COL <- "Time"; SERIES_COL <- "Diet"; Y_COL <- "weight"; ID_COL <- "Chick"
  message("Using the built-in demo data: datasets::ChickWeight")
} else message("Reading data from ", normalizePath(DATA_FILE))
has_id <- !is.null(ID_COL) && nzchar(ID_COL)
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
low1 <- function(s) if (grepl("^[A-Z][a-z]", s)) paste0(tolower(substring(s, 1, 1)), substring(s, 2)) else s
name_of <- function(s) sub("\\s*\\([^()]*\\)\\s*$", "", s)
if (is.null(X_LABEL))     X_LABEL     <- if (demo) "Age (days)" else cap1(X_COL)
if (is.null(Y_LABEL))     Y_LABEL     <- if (demo) "Body weight (g)" else cap1(Y_COL)
if (is.null(X_NOUN))      X_NOUN      <- if (demo) "day" else low1(name_of(X_LABEL))
if (is.null(SERIES_NOUN)) SERIES_NOUN <- if (demo) "diets" else "groups"
if (is.null(IDS_NOUN))    IDS_NOUN    <- if (demo) "chicks" else "individuals"
if (demo && is.null(SERIES_NAMES)) SERIES_NAMES <- c("1" = "Diet 1", "2" = "Diet 2", "3" = "Diet 3", "4" = "Diet 4")
need <- c(X_COL, SERIES_COL, Y_COL, if (has_id) ID_COL)
check_cols <- function(have) {
  miss <- setdiff(need, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set X_COL, SERIES_COL, Y_COL",
                         if (has_id) " and ID_COL" else "", " at the top of the script.")
}

## ---- 5a. Read, count missing values, summarise (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT %s AS id, %s AS grp, %s AS x, %s AS y FROM raw_data",
                              if (has_id) qi(ID_COL) else "CAST(NULL AS VARCHAR)", qi(SERIES_COL), qi(X_COL), qi(Y_COL)))
  typ <- DBI::dbGetQuery(con, "SELECT x, y FROM obs LIMIT 0")
  num_ok <- c(is.numeric(typ$x), is.numeric(typ$y))
  cnt <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(y) AS na_y, COUNT(*) - COUNT(x) AS na_x,
           COUNT(*) - COUNT(grp) AS na_grp, COUNT(*) - COUNT(id) AS na_id FROM obs")
  if (!has_id) cnt$na_id <- 0
  if (all(num_ok)) {
    DBI::dbExecute(con, sprintf("
      CREATE VIEW clean AS
      SELECT CAST(id AS VARCHAR) AS id, CAST(grp AS VARCHAR) AS grp,
             CAST(x AS DOUBLE) AS x, CAST(y AS DOUBLE) AS y
      FROM obs WHERE grp IS NOT NULL AND x IS NOT NULL AND y IS NOT NULL%s",
      if (has_id) " AND id IS NOT NULL" else ""))
    pts  <- DBI::dbGetQuery(con, "SELECT id, grp, x, y FROM clean")
    summ <- DBI::dbGetQuery(con, "
      SELECT grp, x, COUNT(*) AS n, COUNT(DISTINCT id) AS n_ids, AVG(y) AS mean, STDDEV_SAMP(y) AS sd
      FROM clean GROUP BY grp, x")
  }
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  isnum <- function(v) is.numeric(v) || all(is.na(v))
  num_ok <- c(isnum(raw[[X_COL]]), isnum(raw[[Y_COL]]))
  idv <- if (has_id) raw[[ID_COL]] else rep(NA_character_, nrow(raw))
  cnt <- data.frame(n_in = nrow(raw), na_y = sum(is.na(raw[[Y_COL]])), na_x = sum(is.na(raw[[X_COL]])),
                    na_grp = sum(is.na(raw[[SERIES_COL]])), na_id = if (has_id) sum(is.na(idv)) else 0)
  if (all(num_ok)) {
    keep <- !is.na(raw[[SERIES_COL]]) & !is.na(raw[[X_COL]]) & !is.na(raw[[Y_COL]]) & (!has_id | !is.na(idv))
    pts <- data.frame(id = as.character(idv[keep]), grp = as.character(raw[[SERIES_COL]][keep]),
                      x = as.numeric(raw[[X_COL]][keep]), y = as.numeric(raw[[Y_COL]][keep]))
    idx <- split(seq_len(nrow(pts)), list(pts$grp, pts$x), drop = TRUE)
    summ <- data.frame(grp = vapply(idx, function(i) pts$grp[i[1]], ""), x = vapply(idx, function(i) pts$x[i[1]], 0),
                       n = lengths(idx), n_ids = vapply(idx, function(i) length(unique(na.omit(pts$id[i]))), 0),
                       mean = vapply(idx, function(i) mean(pts$y[i]), 0), sd = vapply(idx, function(i) sd(pts$y[i]), 0))
  }
}

## ---- 5b. Check the data, bands, test (identical in both modes) ----------------
if (!all(num_ok))
  stop("D2F-E2002: ", "Column(s) ", paste(c(X_COL, Y_COL)[!num_ok], collapse = " and "),
       " must hold numbers (set X_COL and Y_COL at the top of the script); found text.")
n_in <- cnt$n_in; n_out <- n_in - nrow(pts)
message(sprintf("[%s mode] rows read: %d; missing %s in %d, %s in %d, %s in %d%s; %d rows excluded (some may miss more than one); %d used",
                toupper(MODE), n_in, Y_COL, cnt$na_y, X_COL, cnt$na_x, SERIES_COL, cnt$na_grp,
                if (has_id) sprintf(", %s in %d", ID_COL, cnt$na_id) else "", n_out, nrow(pts)))
if (!nrow(pts)) stop("D2F-E2004: ", "No complete rows: every row misses one of ", paste(need, collapse = ", "), ".")
pts <- pts[order(pts$grp, pts$id, pts$x, method = "radix"), ]      # C-locale order: the same in both modes
summ <- summ[order(summ$grp, summ$x, method = "radix"), ]
rownames(pts) <- NULL; rownames(summ) <- NULL
summ$n <- as.integer(summ$n); summ$n_ids <- as.integer(summ$n_ids)
summ$mean <- signif(summ$mean, 12); summ$sd <- signif(summ$sd, 12)  # SQL and R sum in different orders
if (has_id && any(summ$n != summ$n_ids)) {
  b <- which(summ$n != summ$n_ids)[1]
  stop("D2F-E3001: ", "Some ", ID_COL, " values have more than one row at the same ", X_COL, " in the same curve (",
       SERIES_COL, " ", summ$grp[b], ", ", X_COL, " ", summ$x[b], "). Average replicates first, or give each ",
       "replicate its own ", ID_COL, ".")
}
if (length(unique(pts$x)) < 2) stop("D2F-E3001: ", "Only one value of ", X_COL, ": a curve needs at least two x values.")
groups <- sort(unique(pts$grp), method = "radix")
if (!is.null(SERIES_NAMES)) {
  if (is.null(names(SERIES_NAMES)) || !setequal(names(SERIES_NAMES), groups))
    stop("D2F-E1001: ", "SERIES_NAMES must name every value of ", SERIES_COL, " once, e.g. c(",
         paste0(groups, " = \"...\"", collapse = ", "), ").")
  groups <- names(SERIES_NAMES)                               # drawing order as the user listed them
}
k <- length(groups)
if (k > 4) stop("D2F-E2001: ", k, " curves in column '", SERIES_COL, "': more than four overlapping bands cannot be told apart. ",
                "Use the time-course template (one panel per group) or draw a subset; nothing was saved.")
lab <- setNames(if (is.null(SERIES_NAMES)) groups else unname(SERIES_NAMES), groups)
z <- switch(BAND, ci95 = ifelse(summ$n > 1, qt(0.975, pmax(summ$n - 1, 1)) / sqrt(summ$n), NA),
                  sd = ifelse(summ$n > 1, 1, NA), sem = ifelse(summ$n > 1, 1 / sqrt(summ$n), NA))
summ$half <- z * summ$sd
summ$lwr <- summ$mean - summ$half; summ$upr <- summ$mean + summ$half
summ$grp <- factor(summ$grp, levels = groups)
band <- summ[!is.na(summ$half), ]

# Are the curves independent groups? Only when every individual appears in one curve.
shared <- has_id && any(tapply(pts$grp, pts$id, function(g) length(unique(g))) > 1)
test <- NULL
if (has_id && !shared && k > 1) {
  # One-way ANOVA across curves at the x where the most curves have two or more
  # individuals (the latest such x)
  ux <- sort(unique(pts$x))
  n_ok <- vapply(ux, function(xx) sum(summ$n[summ$x == xx] >= 2), 0)
  if (max(n_ok) >= 2) {
    x_test <- max(ux[n_ok == max(n_ok)])
    g_ok <- as.character(summ$grp[summ$x == x_test & summ$n >= 2])
    d <- pts[pts$x == x_test & pts$grp %in% g_ok, ]
    a <- stats::anova(stats::lm(y ~ factor(grp), data = d))
    if (is.finite(a[1, "Pr(>F)"]))
      test <- data.frame(test = "one-way ANOVA", x = x_test, groups = length(g_ok), n = nrow(d),
                         F = a[1, "F value"], df1 = a[1, "Df"], df2 = a[2, "Df"], P = a[1, "Pr(>F)"])
  }
}

## ---- 5c. Axes, colours and end labels, all computed from the data -------------
# x axis: when a step fits both the first and the last x, the axis starts and ends on
# them (0-21 gives 0, 7, 14, 21; 0-360 gives 0, 60, ..., 360). Otherwise it starts at a
# labelled tick at most 10 % before the data and ends at the last tick inside the data
# plus 2 % padding, unless that leaves over 15 % unlabelled.
x_axis <- function(x, max_int = 6) {
  r <- range(x); span <- diff(r); mag <- 10^floor(log10(span)); eps <- 1e-9 * span
  whole <- function(v) abs(v - round(v)) < 1e-9 * max(1, abs(v))
  for (b in c(1, 2, 5, 3, 4, 6, 7, 2.5)) for (s in b * mag * c(0.1, 1)) {
    n_int <- span / s
    if (whole(n_int) && whole(r[1] / s) && round(n_int) >= min(3, max_int) && round(n_int) <= max_int)
      return(list(breaks = r[1] + s * (0:round(n_int)), limits = r + c(-0.02, 0.02) * span))
  }
  b <- pretty(r, n = max(2, max_int - 1))
  lo <- max(b[b <= r[1] + eps]); if ((r[1] - lo) / span > 0.1) lo <- min(b[b >= r[1] - eps])
  hi <- max(b[b <= r[2] + eps]); if ((r[2] - hi) / span > 0.15) hi <- min(b[b >= r[2] - eps])
  list(breaks = b[b >= lo - eps & b <= hi + eps],
       limits = c(min(lo, r[1] - 0.02 * span), max(hi, r[2] + 0.02 * span)))
}
yv <- c(summ$mean, band$lwr, band$upr)
from_zero <- if (is.null(Y_FROM_ZERO)) min(yv) >= 0 && min(yv) <= 0.5 * max(yv) else isTRUE(Y_FROM_ZERO)
ax_y <- nice_axis(yv, include_zero = from_zero)
if (max(ax_y$breaks) < max(yv) || min(ax_y$breaks) > min(yv))       # axis must end at a labelled tick
  ax_y <- nice_axis(yv, include_zero = from_zero, max_over = 0.2)
cross0 <- min(ax_y$limits) < 0 && max(ax_y$limits) > 0               # thin zero line when values cross 0
# Shaded x range: two numbers, smaller first, overlapping the data; drawn clipped to the axis
shade <- NULL
if (!is.null(SHADE_X)) {
  if (!is.numeric(SHADE_X) || length(SHADE_X) != 2 || any(!is.finite(SHADE_X)) || SHADE_X[1] >= SHADE_X[2])
    stop("D2F-E1001: ", "SHADE_X must be two numbers, smaller first, e.g. SHADE_X <- c(180, 360); nothing was saved.")
  xr <- range(pts$x)
  if (SHADE_X[2] <= xr[1] || SHADE_X[1] >= xr[2])
    stop("D2F-E1001: ", "SHADE_X (", SHADE_X[1], " to ", SHADE_X[2], ") lies outside the data (", X_COL, " from ", xr[1],
         " to ", xr[2], "); set a range inside it; nothing was saved.")
  shade <- SHADE_X
}
has_shade_lab <- !is.null(shade) && !is.null(SHADE_LABEL) && nzchar(SHADE_LABEL)
W <- 89; H <- 60
cols <- setNames(unname(nature_pal[c("blue", "orange", "green", "purple")][seq_len(k)]), groups)
col_word <- setNames(c("blue", "orange", "green", "purple")[seq_len(k)], groups)
lab_pt <- NATURE$small_pt
lab_w <- text_width_mm(unname(lab), lab_pt)
sp <- fig_spec()
lab_h <- sp$text(lab_pt) * 25.4 / 72 * 1.15 / sp$zoom               # one label line, design mm
ends <- do.call(rbind, lapply(groups, function(g) {                  # each curve's last mean
  s <- summ[summ$grp == g, ]; data.frame(grp = g, x = s$x[nrow(s)], y = s$mean[nrow(s)])
}))

## ---- 5d. Draw (fewer x ticks until their labels fit; labels spread apart) -------
make_fig <- function(ax_x, labs_df = NULL) {
  xlab_txt <- format(ax_x$breaks, trim = TRUE)
  last_w <- text_width_mm(xlab_txt[length(xlab_txt)], NATURE$small_pt)
  right <- if (k > 1) max(lab_w) + 2.6 else max(1.5, last_w / 2 + 1)
  ggplot() +
    (if (!is.null(shade)) annotate("rect", xmin = max(shade[1], ax_x$limits[1]), xmax = min(shade[2], ax_x$limits[2]),
                                   ymin = ax_y$limits[1], ymax = ax_y$limits[2], fill = nature_pal[["grey_pale"]],
                                   colour = NA)) +
    (if (has_shade_lab) annotate("text", x = mean(c(max(shade[1], ax_x$limits[1]), min(shade[2], ax_x$limits[2]))),
                                 y = ax_y$limits[2], label = SHADE_LABEL, vjust = -0.35, size = pt_text(lab_pt),
                                 family = FONT, colour = nature_pal[["grey_dark"]])) +   # above the panel, off the data
    (if (cross0) geom_hline(yintercept = 0, colour = nature_pal[["grey_light"]], linewidth = pt_line(0.25))) +
    geom_ribbon(data = band, aes(x, ymin = lwr, ymax = upr, fill = grp), alpha = 0.2, colour = NA) +
    geom_line(data = summ, aes(x, mean, colour = grp), linewidth = pt_line(0.75)) +
    (if (!is.null(labs_df)) geom_segment(data = labs_df, aes(x = x0, y = y0, xend = x1, yend = y),
                                         colour = labs_df$colour, linewidth = pt_line(0.75))) +
    (if (!is.null(labs_df)) annotate("text", x = labs_df$x, y = labs_df$y, label = labs_df$label,
                                     hjust = 0, vjust = 0.5, size = pt_text(lab_pt), family = FONT,
                                     colour = nature_pal[["ink"]])) +
    scale_colour_manual(values = cols, guide = "none") +
    scale_fill_manual(values = cols, guide = "none") +
    scale_x_continuous(breaks = ax_x$breaks, labels = xlab_txt, limits = ax_x$limits, expand = c(0, 0),
                       oob = scales::oob_keep) +                  # end labels sit beyond the right limit
    scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
    coord_cartesian(clip = "off") +
    labs(x = X_LABEL, y = Y_LABEL) +
    theme_nature() +
    theme(plot.margin = margin(1.5 + if (has_shade_lab) lab_h + 0.6 else 0, right, 1, 1, "mm"))
}
for (max_int in 6:2) {
  ax_x <- x_axis(pts$x, max_int)
  fig <- make_fig(ax_x)
  pw <- panel_size_mm(fig, W, H)$width_mm[1]
  at <- (ax_x$breaks - ax_x$limits[1]) / diff(ax_x$limits) * pw  # tick positions in mm
  hw <- text_width_mm(format(ax_x$breaks, trim = TRUE), NATURE$small_pt) / 2
  if (length(at) < 2 || all(diff(at) >= hw[-1] + hw[-length(hw)] + 1)) break
}
# End labels, just right of the panel at the height of each curve's last mean, in ink,
# each led in by a short stroke in the curve's colour that starts at the panel edge (not
# at the curve, so it never reads as data beyond the last x value); labels
# that would touch are pushed apart (in mm of the final panel) and kept inside its height.
labs_df <- NULL
if (k > 1) {
  ph <- panel_size_mm(fig, W, H)$height_mm[1]
  my <- ph / diff(ax_y$limits)
  yy <- (ends$y - ax_y$limits[1]) * my
  o <- order(yy); y_mm <- yy[o]; gap <- lab_h + 0.3
  for (it in 1:200) {                                        # push apart, then pull back inside
    moved <- FALSE
    for (i in seq_along(y_mm)[-1]) if (y_mm[i] - y_mm[i - 1] < gap) {
      d <- (gap - (y_mm[i] - y_mm[i - 1])) / 2; y_mm[i - 1] <- y_mm[i - 1] - d; y_mm[i] <- y_mm[i] + d; moved <- TRUE }
    lo <- lab_h / 2; hi <- ph - lab_h / 2
    if (y_mm[1] < lo) y_mm <- y_mm + (lo - y_mm[1])
    if (y_mm[length(y_mm)] > hi) y_mm <- y_mm - (y_mm[length(y_mm)] - hi)
    if (!moved) break
  }
  y_mm[o] <- y_mm
  mx <- pw / diff(ax_x$limits)
  labs_df <- data.frame(label = unname(lab[ends$grp]), colour = unname(cols[ends$grp]),
                        x0 = ax_x$limits[2], y0 = ends$y, x1 = ax_x$limits[2] + 1.4 / mx,
                        x = ax_x$limits[2] + 1.8 / mx, y = ax_y$limits[1] + y_mm / my)
}
fig <- make_fig(ax_x, labs_df)

## ---- 5e. Check, save, source data, legend ---------------------------------
name <- paste0("fig_band_overlay_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
band_col <- switch(BAND, ci95 = "ci95", sd = "sd", sem = "sem")
src <- summ[, c("grp", "x", "n", "mean", "sd", "lwr", "upr")]
src$grp <- as.character(src$grp)
names(src) <- c(SERIES_COL, X_COL, "n", "mean", "sd", paste0(band_col, "_lower"), paste0(band_col, "_upper"))
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
ind <- if (has_id) setNames(pts, c(ID_COL, SERIES_COL, X_COL, Y_COL)) else setNames(pts[, -1], c(SERIES_COL, X_COL, Y_COL))
write_source(ind, file.path("nature_figures", paste0(name, "_source_data_individuals.csv")))
if (!is.null(test)) write_source(test, file.path("nature_figures", paste0(name, "_source_data_test.csv")))

yn <- name_of(Y_LABEL)
num <- function(v) as.character(signif(v, 6))
ux <- sort(unique(pts$x))
x_txt <- if (length(ux) <= 12)
  paste0(X_NOUN, " ", paste(num(ux[-length(ux)]), collapse = ", "), " and ", num(ux[length(ux)])) else
  paste0(length(ux), " values of ", X_NOUN, " from ", num(ux[1]), " to ", num(ux[length(ux)]))
n_word <- if (has_id) IDS_NOUN else "measurements"
n_txt <- paste(vapply(groups, function(g) {
  s <- summ[summ$grp == g, ]; n1 <- s$n[1]; n2 <- s$n[nrow(s)]
  if (all(s$n == n1)) paste0(lab[[g]], ", ", n1) else
  if (n1 == max(s$n) && n2 == min(s$n))
    paste0(lab[[g]], ", ", n1, " at ", X_NOUN, " ", num(s$x[1]), " and ", n2, " at ", X_NOUN, " ", num(s$x[nrow(s)]))
  else paste0(lab[[g]], ", ", min(s$n), "\u2013", max(s$n), " per ", X_NOUN)
}, ""), collapse = "; ")
drop_out <- any(tapply(summ$n, summ$grp, function(v) length(unique(v)) > 1))
band_txt <- switch(BAND,
  ci95 = paste0("95% confidence interval of the mean (t-based, from the s.d. and n at each ", X_NOUN, ")"),
  sd = "s.d.", sem = "s.e.m.")
all_in <- !is.null(test) && test$groups == k
title <- if (all_in && test$P < 0.05)
  paste0(cap1(yn), " at ", X_NOUN, " ", num(test$x), " differs between ", SERIES_NOUN) else
  paste0(cap1(yn), " against ", X_NOUN, if (k > 1) paste0(" for ", k, " ", SERIES_NOUN) else "")
curves_txt <- if (k > 1) paste0(", for ", k, " ", SERIES_NOUN, ", each named at the right end of its line (",
  paste0(unname(lab), ", ", unname(col_word), collapse = "; "), ")") else paste0(" (", lab[[1]], ")")
test_txt <- if (!is.null(test)) paste0(" One-way ANOVA of ", low1(yn), " at ", X_NOUN, " ", num(test$x), " across ",
    if (all_in) paste0("the ", k) else paste0(test$groups, " of the ", k), " ", SERIES_NOUN,
    if (!all_in) " (those with two or more measured there; n = " else " (n = ", test$n, "): F(", test$df1, ", ",
    test$df2, ") = ", formatC(test$F, digits = 2, format = "f"), ", P = ", fmt_p(test$P), ".") else
  if (k > 1 && shared) paste0(" The same ", IDS_NOUN, " contribute to every curve, so the curves are not ",
    "independent groups and no between-curve test is given.") else
  if (k > 1 && !has_id) " No individual column was given, so no between-curve test is given." else ""
na_n <- c(cnt$na_y, cnt$na_x, cnt$na_grp, cnt$na_id)
miss_txt <- if (n_out == 0) "No values were missing." else
  paste0(n_out, " of ", n_in, " rows were excluded for missing values (", Y_COL, " missing in ", na_n[1], ", ",
         X_COL, " in ", na_n[2], ", ", SERIES_COL, " in ", na_n[3], if (has_id) paste0(", ", ID_COL, " in ", na_n[4]),
         if (sum(na_n) > n_out) "; some rows miss more than one" else "", ").")
legend_txt <- paste0("Fig. | ", title, ". ",
  if (k > 1) "Lines show the mean " else "The line shows the mean ", low1(yn),
  if (k > 1) " and shaded bands the " else " and the shaded band the ", band_txt, curves_txt, ". ",
  "Measured at ", x_txt, ". Number of ", n_word, ": ", n_txt, ".",
  if (drop_out) (if (has_id) paste0(" Where fewer ", IDS_NOUN, " were measured, the mean is over those measured there.")
                 else " Where there are fewer measurements, the mean is over those there.") else "",
  if (any(summ$n == 1)) " No band is drawn where only one was measured." else "",
  if (cross0) " The grey line marks 0." else "",
  if (!is.null(shade)) paste0(" Grey shading: ", if (has_shade_lab) paste0(low1(SHADE_LABEL), " (") else "",
                              X_NOUN, " ", num(shade[1]), " to ", num(shade[2]), if (has_shade_lab) ")" else "", ".") else "",
  test_txt, " ", miss_txt, " ",
  if (demo) "Data: R dataset ChickWeight (Crowder and Hand, Analysis of Repeated Measures; 1990)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
