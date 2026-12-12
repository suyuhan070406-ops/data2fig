## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  SQL mode: DuckDB SQL reads and summarises the CSV, then R draws the figure.
##  R mode:   base R reads and summarises the CSV, then R draws the figure.
##  Both modes produce the same summary table and the same figure.
## =========================================================================
MODE      <- "sql"   # "sql" or "r"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's ToothGrowth data)
## Your CSV: one row per animal or sample, with these three columns
GROUP_COL <- "supp"  # treatment group (text or whole numbers): 1 to 6 groups, one colour each
DOSE_COL  <- "dose"  # dose (numbers): 2 to 12 distinct doses, drawn as equally spaced categories
VALUE_COL <- "len"   # measured response (numbers, in the unit named in VALUE_LABEL)
GROUP_NAMES <- NULL  # names for the key, in key order, e.g. c(A = "Drug A", B = "Placebo");
                     # NULL = the values of GROUP_COL, sorted
## Wording on the axes and in the legend (NULL = the demo wording, or the column name for your CSV)
DOSE_LABEL  <- NULL  # x-axis title with its unit, e.g. "Dose (mg per kg)"
VALUE_LABEL <- NULL  # y-axis title with its unit, e.g. "Tumour diameter (mm)"
ROW_NOUN    <- NULL  # what one row is, plural, e.g. "mice"
UNIT_COL    <- NULL      # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent


## =========================================================================
##  5. The figure: a response measured at a few doses in one or more groups
##     (89 x 60 mm; 75 or 90 mm tall only when the points need the room).
##     Every row is a point beside its group's mean and 95 % confidence
##     interval; a two-way ANOVA tests dose, group and their interaction.
##     Demo message: odontoblast length rises with vitamin C dose, whether the
##     vitamin is given as orange juice or as ascorbic acid.
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("beeswarm", quietly = TRUE))
  install.packages("beeswarm", repos = cran_repos())
