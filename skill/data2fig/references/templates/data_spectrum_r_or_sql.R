## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Frequency content of a signal (EEG, ECG, tremor, any evenly sampled recording):
##  a, the signal; b, its power spectrum by Welch's method, with EEG bands shaded;
##  c, the spectrogram (power at each frequency over time).
##  Demo: a SYNTHETIC EEG-like test signal (not data), 60 s at 128 Hz: eyes open, then
##  eyes closed from 30 s, when a 10 Hz alpha rhythm appears.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = the synthetic demo signal
## Your CSV: one row per sample, evenly spaced in time
TIME_COL    <- "time_s"   # time in seconds
VALUE_COL   <- "eeg_uv"   # the signal
SIGNAL_UNIT <- "\u00b5V"       # unit of the signal
SIGNAL_NAME <- NULL       # what it is, for the legend, e.g. "EEG at electrode O1"; NULL = "the signal"
WINDOW_S    <- 2          # window length in seconds for the spectrum and spectrogram (frequency resolution 1/WINDOW_S Hz)
F_MAX       <- 40         # highest frequency shown, Hz (at most half the sampling rate)
EEG_BANDS   <- TRUE       # TRUE: shade and name delta, theta, alpha and beta, and report their power
EVENT_S     <- NULL       # optional times (s) marked on a and c with dashed lines, e.g. 30 (eyes closed)

## =========================================================================
##  5. The figure: power spectrum and spectrogram. Reading and cleaning is the only
##     part that differs by MODE; then, the same in both modes: Welch's method (Hann
##     windows of WINDOW_S seconds, 50% overlap) and a short-time Fourier transform
##     (the same windows, a step of a quarter window).
##     Demo message: alpha power at 10 Hz appears when the eyes close.  (183 x 105 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
library(patchwork)
if (!requireNamespace("ggtext", quietly = TRUE)) install.packages("ggtext", repos = cran_repos())   # superscripts on the power axis
demo <- is.null(DATA_FILE)
if (demo) {
  set.seed(1); fs0 <- 128; tt <- seq(0, 60 - 1 / fs0, by = 1 / fs0); nn <- length(tt)
  pink <- { f <- c(0, seq_len(nn / 2), -rev(seq_len(nn / 2 - 1))) * fs0 / nn; z <- stats::fft(stats::rnorm(nn)); z <- z / pmax(abs(f), 0.5)^0.5
            Re(stats::fft(z, inverse = TRUE)) / nn }
  pink <- 12 * pink / stats::sd(pink)
  alpha_amp <- ifelse(tt >= 30, 1, 0.15) * (1 + 0.3 * sin(2 * pi * 0.2 * tt))
  input <- data.frame(time_s = round(tt, 6), eeg_uv = round(pink + 20 * alpha_amp * sin(2 * pi * 10 * tt + 0.3) + 3 * sin(2 * pi * 20 * tt), 4))
  TIME_COL <- "time_s"; VALUE_COL <- "eeg_uv"
  if (is.null(EVENT_S)) EVENT_S <- 30
  message("Using the built-in SYNTHETIC demo signal (not data)")
} else message("Reading data from ", normalizePath(DATA_FILE))
if (is.null(SIGNAL_NAME)) SIGNAL_NAME <- if (demo) "a synthetic EEG-like test signal (not data; eyes closed from 30 s)" else "the signal"
need_cols <- function(have) { miss <- setdiff(c(TIME_COL, VALUE_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ", paste(have, collapse = ", "),
                         "; set TIME_COL and VALUE_COL at the top; nothing was saved.") }

## ---- 5a. Read and clean (the only part that differs by MODE) -------------------------------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT CASE WHEN isnan(TRY_CAST(%1$s AS DOUBLE)) THEN NULL ELSE TRY_CAST(%1$s AS DOUBLE) END AS t,
    CASE WHEN isnan(TRY_CAST(%2$s AS DOUBLE)) THEN NULL ELSE TRY_CAST(%2$s AS DOUBLE) END AS v FROM raw_data", qi(TIME_COL), qi(VALUE_COL)))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  sig <- DBI::dbGetQuery(con, "SELECT t, v FROM obs WHERE isfinite(t) AND isfinite(v) ORDER BY t, v")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE)
  need_cols(names(raw)); n_in <- nrow(raw)
  sig <- data.frame(t = suppressWarnings(as.numeric(as.character(raw[[TIME_COL]]))), v = suppressWarnings(as.numeric(as.character(raw[[VALUE_COL]]))))
  sig <- sig[is.finite(sig$t) & is.finite(sig$v), ]; sig <- sig[order(sig$t, sig$v, method = "radix"), ]
}
rownames(sig) <- NULL
message(sprintf("[%s mode] rows read: %d; %d complete samples", toupper(MODE), n_in, nrow(sig)))
if (nrow(sig) < 64) stop("D2F-E3001: ", "Too few samples (", nrow(sig), "); nothing was saved.")
if (anyDuplicated(sig$t)) stop("D2F-E2005: ", "Two samples share a time (", sig$t[duplicated(sig$t)][1], " s); nothing was saved.")
dts <- diff(sig$t); dt <- stats::median(dts); fs <- 1 / dt
if (any(abs(dts - dt) > 0.01 * dt)) stop("D2F-E2005: ", "The samples are not evenly spaced in time (a gap or a missing value near ", sig$t[which(abs(dts - dt) > 0.01 * dt)[1]],
                                         " s); spectra need even sampling; nothing was saved.")
