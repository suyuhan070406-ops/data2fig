## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Pharmacokinetics: a, the one-compartment model with first-order absorption and its
##  fitted rates; b, concentration against time for every subject with the fitted curve and
##  its AUC shaded; c, the same on a log scale (the elimination phase is a straight line).
##  Non-compartmental summaries (AUC, Cmax, Tmax, half-life) per subject in the legend.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's Theoph: theophylline given by
                     # mouth to 12 subjects, Boeckmann, Sheiner and Beal, 1994)
## Your CSV: one row per sample, with these columns. The dose is given once, at time 0, by mouth.
SUBJECT_COL <- "Subject"  # subject identifier
TIME_COL    <- "Time"     # time since the dose, in TIME_UNIT
CONC_COL    <- "conc"     # concentration, in CONC_UNIT
DOSE_COL    <- "Dose"     # the subject's dose, in DOSE_UNIT (the same on every row of a subject)
TIME_UNIT   <- "h"
CONC_UNIT   <- "mg/L"
DOSE_UNIT   <- "mg/kg"
DRUG        <- NULL       # the drug's name for the legend; NULL = "the drug" (demo: theophylline)

## =========================================================================
##  5. The figure: pharmacokinetics of an oral dose.
##     Non-compartmental analysis per subject (the only part that differs by MODE):
##     AUC from 0 to the last measurable (above zero) sample by the linear trapezoidal
##     rule, Cmax and Tmax.
##     Then, the same in both modes: terminal rate lambda_z from a log-linear fit to the
##     last three samples, half-life ln2 / lambda_z, AUC to infinity; and a pooled fit of
##     the one-compartment model with first-order absorption (R's SSfol, nls).
##     Demo message: theophylline peaks within about 2 h and is eliminated with a
##     half-life of about 8 h.                                   (183 x 70 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  input <- as.data.frame(datasets::Theoph); input$Subject <- as.character(input$Subject)
  SUBJECT_COL <- "Subject"; TIME_COL <- "Time"; CONC_COL <- "conc"; DOSE_COL <- "Dose"
  message("Using the built-in demo data: datasets::Theoph")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(DRUG)) DRUG <- if (demo) "theophylline" else "the drug"
need <- c(SUBJECT_COL, TIME_COL, CONC_COL, DOSE_COL)
need_cols <- function(have) { miss <- setdiff(need, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), "; set the column names at the top; nothing was saved.") }

