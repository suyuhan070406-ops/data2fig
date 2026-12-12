# Test runner. Usage (from the repository root):
#   Rscript tools/run_tests.R [tests/cases.csv] [results-name]
#
# For every case (and every mode listed for it) the runner copies ONLY the script and
# its data files into an empty folder, runs `Rscript --vanilla` there, and records:
# exit status, time, files written, the arm-neutral PDF audit (tools/audit_pdf.R),
# and for R/SQL pairs whether the source data and SVG are identical.
# Cases expected to be "blocked" pass only if the script stops and writes no figure;
# "needs_input" (templates without demo data) pass only if the script stops, says it has
# no demo data and writes nothing.
# Cases whose id starts with "doc_" are document-mode figures (TARGET <- "document"):
# for them S2 and S5 use the document bounds (up to 165 x 230 mm, text 8-11 pt with
# panel letters at 11 pt bold) instead of Nature's (89/183 mm, 5-7 pt); the column
# names stay the same. Nothing changes for any other case.
# Writes results/<results-name>.csv and .md (default: results/results.*). Both record
# where the run came from: the solution commit (git rev-parse --short HEAD, plus "-dirty"
# if the working tree had changes when the run started), the cases file, the R version
# and the date (a header line in the .md; columns solution_commit, cases_file, r_version
# and run_date at the end of the .csv). Use a new results-name for a new experiment, so
# no earlier result is overwritten.

args <- commandArgs(trailingOnly = TRUE)
cases_file <- if (length(args)) args[1] else "tests/cases.csv"
out_name <- if (length(args) > 1) args[2] else "results"
# Provenance, read before any case runs (so files the run writes do not count as changes).
git_out <- function(...) tryCatch(suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE)),
                                  error = function(e) character())
run_commit <- git_out("rev-parse", "--short", "HEAD")
run_commit <- if (length(run_commit) == 1 && nzchar(run_commit))
  paste0(run_commit, if (length(git_out("status", "--porcelain"))) "-dirty" else "") else "unknown (not a git checkout)"
run_cases <- normalizePath(cases_file, mustWork = FALSE); repo_dir <- normalizePath(getwd())
run_cases <- if (startsWith(run_cases, paste0(repo_dir, "/"))) substring(run_cases, nchar(repo_dir) + 2) else basename(cases_file)
run_date <- format(Sys.time(), "%Y-%m-%d %H:%M %Z")
source("tools/audit_pdf.R")
source("tools/rule_signatures.R")
# the rules each figure broken on purpose must be blocked BY (and the soft rules that must WARN):
# a figure stopped by some other rule, or a rule that no longer reports, fails the case
expected_rules <- if (file.exists("tests/broken/expected_rules.csv"))
  read.csv("tests/broken/expected_rules.csv", stringsAsFactors = FALSE) else data.frame(id = character(), rules = character())
cases <- read.csv(cases_file, stringsAsFactors = FALSE, na.strings = "")
dir.create("results", showWarnings = FALSE)
rows <- list(); runs <- list()

# Document bounds for doc_ cases (the kit's DOC list: default DOC_WIDTH_MM 165 mm,
# at most 230 mm tall, every word 8-11 pt; panel letters are 11 pt and fall inside).
doc_bounds <- function(a, pdf, tol_mm = 0.5, tol_pt = 0.05) {
  sz <- as.data.frame(pdftools::pdf_data(pdf, font_info = TRUE)[[1]])$font_size
  a$S2_size <- a$width_mm <= 165 + tol_mm && a$height_mm <= 230 + tol_mm
  a$S5_text_5_7pt <- length(sz) > 0 && all(sz >= 8 - tol_pt & sz <= 11 + tol_pt)
  a
}

run_one <- function(case, mode) {
  tmp <- tempfile("case_"); dir.create(tmp)
  src <- readLines(case$script, warn = FALSE)
  if (!is.na(mode)) src <- sub('^MODE +<- +"[a-z]+"', sprintf('MODE      <- "%s"', mode), src)
  writeLines(src, file.path(tmp, "script.R"))
  if (!is.na(case$data)) for (d in strsplit(case$data, ";")[[1]]) file.copy(d, tmp)
  owd <- setwd(tmp); on.exit(setwd(owd))
  t0 <- Sys.time()
  out <- suppressWarnings(system2("Rscript", c("--vanilla", "script.R"),
                                  stdout = TRUE, stderr = TRUE, timeout = 900))
  secs <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  status <- attr(out, "status"); if (is.null(status)) status <- 0L
  pdfs <- list.files(tmp, pattern = "\\.pdf$", recursive = TRUE, full.names = TRUE)
  pdfs <- pdfs[!grepl("Rplots\\.pdf$", pdfs)]
  list(dir = tmp, status = status, secs = secs, log = out, pdfs = pdfs,
       csvs = sort(list.files(file.path(tmp, "nature_figures"), pattern = "source_data.*\\.csv$", full.names = TRUE)),
       svgs = sort(list.files(file.path(tmp, "nature_figures"), pattern = "\\.svg$", full.names = TRUE)))
}

