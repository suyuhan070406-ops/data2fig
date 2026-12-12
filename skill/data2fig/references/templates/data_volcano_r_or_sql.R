## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (prostate microarrays singh2002, package sda)
## Your CSV: long format, one row per feature (gene, protein, ...) and sample, with the four
## columns below. Each sample belongs to one class; two classes are compared feature by
## feature (Welch t-test). Values must be numbers on the scale you want to compare (for
## expression, usually log2). Rows missing any of the four columns are excluded and counted
## per field; the script stops if a column is missing, VALUE_COL holds text, or a class
## below has fewer than 2 samples.
FEATURE_COL <- "gene"     # column: feature id (text or numbers)
SAMPLE_COL  <- "sample"   # column: sample id
CLASS_COL   <- "class"    # column: the class of the sample (text)
VALUE_COL   <- "value"    # column: the measured value (numbers)
GROUP_TEST  <- NULL       # class compared ... (NULL: demo "cancer"; your CSV with exactly two
GROUP_REF   <- NULL       # ... against this one   classes: the second against the first, alphabetically)
FDR         <- 0.05       # Benjamini-Hochberg adjusted P threshold
EFFECT      <- 0          # optional minimum |difference in means| (units of the values); 0 = none
N_LABEL     <- 3          # features labelled per direction (smallest P first)
## Wording (NULL = the demo's wording: gene, expression; for your CSV, the column names)
FEATURE_NOUN  <- NULL     # one feature, e.g. "protein" (legend, key)
FEATURES_NOUN <- NULL     # plural, e.g. "proteins" (NULL = FEATURE_NOUN + "s")
VALUE_NAME    <- NULL     # what the values measure, e.g. "abundance" (x-axis title, legend)
VALUE_UNIT    <- NULL     # unit of a difference, e.g. "log2 units"; NULL = "sample s.d." when every
                          # sample is standardised (mean 0, s.d. 1), otherwise none (please set it)
## =========================================================================
##  5. The figure: volcano plot of a two-class comparison, feature by
##     feature. Per-feature Welch t-test, Benjamini-Hochberg adjusted P;
##     features below the FDR threshold coloured by direction.
##     Message (demo data): 21 of 6,033 genes differ between prostate cancer
##     and healthy tissue at 5% FDR (13 higher, 8 lower in cancer); the
##     legend title states the computed counts.                (89 x 72 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("ggtext", if (is.null(DATA_FILE)) "sda"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
W <- 89; H <- 72
demo <- is.null(DATA_FILE)
if (demo) {
  e <- new.env(); utils::data("singh2002", package = "sda", envir = e)
  x <- e$singh2002$x; cls <- as.character(e$singh2002$y)
  # long table: one row per gene and sample (genes are unnamed: column index 1..6033)
  input <- data.frame(gene = rep(seq_len(ncol(x)), each = nrow(x)), sample = rep(seq_len(nrow(x)), ncol(x)),
                      class = rep(cls, ncol(x)), value = as.vector(x))
  rm(e, x, cls)
  FEATURE_COL <- "gene"; SAMPLE_COL <- "sample"; CLASS_COL <- "class"; VALUE_COL <- "value"
  if (is.null(GROUP_TEST)) GROUP_TEST <- "cancer"
  if (is.null(GROUP_REF)) GROUP_REF <- "healthy"
  message("Using the built-in demo data: sda::singh2002 (", nrow(input), " gene-sample values)")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(FEATURE_NOUN))  FEATURE_NOUN  <- if (demo) "gene" else tolower(FEATURE_COL)