if (!is.numeric(WINDOW_S) || WINDOW_S <= 0) stop("D2F-E1001: ", "WINDOW_S must be a positive number of seconds; nothing was saved.")
nw <- round(WINDOW_S * fs); n <- nrow(sig)
if (nw < 16 || nw > n / 2) stop("D2F-E3001: ", "WINDOW_S gives ", nw, " samples per window at a sampling rate of ", signif(fs, 4), " Hz: it must be at least 16 samples and at most half the recording",
                                 " (is TIME_COL in seconds?); nothing was saved.")
if (stats::sd(sig$v) == 0) stop("D2F-E2005: ", "The signal is constant; it has no spectrum; nothing was saved.")
if (!is.numeric(F_MAX) || F_MAX <= 0 || F_MAX > fs / 2 + 1e-9) stop("D2F-E1001: ", "F_MAX must be above 0 and at most half the sampling rate (", signif(fs / 2, 4), " Hz); nothing was saved.")

## ---- 5b. Welch spectrum and spectrogram (same in both modes) -----------------------------------------
x <- sig$v - mean(sig$v); win <- 0.5 - 0.5 * cos(2 * pi * (0:(nw - 1)) / (nw - 1)); U <- sum(win^2)
freq <- (0:(nw %/% 2)) * fs / nw
seg_psd <- function(i0) { z <- stats::fft((x[i0 + 0:(nw - 1)] - mean(x[i0 + 0:(nw - 1)])) * win); p <- Mod(z[seq_along(freq)])^2 / (fs * U)
  p[-c(1, if (nw %% 2 == 0) length(p))] <- 2 * p[-c(1, if (nw %% 2 == 0) length(p))]; p }
starts <- seq(1, n - nw + 1, by = nw %/% 2); psd <- rowMeans(sapply(starts, seg_psd))
starts2 <- seq(1, n - nw + 1, by = max(1, nw %/% 4)); S <- sapply(starts2, seg_psd)
keep_f <- freq > 0 & freq <= F_MAX
spec <- data.frame(frequency = signif(freq[keep_f], 10), power = signif(psd[keep_f], 10))
sg <- expand.grid(f = freq[keep_f], k = seq_along(starts2)); sg$time <- sig$t[1] + (starts2[sg$k] - 1 + nw / 2) / fs
sg$db <- 10 * log10(pmax(S[cbind(match(sg$f, freq), sg$k)], 1e-30))
f_lo <- if (EEG_BANDS && F_MAX > 1) 1 else 0                      # with EEG bands, slow drifts below 1 Hz are not called the peak
peak_f <- spec$frequency[spec$frequency > f_lo][which.max(spec$power[spec$frequency > f_lo])]
bands <- data.frame(name = c("\u03b4", "\u03b8", "\u03b1", "\u03b2"), word = c("delta", "theta", "alpha", "beta"), lo = c(1, 4, 8, 13), hi = c(4, 8, 13, 30))
bands <- bands[bands$lo < F_MAX, ]; bands$hi <- pmin(bands$hi, F_MAX)
bp <- vapply(seq_len(nrow(bands)), function(i) sum(spec$power[spec$frequency >= bands$lo[i] & spec$frequency < bands$hi[i]]) * fs / nw, 0)   # power in the band = PSD x bin width
share <- 100 * bp / sum(bp)
ev <- EVENT_S[is.finite(EVENT_S) & EVENT_S > min(sig$t) & EVENT_S < max(sig$t)]