demo <- is.null(DATA_FILE)              # NULL = built-in demo data, no file written
if (demo) {
  input <- data.frame(supp = as.character(datasets::ToothGrowth$supp),
                      dose = datasets::ToothGrowth$dose, len = datasets::ToothGrowth$len)
  GROUP_COL <- "supp"; DOSE_COL <- "dose"; VALUE_COL <- "len"
  GROUP_NAMES <- c(OJ = "Orange juice", VC = "Ascorbic acid")
  message("Using the built-in demo data: datasets::ToothGrowth")
} else {
  message("Reading data from ", normalizePath(DATA_FILE))
}
DATA_FILE <- unit_guard(c(GROUP_COL, DOSE_COL), VALUE_COL)   # several rows per animal or culture: n = units
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(DOSE_LABEL))  DOSE_LABEL  <- if (demo) "Vitamin C dose (mg per day)" else cap1(DOSE_COL)
if (is.null(VALUE_LABEL)) VALUE_LABEL <- if (demo) "Odontoblast length (a.u.)" else cap1(VALUE_COL)
if (is.null(ROW_NOUN))    ROW_NOUN    <- if (demo) "guinea pigs" else "samples"
grp_noun <- if (demo) "supplement" else "group"
check_cols <- function(have) {
  miss <- setdiff(c(GROUP_COL, DOSE_COL, VALUE_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "),
                         ". The data have: ", paste(have, collapse = ", "),
                         ". Set GROUP_COL, DOSE_COL and VALUE_COL at the top of the script.")
}

## ---- 5a. Read, count missing values, summarise (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE TABLE obs AS SELECT %s AS grp, %s AS dose, %s AS val FROM raw_data",
                              qi(GROUP_COL), qi(DOSE_COL), qi(VALUE_COL)))
  types <- DBI::dbGetQuery(con, "SELECT dose, val FROM obs LIMIT 0")
  is_num <- c(dose = is.numeric(types$dose), val = is.numeric(types$val))
  na <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(grp) AS grp, COUNT(*) - COUNT(dose) AS dose,
           COUNT(*) - COUNT(val) AS val
    FROM obs")
  if (all(is_num)) {
    DBI::dbExecute(con, "
      CREATE VIEW clean AS
      SELECT CAST(grp AS VARCHAR) AS grp, CAST(dose AS DOUBLE) AS dose, CAST(val AS DOUBLE) AS val
      FROM obs
      WHERE grp IS NOT NULL AND dose IS NOT NULL AND val IS NOT NULL")
    pts  <- DBI::dbGetQuery(con, "SELECT grp, dose, val FROM clean")
    summ <- DBI::dbGetQuery(con, "
      SELECT grp, dose, COUNT(*) AS n, AVG(val) AS mean, STDDEV_SAMP(val) AS sd
      FROM clean
      GROUP BY grp, dose")
  }
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  is_num <- c(dose = is.numeric(raw[[DOSE_COL]]) || all(is.na(raw[[DOSE_COL]])),
              val  = is.numeric(raw[[VALUE_COL]]) || all(is.na(raw[[VALUE_COL]])))
  na <- data.frame(n_in = nrow(raw), grp = sum(is.na(raw[[GROUP_COL]])),
                   dose = sum(is.na(raw[[DOSE_COL]])), val = sum(is.na(raw[[VALUE_COL]])))
  if (all(is_num)) {
    keep <- !is.na(raw[[GROUP_COL]]) & !is.na(raw[[DOSE_COL]]) & !is.na(raw[[VALUE_COL]])
    pts <- data.frame(grp = as.character(raw[[GROUP_COL]][keep]),
                      dose = as.numeric(raw[[DOSE_COL]][keep]), val = as.numeric(raw[[VALUE_COL]][keep]))
    cell <- unique(pts[, c("grp", "dose")])
    summ <- do.call(rbind, lapply(seq_len(nrow(cell)), function(i) {
      v <- pts$val[pts$grp == cell$grp[i] & pts$dose == cell$dose[i]]
      data.frame(grp = cell$grp[i], dose = cell$dose[i], n = length(v), mean = mean(v), sd = sd(v))
    }))
  }
}

## ---- 5b. Check the data, order groups and doses, test (identical in both modes)
if (!is_num[["dose"]]) stop("D2F-E2002: ", "Column '", DOSE_COL, "' (DOSE_COL) must hold numbers; it holds text.")
if (!is_num[["val"]])  stop("D2F-E2002: ", "Column '", VALUE_COL, "' (VALUE_COL) must hold numbers; it holds text.")
message(sprintf(paste("[%s mode] rows read: %d; missing %s in %d, %s in %d, %s in %d;",
                      "%d rows excluded (some may miss more than one); %d used"),
                toupper(MODE), na$n_in, GROUP_COL, na$grp, DOSE_COL, na$dose, VALUE_COL, na$val,
                na$n_in - nrow(pts), nrow(pts)))
present <- sort(unique(pts$grp))
if (is.null(GROUP_NAMES)) GROUP_NAMES <- setNames(present, present)
if (is.null(names(GROUP_NAMES))) stop("D2F-E1001: ", 'GROUP_NAMES needs names: c(value = "name in the key", ...).')
if (length(setdiff(present, names(GROUP_NAMES))))
  stop("D2F-E1001: ", "GROUP_NAMES has no name for these values of ", GROUP_COL, ": ",
       paste(setdiff(present, names(GROUP_NAMES)), collapse = ", "))
groups <- names(GROUP_NAMES)[names(GROUP_NAMES) %in% present]; K <- length(groups)
if (K > 6) stop("D2F-E4003: ", K, " groups in '", GROUP_COL, "' are too many to tell apart by colour (at most 6).")
doses <- sort(unique(pts$dose)); D <- length(doses)
if (D < 2) stop("D2F-E3001: ", "At least two doses are needed in '", DOSE_COL, "'; found ", D, ".")
if (D > 12) stop("D2F-E2001: ", D, " distinct doses in '", DOSE_COL, "' do not fit as categories (at most 12); ",
                 "is the dose column right?")
pts  <- pts[order(match(pts$grp, groups), pts$dose, pts$val), ];  rownames(pts) <- NULL
summ <- summ[order(match(summ$grp, groups), summ$dose), ];        rownames(summ) <- NULL
summ$n <- as.integer(summ$n)
summ$half <- ifelse(summ$n > 1, qt(0.975, pmax(summ$n - 1, 1)) * summ$sd / sqrt(summ$n), NA)
summ$lwr <- summ$mean - summ$half; summ$upr <- summ$mean + summ$half

# Two-way ANOVA, dose as a factor, type II sums of squares (each main effect adjusted for
# the other; right for unequal n as well), all F tests against the full-model residual.
pts$g <- factor(pts$grp, levels = groups); pts$d <- factor(pts$dose)
full <- if (K > 1) lm(val ~ g * d, data = pts) else lm(val ~ d, data = pts)
df_res <- df.residual(full)
check_assumptions(full, groups = interaction(pts$g, pts$d), values = pts$val, what = "the two-way ANOVA")   # kit section 12
term_F <- function(term, small, big) {
  df <- df.residual(small) - df.residual(big)
  f <- ((deviance(small) - deviance(big)) / df) / (deviance(full) / df_res)
  data.frame(term = term, df = df, df_resid = df_res, F = f, p = pf(f, df, df_res, lower.tail = FALSE))
}
tests <- NULL
if (df_res > 0) {
  tests <- if (K > 1) {
    add <- lm(val ~ g + d, data = pts)
    rbind(term_F("dose", lm(val ~ g, data = pts), add), term_F(grp_noun, lm(val ~ d, data = pts), add),
          term_F(paste("dose x", grp_noun, "interaction"), add, full))
  } else term_F("dose", lm(val ~ 1, data = pts), full)
  tests <- tests[tests$df > 0, ]
} else message("No replicate rows: the ANOVA cannot be computed, so the legend reports no test.")

## ---- 5c. Layout: every point beside its group's mean, nothing moved along y --
ink <- nature_pal[["ink"]]
col_key <- if (demo) c("orange", "blue") else c("blue", "orange", "green", "vermillion", "sky", "purple")[seq_len(K)]
cols <- setNames(unname(nature_pal[col_key]), groups)
darker <- function(col, f = 0.65) grDevices::rgb(t(grDevices::col2rgb(col) * f) / 255)
dose_lab <- trimws(formatC(doses, digits = 6, format = "fg"))
key_lab <- unname(GROUP_NAMES[groups])
yv <- c(pts$val, summ$lwr, summ$upr); yv <- yv[!is.na(yv)]
zero <- min(yv) >= 0 && min(yv) <= 0.3 * max(yv)          # amounts and lengths start at 0
ax0 <- nice_axis(yv, include_zero = zero)
if (max(ax0$breaks) < max(yv) || min(ax0$breaks) > min(yv))   # axis ends at a labelled tick
  ax0 <- nice_axis(yv, include_zero = zero, max_over = 0.2)
R_MEAN <- 0.7                                              # mean marker radius (mm)
FIG_W <- 89

draw <- function(p, s, ax, size, key, pan = NULL) {
  fig <- ggplot() +
    geom_line(data = s, aes(bx, mean, group = grp, colour = grp), linewidth = pt_line(0.5)) +
    geom_errorbar(data = s[!is.na(s$half), ], aes(x = bx, ymin = lwr, ymax = upr), width = s$cap[1],
                  linewidth = pt_line(0.5), colour = ink) +
    (if (!is.null(p)) geom_point(data = p, aes(x, val), shape = 21, size = size,
                                 fill = tint(cols[p$grp], 0.45), colour = darker(cols[p$grp]),
                                 stroke = pt_stroke(0.25))) +
    geom_point(data = s, aes(bx, mean, fill = grp), shape = 21, size = 2 * R_MEAN, colour = ink,
               stroke = pt_stroke(0.5)) +
    scale_colour_manual(values = cols, guide = "none") +
    scale_fill_manual(values = cols, breaks = groups, labels = key_lab, name = NULL,
                      guide = if (K > 1) "legend" else "none") +
    scale_x_discrete(limits = dose_lab) +
    scale_y_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0)) +
    coord_cartesian(xlim = c(0.5, D + 0.5), expand = FALSE, clip = "off") +
    labs(x = DOSE_LABEL, y = VALUE_LABEL) +
    theme_nature() +
    theme(legend.key.size = unit(2.6, "mm"), legend.key.spacing.y = unit(0.3, "mm"),
          legend.key.spacing.x = unit(2, "mm"), legend.margin = margin(0, 0, 0, 0),
          legend.text = element_text(size = NATURE$small_pt, margin = margin(l = 0.6, unit = "mm")),
          plot.margin = margin(1.5, 1.5, 1, 1, "mm"))
  if (identical(key, "top"))
    fig + theme(legend.position = "top", legend.justification = "left",
                legend.box.spacing = unit(1, "mm"))
  else if (is.numeric(key))
    fig + theme(legend.position = "inside", legend.justification.inside = key,
                legend.position.inside = c(abs(key[1] - 1 / pan$w), abs(key[2] - 1 / pan$h)))
  else fig + theme(legend.position = "none")
}

