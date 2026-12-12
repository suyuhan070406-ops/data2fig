## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's faithful data)
## Your CSV: one row per observation, with at least this column (other columns are ignored)
VALUE_COL   <- "eruptions"  # the measured value: numbers, in the unit named in VALUE_LABEL
## Wording and binning (NULL = the demo wording, or worked out from your data)
VALUE_LABEL <- NULL         # x-axis title with its unit, e.g. "Rooms per dwelling" or "Home value ($1,000)"
UNIT        <- NULL         # unit of the values for the legend, e.g. "min"; NULL = taken from the brackets in VALUE_LABEL
ROW_NOUN    <- NULL         # what one row is, plural, e.g. "census tracts"; used in the y-axis title and legend
BIN         <- NULL         # bin width in the unit of the values; NULL = Freedman-Diaconis width rounded to 1, 2, 2.5 or 5 x 10^k


## =========================================================================
##  5. The figure: the distribution of one measured value, as a histogram with
##     a kernel density estimate scaled to counts per bin. Demo message: Old
##     Faithful eruptions are either short (about 2 min) or long (about
##     4.5 min). Bins are counted in SQL in SQL mode.              (89 x 55 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(eruptions = datasets::faithful$eruptions)
  VALUE_COL <- "eruptions"
  message("Using the built-in demo data: datasets::faithful")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
lc1 <- function(s) if (grepl("^[A-Z][a-z]", s)) paste0(tolower(substring(s, 1, 1)), substring(s, 2)) else s
if (is.null(VALUE_LABEL)) VALUE_LABEL <- if (demo) "Eruption duration (min)" else cap1(VALUE_COL)
if (is.null(UNIT)) UNIT <- if (grepl("\\(([^()]*)\\)$", VALUE_LABEL)) sub(".*\\(([^()]*)\\)$", "\\1", VALUE_LABEL) else ""
if (is.null(ROW_NOUN)) ROW_NOUN <- if (demo) "eruptions" else "observations"
check_col <- function(have) if (!VALUE_COL %in% have)
  stop("D2F-E2001: ", "Column '", VALUE_COL, "' is not in the data. The data have: ", paste(have, collapse = ", "),
       ". Set VALUE_COL at the top of the script.")
not_numbers <- function() stop("D2F-E2002: ", "Column '", VALUE_COL, "' must hold numbers; it holds text or nothing.")

# Bin width and anchor, worked out from the values (identical in both modes). Width: BIN,
# or the Freedman-Diaconis width rounded to 1, 2, 2.5 or 5 x 10^k (one step narrower when
# that keeps values heaped at round numbers off the bin edges), kept a whole multiple of
# the recording unit. Bin centres sit on multiples of the width, so heaped values fall at
# bin centres; if values would still lie on an edge, the edges move half a recording unit
# down so that every value lies inside one bin.
choose_bins <- function(x, bin = NULL) {
  span <- diff(range(x)); if (span == 0) span <- max(abs(x[1]), 1)
  res <- 0                                                  # recording unit, e.g. 0.1 for one decimal
  for (d in 0:8) if (all(abs(x * 10^d - round(x * 10^d)) < 1e-6)) { res <- 10^-d; break }
  edges_hit <- function(w, a = -w / 2) { u <- (x - a) / w; sum(abs(u - round(u)) < 1e-9) }
  unit_mult <- function(w) if (res > 0) res * max(1, round(w / res)) else w
  if (is.null(bin)) {
    h <- 2 * stats::IQR(x) / length(x)^(1 / 3)
    if (!is.finite(h) || h <= 0) h <- span / 20
    h <- min(max(h, span / 60), span / 6)                   # about 6 to 60 bins
    ladder <- as.vector(outer(c(1, 2, 2.5, 5), 10^(floor(log10(h)) + (-1:1))))
    i <- which.min(abs(log(ladder / h)))
    bin <- unit_mult(ladder[i]); narrower <- unit_mult(ladder[i - 1])
    if (edges_hit(bin) > 0 && narrower < bin && span / narrower <= 60 && edges_hit(narrower) == 0) bin <- narrower
  }
  a <- -bin / 2; on_edge <- edges_hit(bin, a)
  if (on_edge > 0 && res > 0 && res < bin) { a <- a - res / 2; on_edge <- edges_hit(bin, a) }
  list(bin = bin, a = a, res = res, on_edge = on_edge)
}
sql_num <- function(v) sprintf("CAST('%.17g' AS DOUBLE)", v)   # the exact same double in SQL

