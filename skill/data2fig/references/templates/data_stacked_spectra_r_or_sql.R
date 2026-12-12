## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Both modes produce the same source data and the same figure.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (pls::gasoline NIR spectra)
## Your CSV: one row per sample, with a sample ID column, a number column used to order
## and colour the spectra, and one column per wavelength named BAND_PREFIX + wavelength
## (nm900, nm902, ...). Samples missing the number or any spectral value are excluded
## and counted.
SAMPLE_COL   <- "sample"  # sample ID: text or numbers, one row per sample (no repeats)
RESPONSE_COL <- "octane"  # number that orders and colours the spectra (e.g. a measured property)
BAND_PREFIX  <- "nm"      # spectral columns are named this prefix followed by the wavelength
N_SHOW       <- 8         # spectra shown, at evenly spaced ranks (lowest and highest included)
## Wording in the figure and the legend (NULL = the demo wording shown; for your CSV, the
## column names or neutral words: "samples", "Signal")
RESPONSE_LABEL <- NULL    # short key header above the numbers, e.g. "Fat (%)"; NULL = "Octane"
RESPONSE_NOUN  <- NULL    # the number in the legend, e.g. "fat content (%)"; NULL = "octane number"
SAMPLE_NOUN    <- NULL    # what one row is, plural, e.g. "meat samples"; NULL = "gasoline samples"
SIGNAL_NAME    <- NULL    # y quantity, e.g. "Absorbance, log(1/T)"; NULL = "Absorbance, log(1/R)"
X_LABEL        <- NULL    # x-axis title with unit, exponents with ^, e.g. "Wavenumber (cm^-1)";
                          # NULL = "Wavelength (nm)"

## =========================================================================
##  5. The figure: spectra of samples chosen at evenly spaced ranks of a
##     measured number, stacked with a constant vertical offset and labelled
##     with that number                                          (89 x 90 mm)
##     Demo message: gasoline samples across the whole octane range share the
##     same near-infrared spectral shape (every pair of shown spectra
##     correlates at Pearson r > 0.98, stated in the legend).
## =========================================================================
stopifnot(MODE %in% c("sql", "r"), N_SHOW >= 2)
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = cran_repos())
W <- 89; H <- 90             # final size (mm)
demo <- is.null(DATA_FILE)
if (demo) {
  if (!requireNamespace("pls", quietly = TRUE))
    install.packages("pls", repos = cran_repos())
  e <- new.env(); utils::data("gasoline", package = "pls", envir = e)
  nir <- unclass(e$gasoline$NIR)                       # 60 x 401 matrix held in one column
  # the matrix column becomes a plain table: one row per sample, one column per wavelength
  input <- cbind(data.frame(sample = as.integer(rownames(e$gasoline)), octane = e$gasoline$octane),
                 setNames(as.data.frame(nir), paste0("nm", as.numeric(sub(" nm$", "", colnames(nir))))))
  SAMPLE_COL <- "sample"; RESPONSE_COL <- "octane"; BAND_PREFIX <- "nm"
  message("Using the built-in demo data: pls::gasoline")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(RESPONSE_LABEL)) RESPONSE_LABEL <- if (demo) "Octane" else cap1(RESPONSE_COL)