## ---- 5a. Read, clean, non-compartmental summaries (the only part that differs by MODE) --------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  if (!demo) DBI::dbExecute(con, sprintf("CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], types = {'%s': 'VARCHAR'})",
                                         gsub("'", "''", normalizePath(DATA_FILE)), gsub("'", "''", SUBJECT_COL)))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT CAST(%s AS VARCHAR) AS id, TRY_CAST(%s AS DOUBLE) AS t,
                               TRY_CAST(%s AS DOUBLE) AS c, TRY_CAST(%s AS DOUBLE) AS dose FROM raw_data", qi(SUBJECT_COL), qi(TIME_COL), qi(CONC_COL), qi(DOSE_COL)))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  pts <- DBI::dbGetQuery(con, "SELECT id, t, c, dose FROM obs WHERE id IS NOT NULL AND t IS NOT NULL AND c IS NOT NULL AND dose IS NOT NULL
                               ORDER BY id, t")
  nca <- DBI::dbGetQuery(con, "
    WITH o AS (SELECT id, t, c, dose FROM obs WHERE id IS NOT NULL AND t IS NOT NULL AND c IS NOT NULL AND dose IS NOT NULL),
         s AS (SELECT id, t, c, dose, LAG(t) OVER (PARTITION BY id ORDER BY t) AS t0, LAG(c) OVER (PARTITION BY id ORDER BY t) AS c0 FROM o),
         m AS (SELECT id, MAX(c) AS cmax, MAX(CASE WHEN c > 0 THEN t END) AS tlast FROM o GROUP BY id)
    SELECT s.id, MAX(s.dose) AS dose, SUM(CASE WHEN t0 IS NULL OR s.t > m.tlast THEN 0 ELSE (t - t0) * (c + c0) / 2 END) AS auc_0_t,
           MAX(m.cmax) AS cmax, MIN(CASE WHEN s.c = m.cmax THEN s.t END) AS tmax, MAX(m.tlast) AS tlast, COUNT(*) AS n_samples
    FROM s JOIN m USING (id) GROUP BY s.id ORDER BY s.id")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE, colClasses = setNames("character", SUBJECT_COL))
  need_cols(names(raw)); n_in <- nrow(raw)
  pts <- data.frame(id = as.character(raw[[SUBJECT_COL]]), t = suppressWarnings(as.numeric(raw[[TIME_COL]])),
                    c = suppressWarnings(as.numeric(raw[[CONC_COL]])), dose = suppressWarnings(as.numeric(raw[[DOSE_COL]])))
  pts <- pts[complete.cases(pts), ]; pts <- pts[order(pts$id, pts$t, method = "radix"), ]
  nca <- do.call(rbind, lapply(split(pts, pts$id), function(p) { tl <- if (any(p$c > 0)) max(p$t[p$c > 0]) else NA_real_
    q <- p[!is.na(tl) & p$t <= tl, ]                              # AUC to the last measurable concentration
    data.frame(id = p$id[1], dose = max(p$dose), auc_0_t = if (nrow(q) > 1) sum(diff(q$t) * (head(q$c, -1) + tail(q$c, -1)) / 2) else 0,
      cmax = max(p$c), tmax = min(p$t[p$c == max(p$c)]), tlast = tl, n_samples = nrow(p)) }))
  nca <- nca[order(nca$id, method = "radix"), ]
}
rownames(pts) <- NULL; rownames(nca) <- NULL
for (v in c("auc_0_t", "cmax", "tmax", "tlast")) nca[[v]] <- signif(nca[[v]], 10)
message(sprintf("[%s mode] rows read: %d; %d complete samples from %d subjects", toupper(MODE), n_in, nrow(pts), nrow(nca)))
if (nrow(nca) < 1 || nrow(pts) < 4) stop("D2F-E3001: ", "Too few complete samples for a pharmacokinetic analysis; nothing was saved.")
dup <- duplicated(pts[c("id", "t")])
if (any(dup)) stop("D2F-E2005: ", "Two samples of subject ", pts$id[dup][1], " have the same time (", pts$t[dup][1], "); average or remove them; nothing was saved.")
if (any(pts$c < 0)) stop("D2F-E1001: ", "Negative concentrations found; check CONC_COL; nothing was saved.")
if (any(tapply(pts$dose, pts$id, function(d) length(unique(d)) > 1))) stop("D2F-E2005: ", "A subject has more than one dose value; the template expects one oral dose per subject; nothing was saved.")

## ---- 5b. Terminal phase and the pooled one-compartment fit (same in both modes) ---------------
lz <- t(vapply(nca$id, function(i) { p <- pts[pts$id == i & pts$c > 0, ]; p <- p[p$t > p$t[which.max(p$c)], ]
  if (nrow(p) < 3) return(c(NA_real_, NA_real_)); q <- tail(p, 3); f <- stats::lm(log(c) ~ t, data = q)
  c(-unname(stats::coef(f)[2]), summary(f)$r.squared) }, c(0, 0)))