# Positions in mm of the final figure. In each group's slot the mean and its bar sit at
# the left and the points are swarmed (beeswarm::swarmx) to their right; a group's slot
# is as wide as its widest swarm, and the slots of one dose sit side by side, 1.2 mm
# apart, centred on the dose tick and at most 0.92 of the category wide.
place <- function(H, size, key) {
  s <- summ; s$bx <- match(s$dose, doses); s$cap <- 0.3
  pan <- panel_size_mm(draw(NULL, s, ax0, size, if (identical(key, "top")) "top" else "none"), FIG_W, H)
  pw <- pan$width_mm[1]; ph <- pan$height_mm[1]; u <- pw / D        # mm per dose category
  ax <- ax0; g <- (R_MEAN + 0.5) / ph                                 # lowest mark 0.5 mm above the x axis
  ax$limits[1] <- min(ax0$limits[1], (min(c(pts$val, s$mean)) - g * ax0$limits[2]) / (1 - g))
  xs <- (size + 0.1) / u; ys <- (size + 0.1) / ph * diff(ax$limits)
  p <- pts; p$x <- NA_real_; s$spread <- 0                             # swarm offsets first (mm)
  for (i in seq_len(nrow(s))) {
    j <- which(p$grp == s$grp[i] & p$dose == s$dose[i])
    p$x[j] <- beeswarm::swarmx(rep(0, length(j)), p$val[j], xsize = xs, ysize = ys,
                               log = "", cex = 1, side = 1L, compact = TRUE)$x * u
    s$spread[i] <- max(p$x[j])
  }
  pt0 <- 2 * R_MEAN + 0.2 + size / 2                                  # first point centre from slot left
  slot_w <- vapply(groups, function(gr) pt0 + max(s$spread[s$grp == gr]) + size / 2, 0)
  gap <- 1.2; total <- sum(slot_w) + gap * (K - 1)
  slot_left <- -total / 2 + c(0, cumsum(slot_w + gap))[seq_len(K)]   # mm from the dose tick
  left <- match(s$dose, doses) + slot_left[match(s$grp, groups)] / u
  s$bx <- left + R_MEAN / u; s$cap <- 1.2 / u
  ci <- match(paste(p$grp, p$dose), paste(s$grp, s$dose))
  p$x <- left[ci] + (pt0 + p$x) / u
  list(H = H, size = size, p = p, s = s[, setdiff(names(s), "spread")], ax = ax, fits = total <= 0.92 * u,
       pan = list(w = pw, h = ph, u = u))
}
fit_layout <- function(key) {
  for (H in c(60, 75, 90)) for (size in c(1.2, 1.0, 0.85)) {
    L <- place(H, size, key); if (L$fits) return(L)
  }
  stop("D2F-E4003: ", "Too many close values to show every point beside its mean at 89 mm; ",
       "use fewer doses or groups, or a 183 mm figure.")
}

