## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (qqman::gwasResults, simulated)
# Your CSV: one row per tested marker, with columns
#   SNP  marker name (text, kept exactly as written, e.g. leading zeros)
#   CHR  chromosome as a whole number (e.g. X = 23, Y = 24, MT = 25)
#   BP   position on the chromosome (base pairs)
#   P    P value of the association test, 0 < P <= 1 (rows with P = 0 are listed in the legend, not drawn)
UNIT_NAME  <- "SNP"           # what one row is (legend)
GROUP_NAME <- "chromosome"    # what CHR numbers (x-axis title "Chromosome number" and legend)
GWS  <- 5e-8                  # genome-wide significance threshold
SUGG <- 1e-5                  # suggestive threshold
LOCUS_HALF_WIDTH <- 500000    # in BP units: markers this close to a lead SNP form its locus (legend, panel b)
## =========================================================================
##  5. The figure: genome-wide association scan, Manhattan plot (a) and
##     quantile-quantile plot (b) of the same P values.
##     Message (demo data): one locus on chromosome 3 passes genome-wide
##     significance while the rest of the genome follows the null (genomic
##     inflation factor near 1); counts and lambda are computed below.
##                                                             (183 x 70 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("ggtext", "patchwork", if (is.null(DATA_FILE)) "qqman"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)
W <- 183; H <- 70
FIELDS <- c("SNP", "CHR", "BP", "P")
demo <- is.null(DATA_FILE)
if (demo) {
  input <- qqman::gwasResults[, FIELDS]
  input$SNP <- as.character(input$SNP)
  message("Using the built-in demo data: qqman::gwasResults (simulated association results)")
} else message("Reading data from ", normalizePath(DATA_FILE))
units <- paste0(UNIT_NAME, "s"); groups <- paste0(GROUP_NAME, "s")
check_cols <- function(have) {
  gone <- setdiff(FIELDS, have)
  if (length(gone)) stop("D2F-E2001: ", "The data need columns SNP, CHR, BP and P; missing: ", paste(gone, collapse = ", "), ".")
}
need <- function(ok, what) if (!ok) stop("D2F-E9001: ", what)
msg_num <- "Columns CHR, BP and P must hold numbers (CHR as whole numbers: X = 23, Y = 24)."
msg_int <- "CHR must be a whole number for every row (e.g. X = 23, Y = 24)."

