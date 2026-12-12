# Mutation test of the kit's checks. Usage (from the repository root):
#   Rscript tools/mutation_test.R [cores]
#
# Question it answers: if one rule of the kit were switched off, would the test suite notice?
# For every rule below, a copy of the repository gets a kit with that one rule disabled
# (the rule always reports PASS, or one line of the rendered-PDF audit is emptied), is
# rebuilt with build.sh, and runs the cases listed in tests/broken/expected_rules.csv: figures
# broken on purpose, each of which must be blocked BY the rules listed for it, and a correct
# figure on which the soft rules must WARN. The mutant is KILLED if any case now fails (a
# broken figure is saved, or is stopped only by another layer, or a warning is missing); it
# SURVIVES if every case still passes, which means no test needs that rule.
# A first run with no mutation must pass every case, or the result means nothing.
# The repository itself is never changed. Writes results/mutation.csv and results/mutation.md,
# each naming the commit, the cases and the R version.

args <- commandArgs(trailingOnly = TRUE)
cores <- if (length(args)) as.integer(args[1]) else max(1L, min(6L, parallel::detectCores() - 2L))
repo <- normalizePath(".")
git <- function(...) tryCatch(suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE)),
                              error = function(e) character())
commit <- git("rev-parse", "--short", "HEAD")
commit <- if (length(commit) == 1) paste0(commit, if (length(git("status", "--porcelain"))) "-dirty" else "") else "unknown"
files <- git("ls-files")
files <- files[!grepl("^(gallery|results)/", files) & file.exists(files)]
kit <- paste(readLines("src/kit.R", warn = FALSE), collapse = "\n")

# the cases: those with expected rules (tools/rule_signatures.R names the line each rule prints)
source("tools/rule_signatures.R")
expected <- read.csv("tests/broken/expected_rules.csv", stringsAsFactors = FALSE)
cases <- read.csv("tests/cases.csv", stringsAsFactors = FALSE, na.strings = "")
cases <- cases[cases$id %in% expected$id, ]
cases_csv <- tempfile(fileext = ".csv"); write.csv(cases, cases_csv, row.names = FALSE, na = "")

# ---- the mutants ----
ADD <- "  add <- function(check, ok, detail, soft = FALSE) {\n"
rule <- function(name) list(id = paste("nature_check:", name), layer = "nature_check (before drawing)",
                            from = ADD, to = paste0(ADD, sprintf("    if (identical(check, \"%s\")) ok <- TRUE\n", name)))
AUD <- "  audit <- nature_audit_pdf(tmp, words_pdf = marks$text_pdf)\n"
OUT <- "  audit$outside <- unique(c(audit$outside, words_cut_off(tmp, render_pdf_wide(g, width_mm, height_mm))))\n"
audit <- function(what, label, at = AUD) list(id = paste("PDF audit:", label), layer = "save_nature (rendered PDF)",
                                              from = at, to = paste0(at, sprintf("  audit$%s <- character()\n", what)))
MUTANTS <- c(
  lapply(CHECK_RULES, rule),
  list(audit("bad_fonts", "fonts"), audit("bad_sizes", "text sizes"), audit("overlaps", "text overlaps"),
       audit("outside", "text cut off at the edge", OUT), audit("hyphen_minus", "hyphen as minus"),
       list(id = "PDF audit: text over lines or marks", layer = "save_nature (rendered PDF)",
            from = "  crossed <- marks$crossed\n", to = "  crossed <- character()\n"),
       list(id = "font gate (kit refuses to draw without Arial)", layer = "kit, before drawing",
            from = "  if (fu$ok) return(invisible())\n", to = "  return(invisible())\n"),
       list(id = "data fidelity (source data against your file)", layer = "write_source (after saving)",
            from = "  if (length(extra) || sum(gone) != said) {\n", to = "  if (FALSE) {\n"),
       list(id = "assumption checks (normality, equal variances)", layer = "kit section 12 (reported)",
            from = "  r <- if (!is.null(fit)) stats::residuals(fit) else resid\n", to = "  return(invisible(character()))\n"),
       list(id = "document size limit", layer = "save_nature (document mode)",
            from = "    too_big <- doc_size_problem(width_mm, height_mm, sp)\n    if (!is.null(too_big)) stop(",
            to = "    too_big <- NULL\n    if (!is.null(too_big)) stop(")))