nca$lambda_z <- signif(lz[, 1], 10); nca$r2_lambda_z <- signif(lz[, 2], 10); nca$lambda_z[!is.finite(nca$lambda_z) | nca$lambda_z <= 0] <- NA
nca$half_life <- log(2) / nca$lambda_z
clast <- vapply(seq_len(nrow(nca)), function(k) { p <- pts[pts$id == nca$id[k] & pts$t == nca$tlast[k], ]; if (nrow(p)) p$c[1] else NA_real_ }, 0)
nca$auc_0_inf <- nca$auc_0_t + clast / nca$lambda_z
nca$pct_extrapolated <- 100 * (nca$auc_0_inf - nca$auc_0_t) / nca$auc_0_inf
fit <- tryCatch(stats::nls(c ~ stats::SSfol(dose, t, lKe, lKa, lCl), data = pts), error = function(e) NULL)
if (is.null(fit)) stop("D2F-E3002: ", "The one-compartment model with first-order absorption could not be fitted to these data; nothing was saved.")
cf <- stats::coef(fit); ke <- exp(cf[["lKe"]]); ka <- exp(cf[["lKa"]]); CL <- exp(cf[["lCl"]]); V <- CL / ke
dose_med <- stats::median(nca$dose); tg <- seq(0, max(pts$t), length.out = 400)
curve <- data.frame(t = tg, c = dose_med * ka * ke / (CL * (ka - ke)) * (exp(-ke * tg) - exp(-ka * tg)))
auc_curve <- dose_med * ka * ke / (CL * (ka - ke)) * ((1 - exp(-ke * max(tg))) / ke - (1 - exp(-ka * max(tg))) / ka)

## ---- units of the volume and clearance: litres when the dose and concentration units allow it --------
mass_g <- function(u) { u <- sub("^\u00b5|^\u03bc", "u", trimws(u)); c(g = 1, mg = 1e-3, ug = 1e-6, mcg = 1e-6, ng = 1e-9, pg = 1e-12)[u] }
vol_l <- function(u) c(L = 1, l = 1, dL = 0.1, dl = 0.1, mL = 1e-3, ml = 1e-3, uL = 1e-6)[trimws(u)]
per_kg <- grepl("/ *kg$", DOSE_UNIT); dm <- mass_g(sub("/ *kg$", "", DOSE_UNIT)); cu <- strsplit(CONC_UNIT, "/", fixed = TRUE)[[1]]
v_fac <- if (!is.na(dm) && length(cu) == 2 && !is.na(mass_g(cu[1])) && !is.na(vol_l(cu[2]))) unname(dm / (mass_g(cu[1]) / vol_l(cu[2]))) else NA
V_out <- if (is.na(v_fac)) V else V * v_fac; CL_out <- if (is.na(v_fac)) CL else CL * v_fac
v_unit <- if (is.na(v_fac)) paste0(DOSE_UNIT, " per ", CONC_UNIT) else if (per_kg) "L/kg" else "L"
cl_unit <- if (is.na(v_fac)) paste0(DOSE_UNIT, " per ", CONC_UNIT, " per ", TIME_UNIT) else paste0("L/", TIME_UNIT, if (per_kg) "/kg" else "")