# The key goes into an empty corner of the panel (no point, bar or line beneath it);
# if every corner is taken it goes above the panel.
key_free <- function(L, cn) {
  ux <- 1 / L$pan$u; uy <- diff(L$ax$limits) / L$pan$h                 # data units per mm
  kw <- 2.6 + 0.6 + max(text_width_mm(key_lab, NATURE$small_pt)) + 0.5
  kh <- K * 2.6 + (K - 1) * 0.3 + 0.5
  x0 <- if (cn[1] == 0) 0.5 + 0.5 * ux else D + 0.5 - (1 + kw) * ux
  y0 <- if (cn[2] == 0) L$ax$limits[1] + 0.5 * uy else L$ax$limits[2] - (1 + kh) * uy
  b <- c(x0, x0 + (kw + 0.5) * ux, y0, y0 + (kh + 0.5) * uy)
  hit <- function(x, y, rx, ry) any(x + rx > b[1] & x - rx < b[2] & y + ry > b[3] & y - ry < b[4])
  s <- L$s
  line_xy <- do.call(rbind, lapply(groups, function(gr) {
    m <- s[s$grp == gr, ]; if (nrow(m) < 2) return(NULL)
    tt <- seq(0, 1, length.out = 40)
    do.call(rbind, lapply(seq_len(nrow(m) - 1), function(i)
      data.frame(x = m$bx[i] + tt * (m$bx[i + 1] - m$bx[i]), y = m$mean[i] + tt * (m$mean[i + 1] - m$mean[i]))))
  }))
  ci <- s[!is.na(s$half), ]
  bars <- if (nrow(ci)) do.call(rbind, lapply(seq_len(nrow(ci)), function(i)
    data.frame(x = ci$bx[i], y = seq(ci$lwr[i], ci$upr[i], length.out = 40)))) else NULL
  !(hit(L$p$x, L$p$val, L$size / 2 * ux, L$size / 2 * uy) ||
    hit(s$bx, s$mean, R_MEAN * ux, R_MEAN * uy) ||
    (!is.null(bars) && hit(bars$x, bars$y, 0.6 * ux, 0)) ||
    (!is.null(line_xy) && hit(line_xy$x, line_xy$y, 0, 0)))
}
L <- fit_layout("inside"); key <- "none"
if (K > 1) {
  corners <- list(c(0, 1), c(1, 1), c(1, 0), c(0, 0))   # top-left, top-right, bottom-right, bottom-left
  free <- Filter(function(cn) key_free(L, cn), corners)
  if (length(free)) key <- free[[1]] else {
    message("No empty corner for the key: it is placed above the panel.")
    key <- "top"; L <- fit_layout("top")
  }
}
FIG_H <- L$H
pts <- L$p; summ <- L$s
fig_dose <- draw(pts, summ, L$ax, L$size, key, L$pan)

