# Grades the benchmark runs. Usage (from the repository root): Rscript benchmark/grade.R
#
# For every task in benchmark/tasks.csv and both arms (skill = Claude with the data2fig skill,
# plain = Claude without it), copies ONLY the arm's figure.R and the data file into an empty
# folder, runs `Rscript --vanilla figure.R` there and scores the result with code:
#   runs    the script exits without error and saves at least one PDF;
#   nature  the PDF passes the arm-neutral audit tools/audit_pdf.R (89 or 183 mm wide and at most
#           170 mm tall, Arial or Helvetica embedded as TrueType, every word 5-7 pt, no overlapping
#           words, editable text). The audit is independent of data2fig's kit.
# The judgement only a person can make (is the statistical unit right, are excluded rows reported)
# is in benchmark/review.csv, filled in by reading each script; it is merged in here.
# Writes results/benchmark.csv and results/benchmark.md with the commit, the R version and the date.

source("tools/audit_pdf.R")
tasks <- read.csv("benchmark/tasks.csv", stringsAsFactors = FALSE)
review <- if (file.exists("benchmark/review.csv")) read.csv("benchmark/review.csv", stringsAsFactors = FALSE) else NULL
commit <- tryCatch(system2("git", c("rev-parse", "--short", "HEAD"), stdout = TRUE), error = function(e) "unknown")
rows <- list()
for (k in seq_len(nrow(tasks))) for (arm in c("skill", "plain")) {
  t <- tasks[k, ]; src <- file.path("benchmark/runs", t$id, arm, "figure.R")
  row <- data.frame(task = t$id, arm = arm, script = file.exists(src), lines = NA, runs = FALSE, seconds = NA,
                    n_pdf = 0, width_mm = NA, height_mm = NA, sizes_pt = NA, fonts = NA, nature = FALSE, failed = "",
                    stringsAsFactors = FALSE)
  if (row$script) {
    row$lines <- length(readLines(src, warn = FALSE))
    d <- tempfile("bench_"); dir.create(d)
    file.copy(src, d); file.copy(file.path("benchmark/data", t$data), d)
    owd <- setwd(d); t0 <- Sys.time()
    out <- suppressWarnings(system2("Rscript", c("--vanilla", "figure.R"), stdout = TRUE, stderr = TRUE, timeout = 900))
    row$seconds <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1); setwd(owd)
    st <- attr(out, "status"); st <- if (is.null(st)) 0L else st
    pdfs <- list.files(d, pattern = "\\.pdf$", recursive = TRUE, full.names = TRUE)
    pdfs <- pdfs[!grepl("Rplots\\.pdf$", pdfs)]
    row$n_pdf <- length(pdfs); row$runs <- st == 0 && length(pdfs) > 0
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
res <- do.call(rbind, rows)
if (!is.null(review)) res <- merge(res, review, by = c("task", "arm"), all.x = TRUE, sort = FALSE)
res <- res[order(match(res$task, tasks$id), res$arm != "skill"), ]
res$solution_commit <- commit; res$r_version <- paste(R.version$major, R.version$minor, sep = ".")
dir.create("results", showWarnings = FALSE)
write.csv(res, "results/benchmark.csv", row.names = FALSE)
pct <- function(x) sprintf("%d of %d", sum(x, na.rm = TRUE), sum(!is.na(x)))
by_arm <- function(col) vapply(c("skill", "plain"), function(a) pct(res[[col]][res$arm == a]), "")
md <- c("# Benchmark: Claude with and without the data2fig skill", "",
        sprintf("Solution commit: `%s`. R %s. %s. Tasks: `benchmark/tasks.csv` (%d real datasets, one run per arm).",
                commit, res$r_version[1], format(Sys.time(), "%Y-%m-%d %H:%M %Z"), nrow(tasks)), "",
        "| criterion | with data2fig | plain Claude |", "|---|---|---|",
        sprintf("| script runs and saves a PDF | %s | %s |", by_arm("runs")[1], by_arm("runs")[2]),
        sprintf("| PDF meets Nature's format (independent audit) | %s | %s |", by_arm("nature")[1], by_arm("nature")[2]),
        if ("unit_ok" %in% names(res)) sprintf("| statistical unit right (person; the 2 tasks that test repeated measures) | %s | %s |",
          pct(res$unit_ok[res$arm == "skill"]), pct(res$unit_ok[res$arm == "plain"])),
        if ("missing_reported" %in% names(res)) sprintf("| missing or excluded rows reported (person) | %s | %s |",
          pct(res$missing_reported[res$arm == "skill"]), pct(res$missing_reported[res$arm == "plain"])),
        "", "| task | arm | runs | Nature format | failed audit items | width x height (mm) | text sizes (pt) | lines | seconds |",
        "|---|---|---|---|---|---|---|---|---|",
        sprintf("| %s | %s | %s | %s | %s | %s x %s | %s | %s | %s |", res$task, res$arm, res$runs, res$nature,
                res$failed, res$width_mm, res$height_mm, res$sizes_pt, res$lines, res$seconds))
if ("note" %in% names(res)) md <- c(md, "", "Review notes (a person read each script):", "",
                                     sprintf("- **%s, %s:** %s", res$task, res$arm, res$note)[nzchar(res$note %||% "")])
writeLines(md, "results/benchmark.md"); cat(md, sep = "\n")
