# Grades the benchmark runs. Usage (from the repository root): Rscript benchmark/grade.R [output stem]
# (default stem results/benchmark: writes results/benchmark.csv and results/benchmark.md).
#
# Runs live in benchmark/runs/<task>/<arm>/r<k>/ (arm skill = Claude told to follow the data2fig
# skill, plain = the same Claude told to write the R itself; k = repeat). For every run this script copies ONLY
# figure.R and the data file into an empty folder, runs `Rscript --vanilla figure.R` there and
# scores the result with code:
#   runs    the script exits without error and saves at least one PDF;
#   nature  the PDF passes the arm-neutral audit tools/audit_pdf.R (89 or 183 mm wide and at most
#           170 mm tall, Arial or Helvetica embedded as TrueType, every word 5-7 pt, no overlapping
#           words, editable text). The audit is independent of data2fig's kit.
# Cost comes from benchmark/usage.csv: the tokens and wall time the agent harness reported for each run.
# The judgement code cannot make (is the statistical unit right, are excluded rows reported) is in
# benchmark/review.csv, filled in by reading each script; it is merged in here.
# Writes <stem>.csv and <stem>.md with the commit, the R version, the system, whether R's cairo
# devices work there (scripts that ask for cairo_pdf fall back to pdf() without it), and the date.