if (is.null(RESPONSE_NOUN))  RESPONSE_NOUN  <- if (demo) "octane number" else RESPONSE_COL
if (is.null(SAMPLE_NOUN))    SAMPLE_NOUN    <- if (demo) "gasoline samples" else "samples"
if (is.null(SIGNAL_NAME))    SIGNAL_NAME    <- if (demo) "Absorbance, log(1/*R*)" else "Signal"
if (is.null(X_LABEL))        X_LABEL        <- "Wavelength (nm)"
band_re <- paste0("^", BAND_PREFIX, "[0-9.]+$")
check_cols <- function(have) {
  miss <- setdiff(c(SAMPLE_COL, RESPONSE_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "),
                         ". Set SAMPLE_COL and RESPONSE_COL at the top of the script.")
  if (sum(grepl(band_re, have)) < 2)
    stop("D2F-E3001: ", "Fewer than two spectral columns named ", BAND_PREFIX, " followed by a wavelength (e.g. ",
         BAND_PREFIX, "900). Set BAND_PREFIX at the top of the script.")
}
check_num <- function(ok_resp, ok_bands) {
  if (!ok_resp) stop("D2F-E2002: ", "RESPONSE_COL (", RESPONSE_COL, ") must hold numbers only.")
  if (!all(ok_bands)) stop("D2F-E2002: ", "Spectral columns must hold numbers only; text found in: ",
                           paste(head(names(ok_bands)[!ok_bands], 5), collapse = ", "))
}

## ---- 5a. Read, choose the spectra, offset them (the only part that differs by MODE)
# Samples with a missing RESPONSE_COL value or any missing spectral value are excluded. The
# others are ranked by RESPONSE_COL (ties by sample ID, numerically when the IDs are
# numbers); N_SHOW evenly spaced ranks are shown.
# Offset step: the smallest 1-2-5 value that is at least 1.5 times the largest drop
# between neighbouring spectra (so no two spectra cross) and at least 10 % of the
# largest spectrum range.
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  have <- DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")
  check_cols(names(have))
  bands <- grep(band_re, names(have), value = TRUE)
  check_num(is.numeric(have[[RESPONSE_COL]]), vapply(have[bands], is.numeric, logical(1)))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM raw_data")$n
  ids <- DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) - COUNT(%s) AS no_id,
    COUNT(%s) - COUNT(DISTINCT CAST(%s AS VARCHAR)) AS repeated FROM raw_data",
    qi(SAMPLE_COL), qi(SAMPLE_COL), qi(SAMPLE_COL)))
  if (ids$no_id > 0 || ids$repeated > 0)
    stop("D2F-E2004: ", sprintf("Every row needs its own sample ID in %s (missing: %d, repeated: %d).", SAMPLE_COL,
                 ids$no_id, ids$repeated))
  # wide to long: one row per sample and wavelength, missing values kept so they can be counted
  DBI::dbExecute(con, sprintf("
    CREATE TEMP TABLE long AS
    SELECT CAST(%s AS VARCHAR) AS sample, CAST(%s AS DOUBLE) AS resp,
           CAST(SUBSTR(band, %d) AS DOUBLE) AS wavelength, CAST(value AS DOUBLE) AS signal
    FROM raw_data UNPIVOT INCLUDE NULLS (value FOR band IN (COLUMNS('%s')))",
    qi(SAMPLE_COL), qi(RESPONSE_COL), nchar(BAND_PREFIX) + 1, band_re))
  DBI::dbExecute(con, "
    CREATE TEMP TABLE per AS
    SELECT sample, resp, COUNT(*) - COUNT(signal) AS n_na FROM long GROUP BY sample, resp")
  miss <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) FILTER (WHERE resp IS NULL) AS resp, COUNT(*) FILTER (WHERE n_na > 0) AS spectrum,
           COUNT(*) FILTER (WHERE resp IS NULL OR n_na > 0) AS any_field, SUM(n_na) AS n_values,
           (SELECT COUNT(DISTINCT wavelength) FROM long) AS n_wl FROM per")
  if (n_in - miss$any_field < 2) stop("D2F-E3001: ", "Fewer than two complete spectra: nothing to stack.")
  DBI::dbExecute(con, sprintf("
    CREATE TEMP TABLE shown AS
    WITH ranked AS (
      SELECT sample, resp, COUNT(*) OVER () AS n,
             ROW_NUMBER() OVER (ORDER BY resp, TRY_CAST(sample AS DOUBLE) NULLS LAST, sample) AS rank
      FROM per WHERE resp IS NOT NULL AND n_na = 0),
    picks AS (
      SELECT sample, resp, rank, ROW_NUMBER() OVER (ORDER BY rank) AS pos FROM ranked
      WHERE rank IN (SELECT FLOOR(1 + k * (n - 1) / (LEAST(%d, n) - 1) + 0.5)
                     FROM range(0, %d) t(k) WHERE k < LEAST(%d, n)))
    SELECT p.pos, p.sample, p.resp, p.rank, l.wavelength, l.signal
    FROM picks p JOIN long l ON l.sample = p.sample", N_SHOW, N_SHOW, N_SHOW))
  DBI::dbExecute(con, "
    CREATE TEMP TABLE spacing AS
    WITH drops AS (
      SELECT MAX(a.signal - b.signal) AS max_drop
      FROM shown a JOIN shown b ON b.pos = a.pos + 1 AND b.wavelength = a.wavelength),
    ranges AS (
      SELECT MAX(hi - lo) AS max_range
      FROM (SELECT MAX(signal) AS hi, MIN(signal) AS lo FROM shown GROUP BY pos)),
    target AS (
      SELECT max_drop, max_range, GREATEST(1.5 * COALESCE(max_drop, 0), 0.1 * max_range) AS t,
             POWER(10, FLOOR(LOG10(GREATEST(1.5 * COALESCE(max_drop, 0), 0.1 * max_range)))) AS p10
      FROM drops, ranges)
    SELECT max_drop, max_range,
           (CASE WHEN t / p10 <= 1 THEN 1 WHEN t / p10 <= 2 THEN 2 WHEN t / p10 <= 5 THEN 5 ELSE 10 END) * p10 AS step
    FROM target")
  sp <- DBI::dbGetQuery(con, "SELECT * FROM spacing")
  d <- DBI::dbGetQuery(con, "
    SELECT CAST(s.pos AS INTEGER) AS pos, s.sample, s.resp, CAST(s.rank AS INTEGER) AS rank,
           s.wavelength, s.signal, (s.pos - 1) * p.step AS y_offset, s.signal + (s.pos - 1) * p.step AS y
    FROM shown s, spacing p ORDER BY s.pos, s.wavelength")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  bands <- grep(band_re, names(raw), value = TRUE)
  check_num(is.numeric(raw[[RESPONSE_COL]]), vapply(raw[bands], is.numeric, logical(1)))
  n_in <- nrow(raw)
  ids <- as.character(raw[[SAMPLE_COL]])
  no_id <- sum(is.na(ids)); repeated <- sum(duplicated(ids[!is.na(ids)]))
  if (no_id > 0 || repeated > 0)
    stop("D2F-E2004: ", sprintf("Every row needs its own sample ID in %s (missing: %d, repeated: %d).", SAMPLE_COL,
                 no_id, repeated))
  wl <- as.numeric(substring(bands, nchar(BAND_PREFIX) + 1))
  spec <- matrix(as.numeric(unlist(raw[bands], use.names = FALSE)), nrow = n_in)   # samples x wavelengths
  resp <- as.numeric(raw[[RESPONSE_COL]])
  n_na <- rowSums(is.na(spec))
  miss <- data.frame(resp = sum(is.na(resp)), spectrum = sum(n_na > 0),
                     any_field = sum(is.na(resp) | n_na > 0), n_values = sum(n_na),
                     n_wl = length(unique(wl)))
  if (n_in - miss$any_field < 2) stop("D2F-E3001: ", "Fewer than two complete spectra: nothing to stack.")
  ok <- which(!is.na(resp) & n_na == 0)
  ok <- ok[order(resp[ok], suppressWarnings(as.numeric(ids[ok])), ids[ok], method = "radix")]  # rank 1 = lowest
  n <- length(ok); S <- min(N_SHOW, n)
  take <- floor(1 + (seq_len(S) - 1) * (n - 1) / (S - 1) + 0.5)
  sub_spec <- spec[ok[take], , drop = FALSE]
  max_drop <- max(sub_spec[-S, , drop = FALSE] - sub_spec[-1, , drop = FALSE])
  max_range <- max(apply(sub_spec, 1, function(r) max(r) - min(r)))
  target <- max(1.5 * max_drop, 0.1 * max_range)
  p10 <- 10^floor(log10(target))
  sp <- data.frame(max_drop = max_drop, max_range = max_range,
                   step = (if (target / p10 <= 1) 1 else if (target / p10 <= 2) 2
                           else if (target / p10 <= 5) 5 else 10) * p10)
  o <- order(wl)
  d <- data.frame(pos = rep(seq_len(S), each = length(wl)), sample = rep(ids[ok[take]], each = length(wl)),
                  resp = rep(resp[ok[take]], each = length(wl)),
                  rank = rep(as.integer(take), each = length(wl)),
                  wavelength = rep(wl[o], S), signal = as.vector(t(sub_spec[, o, drop = FALSE])))
  d$y_offset <- (d$pos - 1) * sp$step; d$y <- d$signal + d$y_offset
}
rownames(d) <- NULL
n_used <- n_in - miss$any_field
message(sprintf(paste0("[%s mode] samples read: %d, used: %d, excluded for missing values: %d ",
                       "(%s missing in %d, spectral values missing in %d; %d values in all); wavelengths: %d"),
                toupper(MODE), n_in, n_used, miss$any_field, RESPONSE_COL, miss$resp, miss$spectrum,
                miss$n_values, miss$n_wl))

## ---- 5b. Draw (identical in both modes) -----------------------------------
ink <- nature_pal[["ink"]]
S <- max(d$pos); wl_max <- max(d$wavelength)
ends <- d[d$wavelength == wl_max, ]                     # right end of each spectrum, bottom to top
message(sprintf("Spectra shown: %d, at %s ranks %s of %d; offset step %g (largest drop between neighbours %.4f)",
                S, RESPONSE_COL, paste(ends$rank, collapse = ", "), n_used, sp$step, sp$max_drop))
dec <- 0                                                # decimals needed to show every value exactly
while (dec < 3 && any(abs(round(ends$resp, dec) - ends$resp) > 1e-9)) dec <- dec + 1
ends$label <- formatC(ends$resp, format = "f", digits = dec)
GAP <- 1                                                # mm between a line end and its label
bar_lab <- trimws(formatC(sp$step, format = "fg", digits = 1))   # scale bar = one offset step
sup_chr <- c("-" = "\u207b", "0" = "\u2070", "1" = "\u00b9", "2" = "\u00b2", "3" = "\u00b3", "4" = "\u2074",
             "5" = "\u2075", "6" = "\u2076", "7" = "\u2077", "8" = "\u2078", "9" = "\u2079")
unit_txt <- function(u) {                               # "^-1" becomes a Unicode superscript (legend)
  while (grepl("\\^-?[0-9]+", u)) {
    e <- regmatches(u, regexpr("\\^-?[0-9]+", u))
    u <- sub(e, paste(sup_chr[strsplit(substring(e, 2), "")[[1]]], collapse = ""), u, fixed = TRUE)
  }
  u
}
unit_md <- function(u) {                                # "^-1" becomes a 5-pt superscript (axis)
  while (grepl("\\^-?[0-9]+", u)) {
    e <- regmatches(u, regexpr("\\^-?[0-9]+", u))
    u <- sub(e, md_sup(sub("-", "\u2212", substring(e, 2), fixed = TRUE)), u, fixed = TRUE)
  }
  u
}
ax <- nice_axis(d$wavelength)
right_mm <- GAP + max(text_width_mm(c(RESPONSE_LABEL, ends$label), NATURE$small_pt)) + 0.5
base <- ggplot(d, aes(wavelength, y, group = pos, colour = resp)) +
  geom_line(linewidth = pt_line(0.6)) +
  scale_colour_viridis_c(direction = -1, end = 0.85, guide = "none") +
  scale_x_continuous(breaks = ax$breaks, labels = label_minus(big.mark = ",")) +
  scale_y_continuous(breaks = NULL) +
  labs(x = unit_md(X_LABEL), y = paste(SIGNAL_NAME, "+ offset")) +
  theme_nature() +
  theme(axis.line.y = element_blank(), axis.ticks.y = element_blank(),
        axis.title.x = ggtext::element_markdown(size = NATURE$text_pt, colour = ink),
        axis.title.y = ggtext::element_markdown(angle = 90, size = NATURE$text_pt, colour = ink,
                                                margin = margin(r = 1, unit = "mm")),
        plot.margin = margin(1, right_mm, 1, 1, "mm"))
yl <- range(d$y) + c(-0.02, 0.02) * diff(range(d$y))
ps <- panel_size_mm(base + coord_cartesian(xlim = ax$limits, ylim = yl, expand = FALSE), W, H)
nm_mm <- diff(ax$limits) / ps$width_mm                  # x units per mm of the final figure
bar_x <- ax$limits[1] + 2 * nm_mm                       # scale bar near the top-left corner
win <- d$wavelength <= bar_x + (2 + text_width_mm(bar_lab, NATURE$small_pt)) * nm_mm
near_end <- d$wavelength >= wl_max - 8 * nm_mm          # the last 8 mm of the spectra, below the key header
for (i in 1:3) {                                        # positions in mm depend on the y range
  y_mm <- diff(yl) / ps$height_mm
  lab_y <- ends$y                                       # labels at the line ends, >= 2.4 mm apart
  for (k in seq_len(S)[-1]) lab_y[k] <- max(lab_y[k], lab_y[k - 1] + 2.4 * y_mm)
  head_y <- max(max(lab_y) + 2.6 * y_mm, max(d$y[near_end]) + 2.2 * y_mm)   # header clear of end peaks
  bar_y0 <- max(d$y[win]) + 2 * y_mm; bar_y1 <- bar_y0 + sp$step
  yl[2] <- max(range(d$y)[2] + 0.02 * diff(range(d$y)), head_y + 1.2 * y_mm, bar_y1 + y_mm)
}
txt <- function(x, y, label) annotate("text", x = x, y = y, label = label, hjust = 0, size = pt_text(NATURE$small_pt),
                                      family = FONT, colour = ink)
fig <- base +
  annotate("segment", x = bar_x, xend = bar_x, y = bar_y0, yend = bar_y1, colour = ink, linewidth = pt_line(0.75)) +
  txt(bar_x + nm_mm, (bar_y0 + bar_y1) / 2, bar_lab) +
  txt(wl_max + GAP * nm_mm, lab_y, ends$label) +
  txt(wl_max + GAP * nm_mm, head_y, RESPONSE_LABEL) +
  coord_cartesian(xlim = ax$limits, ylim = yl, expand = FALSE, clip = "off")

## ---- 5c. Check, save, source data, legend ---------------------------------
name <- paste0("fig_stacked_spectra_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
sig_col <- if (demo) "absorbance" else "signal"
out <- d; names(out)[match(c("sample", "resp", "signal"), names(out))] <- c(SAMPLE_COL, RESPONSE_COL, sig_col)
write_source(out, file.path("nature_figures", paste0(name, "_source_data.csv")))   # every plotted point
spec_tab <- data.frame(ends[, c("pos", "sample", "resp", "rank", "y_offset")], n_complete = n_used,
                       max_drop = sp$max_drop, max_range = sp$max_range, step = sp$step)
names(spec_tab)[2:3] <- c(SAMPLE_COL, RESPONSE_COL)
write_source(spec_tab, file.path("nature_figures", paste0(name, "_source_data_spectra.csv")))
# shape agreement between the shown spectra: smallest Pearson correlation over all pairs
r_min <- min(stats::cor(matrix(d$signal, ncol = S))[upper.tri(diag(S))])
en <- "\u2013"
plain <- function(s) gsub("*", "", s, fixed = TRUE)
x_unit <- if (grepl("\\(([^()]*)\\)\\s*$", X_LABEL)) sub("^.*\\(([^()]*)\\)\\s*$", "\\1", X_LABEL) else ""
x_unit <- unit_txt(x_unit)
sig_unit <- if (grepl(",", SIGNAL_NAME)) paste(trimws(sub("^[^,]*,", "", plain(SIGNAL_NAME))), "units") else
  paste(tolower(plain(SIGNAL_NAME)), "units")
wl_all <- sort(unique(d$wavelength)); dwl <- unique(round(diff(wl_all), 6))
and_list <- function(x) if (length(x) < 2) x else paste(paste(x[-length(x)], collapse = ", "), "and", x[length(x)])
span <- paste0(RESPONSE_NOUN, " ", ends$label[1], en, ends$label[S])
title <- if (r_min >= 0.95) {                           # a shared shape is claimed only when every pair has r >= 0.95
  sprintf("%s spanning %s share the same %sspectral shape.", cap1(SAMPLE_NOUN), span, if (demo) "near-infrared " else "")
} else sprintf("%s of %d %s spanning %s.", if (demo) "Near-infrared spectra" else "Spectra", S, SAMPLE_NOUN, span)
legend_txt <- paste0("Fig. | ", title, " ", plain(SIGNAL_NAME), ", ", format(min(wl_all), big.mark = ","), en,
  format(max(wl_all), big.mark = ","), if (nzchar(x_unit)) paste0(" ", x_unit),
  if (length(dwl) == 1) paste0(" in steps of ", dwl, if (nzchar(x_unit)) paste0(" ", x_unit)),
  ", of the ", S, " ", SAMPLE_NOUN, " at ranks ", and_list(ends$rank), " of the ", n_used,
  " complete samples ordered by ", RESPONSE_NOUN, " (evenly spaced ranks, ties broken by sample ID), from ",
  "lowest (bottom) to highest (top). Each spectrum is shifted up by ", bar_lab, " from the one below: the smallest 1",
  en, "2", en, "5 value at least 1.5 times the largest drop between neighbouring spectra (",
  sprintf("%.3g", sp$max_drop), ") and at least 10% of the largest spectrum range (", sprintf("%.3g", sp$max_range),
  "), so no two spectra cross. Scale bar, ", bar_lab, " ", sig_unit, ". Numbers at the right and line colour ",
  "(light, low; dark, high) give the ", RESPONSE_NOUN, ". The smallest Pearson correlation between any two of the ", S,
  " spectra shown (", choose(S, 2), " pairs) is r = ", sprintf("%.3f", floor(r_min * 1000) / 1000), ". ",
  if (miss$any_field > 0) sprintf("%d of %d samples were excluded for missing values (%s in %d, spectral values in %d). ",
                                  miss$any_field, n_in, RESPONSE_COL, miss$resp, miss$spectrum)
  else sprintf("No values were missing in the %d samples. ", n_in),
  if (demo) paste0("Data: R package pls, dataset gasoline (diffuse reflectance; Kalivas, Chemometr. Intell. Lab. Syst. 37, 255",
                   en, "259; 1997).")
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