## ---- 5d. Check, save, write source data and legend ------------------------
name <- paste0("fig_dose_response_", MODE)
nature_check(fig_dose, FIG_W, FIG_H)
save_nature(fig_dose, name, FIG_W, FIG_H)
write_source(setNames(pts[, c("grp", "dose", "val")], c(GROUP_COL, DOSE_COL, VALUE_COL)),
             file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(data.frame(group = summ$grp, dose = summ$dose, n = summ$n, mean = summ$mean, sd = summ$sd,
                        ci95_low = summ$lwr, ci95_high = summ$upr),
             file.path("nature_figures", paste0(name, "_source_data_summary.csv")))
if (!is.null(tests))
  write_source(cbind(test = "two-way ANOVA, type II sums of squares", tests),
               file.path("nature_figures", paste0(name, "_source_data_tests.csv")))

en <- "\u2013"; pm <- "\u00b1"
and_list <- function(s, conj = "and") if (length(s) < 3) paste(s, collapse = paste0(" ", conj, " ")) else
  paste0(paste(s[-length(s)], collapse = ", "), " ", conj, " ", s[length(s)])
p_txt <- function(p) if (p < 1e-300) "P < 10\u207b\u00b3\u2070\u2070" else paste("P =", fmt_p(p))
resp <- sub(" *\\([^)]*\\)$", "", VALUE_LABEL)
dose_noun <- sub(" *\\([^)]*\\)$", "", DOSE_LABEL)
if (grepl("^[A-Z][a-z]", dose_noun)) dose_noun <- paste0(tolower(substring(dose_noun, 1, 1)), substring(dose_noun, 2))
dose_unit <- if (grepl("\\([^)]*\\)$", DOSE_LABEL)) sub(".*\\(([^)]*)\\)$", "\\1", DOSE_LABEL) else ""
m_dose <- tapply(pts$val, pts$dose, mean)                      # pooled over groups, by dose
p_dose <- if (!is.null(tests)) tests$p[tests$term == "dose"] else NA
title <- if (is.na(p_dose) || p_dose >= 0.05) sprintf("%s did not differ clearly between doses.", resp) else
  if (all(diff(m_dose) > 0)) sprintf("%s rises with %s.", resp, dose_noun) else
  if (all(diff(m_dose) < 0)) sprintf("%s falls with %s.", resp, dose_noun) else
  sprintf("%s differs between doses.", resp)
col_word <- c(blue = "blue", orange = "orange", green = "green", vermillion = "vermillion",
              sky = "sky blue", purple = "reddish purple")
grp_txt <- paste0(key_lab, " (", col_word[col_key], ")")
dose_txt <- paste0(and_list(dose_lab), if (nzchar(dose_unit)) paste0(" ", dose_unit) else "")
what <- if (demo) sprintf("%s in %d %s given vitamin C as orange juice (orange) or ascorbic acid (blue) at %s.",
                          resp, nrow(pts), ROW_NOUN, dose_txt) else
  sprintf("%s in %d %s%s at doses of %s.", resp, nrow(pts), ROW_NOUN,
          if (K > 1) paste0(" in ", K, " groups, ", and_list(grp_txt)) else "", dose_txt)
n_rng <- range(summ$n)
n_txt <- if (n_rng[1] == n_rng[2]) sprintf("n = %d %s per %s and dose.", n_rng[1], ROW_NOUN,
                                           if (K > 1) grp_noun else "group") else
  sprintf("n = %d%s%d %s per %s and dose (each n is in the source data).", n_rng[1], en, n_rng[2],
          ROW_NOUN, if (K > 1) grp_noun else "group")
test_txt <- if (is.null(tests)) "" else paste0(
  if (K > 1) "Two-way ANOVA with dose as a factor (type II sums of squares): " else
    "One-way ANOVA with dose as a factor: ",
  paste(sprintf("%s, F(%d, %d) = %s, %s", tests$term, tests$df, tests$df_resid,
                sub("\\.$", "", formatC(signif(tests$F, 3), digits = 3, format = "fg", flag = "#")),
                vapply(tests$p, p_txt, "")),
        collapse = "; "), ".")
test_txt <- gsub(" x ", " \u00d7 ", test_txt, fixed = TRUE)
legend_txt <- paste(
  "Fig. 1 |", title, what,
  sprintf("Small circles, individual %s, set beside their %s's mean and spread sideways so that equal values stay visible (their horizontal position carries no meaning);",
          ROW_NOUN, if (K > 1) grp_noun else "dose"),
  sprintf("large circles and bars, mean %s 95%% confidence interval (t distribution)%s.", pm,
          if (K > 1) sprintf("; lines join the means of each %s", grp_noun) else "; the line joins the means"),
  "Doses are drawn as equally spaced categories, not to scale.", n_txt,
  if (any(summ$n < 2)) "A mean from one value has no bar." else "",
  test_txt,
  if (na$n_in > nrow(pts)) sprintf("%d rows with a missing value were excluded.", na$n_in - nrow(pts)) else "",
  if (demo) paste0("Data: R dataset ToothGrowth (Crampton, J. Nutr. 33, 491", en, "504; 1947).")
  else paste0("Data: ", basename(DATA_FILE), "."))
legend_txt <- gsub(" +", " ", legend_txt)
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig_dose)   # preview in the RStudio Plots pane
