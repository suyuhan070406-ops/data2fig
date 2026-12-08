## =========================================================================
##  Excel to CSV for data2fig: the figure scripts read CSV files. This script turns each
##  sheet of an Excel workbook (.xlsx or .xls) into a UTF-8 CSV next to it, checks the
##  layout the figure scripts need (one header row, one row per observation) and prints
##  the DATA_FILE line to paste into a figure script.
##  Paste the WHOLE script into RStudio, set the three lines below and press Source.
## =========================================================================
EXCEL_FILE <- "my_data.xlsx"  # path to your workbook, e.g. "~/Desktop/results.xlsx" (on Windows use / not \)
SHEET      <- NULL            # NULL = every sheet; or a sheet name ("Sheet1") or number (1)
SKIP       <- 0               # rows above the header row to skip (e.g. 1 if row 1 is a title)

## ---- nothing to change below -----------------------------------------------------------------
if (!requireNamespace("readxl", quietly = TRUE)) install.packages("readxl", repos = (function(r) if (is.null(r) || !nzchar(r[1]) || r[1] == "@CRAN@") "https://cloud.r-project.org" else r)(getOption("repos")))
if (!file.exists(EXCEL_FILE)) stop("No file at ", EXCEL_FILE, " (working directory: ", getwd(), "); set EXCEL_FILE to the full path; nothing was written.")
if (!grepl("\\.(xlsx|xlsm|xls)$", EXCEL_FILE, ignore.case = TRUE)) stop("EXCEL_FILE must end in .xlsx, .xlsm or .xls; nothing was written.")
sheets <- readxl::excel_sheets(EXCEL_FILE)
use <- if (is.null(SHEET)) sheets else if (is.numeric(SHEET)) sheets[SHEET] else SHEET
if (anyNA(use) || !all(use %in% sheets)) stop("Sheet not found. The workbook has: ", paste(sheets, collapse = ", "), "; nothing was written.")
base <- sub("\\.(xlsx|xlsm|xls)$", "", EXCEL_FILE, ignore.case = TRUE)
safe <- function(s) gsub("[^A-Za-z0-9_-]+", "_", s)
for (sh in use) {
  tb <- readxl::read_excel(EXCEL_FILE, sheet = sh, skip = SKIP, .name_repair = "minimal", guess_max = 10000)
  d <- as.data.frame(tb, stringsAsFactors = FALSE); names(d) <- names(tb)        # keep the names exactly as in the sheet
  notes <- character()
  keep_c <- vapply(d, function(v) !all(is.na(v) | (is.character(v) & trimws(v) == "")), TRUE)
  keep_r <- if (ncol(d)) rowSums(!(is.na(d) | as.matrix(as.data.frame(lapply(d, function(v) is.character(v) & trimws(v) == ""))))) > 0 else logical()
  if (sum(!keep_c)) notes <- c(notes, paste(sum(!keep_c), "empty column(s) removed"))
  if (sum(!keep_r)) notes <- c(notes, paste(sum(!keep_r), "empty row(s) removed"))
  nm_all <- names(d); d <- d[keep_r, keep_c, drop = FALSE]; names(d) <- nm_all[keep_c]   # subsetting would rename repeated names
  if (!nrow(d) || !ncol(d)) { message("Sheet '", sh, "': empty, skipped."); next }
  nm <- names(d); blank <- !nzchar(trimws(nm))
  if (sum(blank) >= max(1, ncol(d) - 1)) notes <- c(notes, "the header row is mostly empty: if row 1 is a title, set SKIP <- 1 (or more) and run again")
  if (any(blank)) { nm[blank] <- paste0("column_", which(blank)); notes <- c(notes, paste0("unnamed column(s) named ", paste(nm[blank], collapse = ", "))) }
  if (anyDuplicated(nm)) { nm <- make.unique(nm, sep = "_"); notes <- c(notes, "repeated column names made unique (e.g. x, x_1)") }
  names(d) <- nm
  for (j in seq_along(d)) {                                          # dates as ISO text; flag numbers stored as text
    v <- d[[j]]
    if (inherits(v, c("POSIXct", "Date"))) d[[j]] <- if (all(is.na(v) | format(v, "%H:%M:%S") == "00:00:00")) format(v, "%Y-%m-%d") else format(v, "%Y-%m-%d %H:%M:%S")
    if (is.character(v)) { num <- suppressWarnings(as.numeric(v)); bad <- v[!is.na(v) & nzchar(trimws(v)) & is.na(num)]
      if (length(bad) && mean(!is.na(num[!is.na(v)])) > 0.5) notes <- c(notes, paste0("column '", nm[j], "' is mostly numbers but has text such as '", bad[1],
        "' (", length(bad), " cell(s)); those cells will be read as missing")) }
  }
  out <- paste0(base, if (length(use) > 1 || !is.null(SHEET)) paste0("_", safe(sh)) else "", ".csv")
  utils::write.csv(d, out, row.names = FALSE, na = "", fileEncoding = "UTF-8")
  message("\nSheet '", sh, "' -> ", normalizePath(out), "\n  ", nrow(d), " rows x ", ncol(d), " columns: ", paste(nm, collapse = ", "),
          if (length(notes)) paste0("\n  Notes: ", paste(notes, collapse = "; ")) else "",
          "\n  Paste into a figure script:  DATA_FILE <- \"", normalizePath(out, winslash = "/"), "\"")
}