for (k in seq_len(nrow(cases))) {
  case <- cases[k, ]
  modes <- if (is.na(case$modes)) NA_character_ else strsplit(case$modes, ";")[[1]]
  for (m in modes) {
    cat(sprintf("[%s%s] running ...\n", case$id, if (is.na(m)) "" else paste0(" / ", m)))
    r <- run_one(case, m)
    runs[[paste(case$id, m)]] <- r
    src_chars <- utf8ToInt(paste(readLines(case$script, warn = FALSE, encoding = "UTF-8"), collapse = "\n"))
    base <- data.frame(id = case$id, mode = ifelse(is.na(m), "-", m), expect = case$expect,
                       exit = r$status, seconds = r$secs, n_pdf = length(r$pdfs),
                       non_ascii = sum(src_chars > 127), stringsAsFactors = FALSE)
    wl <- grep("\\sWARN\\s", r$log, value = TRUE)
    base$check_warnings <- paste(unique(trimws(sub("\\s+WARN\\s.*$", "", wl))), collapse = "; ")
    if (length(r$pdfs)) {
      a <- audit_pdf(r$pdfs[1])
      if (startsWith(case$id, "doc_")) a <- doc_bounds(a, r$pdfs[1])
      # the figure must have the width the request asked for
      if (!is.na(case$width_mm)) a$S2_size <- a$S2_size && abs(a$width_mm - case$width_mm) <= 0.5
      row <- cbind(base, a)
    } else {
      row <- base
    }
    reasons <- "fails the Nature spec|fails the audit|nothing was saved"
    if (startsWith(case$id, "doc_")) reasons <- paste0(reasons, "|fails the document spec|Nothing was saved")
    stopped_with_reason <- any(grepl(reasons, r$log))
    row$verdict <- if (case$expect == "blocked") {
      if (r$status != 0 && length(r$pdfs) == 0 && stopped_with_reason) "PASS (blocked)" else "FAIL (not blocked)"
    } else if (case$expect == "needs_input") {
      # a template without demo data must stop, say it has no demo data, and write nothing
      said <- any(grepl("no demo data", r$log))
      if (r$status != 0 && length(r$pdfs) == 0 && said) "PASS (stops, asks for files)" else "FAIL (did not stop cleanly)"
    } else {
      ok <- r$status == 0 && length(r$pdfs) > 0 &&
        isTRUE(row$S2_size) && isTRUE(row$S3_family) && isTRUE(row$S4_embedded_truetype) &&
        isTRUE(row$S5_text_5_7pt) && isTRUE(row$S6_no_overlap) && isTRUE(row$S7_editable_text)
      if (ok) "PASS" else "FAIL"
    }
    want <- expected_rules$rules[expected_rules$id == case$id]
    if (length(want) && startsWith(row$verdict, "PASS")) {
      missing <- setdiff(strsplit(want, ";")[[1]], rules_fired(r$log))
      if (length(missing)) row$verdict <- paste0("FAIL (rule did not report: ", paste(missing, collapse = ", "), ")")
    }
    if (!startsWith(row$verdict, "PASS"))
      writeLines(r$log, file.path("results", sprintf("%s_%s.log", case$id, ifelse(is.na(m), "run", m))))
    rows[[length(rows) + 1]] <- row
  }
  # R = SQL: identical source data and identical SVG
  if (!all(is.na(modes)) && all(c("sql", "r") %in% modes)) {
    a <- runs[[paste(case$id, "sql")]]; b <- runs[[paste(case$id, "r")]]
    same_csv <- length(a$csvs) > 0 && length(a$csvs) == length(b$csvs) &&
      all(mapply(function(x, y) isTRUE(all.equal(read.csv(x), read.csv(y), tolerance = 1e-12)), a$csvs, b$csvs))
    same_svg <- length(a$svgs) > 0 && length(a$svgs) == length(b$svgs) &&
      all(mapply(function(x, y) identical(readBin(x, "raw", file.size(x)), readBin(y, "raw", file.size(y))), a$svgs, b$svgs))
    rows[[length(rows) + 1]] <- data.frame(id = case$id, mode = "sql = r", expect = "identical",
                                           exit = NA, seconds = NA, n_pdf = NA,
                                           verdict = if (same_csv && same_svg) "PASS" else
                                             sprintf("FAIL (csv %s, svg %s)", same_csv, same_svg),
                                           stringsAsFactors = FALSE)
  }
}

all_cols <- unique(unlist(lapply(rows, names)))
res <- do.call(rbind, lapply(rows, function(r) { r[setdiff(all_cols, names(r))] <- NA; r[all_cols] }))
prov <- data.frame(solution_commit = run_commit, cases_file = run_cases,
                   r_version = as.character(getRversion()), run_date = run_date, stringsAsFactors = FALSE)
write.csv(cbind(res, prov[rep(1, nrow(res)), , drop = FALSE], row.names = NULL),
          file.path("results", paste0(out_name, ".csv")), row.names = FALSE)

show <- c("id", "mode", "expect", "verdict", "exit", "seconds", "non_ascii", "width_mm", "height_mm",
          "sizes_pt", "S2_size", "S3_family", "S4_embedded_truetype", "S5_text_5_7pt", "S6_no_overlap")
show <- intersect(show, names(res))
md <- c(sprintf("# Test results (%s, R %s)", format(Sys.time(), "%Y-%m-%d %H:%M"), getRversion()), "",
        sprintf("Solution commit: `%s`. Cases file: `%s`. R %s. Run started %s.",
                run_commit, run_cases, getRversion(), run_date), "",
        sprintf("%d of %d checks pass.", sum(grepl("^PASS", res$verdict)), nrow(res)), "",
        paste0("| ", paste(show, collapse = " | "), " |"),
        paste0("|", paste(rep("---", length(show)), collapse = "|"), "|"),
        apply(res[show], 1, function(x) paste0("| ", paste(ifelse(is.na(x), "", x), collapse = " | "), " |")))
writeLines(md, file.path("results", paste0(out_name, ".md")))
cat(md, sep = "\n")
quit(status = if (all(grepl("^PASS", res$verdict))) 0 else 1)