## ---- 5a. Read, clean, cumulative positions (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  ty <- DBI::dbGetQuery(con, "DESCRIBE raw_data"); check_cols(ty$column_name)
  if (!demo)    # read marker names as text, exactly as written (no date or number guessing)
    DBI::dbExecute(con, sprintf(paste0("CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', ",
                                       "nullstr = ['NA', ''], types = {'SNP': 'VARCHAR'})"),
                                gsub("'", "''", normalizePath(DATA_FILE))))
  ty <- DBI::dbGetQuery(con, "DESCRIBE raw_data")
  need(all(grepl("^(U?TINYINT|U?SMALLINT|U?INTEGER|U?BIGINT|U?HUGEINT|FLOAT|REAL|DOUBLE|DECIMAL)",
                 ty$column_type[match(c("CHR", "BP", "P"), ty$column_name)])), msg_num)
  need(DBI::dbGetQuery(con, "SELECT COUNT(*) AS k FROM raw_data
                             WHERE CHR IS NOT NULL AND CAST(CHR AS DOUBLE) <> FLOOR(CAST(CHR AS DOUBLE))")$k == 0, msg_int)
  miss <- DBI::dbGetQuery(con, "
    SELECT CAST(COUNT(*) AS INTEGER) AS n_in, CAST(COUNT(*) - COUNT(SNP) AS INTEGER) AS SNP,
           CAST(COUNT(*) - COUNT(CHR) AS INTEGER) AS CHR, CAST(COUNT(*) - COUNT(BP) AS INTEGER) AS BP,
           CAST(COUNT(*) - COUNT(P) AS INTEGER) AS P,
           CAST(COUNT(*) FILTER (WHERE SNP IS NULL OR CHR IS NULL OR BP IS NULL OR P IS NULL) AS INTEGER) AS any_na,
           CAST(COUNT(*) FILTER (WHERE SNP IS NOT NULL AND CHR IS NOT NULL AND BP IS NOT NULL
                                   AND (P < 0 OR P > 1)) AS INTEGER) AS bad_p,
           CAST(COUNT(*) FILTER (WHERE SNP IS NOT NULL AND CHR IS NOT NULL AND BP IS NOT NULL
                                   AND P = 0) AS INTEGER) AS p_zero
    FROM raw_data")
  zero <- DBI::dbGetQuery(con, "
    SELECT CAST(SNP AS VARCHAR) AS snp, CAST(CHR AS INTEGER) AS chr, CAST(BP AS DOUBLE) AS bp
    FROM raw_data WHERE SNP IS NOT NULL AND CHR IS NOT NULL AND BP IS NOT NULL AND P = 0")
  DBI::dbExecute(con, "
    CREATE VIEW clean AS
    SELECT CAST(SNP AS VARCHAR) AS snp, CAST(CHR AS INTEGER) AS chr,
           CAST(BP AS DOUBLE) AS bp, CAST(P AS DOUBLE) AS p
    FROM raw_data
    WHERE SNP IS NOT NULL AND CHR IS NOT NULL AND BP IS NOT NULL AND P > 0 AND P <= 1")
  # chromosome blocks laid end to end: offset = running total of the previous blocks' last position
  DBI::dbExecute(con, "
    CREATE VIEW chrom AS
    SELECT chr, n, bp_min, bp_max,
           COALESCE(SUM(bp_max) OVER (ORDER BY chr ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0)
             AS chr_offset
    FROM (SELECT chr, CAST(COUNT(*) AS INTEGER) AS n, MIN(bp) AS bp_min, MAX(bp) AS bp_max
          FROM clean GROUP BY chr)")
  chrom <- DBI::dbGetQuery(con, "
    SELECT chr, n, bp_min, bp_max, chr_offset, chr_offset + (bp_min + bp_max) / 2 AS centre
    FROM chrom ORDER BY chr")
  gw <- DBI::dbGetQuery(con, "
    SELECT c.snp, c.chr, c.bp, c.bp + k.chr_offset AS pos, c.p,
           CAST(ROW_NUMBER() OVER (ORDER BY c.p, c.bp + k.chr_offset, c.snp) AS INTEGER) AS p_rank
    FROM clean c JOIN chrom k ON c.chr = k.chr
    ORDER BY pos, c.snp")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  if (demo) raw <- input else {
    check_cols(names(read.csv(DATA_FILE, nrows = 1)))
    raw <- read.csv(DATA_FILE, na.strings = c("NA", ""), colClasses = c(SNP = "character"))
  }
  check_cols(names(raw))
  need(all(vapply(raw[, c("CHR", "BP", "P")], function(v) is.numeric(v) || all(is.na(v)), TRUE)), msg_num)
  need(all(raw$CHR[!is.na(raw$CHR)] == floor(raw$CHR[!is.na(raw$CHR)])), msg_int)
  na <- vapply(raw[, FIELDS], function(v) sum(is.na(v)), 0)
  ok <- complete.cases(raw[, FIELDS])
  miss <- data.frame(n_in = nrow(raw), t(na), any_na = sum(!ok),
                     bad_p = sum(ok & (raw$P < 0 | raw$P > 1)), p_zero = sum(ok & raw$P == 0))
  zero <- data.frame(snp = as.character(raw$SNP[ok & raw$P == 0]), chr = as.integer(raw$CHR[ok & raw$P == 0]),
                     bp = as.numeric(raw$BP[ok & raw$P == 0]))
  k <- ok & raw$P > 0 & raw$P <= 1
  gw <- data.frame(snp = as.character(raw$SNP[k]), chr = as.integer(raw$CHR[k]),
                   bp = as.numeric(raw$BP[k]), p = as.numeric(raw$P[k]))
  chrom <- do.call(rbind, lapply(split(gw, gw$chr), function(d)
    data.frame(chr = d$chr[1], n = nrow(d), bp_min = min(d$bp), bp_max = max(d$bp))))
  chrom <- chrom[order(chrom$chr), ]
  chrom$chr_offset <- c(0, cumsum(chrom$bp_max)[-nrow(chrom)])
  chrom$centre <- chrom$chr_offset + (chrom$bp_min + chrom$bp_max) / 2
  gw$pos <- gw$bp + chrom$chr_offset[match(gw$chr, chrom$chr)]
  o <- order(gw$p, gw$pos, gw$snp, method = "radix")      # radix = byte order, as in DuckDB
  gw$p_rank <- integer(nrow(gw)); gw$p_rank[o] <- seq_len(nrow(gw))
  gw <- gw[order(gw$pos, gw$snp, method = "radix"), c("snp", "chr", "bp", "pos", "p", "p_rank")]
  rm(raw)
}
zero <- zero[order(zero$chr, zero$bp, zero$snp, method = "radix"), , drop = FALSE]
rownames(gw) <- NULL; rownames(chrom) <- NULL; rownames(zero) <- NULL
if (nrow(gw) < 10) stop("D2F-E3001: ", "Fewer than 10 rows with a P value in (0, 1]; nothing to plot.")
na_txt <- paste(sprintf("%s %d", FIELDS, unlist(miss[1, FIELDS])), collapse = ", ")
message(sprintf("[%s mode] rows read: %d, used: %d, excluded: %d (missing values: %s; %d rows miss any; P outside [0, 1]: %d; P = 0: %d)",
                toupper(MODE), miss$n_in, nrow(gw), miss$n_in - nrow(gw), na_txt, miss$any_na, miss$bad_p, miss$p_zero))

## ---- 5b. Statistics (identical in both modes) --------------------------------
n <- nrow(gw)
gw$neg_log10_p <- -log10(gw$p)
gw$expected_neg_log10_p <- -log10((gw$p_rank - 0.5) / n)      # uniform order statistics, as ppoints(n)
gw$class <- ifelse(gw$p < GWS, "genome-wide", ifelse(gw$p < SUGG, "suggestive", "none"))
chisq <- qchisq(gw$p, df = 1, lower.tail = FALSE)              # 1-df chi-squared statistic for each P
lambda <- median(chisq) / qchisq(0.5, df = 1)                  # genomic inflation factor
n_gws <- sum(gw$p < GWS); n_sugg <- sum(gw$p < SUGG)
gws_chr <- sort(unique(gw$chr[gw$p < GWS])); sugg_chr <- sort(unique(gw$chr[gw$p < SUGG]))
lead <- do.call(rbind, lapply(gws_chr, function(ch) { d <- gw[gw$chr == ch, ]; d[which.min(d$p), ] }))
# pointwise 95% interval of the i-th smallest of n uniform P values: Beta(i, n - i + 1)
q_upper <- function(i, n) -log10(qbeta(0.025, i, n - i + 1))
i_b <- unique(round(exp(seq(0, log(n), length.out = 400))))
band <- data.frame(rank = i_b, expected_neg_log10_p = -log10((i_b - 0.5) / n),
                   lower = -log10(qbeta(0.975, i_b, n - i_b + 1)), upper = q_upper(i_b, n))
# Where the observed curve leaves the band: the run of points, from the top down, that lie
# clearly above it (by more than EXCESS in -log10 P; a pointwise band is so narrow that many
# points of a null scan graze it by about 0.01)
EXCESS <- 0.05
gw$excess_over_band <- gw$neg_log10_p - q_upper(gw$p_rank, n)
ex <- gw$excess_over_band[order(gw$p_rank)]
k_run <- if (ex[1] <= EXCESS) 0L else if (all(ex > EXCESS)) n else which(ex <= EXCESS)[1] - 1L
x_on <- if (k_run > 0) -log10((k_run - 0.5) / n) else NA
# the same plot without the lead loci (markers within LOCUS_HALF_WIDTH of a lead SNP)
win <- if (demo) 50 else LOCUS_HALF_WIDTH      # demo positions are marker indices, not base pairs
in_locus <- rep(FALSE, n)
for (i in seq_len(if (is.null(lead)) 0 else nrow(lead)))
  in_locus <- in_locus | (gw$chr == lead$chr[i] & abs(gw$bp - lead$bp[i]) <= win)
gw$in_lead_locus <- in_locus
n2 <- sum(!in_locus); rest <- NULL
if (n_gws > 0 && k_run > 0 && n2 >= 100) {
  r2 <- rank(gw$p_rank[!in_locus]); ex2 <- -log10(gw$p[!in_locus]) - q_upper(r2, n2)
  rest <- data.frame(n_without_loci = n2, n_clearly_above_without_loci = sum(ex2 > EXCESS),
                     max_excess_without_loci = max(ex2),
                     lambda_without_loci = median(chisq[!in_locus]) / qchisq(0.5, df = 1))
}
summ <- data.frame(n_snps = n, n_chromosomes = nrow(chrom), n_genome_wide = n_gws, n_suggestive = n_sugg,
                   n_p_zero_not_drawn = nrow(zero), median_chisq = median(chisq), lambda = lambda,
                   n_top_run_clearly_above_band = k_run, max_excess_over_band = max(ex))
message(sprintf("%d %s on %d %s; P < %g: %d; P < %g: %d; lambda = %.3f",
                n, units, nrow(chrom), groups, GWS, n_gws, SUGG, n_sugg, lambda))

## ---- 5c. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]; sig_col <- nature_pal[["vermillion"]]; minus <- "\u2212"
sig_edge <- grDevices::rgb(t(grDevices::col2rgb(sig_col)) * 0.6 / 255)   # darker vermillion, same hue
st_out <- pt_stroke(0.3)
stopifnot(has_glyph(c("\u2212", "\u00d7", "\u03bb")))
y_title <- paste0(minus, "log", md_sub("10 "), "*P*")        # the space sits inside the subscript
sci_rich <- function(p) {                                     # "P = 5 x 10^-8" with a 5 pt exponent
  e <- floor(log10(p) + 1e-9); m <- signif(p / 10^e, 3)
  paste0("*P* = ", format(m), " \u00d7 10",
         md_sup(sub("-", minus, as.character(e))))
}
plain <- function(s) gsub("\\*", "", gsub("<[^>]+>", "", s))
gw$chr_shade <- factor(ifelse(match(gw$chr, chrom$chr) %% 2 == 1, "odd", "even"), c("odd", "even"))
ax_y <- nice_axis(c(0, gw$neg_log10_p, -log10(GWS)))         # padded below 0: points clear the axis line
span <- max(chrom$chr_offset + chrom$bp_max) - min(chrom$bp_min)
lim_x <- c(min(chrom$bp_min) - 0.01 * span, max(chrom$chr_offset + chrom$bp_max) + 0.01 * span)
ax_q <- nice_axis(c(0, gw$expected_neg_log10_p), max_over = 0.12)   # end at a labelled tick
lines_df <- data.frame(y = -log10(c(GWS, SUGG)), lt = c("22", "11"),
                       label = c(sci_rich(GWS), sci_rich(SUGG)))
x_title <- paste0(toupper(substr(GROUP_NAME, 1, 1)), substring(GROUP_NAME, 2), " number")   # the tick labels

make_a <- function(chr_labels, labs_df = NULL) {
  ggplot(gw, aes(pos, neg_log10_p)) +
    geom_hline(data = lines_df, aes(yintercept = y, linetype = lt), linewidth = pt_line(0.5),
               colour = nature_pal[["grey_dark"]]) +
    geom_point(data = gw[gw$p >= GWS, ], aes(colour = chr_shade), size = 0.45, shape = 16) +
    geom_point(data = gw[gw$p < GWS, ], size = 1.2, shape = 21, fill = sig_col, colour = sig_edge, stroke = st_out) +
    { if (!is.null(labs_df)) ggtext::geom_richtext(data = labs_df, aes(lx, ly, label = label, hjust = hj),
        inherit.aes = FALSE, size = pt_text(NATURE$small_pt), family = FONT, colour = ink,
        fill = NA, label.colour = NA, label.padding = unit(0, "mm"), vjust = 0.5) } +
    scale_colour_manual(values = c(odd = nature_pal[["grey_dark"]], even = nature_pal[["grey_mid"]]), guide = "none") +
    scale_linetype_identity() +
    scale_x_continuous(breaks = chrom$centre, labels = chr_labels, limits = lim_x, expand = c(0, 0)) +
    scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
    labs(x = x_title, y = y_title) +
    theme_nature() + theme(axis.title.y = ggtext::element_markdown(), plot.margin = margin(1, 2, 1, 1, "mm"))
}
qq_x <- c(min(ax_q$limits[1], 0), min(ax_q$limits[2], ax_y$limits[2]))
p_b <- ggplot(gw, aes(expected_neg_log10_p, neg_log10_p)) +
  geom_ribbon(data = band, aes(x = expected_neg_log10_p, ymin = lower, ymax = upper), inherit.aes = FALSE,
              fill = nature_pal[["grey_light"]], colour = NA) +
  annotate("segment", x = 0, y = 0, xend = qq_x[2], yend = qq_x[2], linewidth = pt_line(0.5),
           colour = nature_pal[["grey_mid"]]) +
  geom_point(data = gw[gw$p >= GWS, ], size = 0.45, shape = 16, colour = nature_pal[["grey_dark"]]) +
  geom_point(data = gw[gw$p < GWS, ], size = 1.2, shape = 21, fill = sig_col, colour = sig_edge, stroke = st_out) +
  scale_x_continuous(breaks = ax_q$breaks, limits = ax_q$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
  labs(x = paste0("Expected ", y_title), y = paste0("Observed ", y_title)) +
  theme_nature() + theme(axis.title.x = ggtext::element_markdown(), axis.title.y = ggtext::element_markdown(),
                         plot.margin = margin(1, 3, 1, 3, "mm"))
combine <- function(pa) pa + p_b + plot_layout(widths = c(2.7, 1)) +
  plot_annotation(tag_levels = "a") & theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

# Panel a in mm of the final figure: thin the chromosome labels if they would touch, then place
# the threshold labels and the lead-SNP labels where no point, line or other label is.
# patchwork gives the two panels widths in the ratio 2.7 : 1 of what the axes and margins leave
pa0 <- panel_size_mm(make_a(as.character(chrom$chr)), W / 2, H); pb0 <- panel_size_mm(p_b, W / 2, H)
fixed_w <- (W / 2 - pa0$width_mm[1]) + (W / 2 - pb0$width_mm[1])
pw <- (W - fixed_w) * 2.7 / 3.7; ph <- min(pa0$height_mm[1], pb0$height_mm[1])
to_mm <- function(x, y) cbind((x - lim_x[1]) / diff(lim_x) * pw, (y - ax_y$limits[1]) / diff(ax_y$limits) * ph)
cx <- to_mm(chrom$centre, 0)[, 1]; cw <- text_width_mm(as.character(chrom$chr), NATURE$small_pt)
keep <- logical(nrow(chrom)); last <- -Inf
for (j in seq_len(nrow(chrom))) if (cx[j] - cw[j] / 2 >= last + 0.8) { keep[j] <- TRUE; last <- cx[j] + cw[j] / 2 }
chr_labels <- ifelse(keep, as.character(chrom$chr), "")
if (!all(keep)) message(x_title, " labels thinned (too close to read): ", paste(chrom$chr[!keep], collapse = ", "))

pts_mm <- to_mm(gw$pos, gw$neg_log10_p); r_pt <- ifelse(gw$p < GWS, 0.75, 0.4)
line_mm <- to_mm(0, lines_df$y)[, 2]
th <- 0.75 * NATURE$small_pt * 25.4 / 72; pad <- 0.35; boxes <- matrix(numeric(), 0, 4)
clear <- function(b, gap_line = 0.4) {
  !any(pts_mm[, 1] + r_pt > b[1] & pts_mm[, 1] - r_pt < b[2] & pts_mm[, 2] + r_pt > b[3] & pts_mm[, 2] - r_pt < b[4]) &&
    !any(line_mm > b[3] - gap_line & line_mm < b[4] + gap_line) &&
    !(nrow(boxes) > 0 && any(boxes[, 1] < b[2] & boxes[, 2] > b[1] & boxes[, 3] < b[4] & boxes[, 4] > b[3])) &&
    b[1] > 0 && b[2] < pw && b[3] > 0 && b[4] < ph
}
labs_df <- data.frame(lx = numeric(), ly = numeric(), label = character(), hj = numeric())
add_label <- function(cxm, cym, tw, label, hj) {
  boxes <<- rbind(boxes, c(cxm - tw / 2 - pad, cxm + tw / 2 + pad, cym - th / 2 - pad, cym + th / 2 + pad))
  ax <- if (hj == 0) cxm - tw / 2 else if (hj == 1) cxm + tw / 2 else cxm
  labs_df <<- rbind(labs_df, data.frame(lx = lim_x[1] + ax / pw * diff(lim_x),
                                        ly = ax_y$limits[1] + cym / ph * diff(ax_y$limits), label = label, hj = hj))
}
# lead SNPs first (beside their point), then the two threshold labels (just above their line)
lead_placed <- logical(if (is.null(lead)) 0 else nrow(lead))
for (i in seq_along(lead_placed)) {
  c0 <- to_mm(lead$pos[i], lead$neg_log10_p[i]); tw <- text_width_mm(lead$snp[i], NATURE$small_pt)
  dx <- c(1, -1, 1, -1, 0, 0); dy <- c(0, 0, -1, -1, 1, -1)
  for (j in seq_along(dx)) {
    cxm <- c0[1] + dx[j] * (0.75 + 0.6 + tw / 2); cym <- c0[2] + dy[j] * (0.75 + 0.6 + th / 2)
    b <- c(cxm - tw / 2 - pad, cxm + tw / 2 + pad, cym - th / 2 - pad, cym + th / 2 + pad)
    if (clear(b)) { add_label(cxm, cym, tw, lead$snp[i], 0.5); lead_placed[i] <- TRUE; break }
  }
}
line_placed <- logical(nrow(lines_df))
for (i in seq_len(nrow(lines_df))) {
  tw <- text_width_mm(plain(lines_df$label[i]), NATURE$small_pt); th_r <- th * 1.25
  cym <- line_mm[i] + 0.6 + th_r / 2 + pad
  for (f in c(seq(1, 0, by = -0.05))) {                          # from the right end leftwards
    cxm <- 0.5 + tw / 2 + pad + f * (pw - tw - 2 * pad - 1)
    b <- c(cxm - tw / 2 - pad, cxm + tw / 2 + pad, cym - th_r / 2 - pad, cym + th_r / 2 + pad)
    if (clear(b)) { add_label(cxm, cym, tw, lines_df$label[i], 0.5); line_placed[i] <- TRUE; break }
  }
}
if (!all(lead_placed)) message("Lead ", UNIT_NAME, "s without a label in a (no free space): ",
                               paste(lead$snp[!lead_placed], collapse = ", "))
if (!all(line_placed)) message("Threshold labels left out in a (no free space): ",
                               paste(plain(lines_df$label[!line_placed]), collapse = ", "))
p_a <- make_a(chr_labels, if (nrow(labs_df)) labs_df)
# significant SNPs whose markers hide each other in a (centres closer than half a marker diameter)
sig_mm <- pts_mm[gw$p < GWS, , drop = FALSE]
n_marks <- if (nrow(sig_mm) > 1) length(unique(cutree(hclust(dist(sig_mm), "single"), h = 0.65))) else nrow(sig_mm)
fig <- combine(p_a)

## ---- 5d. Check, legend, save, source data -----------------------------------
name <- paste0("fig_manhattan_qq_", MODE)
nature_check(list(p_a, p_b), W, H)
big <- function(x) format(x, big.mark = ",", trim = TRUE)
thr <- function(x) sub("\\. ", " ", fmt_p(x, 1))           # "5 x 10^-8", no stray decimal point
and_list <- function(x) if (length(x) < 2) x else paste(paste(head(x, -1), collapse = ", "), "and", tail(x, 1))
s_ <- function(k, word) paste0(word, if (k != 1) "s")
on_chr <- function(ch) paste0(s_(length(ch), GROUP_NAME), " ", and_list(ch))
win_txt <- if (demo) paste0(win, " marker positions") else paste0(big(win), " bp")
lead_txt <- if (n_gws == 0) paste0("no ", UNIT_NAME, " reaches genome-wide significance") else paste0(
  big(n_gws), " ", s_(n_gws, UNIT_NAME), if (n_gws == 1) " reaches" else " reach",
  " genome-wide significance (vermillion circles; ", on_chr(gws_chr), "); lead ", s_(nrow(lead), UNIT_NAME), " ",
  paste(sprintf("%s (P = %s)", lead$snp, fmt_p(lead$p)), collapse = ", "),
  if (!all(lead_placed)) paste0(" (", if (any(lead_placed)) paste(lead$snp[!lead_placed], collapse = ", ")
                                else "all", " not labelled in a for lack of space)"))
sugg_txt <- if (n_sugg == 0) paste0("no ", UNIT_NAME, " has P < ", thr(SUGG), ". ") else paste0(
  big(n_sugg), " ", s_(n_sugg, UNIT_NAME),
  if (length(sugg_chr) == 1 || n_gws > 0) paste0(", ",
    if (length(sugg_chr) == 1) paste0(if (n_sugg > 1) "all " , "on ", on_chr(sugg_chr)),
    if (length(sugg_chr) == 1 && n_gws > 0) " and ",
    if (n_gws > 0) paste0("including the ", big(n_gws), " above"), ","),
  if (n_sugg == 1) " has" else " have", " P < ", thr(SUGG), ". ")
zero_txt <- if (nrow(zero) == 0) "" else paste0(
  nrow(zero), " ", s_(nrow(zero), "row"), " with P = 0 (too small to be stored, so among the strongest results) ",
  if (nrow(zero) == 1) "is" else "are", " not drawn",
  if (nrow(zero) <= 8) paste0(": ", paste(sprintf("%s (%s %d)", zero$snp, GROUP_NAME, zero$chr), collapse = ", "))
  else paste0(" (", on_chr(sort(unique(zero$chr))), ")"),
  if (n_gws > 0) "; lead SNPs are the strongest drawn", ". ")
f2 <- function(x) sprintf("%.2f", x)
dep_txt <- if (k_run == 0) paste0("No point at the top lies more than ", EXCESS, " above the band. ") else paste0(
  "From expected ", minus, "log10 P = ", sprintf("%.1f", x_on), " upwards, ",
  if (k_run == 1) "the top point lies" else paste0("all ", big(k_run), " points lie"), " more than ", EXCESS,
  " (up to ", f2(max(ex)), ") above the band",
  if (is.null(rest)) ". " else paste0("; without the ", big(n - n2), " ", units, " within ",
    win_txt, " of the lead ", s_(nrow(lead), UNIT_NAME), " (", on_chr(lead$chr), "), ",
    if (rest$n_clearly_above_without_loci == 0) paste0("no point lies more than ", EXCESS, " above it (largest excess ",
                                                       f2(rest$max_excess_without_loci), "; ")
    else paste0(big(rest$n_clearly_above_without_loci), " points still do ("),
    "\u03bb = ", f2(rest$lambda_without_loci), ")",
    if (rest$n_clearly_above_without_loci == 0) paste0(", so the departure comes from ",
                                                       if (nrow(lead) == 1) "that locus" else "those loci"), ". "))
legend_txt <- paste0("Fig. | ",
  if (n_gws > 0) paste0("Genome-wide significant association", if (length(gws_chr) > 1) "s", " on ", on_chr(gws_chr))
  else "No genome-wide significant association",
  if (lambda <= 1.05) " and no genome-wide inflation of test statistics. " else " with inflated test statistics. ",
  if (demo) "Simulated data: the association results shipped with the qqman R package, not a real study. ",
  "a, Manhattan plot: ", minus, "log10 P of ", big(n), " ", units, " on ", nrow(chrom), " ", groups, " against position, ",
  groups, " laid end to end (alternating dark and mid grey); dashed line, genome-wide significance (P = ",
  thr(GWS), "); dotted line, suggestive threshold (P = ", thr(SUGG), "); ", lead_txt, "; ", sugg_txt,
  if (n_marks < n_gws) sprintf("Markers of significant %s with nearly equal position and P coincide in a (%s visible); all %s are visible in b. ",
                               units, big(n_marks), big(n_gws)),
  "b, Quantile-quantile plot of observed against expected ", minus, "log10 P under the null (uniform P values, ",
  "expected (i ", minus, " 0.5)/n); line, identity; grey band, pointwise 95% interval of the uniform order statistics ",
  "(beta distribution). ", dep_txt, "Genomic inflation factor \u03bb = ", sprintf("%.2f", lambda),
  " (median of the 1-df chi-squared statistics corresponding to the P values, divided by ", sprintf("%.3f", qchisq(0.5, 1)),
  "). ", zero_txt, miss$n_in - n, " of ", big(miss$n_in), " rows were not drawn (", miss$any_na, " with missing values, ",
  miss$bad_p, " with P outside 0", "\u2013", "1, ", miss$p_zero, " with P = 0). ",
  if (demo) "Data: qqman::gwasResults (Turner, J. Open Source Softw. 3, 731; 2018); positions are consecutive marker indices, not base pairs."
  else paste0("Data: ", basename(DATA_FILE), "."))
save_nature(fig, name, W, H)
src_file <- function(part = "") file.path("nature_figures", paste0(name, "_source_data", part, ".csv"))
write_source(gw[, setdiff(names(gw), "chr_shade")], src_file())
write_source(chrom, src_file("_chromosomes"))
write_source(band, src_file("_qq_band"))
write_source(if (is.null(rest)) summ else cbind(summ, rest), src_file("_summary"))
if (nrow(zero)) write_source(zero, src_file("_p_zero_not_drawn"))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