for (m in MUTANTS) {
  n <- lengths(regmatches(kit, gregexpr(m$from, kit, fixed = TRUE)))
  if (n != 1) stop("D2F-E9002: mutant '", m$id, "' does not apply (its anchor occurs ", n, " times in src/kit.R)")
}
MUTANTS <- c(list(list(id = "none (unchanged kit)", layer = "-", from = "", to = "")), MUTANTS)

run_mutant <- function(m) {
  dir <- tempfile("mutant_"); dir.create(dir)
  for (f in files) { dir.create(file.path(dir, dirname(f)), recursive = TRUE, showWarnings = FALSE)
                     file.copy(f, file.path(dir, f)) }
  if (nzchar(m$from)) writeLines(sub(m$from, m$to, kit, fixed = TRUE), file.path(dir, "src/kit.R"))
  owd <- setwd(dir); on.exit({ setwd(owd); unlink(dir, recursive = TRUE) })
  system2("sh", "build.sh", stdout = FALSE, stderr = FALSE)   # its kit check may complain; the cases still run
  system2("Rscript", c("tools/run_tests.R", cases_csv, "mutant"), stdout = FALSE, stderr = FALSE)
  r <- tryCatch(read.csv("results/mutant.csv", stringsAsFactors = FALSE), error = function(e) NULL)
  if (is.null(r)) return(data.frame(mutant = m$id, layer = m$layer, status = "ERROR", caught_by = "the test run failed"))
  saved <- r$id[!startsWith(r$verdict, "PASS")]   # a blocked case passes as "PASS (blocked)"
  status <- if (m$layer == "-") (if (length(saved)) "BASELINE FAILS" else "baseline: every case passes")
            else if (length(saved)) "KILLED" else "SURVIVED"
  data.frame(mutant = m$id, layer = m$layer, status = status,
             caught_by = if (length(saved)) paste(sub("^broken_", "", saved), collapse = ", ") else "-")
}

t0 <- Sys.time()
res <- do.call(rbind, parallel::mclapply(MUTANTS, run_mutant, mc.cores = cores, mc.preschedule = FALSE))
mins <- round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
res$solution_commit <- commit; res$r_version <- paste(R.version$major, R.version$minor, sep = ".")
dir.create("results", showWarnings = FALSE)
write.csv(res, "results/mutation.csv", row.names = FALSE)
k <- sum(res$status == "KILLED"); s <- sum(res$status == "SURVIVED"); e <- sum(res$status == "ERROR")
md <- c("# Mutation test of the kit's checks", "",
        sprintf("Solution commit: `%s`. Cases: the %d in `tests/broken/expected_rules.csv`. R %s. %s, %g min.",
                commit, nrow(cases), res$r_version[1], format(Sys.time(), "%Y-%m-%d %H:%M %Z"), mins), "",
        sprintf("%d of %d mutants killed, %d survived%s. Baseline: %s.", k, k + s + e, s,
                if (e) sprintf(", %d errors", e) else "", res$status[1]), "",
        "A mutant is one rule switched off. KILLED: a case now fails (a broken figure is saved or stopped only by",
        "another rule, or a warning is missing), so a test needs that rule. SURVIVED: every case still passes.",
        "", "| mutant | layer | status | cases that noticed |", "|---|---|---|---|",
        sprintf("| %s | %s | %s | %s |", res$mutant, res$layer, res$status, res$caught_by))
writeLines(md, "results/mutation.md")
cat(md, sep = "\n")
if (res$status[1] != "baseline: every case passes" || e || s) quit(status = 1)
