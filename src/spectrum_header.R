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