## ---- 5c. Draw ----------------------------------------------------------------------------------------
doc <- fig_spec()$target == "document"
W <- if (doc) 110 else 183; HA <- 30; HB <- if (doc) 120 else 68; num <- function(v, d = 3) as.character(signif(v, d))
ax_t <- nice_axis(range(sig$t)); ax_v <- nice_axis(sig$v, n = 4)
show <- sig[seq(1, n, by = max(1, n %/% 20000)), ]
p_a <- ggplot(show, aes(t, v)) + geom_line(colour = nature_pal[["ink"]], linewidth = pt_line(0.25)) +
  (if (length(ev)) geom_vline(xintercept = ev, colour = nature_pal[["vermillion"]], linewidth = pt_line(0.5), linetype = "22")) +
  scale_x_continuous(breaks = ax_t$breaks, limits = ax_t$limits, expand = c(0, 0)) +
  scale_y_continuous(breaks = ax_v$breaks, limits = ax_v$limits, expand = c(0, 0), labels = label_minus()) +
  labs(x = "Time (s)", y = paste0("Signal (", SIGNAL_UNIT, ")")) + theme_nature() + theme(plot.margin = margin(1, 3, 1, 1, "mm"))
pw <- spec$power[spec$power > 0]; lo10 <- floor(log10(min(pw))); hi10 <- ceiling(log10(max(pw)))
if (EEG_BANDS && nrow(bands) && log10(max(pw)) > hi10 - 0.5) hi10 <- hi10 + 1   # room for the band names above the curve
if (hi10 - lo10 > 6) lo10 <- hi10 - 6
yb <- 10^(lo10:hi10); spec_d <- spec[spec$power >= 10^lo10, ]
fb <- pretty(c(0, F_MAX)); fb <- fb[fb <= F_MAX]
p_b <- ggplot() +
  (if (EEG_BANDS && nrow(bands)) annotate("rect", xmin = bands$lo, xmax = bands$hi, ymin = 10^lo10, ymax = 10^hi10,
                                           fill = rep(c(nature_pal[["grey_pale"]], "white"), length.out = nrow(bands)), colour = NA)) +
  (if (EEG_BANDS && nrow(bands)) annotate("text", x = (bands$lo + bands$hi) / 2, y = 10^(hi10 - 0.25), label = bands$name, size = NATURE$small_pt / .pt,
                                           family = FONT, colour = nature_pal[["ink"]])) +
  geom_line(data = spec_d, aes(frequency, power), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
  scale_x_continuous(breaks = fb, limits = c(0, F_MAX), expand = c(0, 0)) +
  scale_y_log10(breaks = yb, limits = range(yb), expand = c(0, 0), labels = if (lo10 >= -3 && hi10 <= 4) format(yb, scientific = FALSE, drop0trailing = TRUE, trim = TRUE) else
                paste0("10", md_sup(sub("-", "\u2212", as.character(lo10:hi10))))) +
  labs(x = "Frequency (Hz)", y = paste0("Power (", SIGNAL_UNIT, "\u00b2/Hz)")) + theme_nature() +
  theme(plot.margin = margin(1, 3, 1, 1, "mm"), axis.text.y = ggtext::element_markdown(size = NATURE$small_pt, colour = nature_pal[["ink"]]))
zl <- stats::quantile(sg$db, c(0.02, 1), names = FALSE); zl[1] <- floor(zl[1] / 5) * 5; zl[2] <- ceiling(zl[2] / 5) * 5
sg$db_c <- pmin(pmax(sg$db, zl[1]), zl[2]); zb <- pretty(zl, 4); zb <- zb[zb >= zl[1] & zb <= zl[2]]
tlim <- range(sg$time) + c(-1, 1) * 0.501 * max(1, nw %/% 4) / fs   # half a step beyond the first and last window centres
p_c <- ggplot(sg, aes(time, f, fill = db_c)) + geom_raster(interpolate = FALSE) +
  (if (length(ev)) geom_vline(xintercept = ev, colour = "white", linewidth = pt_line(0.5), linetype = "22")) +
  scale_fill_viridis_c(option = "viridis", end = 0.9, limits = zl, breaks = zb, name = "Power (dB)",
                       guide = guide_colourbar(theme = theme(legend.key.width = grid::unit(2, "mm"), legend.key.height = grid::unit(22, "mm")))) +
  scale_x_continuous(breaks = ax_t$breaks[ax_t$breaks >= tlim[1] & ax_t$breaks <= tlim[2]], limits = tlim, expand = c(0, 0)) +
  scale_y_continuous(breaks = fb[fb >= 0.499 * freq[2]], limits = c(0.499 * freq[2], F_MAX + 0.501 * freq[2]), expand = c(0, 0)) +
  labs(x = "Time (s)", y = "Frequency (Hz)") + theme_nature() +
  theme(legend.position = "right", legend.title.position = "top", legend.title = element_text(margin = margin(b = 2, unit = "mm")), plot.margin = margin(1, 1, 1, 1, "mm"))
fig <- (if (doc) p_a / p_b / p_c + plot_layout(heights = c(HA, HB / 2, HB / 2)) else p_a / (p_b | p_c) + plot_layout(heights = c(HA, HB))) &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))
if (!doc) fig[[2]] <- fig[[2]] + plot_layout(widths = c(1, 1.6))
fig <- fig + plot_annotation(tag_levels = "a")
H <- HA + HB

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_spectrum_", MODE)
nature_check(list(p_a, p_b, p_c), W, H)
save_nature(fig, name, W, H)
write_source(sig, file.path("nature_figures", paste0(name, "_source_data_signal.csv")))
write_source(spec, file.path("nature_figures", paste0(name, "_source_data_spectrum.csv")))
write_source(data.frame(time = signif(sg$time, 10), frequency = signif(sg$f, 10), power_db = signif(sg$db, 6)), file.path("nature_figures", paste0(name, "_source_data_spectrogram.csv")))
band_txt <- if (EEG_BANDS && nrow(bands)) paste0("; shaded bands ", paste0(bands$word, " (", bands$name, ", ", bands$lo, "\u2013", bands$hi, " Hz) ", num(share, 2), "%", collapse = ", "),
                                                 " of the power from ", bands$lo[1], " to ", max(bands$hi), " Hz") else ""
