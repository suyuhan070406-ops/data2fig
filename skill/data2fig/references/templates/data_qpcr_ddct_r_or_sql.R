## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (Lee et al. 2020 qPCR data from the rtpcr package)
## Your CSV: one row per well (column names set below; the demo uses its own):
##   condition   text, e.g. protocol or treatment; 1 to 3 conditions. The first condition in
##               the file at the first sampling point is the calibrator (fold change 1).
##   point       sampling point, text such as D7 or t1 (ordered by the number in the label)
##   replicate   biological replicate number; at least 2 per condition and point. Rows with
##               the same condition, point and replicate are technical replicates (averaged).
##   Ct_<TARGET_GENE>, Ct_<REF>  Ct values (cycles) of the target and the reference gene
##   <TARGET_GENE>, <REF>        optional per-well amplification factors (2 = 100 % efficiency)
## Rows missing a value in a required column are excluded and counted per column.
CONDITION_COL <- "factor1"   # column: condition
POINT_COL     <- "DS"        # column: sampling point
REP_COL       <- "biolRep"   # column: biological replicate number
TARGET_GENE        <- "APOE"      # target gene: Ct column "Ct_APOE", optional efficiency column "APOE"
REF           <- "GAPDH"     # reference gene: Ct column "Ct_GAPDH", optional efficiency column "GAPDH"
REPEATED      <- FALSE       # TRUE: replicate k of a condition is the same culture or individual sampled at every point (linear mixed model); FALSE: a new one at each point (two-way ANOVA; the demo data are documented as independent)
## Wording (NULL = the demo's wording for the demo data; generic wording for your CSV)
POINT_LABEL     <- NULL      # x-axis title, e.g. "Hours after treatment"; NULL = "Sampling point"
CONDITION_LABEL <- NULL      # key title, e.g. "Treatment"; NULL = "Condition"