if (is.null(FEATURES_NOUN)) FEATURES_NOUN <- paste0(FEATURE_NOUN, "s")
if (is.null(VALUE_NAME))    VALUE_NAME    <- if (demo) "expression" else tolower(VALUE_COL)
FIELDS <- c(FEATURE_COL, SAMPLE_COL, CLASS_COL, VALUE_COL)
check_cols <- function(have) {
  miss <- setdiff(FIELDS, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set FEATURE_COL, SAMPLE_COL, CLASS_COL and VALUE_COL at the top.")
}
need_numeric <- function(ok) if (!ok)
  stop("D2F-E2002: ", "Column '", VALUE_COL, "' (VALUE_COL) must hold numbers; it holds text.")
# The two classes compared: as set at the top, or the only two classes in the data
choose_groups <- function(classes) {
  gt <- GROUP_TEST; gr <- GROUP_REF
  if (length(classes) == 2) {
    if (is.null(gt) && is.null(gr)) { gr <- classes[1]; gt <- classes[2] }
    else if (is.null(gt) && gr %in% classes) gt <- setdiff(classes, gr)
    else if (is.null(gr) && gt %in% classes) gr <- setdiff(classes, gt)
  }
  if (is.null(gt) || is.null(gr) || !all(c(gt, gr) %in% classes) || gt == gr)
    stop("D2F-E2001: ", "Column '", CLASS_COL, "' holds the classes ", paste(classes, collapse = ", "),
         "; set GROUP_TEST and GROUP_REF at the top to two different ones of them.")
  message("Comparing class '", gt, "' (GROUP_TEST) against '", gr, "' (GROUP_REF)")
  c(test = gt, ref = gr)
}

## ---- 5a. Read and summarise per feature (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT %s AS gene, %s AS sample,
    CAST(%s AS VARCHAR) AS class, %s AS value FROM raw_data", qi(FEATURE_COL), qi(SAMPLE_COL), qi(CLASS_COL), qi(VALUE_COL)))
  need_numeric(is.numeric(DBI::dbGetQuery(con, "SELECT value FROM obs LIMIT 0")$value))
  grp <- choose_groups(DBI::dbGetQuery(con, "SELECT DISTINCT class FROM obs WHERE class IS NOT NULL ORDER BY class")$class)
  DBI::dbExecute(con, "CREATE TEMP TABLE pars (test VARCHAR, ref VARCHAR)")
  DBI::dbExecute(con, "INSERT INTO pars VALUES (?, ?)", params = list(grp[["test"]], grp[["ref"]]))
  miss <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(gene) AS gene, COUNT(*) - COUNT(sample) AS sample,
           COUNT(*) - COUNT(class) AS class, COUNT(*) - COUNT(value) AS value,
           COUNT(*) FILTER (WHERE gene IS NULL OR sample IS NULL OR class IS NULL OR value IS NULL) AS any_na
    FROM obs")
  DBI::dbExecute(con, "
    CREATE VIEW clean AS
    SELECT r.gene, r.sample, r.class, CAST(r.value AS DOUBLE) AS value
    FROM obs r, pars
    WHERE r.gene IS NOT NULL AND r.sample IS NOT NULL AND r.value IS NOT NULL
      AND r.class IN (pars.test, pars.ref)")
  n_used <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM clean")$n
  summ <- DBI::dbGetQuery(con, "
    SELECT c.gene,
           COUNT(*) FILTER (WHERE c.class = p.test)            AS n_test,
           COUNT(*) FILTER (WHERE c.class = p.ref)             AS n_ref,
           AVG(c.value) FILTER (WHERE c.class = p.test)        AS mean_test,
           AVG(c.value) FILTER (WHERE c.class = p.ref)         AS mean_ref,
           VAR_SAMP(c.value) FILTER (WHERE c.class = p.test)   AS var_test,
           VAR_SAMP(c.value) FILTER (WHERE c.class = p.ref)    AS var_ref
    FROM clean c, pars p GROUP BY c.gene ORDER BY c.gene")
  arrays <- DBI::dbGetQuery(con, "
    SELECT sample, AVG(value) AS mean, STDDEV_SAMP(value) AS sd, COUNT(DISTINCT class) AS n_class
    FROM clean GROUP BY sample ORDER BY sample")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  need_numeric(is.numeric(raw[[VALUE_COL]]) || all(is.na(raw[[VALUE_COL]])))
  raw <- data.frame(gene = raw[[FEATURE_COL]], sample = raw[[SAMPLE_COL]], class = as.character(raw[[CLASS_COL]]),
                    value = raw[[VALUE_COL]])
  grp <- choose_groups(sort(unique(raw$class[!is.na(raw$class)]), method = "radix"))
  na <- vapply(raw[, c("gene", "sample", "class", "value")], function(v) sum(is.na(v)), 0)
  miss <- data.frame(n_in = nrow(raw), t(na),
                     any_na = sum(!complete.cases(raw[, c("gene", "sample", "class", "value")])))
  k <- complete.cases(raw[, c("gene", "sample", "value")]) & !is.na(raw$class) &
    raw$class %in% grp
  cl <- data.frame(gene = raw$gene[k], sample = raw$sample[k], class = raw$class[k],
                   value = as.numeric(raw$value[k]))
  n_used <- nrow(cl)
  genes <- sort(unique(cl$gene))
  per <- function(cls, f) {                     # per-feature statistic within one class
    s <- cl$class == cls; v <- tapply(cl$value[s], cl$gene[s], f)
    unname(v[match(as.character(genes), names(v))])
  }
  summ <- data.frame(gene = genes,
                     n_test = per(grp[["test"]], length), n_ref = per(grp[["ref"]], length),
                     mean_test = per(grp[["test"]], mean), mean_ref = per(grp[["ref"]], mean),
                     var_test = per(grp[["test"]], var), var_ref = per(grp[["ref"]], var))
  summ$n_test[is.na(summ$n_test)] <- 0; summ$n_ref[is.na(summ$n_ref)] <- 0
  sp <- split(cl, cl$sample)
  arrays <- data.frame(sample = names(sp), mean = vapply(sp, function(d) mean(d$value), 0),
                       sd = vapply(sp, function(d) sd(d$value), 0),
                       n_class = vapply(sp, function(d) length(unique(d$class)), 0))
  rm(raw, cl, sp)
}
GROUP_TEST <- grp[["test"]]; GROUP_REF <- grp[["ref"]]
summ <- summ[order(summ$gene), ]; rownames(summ) <- NULL
for (v in c("n_test", "n_ref")) summ[[v]] <- as.integer(summ[[v]])
# DuckDB and R add numbers in different orders, so means and variances differ in the
# 15th-16th digit; keeping 10 significant digits makes both modes give the same numbers.
# Everything downstream (t, P, adjusted P, the source-data CSVs and the drawing) is
# computed from these rounded summaries, so the source data carry this rounding (means
# to about 1e-10 of the largest |mean|, variances to 10 significant digits): it is what
# makes R mode and SQL mode byte-identical, and it is far below any displayed precision.
mscale <- max(abs(c(summ$mean_test, summ$mean_ref)), na.rm = TRUE)
for (v in c("mean_test", "mean_ref")) summ[[v]] <- round(summ[[v]], 10 - ceiling(log10(mscale)))
for (v in c("var_test", "var_ref")) summ[[v]] <- signif(summ[[v]], 10)
na_txt <- paste(sprintf("%s %d", FIELDS,
                        unlist(miss[1, c("gene", "sample", "class", "value")])), collapse = ", ")
message(sprintf("[%s mode] rows read: %d, used: %d, excluded: %d (missing values: %s; %d rows miss any; the rest are other classes)",
                toupper(MODE), miss$n_in, n_used, miss$n_in - n_used, na_txt, miss$any_na))

## ---- 5b. Welch t-test per feature from the summaries (identical in both modes)
ok <- summ$n_test >= 2 & summ$n_ref >= 2 & !is.na(summ$var_test) & !is.na(summ$var_ref) &
  (summ$var_test + summ$var_ref) > 0
if (any(!ok)) message(sum(!ok), " ", FEATURES_NOUN, " excluded (fewer than 2 values per class or no variance)")
if (sum(ok) < 2) stop("D2F-E3001: ", "Fewer than two ", FEATURES_NOUN, " have at least 2 values in each of the classes '", GROUP_TEST,
                      "' and '", GROUP_REF, "' (column '", CLASS_COL, "') and some variance; nothing to test.")
res <- summ[ok, ]
se_t <- res$var_test / res$n_test; se_r <- res$var_ref / res$n_ref
res$diff <- res$mean_test - res$mean_ref
res$t <- res$diff / sqrt(se_t + se_r)
res$df <- (se_t + se_r)^2 / (se_t^2 / (res$n_test - 1) + se_r^2 / (res$n_ref - 1))
res$p <- 2 * pt(-abs(res$t), res$df)
res$p_adj <- p.adjust(res$p, method = "BH")
res$neg_log10_p <- -log10(res$p)
sig <- res$p_adj < FDR & abs(res$diff) >= EFFECT
res$status <- ifelse(sig & res$diff > 0, "up", ifelse(sig & res$diff < 0, "down", "ns"))
n_up <- sum(res$status == "up"); n_down <- sum(res$status == "down"); n_ns <- sum(res$status == "ns")
n_fdr <- sum(res$p_adj < FDR)
# BH is monotone in P: genes with adjusted P < FDR are exactly those below a raw-P boundary
p_in <- max(c(-Inf, res$p[res$p_adj < FDR])); p_out <- min(c(Inf, res$p[res$p_adj >= FDR]))
y_fdr <- if (n_fdr > 0 && is.finite(p_out)) -(log10(p_in) + log10(p_out)) / 2 else NA_real_
lab <- do.call(rbind, lapply(c("up", "down"), function(s) {
  d <- res[res$status == s, ]; head(d[order(d$p, d$gene), ], N_LABEL) }))
message(sprintf("%d %s tested; adjusted P < %g: %d; also |difference| >= %g: %d higher, %d lower in %s",
                nrow(res), FEATURES_NOUN, FDR, n_fdr, EFFECT, n_up, n_down, GROUP_TEST))

## ---- 5c. Draw ---------------------------------------------------------------
# Unit of a difference: as set at the top, or sample s.d. when every sample is standardised
standardised <- nrow(arrays) > 0 && all(abs(arrays$mean) < 1e-6) && all(abs(arrays$sd - 1) < 1e-6, na.rm = FALSE)
standardised <- isTRUE(standardised)
SAMP <- if (demo) "array" else "sample"
unit <- if (!is.null(VALUE_UNIT)) VALUE_UNIT else if (standardised) paste(SAMP, "s.d.") else ""
unit_txt <- if (nzchar(unit)) paste0(" (", unit, ")") else ""; unit_leg <- if (nzchar(unit)) paste0(" ", unit) else ""
if (!nzchar(unit)) message("No unit for the differences: set VALUE_UNIT at the top (e.g. \"log2 units\")")
minus <- "\u2212"
lev <- c("up", "down", "ns")
key <- c(up = sprintf("Higher in %s (%d)", GROUP_TEST, n_up), down = sprintf("Lower in %s (%d)", GROUP_TEST, n_down),
         ns = sprintf("Not significant (%s)", format(n_ns, big.mark = ",")))
cols <- c(up = nature_pal[["vermillion"]], down = nature_pal[["blue"]], ns = nature_pal[["grey_light"]])
ink <- nature_pal[["ink"]]
st_out <- pt_stroke(0.5)                                 # point outline of 0.5 pt (the axis weight)
res$status <- factor(res$status, lev)
lim_x <- max(abs(res$diff)); ax_x <- nice_axis(c(-lim_x, lim_x))
ax_y <- nice_axis(c(0, res$neg_log10_p))    # lower limit padded below 0: genes with P near 1 clear the axis line
x_tick <- ifelse(ax_x$breaks < 0, paste0(minus, format(abs(ax_x$breaks), trim = TRUE)), format(ax_x$breaks, trim = TRUE))
base <- ggplot(res, aes(diff, neg_log10_p, fill = status)) +
  { if (EFFECT > 0) geom_vline(xintercept = c(-EFFECT, EFFECT), linetype = "22", linewidth = pt_line(0.5), colour = nature_pal[["grey_mid"]]) } +
  { if (!is.na(y_fdr)) geom_hline(yintercept = y_fdr, linetype = "22", linewidth = pt_line(0.5), colour = nature_pal[["grey_mid"]]) } +
  geom_point(data = res[res$status == "ns", ], size = 0.5, shape = 16, colour = cols[["ns"]], show.legend = FALSE) +
  # coloured genes: filled circles with a thin ink outline, so overlapping genes stay countable
  geom_point(data = res[res$status != "ns", ], size = 1.1, shape = 21, colour = ink, stroke = st_out,
             show.legend = TRUE) +                  # TRUE: also draws the key of the grey genes
  scale_fill_manual(values = cols, labels = key, breaks = lev, drop = FALSE, name = NULL) +
  guides(fill = guide_legend(override.aes = list(size = 1.4, colour = c(ink, ink, cols[["ns"]]), stroke = c(st_out, st_out, 0)))) +
  scale_x_continuous(breaks = ax_x$breaks, labels = x_tick, limits = ax_x$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
  labs(x = paste0("Difference in mean ", VALUE_NAME, ", ", GROUP_TEST, " ", minus, " ", GROUP_REF, unit_txt),
       y = paste0(minus, "log", md_sub("10 "), "*P*")) +   # the space sits inside the subscript (gridtext drops it after </sub>)
  theme_nature() +
  theme(axis.title.y = ggtext::element_markdown(), legend.position = "top", legend.justification = "left",
        legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(1, "mm"),
        legend.spacing.x = unit(0.5, "mm"), legend.key.spacing.x = unit(2.5, "mm"),
        legend.key.width = unit(2, "mm"), plot.margin = margin(1, 3, 1, 1, "mm"))

# Labels beside their points: try eight positions around each point (in mm of the final
# panel): beside it on the outer, then the inner side, then the four diagonals, then above
# and below; take the first that keeps clear of every point, threshold line and label.
pan <- panel_size_mm(base, W, H); pw <- pan$width_mm[1]; ph <- pan$height_mm[1]
to_mm <- function(x, y) cbind((x - ax_x$limits[1]) / diff(ax_x$limits) * pw,
                              (y - ax_y$limits[1]) / diff(ax_y$limits) * ph)
pts_mm <- to_mm(res$diff, res$neg_log10_p)
r_pt <- ifelse(res$status == "ns", 0.35, 0.65)           # drawn radius (mm) incl. antialiasing
vx <- if (EFFECT > 0) to_mm(c(-EFFECT, EFFECT), 0)[, 1] else numeric()
hy <- if (is.na(y_fdr)) numeric() else to_mm(0, y_fdr)[, 2]
lab_pt <- NATURE$small_pt; th <- 0.75 * lab_pt * 25.4 / 72; gap <- 0.6; pad <- 0.35
ln_gap <- 0.5                                            # extra clearance (mm) between a label and a dashed line
lab$text <- if (is.numeric(lab$gene)) format(lab$gene, trim = TRUE) else as.character(lab$gene)
boxes <- matrix(numeric(), 0, 4)
lab$lx <- NA_real_; lab$ly <- NA_real_
for (i in seq_len(nrow(lab))) {
  c0 <- to_mm(lab$diff[i], lab$neg_log10_p[i]); r0 <- 0.65; tw <- text_width_mm(lab$text[i], lab_pt)
  dx <- c(1, -1, 1, -1, 1, -1, 0, 0); dy <- c(0, 0, 1, 1, -1, -1, 1, -1)
  if (lab$diff[i] < 0) dx <- -dx                         # prefer the outer side
  for (j in seq_along(dx)) {
    cx <- c0[1] + dx[j] * (r0 + gap + tw / 2) * (if (dy[j] != 0 && dx[j] != 0) 0.85 else 1)
    cy <- c0[2] + dy[j] * (r0 + gap + th / 2)
    b <- c(cx - tw / 2 - pad, cx + tw / 2 + pad, cy - th / 2 - pad, cy + th / 2 + pad)
    hit_pt <- any(pts_mm[, 1] + r_pt > b[1] & pts_mm[, 1] - r_pt < b[2] &
                  pts_mm[, 2] + r_pt > b[3] & pts_mm[, 2] - r_pt < b[4])
    hit_ln <- any(vx > b[1] - ln_gap & vx < b[2] + ln_gap) || any(hy > b[3] - ln_gap & hy < b[4] + ln_gap)
    hit_lb <- nrow(boxes) > 0 && any(boxes[, 1] < b[2] & boxes[, 2] > b[1] & boxes[, 3] < b[4] & boxes[, 4] > b[3])
    inside <- b[1] > 0 && b[2] < pw && b[3] > 0 && b[4] < ph
    if (!hit_pt && !hit_ln && !hit_lb && inside) {
      boxes <- rbind(boxes, b)
      lab$lx[i] <- ax_x$limits[1] + cx / pw * diff(ax_x$limits)
      lab$ly[i] <- ax_y$limits[1] + cy / ph * diff(ax_y$limits)
      break
    }
  }
}
if (any(is.na(lab$lx))) message("No clear spot beside ", FEATURE_NOUN, "(s) ", paste(lab$text[is.na(lab$lx)], collapse = ", "),
                                 ": left unlabelled")
lab <- lab[!is.na(lab$lx), ]
fig <- base + geom_text(data = lab, aes(lx, ly, label = text), inherit.aes = FALSE,
                        size = pt_text(lab_pt), family = FONT, colour = nature_pal[["ink"]])

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_volcano_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
res$status <- as.character(res$status)
src <- res; names(src)[names(src) == "gene"] <- FEATURE_COL
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
src_lab <- lab[, c("gene", "diff", "t", "df", "p", "p_adj", "status", "lx", "ly")]
names(src_lab) <- c(FEATURE_COL, "diff", "t", "df", "p", "p_adj", "status", "label_x", "label_y")
write_source(src_lab, file.path("nature_figures", paste0(name, "_source_data_labelled.csv")))
big <- function(n) format(n, big.mark = ",")
n_samp <- c(max(res$n_test), max(res$n_ref))
lab_txt <- paste(sprintf("%s (%s%.2f; %s)", lab$text, ifelse(lab$diff < 0, minus, "+"), abs(lab$diff),
                         fmt_p(lab$p_adj)), collapse = "; ")
n_lab <- c(sum(lab$status == "up"), sum(lab$status == "down"))
eff_txt <- if (EFFECT > 0) paste0(" by at least ", EFFECT, unit_leg) else ""
n_sig <- n_up + n_down
legend_txt <- paste0("Fig. | ",
  if (n_sig > 0) paste0(n_sig, " of ", big(nrow(res)), " ", FEATURES_NOUN, " differ")
  else paste0("None of ", big(nrow(res)), " ", FEATURES_NOUN, " differs"),
  " between ", GROUP_TEST, " and ", GROUP_REF, " samples", eff_txt, " at ", format(100 * FDR),
  "% false discovery rate", if (n_sig > 0) paste0(" (", n_up, " higher, ", n_down, " lower in ", GROUP_TEST, ")"), ". ",
  "Each point is one ", FEATURE_NOUN, ": difference in mean ", VALUE_NAME, " (", GROUP_TEST, " ", minus, " ",
  GROUP_REF, if (nzchar(unit)) paste0(", in", unit_leg), "; ", n_samp[1], " ", GROUP_TEST, " and ", n_samp[2], " ",
  GROUP_REF, " samples) against ", minus, "log10 of the two-sided Welch t-test P. ",
  "Coloured ", FEATURES_NOUN, " have Benjamini\u2013Hochberg adjusted P < ", FDR,
  if (!is.na(y_fdr)) " (dashed horizontal line, between the largest P that passes and the smallest that does not)"
  else if (n_fdr == 0) " (none does, so no threshold line is drawn)"
  else " (all do, so no threshold line is drawn)",
  if (EFFECT > 0) paste0(" and an absolute difference of at least ", EFFECT, unit_leg, " (dashed vertical lines; ",
    n_sig, " of the ", n_fdr, " ", FEATURES_NOUN, " with adjusted P < ", FDR, " pass it)") else "",
  "; they are drawn larger, as filled circles with a thin dark outline, so that overlapping ", FEATURES_NOUN,
  " stay countable. ",
  if (standardised && is.null(VALUE_UNIT)) {
    if (demo) paste0("Values are expression levels standardised within each array (mean 0, s.d. 1 across its ",
      big(nrow(summ)), " genes), not log2 intensities, so effects are differences in array s.d. units rather than ",
      "log2 fold changes. ")
    else paste0("Values are standardised within each sample (mean 0, s.d. 1 across its ", big(nrow(summ)), " ",
      FEATURES_NOUN, "), so differences are in sample s.d. units. ")
  } else "",
  if (is.numeric(res$gene)) { if (demo) "Genes are unnamed in the data and are identified by column index. "
    else paste0(cap1(FEATURES_NOUN), " are identified by their numeric ID in column ", FEATURE_COL, ". ") } else "",
  if (nrow(lab)) paste0("Labelled: ", if (all(n_lab == N_LABEL)) "the " else "up to ", N_LABEL, " ", FEATURES_NOUN,
    " with the smallest P in each direction (difference; adjusted P): ", lab_txt, ". "),
  miss$n_in - n_used, " of ", big(miss$n_in), " values were excluded",
  if (miss$n_in > n_used) paste0(" (", miss$any_na, " for missing values, the rest from other classes)"), ". ",
  if (demo) "Data: R package sda, dataset singh2002 (prostate microarrays of Singh et al., Cancer Cell 1, 203\u2013209; 2002, in the form used by Efron, 2008)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