legend_txt <- paste0("Fig. | Frequency content of ", SIGNAL_NAME, ", ", num(n * dt, 4), " s sampled at ", num(fs, 4), " Hz. ",
  "a, The signal", if (length(ev)) paste0("; dashed line", if (length(ev) > 1) "s", " at ", paste(num(ev), collapse = ", "), " s") else "", ". ",
  "b, Power spectral density by Welch's method: Hann windows of ", num(WINDOW_S), " s (", nw, " samples) overlapping by half, ", length(starts),
  " windows averaged, frequency resolution ", num(fs / nw), " Hz; peak at ", num(peak_f), " Hz", band_txt, ". ",
  "c, Spectrogram: power in each window (the same ", num(WINDOW_S), " s Hann windows, moved in steps of ", num(max(1, nw %/% 4) / fs), " s), in decibels; colours are clipped at the 2nd percentile. ",
  "A spectrum describes the whole recording; changes over time show only in c.", if (n > 20000) paste0(" Panel a draws every ", n %/% 20000, "th sample; the analysis uses all of them.") else "",
  if (n_in > n) paste0(" ", n_in - n, " of ", n_in, if (n_in - n == 1) " rows was" else " rows were", " excluded for a missing or non-numeric value.") else "",
  if (demo) " The demo is synthetic (pink noise, a 10 Hz rhythm that grows at 30 s and a weak 20 Hz component), made by the script to show the method; it is not a recording." else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