## =========================================================================
##  5. The figure: qPCR relative expression (2^-ddCt) of a target gene,
##     normalised to a reference gene, by condition and sampling point
##     (demo: APOE normalised to GAPDH in human iPSCs differentiated under
##     three neural induction protocols, sampled on four days)
##     Message: how expression changes across sampling points under each
##     condition (demo: APOE falls from day 7 to day 18 under every
##     protocol); every biological replicate is shown.            (89 x 75 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"), is.logical(REPEATED), length(REPEATED) == 1, !is.na(REPEATED))
demo <- is.null(DATA_FILE)
for (p in c("ggtext", if (demo) "rtpcr", if (REPEATED) "nlme"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
if (demo) {
  CONDITION_COL <- "factor1"; POINT_COL <- "DS"; REP_COL <- "biolRep"; TARGET_GENE <- "APOE"; REF <- "GAPDH"
  e <- new.env()
  utils::data("data_Lee_etal2020qPCR", package = "rtpcr", envir = e)
  input <- as.data.frame(e$data_Lee_etal2020qPCR)
  message("Using the built-in demo data: rtpcr::data_Lee_etal2020qPCR")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (TARGET_GENE == REF) stop("D2F-E1001: ", "TARGET_GENE and REF must be two different genes.")
need_cols <- c(CONDITION_COL, POINT_COL, REP_COL, paste0("Ct_", TARGET_GENE), paste0("Ct_", REF))
col_check <- function(have) {
  gone <- setdiff(need_cols, have)
  if (length(gone)) stop("D2F-E2001: ", "Missing column(s): ", paste(gone, collapse = ", "), ". Set CONDITION_COL, POINT_COL, ",
                         "REP_COL, TARGET_GENE and REF in the settings to match your CSV (Ct columns are Ct_<gene>).")
}
cond_word <- if (demo) "protocol" else "condition"
x_title <- if (demo) "Day of neural induction" else if (is.null(POINT_LABEL)) "Sampling point" else POINT_LABEL
key_title <- if (demo) "Induction protocol" else if (is.null(CONDITION_LABEL)) "Condition" else CONDITION_LABEL

## ---- 5a. Read, clean, average technical replicates, dCt (differs by MODE) --
## One row per biological replicate: the mean Ct of its technical replicates for the
## target and the reference gene, computed as sum / count in both modes so that R and
## DuckDB agree to the last bit; dCt = Ct(target) - Ct(reference). Per-well amplification
## factors (if the file has them) are averaged the same way.
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  have <- DBI::dbListFields(con, "raw_data"); col_check(have)
  qi <- function(v) paste0('"', gsub('"', '""', v), '"')
  opt_sql <- function(v) if (v %in% have) sprintf("TRY_CAST(%s AS DOUBLE)", qi(v)) else "CAST(NULL AS DOUBLE)"
  DBI::dbExecute(con, paste0("
    CREATE VIEW wells AS
    SELECT row_number() OVER () AS row_id,
           CAST(", qi(CONDITION_COL), " AS VARCHAR) AS line, CAST(", qi(POINT_COL), " AS VARCHAR) AS point,
           TRY_CAST(", qi(REP_COL), " AS INTEGER) AS rep,
           TRY_CAST(", qi(need_cols[4]), " AS DOUBLE) AS ct_t, TRY_CAST(", qi(need_cols[5]), " AS DOUBLE) AS ct_r,
           ", opt_sql(TARGET_GENE), " AS e_t, ", opt_sql(REF), " AS e_r
    FROM raw_data"))
  DBI::dbExecute(con, "
    CREATE VIEW clean AS SELECT * FROM wells
    WHERE line IS NOT NULL AND point IS NOT NULL AND rep IS NOT NULL
      AND ct_t IS NOT NULL AND ct_r IS NOT NULL")
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM wells")$n
  miss <- setNames(unlist(DBI::dbGetQuery(con, "
    SELECT CAST(SUM(CASE WHEN line IS NULL THEN 1 ELSE 0 END) AS INTEGER) AS m1,
           CAST(SUM(CASE WHEN point IS NULL THEN 1 ELSE 0 END) AS INTEGER) AS m2,
           CAST(SUM(CASE WHEN rep IS NULL THEN 1 ELSE 0 END) AS INTEGER) AS m3,
           CAST(SUM(CASE WHEN ct_t IS NULL THEN 1 ELSE 0 END) AS INTEGER) AS m4,
           CAST(SUM(CASE WHEN ct_r IS NULL THEN 1 ELSE 0 END) AS INTEGER) AS m5
    FROM wells")), need_cols)
  n_eff <- unlist(DBI::dbGetQuery(con, "
    SELECT CAST(COUNT(e_t) AS INTEGER) AS t, CAST(COUNT(e_r) AS INTEGER) AS r FROM clean"))
  line_order <- DBI::dbGetQuery(con, "SELECT line FROM clean GROUP BY line ORDER BY MIN(row_id)")$line
  bio <- DBI::dbGetQuery(con, "
    SELECT line, point, rep, CAST(COUNT(*) AS INTEGER) AS n_tech,
           SUM(ct_t) / COUNT(*) AS ct_target, SUM(ct_r) / COUNT(*) AS ct_ref,
           SUM(ct_t) / COUNT(*) - SUM(ct_r) / COUNT(*) AS dct,
           SUM(e_t) / COUNT(e_t) AS e_target, SUM(e_r) / COUNT(e_r) AS e_ref
    FROM clean GROUP BY line, point, rep")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  col_check(names(raw))
  n_in <- nrow(raw)
  ## Exact column names ([[ ]], never $, which matches partial names), as in SQL mode
  num <- function(v) if (is.numeric(v)) as.numeric(v) else suppressWarnings(as.numeric(as.character(v)))
  opt <- function(v) if (v %in% names(raw)) num(raw[[v]]) else rep(NA_real_, n_in)
  w <- data.frame(line = as.character(raw[[CONDITION_COL]]), point = as.character(raw[[POINT_COL]]),
                  rep = suppressWarnings(as.integer(num(raw[[REP_COL]]))), ct_t = num(raw[[need_cols[4]]]),
                  ct_r = num(raw[[need_cols[5]]]), e_t = opt(TARGET_GENE), e_r = opt(REF))
  key <- c("line", "point", "rep", "ct_t", "ct_r")
  miss <- setNames(vapply(w[key], function(v) sum(is.na(v)), integer(1)), need_cols)
  w <- w[stats::complete.cases(w[key]), ]
  n_eff <- c(sum(!is.na(w$e_t)), sum(!is.na(w$e_r)))
  line_order <- unique(w$line)
  avg <- function(v) { v <- v[!is.na(v)]; if (length(v)) Reduce(`+`, v) / length(v) else NA_real_ }
  g <- split(seq_len(nrow(w)), list(w$line, w$point, w$rep), drop = TRUE, sep = "\r")
  bio <- do.call(rbind, lapply(g, function(i) {
    ct_target <- avg(w$ct_t[i]); ct_ref <- avg(w$ct_r[i])
    data.frame(line = w$line[i[1]], point = w$point[i[1]], rep = w$rep[i[1]], n_tech = length(i),
               ct_target = ct_target, ct_ref = ct_ref, dct = ct_target - ct_ref,
               e_target = avg(w$e_t[i]), e_ref = avg(w$e_r[i]))
  }))
}
if (is.null(bio) || !nrow(bio)) stop("D2F-E2005: ", "No well has all of ", paste(need_cols, collapse = ", "), ".")
## Order (same rule in both modes): conditions as they first appear in the file,
## sampling points by the number in their label (D7, D12, ...), replicates by number.
bio <- as.data.frame(bio)[, c("line", "point", "rep", "n_tech", "ct_target", "ct_ref", "dct", "e_target", "e_ref")]
bio$rep <- as.integer(bio$rep); bio$n_tech <- as.integer(bio$n_tech)
lab <- unique(bio$point); pnum <- suppressWarnings(as.numeric(sub("^[^0-9]*", "", lab)))
point_order <- if (!anyNA(pnum)) lab[order(pnum)] else sort(lab, method = "radix")
bio <- bio[order(match(bio$line, line_order), match(bio$point, point_order), bio$rep), ]
rownames(bio) <- NULL
n_used <- sum(bio$n_tech)
message(sprintf(paste0("[%s mode] wells read: %d, used: %d, excluded: %d (missing %s; total %d); ",
                       "biological replicates: %d, technical replicates per biological replicate: %s"),
                toupper(MODE), n_in, n_used, n_in - n_used,
                paste(sprintf("%s in %d", names(miss), miss), collapse = ", "), n_in - n_used, nrow(bio),
                paste(unique(range(bio$n_tech)), collapse = "-")))

## ---- 5b. Efficiency, ddCt, fold change, summaries, tests (same in both modes)
## Efficiency: each gene's amplification factor E is the mean of its biological-replicate
## means of the per-well values, one E per gene because per-well estimates are noisy.
## Wells without a value are left out of that mean and reported (never dropped silently);
## with no efficiency values for either gene E = 2 (100 %); values for one gene only stop.
## Efficiency-weighted dCt (Pfaffl; Ganger et al. 2017): log2(E_t) Ct_t - log2(E_r) Ct_r,
## which equals Ct_t - Ct_r when E = 2, so the method reduces to Livak 2^-ddCt.
mean_r <- function(v) Reduce(`+`, v) / length(v)
n_eff <- setNames(as.integer(n_eff), c(TARGET_GENE, REF)); eff_gap <- n_used - n_eff
if (xor(n_eff[1] > 0, n_eff[2] > 0))
  stop("D2F-E2001: ", "Efficiency values found for ", names(n_eff)[n_eff > 0], " but not for ", names(n_eff)[n_eff == 0],
       ": supply per-well efficiencies for both genes (columns ", TARGET_GENE, " and ", REF, ") or for neither.")
has_eff <- all(n_eff > 0)
if (!has_eff) message("No efficiency values (columns ", TARGET_GENE, ", ", REF, "): E = 2 for both genes (Livak method).")
if (has_eff && any(eff_gap > 0))
  message("Efficiency values missing in ", paste(sprintf("%d of %d %s wells", eff_gap, n_used, names(n_eff)),
          collapse = " and "), "; each E is the mean over the wells that have a value.")
E_t <- if (has_eff) mean_r(bio$e_target[!is.na(bio$e_target)]) else 2
E_r <- if (has_eff) mean_r(bio$e_ref[!is.na(bio$e_ref)]) else 2
bio$dct_w <- log2(E_t) * bio$ct_target - log2(E_r) * bio$ct_ref
## Calibrator (control group): the first condition at the first sampling point.
cal_rows <- bio$line == line_order[1] & bio$point == point_order[1]
cal <- mean_r(bio$dct_w[cal_rows])
bio$ddct <- bio$dct_w - cal
bio$log2_fc <- -bio$ddct
bio$fold_change <- 2^bio$log2_fc
## Mean and 95 % t confidence interval on the dCt scale, back-transformed to fold change.
grp <- do.call(rbind, lapply(line_order, function(l) do.call(rbind, lapply(point_order, function(pt) {
  v <- bio$dct_w[bio$line == l & bio$point == pt]; n <- length(v)
  m <- if (n) mean(v) else NA_real_; s <- if (n > 1) stats::sd(v) else NA_real_
  h <- if (n > 1) stats::qt(0.975, n - 1) * s / sqrt(n) else NA_real_
  data.frame(line = l, point = pt, n = n, mean_dct = m, sd_dct = s, ci_lo_dct = m - h, ci_hi_dct = m + h,
             fc_mean = 2^-(m - cal), fc_ci_lo = 2^-(m + h - cal), fc_ci_hi = 2^-(m - h - cal))
}))))
rownames(grp) <- NULL
if (any(grp$n < 2)) stop("D2F-E3001: ", "Every condition and sampling point needs at least two biological replicates (",
                         paste(sprintf("%s at %s: %d", grp$line, grp$point, grp$n)[grp$n < 2], collapse = "; "), ").")
bio$line_f <- factor(bio$line, levels = line_order); bio$point_f <- factor(bio$point, levels = point_order)
grp$line_f <- factor(grp$line, levels = line_order)
balanced <- length(unique(table(bio$line_f, bio$point_f))) == 1
## One culture = one condition x biological replicate. With REPEATED, culture k is sampled
## at every point (split-plot / repeated measures), so its values are not independent.
bio$unit <- factor(paste(bio$line, bio$rep, sep = "\r"))
if (REPEATED && all(table(bio$unit) == 1))
  stop("D2F-E1001: ", "REPEATED = TRUE, but no biological replicate was sampled at more than one point: set REPEATED <- FALSE.")
terms <- c(point = "point_f", line = "line_f", interaction = "point_f:line_f")
model_name <- if (REPEATED) "linear mixed model" else "two-way ANOVA"
anova_tab <- function(y, label) {
  d <- bio; d$y <- y
  if (REPEATED) {
    ## Fixed effects point, condition and their interaction; random intercept per culture.
    ## REML; marginal (type III, sum-to-zero contrasts) F tests with nlme's containment df,
    ## which for a balanced design equal aov(y ~ point_f * line_f + Error(unit)).
    fit <- nlme::lme(y ~ point_f * line_f, random = ~ 1 | unit, data = d, method = "REML",
                     contrasts = list(point_f = "contr.sum", line_f = "contr.sum"))
    av <- as.data.frame(stats::anova(fit, type = "marginal"))
    check_assumptions(resid = stats::residuals(fit, type = "normalized"), what = paste("the mixed model of", label))   # kit section 12
    data.frame(response = label, model = model_name, term = names(terms), df1 = av[terms, "numDF"],
               df2 = av[terms, "denDF"], F = av[terms, "F-value"], p = av[terms, "p-value"], row.names = NULL)
  } else {
    av <- stats::anova(stats::lm(y ~ point_f * line_f, data = d))    # two-way ANOVA with interaction
    check_assumptions(stats::lm(y ~ point_f * line_f, data = d), groups = interaction(d$point_f, d$line_f), values = d$y,
                      what = paste("the two-way ANOVA of", label))   # kit section 12
    data.frame(response = label, model = model_name, term = names(terms), df1 = av[terms, "Df"],
               df2 = av["Residuals", "Df"], F = av[terms, "F value"], p = av[terms, "Pr(>F)"], row.names = NULL)
  }
}
K <- length(line_order); J <- length(point_order)
if (K > 3) stop("D2F-E4003: ", "More than three conditions: this layout keeps three groups per sampling point legible.")
if (J < 2) stop("D2F-E3001: ", "At least two sampling points are needed.")
if (K > 1) {
  test <- anova_tab(bio$dct_w, if (has_eff) "efficiency-weighted dCt" else "dCt")
  ## Sensitivity check when efficiencies were used: the same ANOVA assuming E = 2 (Livak).
  if (has_eff) test <- rbind(test, anova_tab(bio$dct, "dCt assuming E = 2"))
} else stop("D2F-E3001: ", "Only one condition: this figure compares 2 or 3 conditions across sampling points.")

## ---- 5c. Draw ---------------------------------------------------------------
W <- 89; H <- 75
ink <- nature_pal[["ink"]]
dk <- function(col, f = 0.7) grDevices::rgb(t(grDevices::col2rgb(col) * f), maxColorValue = 255)
cols <- setNames(unname(nature_pal[c("blue", "orange", "green")])[seq_len(K)], line_order)
cols_dk <- setNames(vapply(cols, dk, ""), line_order)    # outlines, means and CIs: darker shade of the fill
gw <- 0.84 / K                                          # width of one condition's slot on the x axis
xc <- function(l, pt) match(pt, point_order) + (match(l, line_order) - (K + 1) / 2) * gw
grp$xc <- xc(grp$line, grp$point); bio$xc <- xc(bio$line, bio$point)
## y axis (log2 fold change, labelled as powers of 2): both ends at labelled ticks. Spans of
## 3 or more doublings: integer powers, every s-th labelled (at most 8 labels, the rest are
## minor ticks), preferring a grid that labels 2^0 = 1 when it stays within 10 % of the data
## range at each end, otherwise the tightest grid. Short spans: decimal fold changes.
minus <- intToUtf8(0x2212); Dl <- intToUtf8(0x394)
lo_d <- min(c(bio$log2_fc, log2(grp$fc_ci_lo))); hi_d <- max(c(bio$log2_fc, log2(grp$fc_ci_hi)))
if (hi_d - lo_d >= 3) {
  for (s in 1:8) {
    cand <- do.call(rbind, lapply(0:(s - 1), function(o) {
      lo <- o + s * floor((lo_d - o) / s); hi <- o + s * ceiling((hi_d - o) / s)
      data.frame(lo = lo, hi = hi, nb = (hi - lo) / s + 1, zero = (0 - o) %% s == 0 && lo <= 0 && hi >= 0,
                 over = max(lo_d - lo, hi - hi_d) / (hi_d - lo_d))
    }))
    cand <- cand[cand$nb <= 8, ]
    if (nrow(cand)) break
  }
  pick <- cand[cand$zero & cand$over <= 0.1, ]
  pick <- if (nrow(pick)) pick[which.min(pick$hi - pick$lo), ] else cand[which.min(cand$hi - cand$lo), ]
  y_major <- seq(pick$lo, pick$hi, by = s); y_minor <- setdiff(pick$lo:pick$hi, y_major)
  y_lim <- c(pick$lo, pick$hi)
  y_lab <- paste0("2", md_sup(sub("-", minus, format(y_major, trim = TRUE))))
} else {
  ay <- nice_axis(c(lo_d, hi_d)); y_major <- ay$breaks; y_minor <- numeric(); y_lim <- ay$limits
  y_lab <- formatC(2^y_major, digits = 2, format = "fg")
}
pad <- 0.02 * diff(y_lim)                      # a mark exactly at a limit would be cut in half
if (lo_d <= y_lim[1]) y_lim[1] <- y_lim[1] - pad
if (hi_d >= y_lim[2]) y_lim[2] <- y_lim[2] + pad
## Sampling points are categories, evenly spaced whatever the time between them. Demo:
## Lee et al. 2020 collected RNA on days 7, 12, 15 or 16, and 18 or 19 (labelled D7-D18).
demo_day <- c(D7 = "7", D12 = "12", D15 = "15/16", D18 = "18/19")
x_lab <- if (demo && all(point_order %in% names(demo_day))) unname(demo_day[point_order]) else point_order
build <- function(bio, grp, tick) {
  ggplot() +
    geom_segment(data = grp, aes(x = xb, xend = xb, y = log2(fc_ci_lo), yend = log2(fc_ci_hi), colour = line_f),
                 linewidth = pt_line(0.5), show.legend = FALSE) +
    geom_segment(data = grp, aes(x = xb - tick, xend = xb + tick, y = log2(fc_mean), yend = log2(fc_mean),
                                 colour = line_f), linewidth = pt_line(0.5), show.legend = FALSE) +
    geom_point(data = bio, aes(xp, log2_fc, fill = line_f, colour = line_f), shape = 21, size = 1.3,
               stroke = pt_stroke(0.25)) +
    scale_fill_manual(values = cols, name = key_title) +
    scale_colour_manual(values = cols_dk, name = key_title) +
    scale_x_discrete(limits = point_order, labels = x_lab) +           # categorical axis
    scale_y_continuous(breaks = y_major, minor_breaks = if (length(y_minor)) y_minor else NULL, labels = y_lab,
                       limits = y_lim, expand = c(0, 0), guide = guide_axis(minor.ticks = length(y_minor) > 0)) +
    coord_cartesian(xlim = c(0.5, J + 0.5), expand = FALSE) +
    labs(x = x_title, y = paste0("Relative *", TARGET_GENE, "* expression (fold change)")) +
    guides(fill = guide_legend(nrow = 1, override.aes = list(size = 1.6))) +
    theme_nature() +
    theme(axis.title.y = ggtext::element_markdown(), axis.text.y = ggtext::element_markdown(),
          axis.minor.ticks.length = unit(0.6, "mm"),
          legend.position = "top", legend.justification = "left",
          legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(1, "mm"),
          legend.key.spacing.x = unit(2, "mm"),
          legend.text = element_text(margin = margin(l = 0.6, unit = "mm")),
          plot.margin = margin(1, 2, 1, 1, "mm"))
}
## Layout in drawn millimetres, along the categorical axis only (heights are never moved).
## Within a slot: the replicates' column, then (to its right) the mean dash and the CI of
## the same group. Replicates that would overlap are offset sideways by the smallest
## distance that keeps them apart (a beeswarm, ties to the left, away from the CI).
bio$xp <- bio$xc; grp$xb <- grp$xc
ps <- panel_size_mm(build(bio, grp, 0.05), W, H)
mm_x <- ps$width_mm[1] / J; mm_y <- ps$height_mm[1] / diff(y_lim)
r_mm <- 0.7; d_mm <- 2 * r_mm + 0.1; tick_mm <- 0.75; gap_mm <- 0.35
swarm <- function(y) {                                   # y in mm; returns offsets in mm
  x <- numeric(length(y)); done <- integer()
  for (i in order(y)) {
    near <- done[abs(y[done] - y[i]) < d_mm]
    cand <- c(0, unlist(lapply(near, function(j) x[j] + c(-1, 1) * sqrt(d_mm^2 - (y[i] - y[j])^2))))
    ok <- vapply(cand, function(cx) all((cx - x[near])^2 + (y[i] - y[near])^2 >= d_mm^2 - 1e-9), TRUE)
    cand <- cand[ok]; x[i] <- cand[order(abs(cand), cand)][1]; done <- c(done, i)
  }
  x
}
off <- numeric(nrow(bio))
for (gi in split(seq_len(nrow(bio)), list(bio$line, bio$point), drop = TRUE))
  off[gi] <- swarm(bio$log2_fc[gi] * mm_y)
n_side <- sum(abs(off) > 1e-9)
left <- max(-off) + r_mm; right <- max(off) + r_mm     # widest reach of a replicate column, each side
block <- left + right + gap_mm + 2 * tick_mm
col_mm <- -block / 2 + left                             # column centre relative to the slot centre
bar_mm <- col_mm + right + gap_mm + tick_mm
if (block > gw * mm_x) message("Replicate columns are wide (", sprintf("%.1f", block), " mm in a ",
                                sprintf("%.1f", gw * mm_x), " mm slot); groups may touch.")
bio$xp <- bio$xc + (col_mm + off) / mm_x
grp$xb <- grp$xc + bar_mm / mm_x
fig <- build(bio, grp, tick_mm / mm_x)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_qpcr_ddct_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
src <- bio[, c("line", "point", "rep", "n_tech", "ct_target", "ct_ref", "dct", "e_target", "e_ref", "dct_w",
               "ddct", "log2_fc", "fold_change", "xp")]
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(grp[, c("line", "point", "n", "mean_dct", "sd_dct", "ci_lo_dct", "ci_hi_dct", "fc_mean", "fc_ci_lo",
                     "fc_ci_hi", "xb")], file.path("nature_figures", paste0(name, "_source_data_groups.csv")))
write_source(test, file.path("nature_figures", paste0(name, "_source_data_anova.csv")))
en <- intToUtf8(0x2013); dot <- intToUtf8(0xb7)
last <- grp[grp$point == point_order[J], ]; first <- grp[grp$point == point_order[1], ]
falls <- test$p[1] < 0.05 && all(last$mean_dct > first$mean_dct[match(last$line, first$line)])
rises <- test$p[1] < 0.05 && all(last$mean_dct < first$mean_dct[match(last$line, first$line)])
nr <- range(grp$n); nt <- range(bio$n_tech); n_out <- n_in - n_used
rng <- function(r) if (r[1] == r[2]) r[1] else paste0(r[1], en, r[2])
and_list <- function(x) if (length(x) == 1) x else
  paste0(paste(x[-length(x)], collapse = ", "), if (any(grepl(" or ", x))) ", and " else " and ", x[length(x)])
day_txt <- sub("/", " or ", x_lab, fixed = TRUE)
pt_word <- function(i) if (demo) paste("day", day_txt[i]) else point_order[i]
t_pt <- if (demo) "day" else "point"
f3 <- function(x) sub("\\.$", "", formatC(x, digits = 2, format = "fg", flag = "#"))
an <- function(r) sprintf("%s F(%d, %d) = %.2f, P = %s", c(t_pt, cond_word, "interaction"),
                          as.integer(round(test$df1[r])), as.integer(round(test$df2[r])), test$F[r], fmt_p(test$p[r]))
legend_txt <- paste0("Fig. | ",
  if (falls || rises) paste0(TARGET_GENE, " expression ", if (falls) "falls" else "rises", " from ", pt_word(1), " to ",
                             pt_word(J), " under every ", cond_word, ". ")
  else paste0(TARGET_GENE, " expression across sampling points. "),
  if (demo) paste0("APOE in one human induced pluripotent stem cell line under three neural induction protocols ",
                   "(DSi, dual SMAD inhibition; DSWi, DSi plus Wnt inhibition; DSWHi, DSWi plus sonic hedgehog ",
                   "inhibition), sampled on days ", and_list(day_txt), " of induction")
  else paste0("Relative ", TARGET_GENE, " expression under ", and_list(line_order), " at ", and_list(point_order)),
  " (categorical axis). Points, biological replicates (n = ", rng(nr), " per group, ",
  if (all(nt == 1)) "one well each" else paste0("each the mean of ", rng(nt), " technical replicates"),
  if (n_side > 0) "; overlapping points offset sideways" else "",
  if (REPEATED) paste0("; each replicate culture was sampled at every ", t_pt, "). ") else "). ",
  "Fold change = 2^", minus, Dl, Dl, "Ct, normalised to ", REF, " and relative to the mean ", Dl, "Ct of ",
  line_order[1], " on ", pt_word(1), " (n = ", sum(cal_rows), "); ",
  if (has_eff) paste0(Dl, "Ct = log2(E_", TARGET_GENE, ")", dot, "Ct(", TARGET_GENE, ") ", minus, " log2(E_", REF, ")", dot,
                      "Ct(", REF, "), ", sprintf("E_%s = %.4f, E_%s = %.4f", TARGET_GENE, E_t, REF, E_r),
                      " (per-gene means of per-well efficiencies",
                      if (any(eff_gap > 0)) paste0("; ", and_list(sprintf("%d %s", eff_gap, names(n_eff))[eff_gap > 0]),
                                                   " wells without a value left out") else "", ")")
  else paste0(Dl, "Ct = Ct(", TARGET_GENE, ") ", minus, " Ct(", REF, "), assuming 100% amplification efficiency (E = 2) ",
              "for both genes (Livak method)"),
  ". Beside each group's points, in a darker shade of its colour: dash, mean; vertical line, 95% confidence ",
  "interval (CI; t distribution), on the ", Dl, "Ct scale, back-transformed. Fold change (95% CI) on ",
  pt_word(J), ": ", paste(sprintf("%s %s (%s%s%s)", last$line, f3(last$fc_mean), f3(last$fc_ci_lo), en,
                                  f3(last$fc_ci_hi)), collapse = "; "), ". ",
  if (REPEATED) paste0("Linear mixed model on ", Dl, "Ct (fixed ", t_pt, ", ", cond_word,
                       " and interaction; random replicate intercept; REML, marginal F tests, R nlme)")
  else paste0("Two-way ANOVA on ", Dl, "Ct with interaction, replicates independent",
              if (demo) " (a non-repeated-measures design, as documented with the data set)" else "",
              if (balanced) "" else "; sequential sums of squares"),
  ": ", paste(an(1:3), collapse = "; "), ".",
  if (has_eff && !(E_t == 2 && E_r == 2)) paste0(" With E = 2: P = ", and_list(sprintf("%s (%s)", fmt_p(test$p[4:6]),
                      c(t_pt, cond_word, "interaction"))), ".") else "",
  if (n_out > 0) sprintf(" %d of %d wells %s excluded for missing values.", n_out, n_in,
                         if (n_out == 1) "was" else "were") else "",
  if (demo) " Data: Lee et al., F1000Research 9, 353 (2020), from R package rtpcr (data_Lee_etal2020qPCR)."
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend (", length(strsplit(legend_txt, "\\s+")[[1]]), " words): ", legend_txt)
if (interactive()) print(fig)