## ---- 5c. Draw -------------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; H <- if (doc) 150 else 70
pt <- NATURE$small_pt; num <- function(v, d = 3) as.character(signif(v, d))
lab <- c("Dose (by mouth)", "Gut", paste0("Central, V/F = ", num(V_out), " ", v_unit), "Eliminated")
bw <- text_width_mm(lab, pt) * 1.25 + 6; WA <- if (doc) 100 else 52
by <- c(42, 28, 14, 2) + 2; bx <- rep(WA / 2, 4); bh <- 7
boxes <- round_boxes(bx[2:3], by[2:3], bw[2:3], bh)
p_a <- nature_canvas(WA, 52) +
  annotate("polygon", x = boxes$x, y = boxes$y, group = boxes$id, fill = c(rep(tint(nature_pal[["orange"]], 0.7), sum(boxes$id == 1)),
           rep(tint(nature_pal[["blue"]], 0.7), sum(boxes$id == 2))), colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
  mm_text(bx, by, lab, pt = pt)
for (k in 1:3) {
  y0 <- by[k] - (if (k == 1) 1.6 else bh / 2) - 0.6; y1 <- by[k + 1] + (if (k + 1 == 4) 1.6 else bh / 2) + 0.6
  hd <- arrow_head(WA / 2, y1, -90, len = 1.3, width = 1.1)
  p_a <- p_a + annotate("segment", x = WA / 2, xend = WA / 2, y = y0, yend = y1 + 1.2, colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
    annotate("polygon", x = hd$x, y = hd$y, fill = nature_pal[["ink"]], colour = NA) +
    mm_text(WA / 2 + 2, (y0 + y1) / 2, c("", paste0("ka = ", num(ka), " per ", TIME_UNIT), paste0("ke = ", num(ke), " per ", TIME_UNIT))[k], pt = pt, hjust = 0)
}
ax_t <- nice_axis(c(0, pts$t), include_zero = TRUE); ax_c <- nice_axis(c(0, pts$c, curve$c), include_zero = TRUE)
xl <- paste0("Time after dose (", TIME_UNIT, ")"); yl <- paste0("Concentration (", CONC_UNIT, ")")
p_b <- ggplot() +
  geom_area(data = curve, aes(t, c), fill = tint(nature_pal[["blue"]], 0.75), colour = NA) +
  geom_line(data = pts, aes(t, c, group = id), colour = nature_pal[["grey_light"]], linewidth = pt_line(0.25)) +
  geom_point(data = pts, aes(t, c), colour = nature_pal[["grey_mid"]], size = 0.4, shape = 16) +
  geom_line(data = curve, aes(t, c), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
  scale_x_continuous(breaks = ax_t$breaks, limits = ax_t$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_c$breaks, limits = ax_c$limits, expand = c(0, 0)) +
  labs(x = xl, y = yl) + theme_nature() + theme(plot.margin = margin(1, 3, 1, 2, "mm"))
pl <- pts[pts$c > 0, ]; cl <- curve[curve$c > 0 & curve$t > 0, ]
cand <- sort(as.vector(outer(c(1, 2, 5), 10^(floor(log10(min(pl$c))):ceiling(log10(max(pl$c, cl$c)))))))
y_top <- min(cand[cand >= max(pl$c, cl$c) * (1 - 1e-9)]); y_bot <- max(cand[cand <= min(pl$c) * (1 + 1e-9)])
yb <- cand[cand >= y_bot & cand <= y_top]; dec <- yb[abs(log10(yb) - round(log10(yb))) < 1e-9]
if (length(dec) >= 2) yb <- sort(unique(c(y_bot, dec, y_top)))
p_c <- ggplot() +
  geom_line(data = pl, aes(t, c, group = id), colour = nature_pal[["grey_light"]], linewidth = pt_line(0.25)) +
  geom_point(data = pl, aes(t, c), colour = nature_pal[["grey_mid"]], size = 0.4, shape = 16) +
  geom_line(data = cl[cl$c >= min(yb), ], aes(t, c), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
  scale_x_continuous(breaks = ax_t$breaks, limits = ax_t$limits, expand = c(0, 0)) +
  scale_y_log10(breaks = yb, labels = format(yb, scientific = FALSE, drop0trailing = TRUE, trim = TRUE), limits = range(yb), expand = c(0, 0)) +
  labs(x = xl, y = paste0(yl, ", log scale")) + theme_nature() + theme(plot.margin = margin(1, 3, 1, 2, "mm"))
fig <- (if (doc) p_a / (p_b + p_c) + plot_layout(heights = c(1, 1.3)) else p_a + p_b + p_c + plot_layout(widths = c(0.8, 1, 1))) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_pk_", MODE)
nature_check(list(p_a, p_b, p_c), W, H)
save_nature(fig, name, W, H)
write_source(pts, file.path("nature_figures", paste0(name, "_source_data_samples.csv")))
write_source(nca, file.path("nature_figures", paste0(name, "_source_data_nca.csv")))
write_source(data.frame(parameter = c("ka", "ke", "CL/F", "V/F"), estimate = c(ka, ke, CL_out, V_out),
                        unit = c(paste0("per ", TIME_UNIT), paste0("per ", TIME_UNIT), cl_unit, v_unit)),
             file.path("nature_figures", paste0(name, "_source_data_model.csv")))
mi <- function(v) { v <- v[is.finite(v)]; if (length(v) == 1) return(num(v)); paste0(num(stats::median(v)), " (", num(min(v)), "\u2013", num(max(v)), ")") }
ns <- nrow(nca); subj <- function(k) paste(k, if (k == 1) "subject" else "subjects")
early <- sum(nca$tmax <= vapply(nca$id, function(i) min(pts$t[pts$id == i]), 0))
big_ex <- sum(nca$pct_extrapolated > 20, na.rm = TRUE)
at0 <- length(unique(pts$id[pts$t == 0 & pts$c > 0.5 * nca$cmax[match(pts$id, nca$id)]]))   # an oral dose cannot be near its peak at once
legend_txt <- paste0("Fig. | Pharmacokinetics of ", DRUG, " after one oral dose in ", subj(ns), ". ",
  "a, One-compartment model with first-order absorption, fitted to all ", nrow(pts), " samples together (naive pooling; R's SSfol by ",
  "nonlinear least squares): absorption rate ka = ", num(ka), " per ", TIME_UNIT, ", elimination rate ke = ", num(ke), " per ", TIME_UNIT,
  ", apparent clearance CL/F = ", num(CL_out), " ", cl_unit, " and apparent volume V/F = CL/ke = ", num(V_out), " ", v_unit,
  " (F, the share of the dose absorbed, is not known from oral data). ",
  "b, Concentration against time for each subject (grey) and the fitted curve for the median dose, ", num(dose_med), " ", DOSE_UNIT,
  " (blue)", if (length(unique(nca$dose)) > 1) "; the doses differ between subjects and the grey curves are not dose-normalised" else "",
  "; the shaded area is its AUC from 0 to ", num(max(tg)), " ", TIME_UNIT, ", ", num(auc_curve), " ", CONC_UNIT, "\u00b7", TIME_UNIT, ". ",
  "c, The same on a log scale, where elimination at a constant rate is a straight line. ",
  "Non-compartmental summaries per subject, median (range): Cmax ", mi(nca$cmax), " ", CONC_UNIT, "; Tmax ", mi(nca$tmax), " ", TIME_UNIT,
  "; AUC from 0 to the last measurable concentration (linear trapezoidal rule) ", mi(nca$auc_0_t), " ", CONC_UNIT, "\u00b7", TIME_UNIT,
  "; terminal half-life (log-linear fit to the last three samples) ", mi(nca$half_life), " ", TIME_UNIT,
  "; AUC to infinity ", mi(nca$auc_0_inf), " ", CONC_UNIT, "\u00b7", TIME_UNIT, ", of which ", mi(nca$pct_extrapolated), "% extrapolated",
  if (any(is.na(nca$lambda_z))) paste0("; no terminal rate for ", subj(sum(is.na(nca$lambda_z))), " (fewer than three falling samples)") else "", ". ",
  if (big_ex) paste0("For ", subj(big_ex), " more than 20% of the AUC to infinity is extrapolated, so that value is unreliable there. ") else "",
  if (at0) paste0("In ", subj(at0), " the concentration is already above half its peak at time 0, which does not fit one oral dose given at time 0. ") else "",
  if (early > ns / 2) paste0("Cmax is at the first sample in ", subj(early), ": the absorption phase is not captured, so ka is poorly determined (or the dose was not oral). ") else "",
  if (n_in > nrow(pts)) paste0(n_in - nrow(pts), " of ", n_in, if (n_in - nrow(pts) == 1) " rows was" else " rows were", " excluded for a missing value. ") else "No values were missing. ",
  if (demo) "Data: R dataset Theoph (Boeckmann, Sheiner and Beal, NONMEM Users Guide, 1994)." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