## ---- 5a. Read, count missing values and bin (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_col(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  v <- as.character(DBI::dbQuoteIdentifier(con, VALUE_COL))
  if (!is.numeric(DBI::dbGetQuery(con, sprintf("SELECT %s AS v FROM raw_data LIMIT 0", v))$v)) not_numbers()
  cnt <- DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(%s) AS na FROM raw_data", v))
  x <- DBI::dbGetQuery(con, sprintf("SELECT CAST(%1$s AS DOUBLE) AS x FROM raw_data
                                     WHERE %1$s IS NOT NULL ORDER BY x", v))$x
  if (length(x) < 5) stop("D2F-E3001: ", "At least 5 values are needed for a histogram; found ", length(x), ".")
  bn <- choose_bins(x, BIN)
  counts <- DBI::dbGetQuery(con, sprintf("
    SELECT CAST(FLOOR((CAST(%1$s AS DOUBLE) - %2$s) / %3$s) AS BIGINT) AS k, COUNT(*) AS n
    FROM raw_data WHERE %1$s IS NOT NULL GROUP BY k ORDER BY k", v, sql_num(bn$a), sql_num(bn$bin)))
  DBI::dbDisconnect(con, shutdown = TRUE)
  n_in <- cnt$n_in; na <- cnt$na
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_col(names(raw))
  if (!is.numeric(raw[[VALUE_COL]])) not_numbers()
  n_in <- nrow(raw); na <- sum(is.na(raw[[VALUE_COL]]))
  x <- sort(as.numeric(raw[[VALUE_COL]][!is.na(raw[[VALUE_COL]])]))
  if (length(x) < 5) stop("D2F-E3001: ", "At least 5 values are needed for a histogram; found ", length(x), ".")
  bn <- choose_bins(x, BIN)
  k <- floor((x - bn$a) / bn$bin)
  counts <- data.frame(k = sort(unique(k)), n = as.vector(table(k)))
}
message(sprintf("[%s mode] rows read: %d; missing %s in %d; %d rows excluded; %d used",
                toupper(MODE), n_in, VALUE_COL, na, n_in - length(x), length(x)))

## ---- 5b. Bins, density scaled to counts, draw (identical in both modes) ------
n <- length(x); bin <- bn$bin
ks <- seq(min(counts$k), max(counts$k))                       # every bin, empty ones included
bins <- data.frame(lo = bn$a + ks * bin, n = 0L)
bins$hi <- bins$lo + bin; bins$centre <- bins$lo + bin / 2
bins$n[match(counts$k, ks)] <- as.integer(counts$n)
message(sprintf("Bins: width %g, %d bins; %d values lie exactly on a bin edge", bin, nrow(bins), bn$on_edge))
bw_name <- "Sheather\u2013Jones"
bw <- tryCatch(stats::bw.SJ(x), error = function(e) NULL)
if (is.null(bw)) { bw <- stats::bw.nrd0(x); bw_name <- "Silverman rule-of-thumb" }
ax_x <- nice_axis(c(bins$lo, bins$hi))
if (min(ax_x$breaks) > min(bins$lo) || max(ax_x$breaks) < max(bins$hi))   # the axis must end at labelled ticks
  ax_x <- nice_axis(c(bins$lo, bins$hi), max_over = 0.15)
d <- stats::density(x, bw = bw, kernel = "gaussian", n = 512,
                    from = max(ax_x$limits[1], min(x) - 3 * bw), to = min(ax_x$limits[2], max(x) + 3 * bw))
dens <- data.frame(x = d$x, density = d$y, count_per_bin = d$y * n * bin)   # same units as the bars
pk <- which(diff(sign(diff(dens$density))) < 0) + 1           # local maxima of the density ...
pk <- pk[dens$density[pk] >= 0.1 * max(dens$density)]         # ... at least a tenth of the highest
modes <- integer(0)
for (i in pk) {                                               # merge maxima without a clear dip between
  j <- modes[length(modes)]
  if (!length(modes) || min(dens$density[j:i]) < 0.9 * min(dens$density[c(i, j)])) modes <- c(modes, i)
  else if (dens$density[i] > dens$density[j]) modes[length(modes)] <- i
}
ax_y <- nice_axis(c(bins$n, dens$count_per_bin), include_zero = TRUE)
fig <- ggplot() +
  geom_rect(data = bins[bins$n > 0, ], aes(xmin = lo, xmax = hi, ymin = 0, ymax = n),
            fill = tint(nature_pal[["blue"]], 0.45), colour = "white", linewidth = pt_line(0.25)) +
  geom_line(data = dens, aes(x, count_per_bin), colour = nature_pal[["ink"]], linewidth = pt_line(0.75)) +
  scale_x_continuous(breaks = ax_x$breaks, limits = ax_x$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_y$breaks, limits = ax_y$limits, expand = c(0, 0)) +
  labs(x = VALUE_LABEL, y = paste(cap1(ROW_NOUN), "per bin")) +
  theme_nature() + theme(plot.margin = margin(1.5, 3, 1, 1, "mm"))

## ---- 5c. Check, save, source data, legend ---------------------------------
name <- paste0("fig_histogram_density_", MODE)
nature_check(fig, 89, 55)
save_nature(fig, name, 89, 55)
write_source(bins[, c("lo", "hi", "centre", "n")], file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(dens, file.path("nature_figures", paste0(name, "_source_data_density.csv")))
write_source(data.frame(quantity = c("values used", "bin width", paste0("bandwidth (", bw_name, ", Gaussian kernel)"),
                                     if (length(modes)) paste("local maximum", seq_along(modes))),
                        value = c(n, bin, bw, dens$x[modes])),
             file.path("nature_figures", paste0(name, "_source_data_kde.csv")))
us <- if (nzchar(UNIT)) paste0(" ", UNIT) else ""
num <- function(v, dg) sub("^-", "\u2212", formatC(v, format = "f", digits = dg))
wid <- function(v) sub("^-", "\u2212", trimws(formatC(v, format = "fg", digits = 6)))
dg <- max(0, -floor(log10(bw)))                               # report positions to the bandwidth's precision
and_list <- function(s) if (length(s) < 3) paste(s, collapse = " and ") else
  paste0(paste(s[-length(s)], collapse = ", "), " and ", s[length(s)])
anchor_txt <- if (bn$a == -bin / 2) paste0("centred on multiples of ", wid(bin), us) else
  paste0("with edges at ", paste(wid(bins$lo[1:min(3, nrow(bins))]), collapse = ", "), us,
         " and so on, between recorded values, so that no value lies on an edge")
edge_txt <- if (bn$on_edge > 0) sprintf(" %d values lying exactly on a bin edge are counted in the bin above.",
                                         bn$on_edge) else ""
mode_txt <- if (length(modes) == 1) paste0(", with its maximum at ", num(dens$x[modes], dg), us) else
  if (length(modes) > 1) paste0(", with local maxima at ", and_list(num(dens$x[modes], dg)), us) else ""
legend_txt <- paste0("Fig. | Distribution of ", lc1(sub(" \\([^)]*\\)$", "", VALUE_LABEL)), ". ",
  "Bars show the number of ", ROW_NOUN, " in bins of width ", wid(bin), us, ", ", anchor_txt, " (", n, " ",
  ROW_NOUN, ").", edge_txt, " The line is a Gaussian kernel density estimate (", bw_name, " bandwidth ",
  num(bw, dg + 1), us, ") scaled to counts per bin (density \u00d7 ", n, " \u00d7 ", wid(bin), ")", mode_txt, ".",
  if (n_in > n) sprintf(" %d rows with a missing value were excluded.", n_in - n) else "",
  if (demo) paste0(" Data: R dataset faithful (Old Faithful geyser, Yellowstone National Park; H\u00e4rdle, ",
                   "Smoothing Techniques with Implementation in S, Springer; 1991).")
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