stem <- commandArgs(TRUE)[1]; if (is.na(stem)) stem <- "results/benchmark"
`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a
source("tools/audit_pdf.R")
tasks <- read.csv("benchmark/tasks.csv", stringsAsFactors = FALSE)
usage <- read.csv("benchmark/usage.csv", stringsAsFactors = FALSE)
review <- if (file.exists("benchmark/review.csv")) read.csv("benchmark/review.csv", stringsAsFactors = FALSE) else NULL
commit <- tryCatch(system2("git", c("rev-parse", "--short", "HEAD"), stdout = TRUE), error = function(e) "unknown")
rows <- list()
for (k in seq_len(nrow(tasks))) for (arm in c("skill", "plain")) {
  t <- tasks[k, ]
  reps <- sort(list.files(file.path("benchmark/runs", t$id, arm), pattern = "^r[0-9]+$"))
  for (rp in reps) {
    rd <- file.path("benchmark/runs", t$id, arm, rp); src <- file.path(rd, "figure.R")
    row <- data.frame(task = t$id, arm = arm, rep = as.integer(sub("^r", "", rp)), script = file.exists(src),
                      lines = NA, runs = FALSE, n_pdf = 0, width_mm = NA, height_mm = NA, sizes_pt = NA,
                      fonts = NA, nature = FALSE, failed = "", stop_reason = "", agent_minutes = NA,
                      tokens = NA, stringsAsFactors = FALSE)
    u <- usage[usage$task == t$id & usage$arm == arm & usage$rep == row$rep, ]
    if (nrow(u) == 1) { row$tokens <- u$tokens; row$agent_minutes <- round(u$duration_ms / 60000, 2) }
    if (row$script) {
      row$lines <- length(readLines(src, warn = FALSE))
      d <- tempfile("bench_"); dir.create(d)
      file.copy(src, d); file.copy(file.path("benchmark/data", t$data), d)
      owd <- setwd(d)
      out <- suppressWarnings(system2("Rscript", c("--vanilla", "figure.R"), stdout = TRUE, stderr = TRUE, timeout = 900))
      setwd(owd)
      st <- attr(out, "status"); st <- if (is.null(st)) 0L else st
      pdfs <- list.files(d, pattern = "\\.pdf$", recursive = TRUE, full.names = TRUE)
      pdfs <- pdfs[!grepl("Rplots\\.pdf$|_text_only\\.pdf$", pdfs)]
      row$n_pdf <- length(pdfs); row$runs <- st == 0 && length(pdfs) > 0
      if (st != 0) {   # why the script stopped: the error lines (data2fig error codes) or the last line it printed
        why <- grep("D2F-E[0-9]+|Error|FAIL", out, value = TRUE)
        row$stop_reason <- substr(paste(utils::tail(if (length(why)) why else out, 3), collapse = " / "), 1, 400)
      }
      if (length(pdfs)) {
        a <- audit_pdf(pdfs[which.max(file.size(pdfs))])   # the main figure: the largest PDF
        row$width_mm <- a$width_mm; row$height_mm <- a$height_mm; row$sizes_pt <- a$sizes_pt; row$fonts <- a$fonts
        checks <- c(size = a$S2_size, font = a$S3_family, embedded = a$S4_embedded_truetype,
                    text_5_7pt = a$S5_text_5_7pt, no_overlap = a$S6_no_overlap, editable = a$S7_editable_text)
        row$nature <- row$runs && all(checks)
        row$failed <- paste(names(checks)[!checks], collapse = ", ")
      } else row$failed <- if (st != 0) "script stopped" else "no PDF"
    } else row$failed <- "no script"
    rows[[length(rows) + 1]] <- row
  }
}
res <- do.call(rbind, rows)
if (!is.null(review)) res <- merge(res, review, by = c("task", "arm", "rep"), all.x = TRUE, sort = FALSE)
res <- res[order(match(res$task, tasks$id), res$arm != "skill", res$rep), ]
res$solution_commit <- commit; res$r_version <- paste(R.version$major, R.version$minor, sep = ".")
dir.create(dirname(stem), showWarnings = FALSE, recursive = TRUE)
cairo_ok <- isTRUE(tryCatch({ f <- tempfile(fileext = ".pdf"); grDevices::cairo_pdf(f); grDevices::dev.off(); file.exists(f) },
                             error = function(e) FALSE, warning = function(w) FALSE))
write.csv(res, paste0(stem, ".csv"), row.names = FALSE)

arms <- c("skill", "plain")
pct <- function(x) sprintf("%d of %d", sum(x, na.rm = TRUE), sum(!is.na(x)))
row_of <- function(label, col) sprintf("| %s | %s | %s |", label,
  pct(res[[col]][res$arm == "skill"]), pct(res[[col]][res$arm == "plain"]))
mean_of <- function(col, f = "%.0f") vapply(arms, function(a) sprintf(f, mean(res[[col]][res$arm == a], na.rm = TRUE)), "")
emb_ok <- function(r) r$runs & !grepl("size|font|text_5_7pt|no_overlap|editable", r$failed)
res$nature_but_embedding <- emb_ok(res)
n_rep <- max(res$rep)
md <- c("# Benchmark: Claude with and without the data2fig skill", "",
        sprintf("Solution commit: `%s`. R %s on %s; cairo devices %s. Graded %s. Tasks: `benchmark/tasks.csv` (%d real datasets), %d runs per task and arm.",
                commit, res$r_version[1], paste(Sys.info()[["sysname"]], Sys.info()[["release"]]),
                if (cairo_ok) "work" else "do not work (scripts that ask for cairo_pdf fall back to pdf())",
                format(Sys.time(), "%Y-%m-%d %H:%M %Z"), nrow(tasks), n_rep), "",
        "| criterion | with data2fig | plain Claude |", "|---|---|---|",
        row_of("script runs and saves a PDF", "runs"),
        row_of("PDF meets Nature's format (independent audit)", "nature"),
        row_of("... if embedded fonts were not required", "nature_but_embedding"),
        if ("unit_ok" %in% names(res)) row_of("statistical unit right (repeated-measures tasks)", "unit_ok"),
        if ("missing_reported" %in% names(res)) row_of("excluded rows reported (airquality)", "missing_reported"),
        sprintf("| tokens per run (mean, as the agent harness reports them) | %s | %s |", mean_of("tokens")[1], mean_of("tokens")[2]),
        sprintf("| agent minutes per run (mean) | %s | %s |", mean_of("agent_minutes", "%.2f")[1], mean_of("agent_minutes", "%.2f")[2]),
        sprintf("| script lines (mean) | %s | %s |", mean_of("lines")[1], mean_of("lines")[2]),
        "", "Per task (passes of the independent audit out of the runs):", "",
        "| task | with data2fig | plain Claude |", "|---|---|---|",
        vapply(tasks$id, function(id) sprintf("| %s | %s | %s |", id,
          pct(res$nature[res$task == id & res$arm == "skill"]), pct(res$nature[res$task == id & res$arm == "plain"])), ""),
        "", "| task | arm | rep | runs | Nature format | failed audit items | width x height (mm) | text sizes (pt) | lines | tokens | minutes |",
        "|---|---|---|---|---|---|---|---|---|---|---|",
        sprintf("| %s | %s | %d | %s | %s | %s | %s x %s | %s | %s | %s | %s |", res$task, res$arm, res$rep, res$runs,
                res$nature, res$failed, res$width_mm, res$height_mm, res$sizes_pt, res$lines, res$tokens, res$agent_minutes))
if ("note" %in% names(res)) {
  keep <- !is.na(res$note) & nzchar(res$note)
  stopped <- nzchar(res$stop_reason)
  if (any(stopped)) md <- c(md, "", "Why a script stopped (from its own output):", "",
                            sprintf("- **%s, %s, run %d:** `%s`", res$task[stopped], res$arm[stopped], res$rep[stopped],
                                    gsub("`", "'", res$stop_reason[stopped])))
  md <- c(md, "", "Review notes (from reading each script):", "",
          sprintf("- **%s, %s, run %d:** %s", res$task[keep], res$arm[keep], res$rep[keep], res$note[keep]))
}
writeLines(md, paste0(stem, ".md")); cat(md, sep = "\n")
