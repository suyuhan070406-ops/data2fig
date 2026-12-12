## ===========================================================================
##  data2fig command-line tool. Run it from a terminal (macOS, Linux or Windows):
##
##    Rscript data2fig.R doctor                     is this computer ready? (R, packages, Arial, PDF device)
##    Rscript data2fig.R verify SCRIPT.R [...]      is the script's kit references/kit.R unchanged, with no
##                                                  kit function or rule redefined elsewhere in the script?
##    Rscript data2fig.R audit FIGURE.pdf [...]     check finished PDFs with the trusted kit, outside the
##                                                  script that made them (works on a PDF from any tool)
##    Rscript data2fig.R render SCRIPT.R [DATA_FILE] [--out DIR]
##                                                  verify, run the script in an empty temporary folder,
##                                                  audit its PDFs, and only then copy the files to DIR
##                                                  (default nature_figures)
##    Rscript data2fig.R reproduce SCRIPT.R PROVENANCE.json [DATA_FILE]
##                                                  run the script again and compare with the saved figure
##
##  Exit status: 0 everything passed; 1 a check failed (the message starts with its D2F code,
##  explained in references/error-codes.md); 2 the command was not understood.
## ===========================================================================
args <- commandArgs(trailingOnly = TRUE)
self <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
skill_dir <- normalizePath(file.path(dirname(self), ".."), mustWork = FALSE)
kit_path <- file.path(skill_dir, "references", "kit.R")

usage <- function() {
  l <- readLines(self, warn = FALSE)
  cat(sub("^##( {1,2}|$)", "", l[2:17]), sep = "\n")
  quit(status = 2)
}
say <- function(...) cat(..., "\n", sep = "")
fail <- function(code, ...) { say("D2F-", code, ": ", ...); quit(status = 1) }
row <- function(item, verdict, detail = "") say(sprintf("  %-34s %-6s %s", item, verdict, detail))

## ---- verify: the kit is unchanged and nothing redefines it --------------------
# The checks live in the kit, so a script whose kit was edited, or whose settings or
# Section 5 redefine a kit function or rule (say NATURE$min_pt), could pass while
# breaking a rule. fmt_p only formats P values, so a figure may define its own.
KIT_RULES <- c("NATURE", "DOC", "NATURE_FONT_RE", "FONT", "nature_pal", "nature_series",
               "MINUS", "cvd_matrix", "UNITLESS", "KIT_VERSION", "UNIT_ID_RE")
verify_problems <- function(script) {
  k <- readLines(kit_path, warn = FALSE)
  s <- sub("\r$", "", readLines(script, warn = FALSE))
  st <- grep("^##  Nature figure kit for R", s)[1]
  if (is.na(st)) return(c("E5001", paste0(basename(script), " has no data2fig kit.")))
  st <- st - 1L
  span <- st:(st + length(k) - 1L)
  if (max(span) > length(s) || !identical(s[span], k))
    return(c("E5001", paste0("the kit inside ", basename(script), " differs from references/kit.R. Rebuild ",
                             "the script with assemble.sh and change only the settings header or Section 5.")))
  fns <- sub(" *<-.*", "", grep("^[A-Za-z_.][A-Za-z0-9_.]* *<- *function", k, value = TRUE))
  nm <- setdiff(unique(c(fns, KIT_RULES)), "fmt_p")
  alt <- paste(gsub(".", "\\.", nm, fixed = TRUE), collapse = "|")
  pat <- paste0("^\\s*(", alt, ")\\s*(<<?-|=[^=]|(\\$|\\[)[^#]*<<?-)|assign\\(\\s*[\"'](", alt, ")[\"']")
  out <- setdiff(seq_along(s), span)
  hit <- out[grepl(pat, s[out], perl = TRUE)]
  if (length(hit))
    return(c("E5002", paste0("these lines redefine a kit function or rule, so the checks would no longer hold:\n",
                             paste0("  line ", head(hit, 5), ": ", trimws(s[head(hit, 5)]), collapse = "\n"))))
  NULL
}
cmd_verify <- function(scripts) {
  miss <- scripts[!file.exists(scripts)]
  if (length(miss)) fail("E2003", "no file at ", paste(miss, collapse = ", "), ".")
  ps <- lapply(scripts, verify_problems)
  bad <- !vapply(ps, is.null, logical(1))
  for (i in which(bad)) say("D2F-", ps[[i]][1], ": ", ps[[i]][2])
  if (any(bad)) quit(status = 1)
  say("Kit check: PASS (", length(scripts), " script(s): kit unchanged; no kit function or rule redefined).")
}

## ---- doctor: is this computer ready? -------------------------------------------
CORE <- c("ggplot2", "patchwork", "ggtext", "scales", "systemfonts", "ragg", "svglite", "pdftools",
          "farver", "rlang", "isoband", "DBI", "duckdb", "beeswarm", "png", "tiff", "jpeg")
cmd_doctor <- function() {
  bad <- 0L
  say("data2fig doctor")
  rv <- getRversion()
  if (rv < "4.1.0") { row("R version", "FAIL", paste0(rv, ": D2F-E6002, data2fig needs R 4.1 or later")); bad <- bad + 1L }
  else row("R version", "PASS", paste0(rv, if (rv < "4.5.0") " (the penguins demo data need R 4.5, or the palmerpenguins package)"))
  have <- vapply(CORE, requireNamespace, logical(1), quietly = TRUE)
  if (all(have)) row("Packages every script uses", "PASS", paste(length(CORE), "installed"))
  else { row("Packages every script uses", "WARN", paste0("missing: ", paste(CORE[!have], collapse = ", "),
             " (D2F-E6002; run setup.R, or let the first script install them, which needs the internet)")) }
  if (requireNamespace("systemfonts", quietly = TRUE)) {
    fam <- unique(systemfonts::system_fonts()$family)
    ok <- any(c("Arial", "Helvetica") %in% fam)
    if (ok) row("Arial or Helvetica", "PASS", paste(intersect(c("Arial", "Helvetica"), fam), collapse = ", "))
    else { row("Arial or Helvetica", "FAIL", if (file.exists("/.dockerenv") || dir.exists("/opt/data2fig"))
                 "D2F-E6001: not in this container; mount your Arial read-only: -v <folder with arial.ttf>:/usr/share/fonts/host:ro"
               else "D2F-E6001: not installed; on Linux install ttf-mscorefonts-installer"); bad <- bad + 1L }
  } else { row("Arial or Helvetica", "WARN", "cannot tell without systemfonts") }
  row("PDF device that embeds fonts", "PASS",
      if (isTRUE(capabilities("cairo"))) "cairo_pdf" else "the kit's fallback device (R's pdf with embedded fonts)")
  if (file.access(".", 2) == 0) row("This folder is writable", "PASS", normalizePath("."))
  else { row("This folder is writable", "FAIL", "the figures are written into nature_figures/ here"); bad <- bad + 1L }
  row("Kit", if (file.exists(kit_path)) "PASS" else "FAIL", kit_path)
  if (!file.exists(kit_path)) bad <- bad + 1L
  say(if (bad) paste(bad, "problem(s): fix the FAIL rows above.") else "Ready: scripts can draw and check figures here.")
  quit(status = if (bad) 1 else 0)
}

## ---- audit: check finished PDFs with the trusted kit -------------------------------
load_kit <- function() {
  e <- new.env(parent = globalenv())
  suppressMessages(sys.source(kit_path, envir = e))
  e
}
read_provenance <- function(f) {
  l <- readLines(f, warn = FALSE, encoding = "UTF-8")
  m <- regmatches(l, regexec('^\\s*"([^"]+)": "([^"]*)"', l))
  kv <- do.call(rbind, lapply(m[lengths(m) == 3], function(x) x[2:3]))
  list(get = function(k) { v <- kv[kv[, 1] == k, 2]; if (length(v)) v[1] else NA_character_ },
       files = kv[grepl("^(sha256|md5):", kv[, 2]) & kv[, 1] != "hash", , drop = FALSE],
       data_hash = { v <- kv[kv[, 1] == "hash", 2]; if (length(v)) v[1] else NA_character_ })
}
audit_one <- function(pdf, e) {
  problems <- character(0)
  stem <- sub("\\.pdf$", "", pdf, ignore.case = TRUE)
  prov_f <- paste0(stem, "_provenance.json")
  prov <- if (file.exists(prov_f)) read_provenance(prov_f) else NULL
  target <- if (!is.null(prov) && identical(prov$get("target"), "document")) "document" else "nature"
  assign("TARGET", target, envir = globalenv())
  sp <- e$fig_spec()
  pg <- pdftools::pdf_pagesize(pdf)[1, ]
  w <- pg$width * 25.4 / 72; h <- pg$height * 25.4 / 72
  say(basename(pdf), sprintf("  (%.1f x %.1f mm, checked as %s)", w, h, target))
  if (target == "nature") {
    ok <- (abs(w - 89) <= 0.5 || abs(w - 183) <= 0.5) && h <= 170.5
    row("Size: 89 or 183 mm wide, <= 170 mm", if (ok) "PASS" else "FAIL")
    if (!ok) problems <- c(problems, "size")
  } else {
    tb <- e$doc_size_problem(w, h, sp)
    row("Size fits the document page", if (is.null(tb)) "PASS" else "FAIL", if (!is.null(tb)) tb else "")
    if (!is.null(tb)) problems <- c(problems, "size")
  }
  a <- e$nature_audit_pdf(pdf)
  chk <- function(item, x, detail) {
    row(item, if (length(x)) "FAIL" else "PASS", if (length(x)) paste(x, collapse = ", ") else detail)
    if (length(x)) problems <<- c(problems, item)
  }
  chk("Fonts: Arial/Helvetica, embedded", a$bad_fonts, "")
  chk(sprintf("Text %g-%g pt", sp$min_pt, sp$max_pt), a$bad_sizes, paste(a$sizes_pt, collapse = "/"))
  chk("No overlapping words", a$overlaps, "")
  chk("No text cut off at the edge", a$outside, "")
  chk("Minus signs, not hyphens", a$hyphen_minus, "")
  if (!is.null(prov)) {
    fl <- prov$files
    here <- file.path(dirname(pdf), fl[, 1])
    exist <- file.exists(here)
    now <- vapply(here[exist], e$file_hash, "")
    changed <- fl[exist, 1][now != fl[exist, 2]]
    row("Files unchanged since the checks", if (length(changed)) "FAIL" else "PASS",
        if (length(changed)) paste0("D2F-E4004: ", paste(changed, collapse = ", ")) else
          paste(sum(exist), "file(s) match", basename(prov_f)))
    if (length(changed)) problems <- c(problems, "changed")
  } else row("Files unchanged since the checks", "-", "no provenance file next to the PDF")
  problems
}
cmd_audit <- function(pdfs) {
  if (!length(pdfs)) usage()
  miss <- pdfs[!file.exists(pdfs)]
  if (length(miss)) fail("E2003", "no file at ", paste(miss, collapse = ", "), ".")
  e <- load_kit()
  res <- lapply(pdfs, audit_one, e = e)
  bad <- basename(pdfs)[lengths(res) > 0]
  if (length(bad)) fail(if (all(unlist(res) == "changed")) "E4004" else "E4002",
                        "the independent audit fails for ", paste(bad, collapse = ", "), " (see the FAIL rows above).")
  say("Independent audit: PASS (", length(pdfs), " PDF file(s)).")
}

## ---- render: verify, run in an empty folder, audit, then copy ----------------------
run_script <- function(script, data = NULL) {
  p <- verify_problems(script)
  if (!is.null(p)) fail(p[1], p[2])
  say("Kit check: PASS")
  run <- tempfile("data2fig_run_"); dir.create(run)
  file.copy(script, file.path(run, "figure.R"))
  if (!is.null(data)) {
    if (!file.exists(data)) fail("E2003", "no file at ", data, ".")
    file.copy(data, run)
  }
  old <- setwd(run); on.exit(setwd(old))
  st <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", "figure.R"))
  setwd(old); on.exit()
  if (st != 0) fail("E4000", "the script stopped (the reason is above; a data2fig message starts with its ",
                    "D2F code). Nothing was copied.")
  figs <- file.path(run, "nature_figures")
  if (!dir.exists(figs) || !length(list.files(figs, "\\.pdf$")))
    fail("E4000", "the script ran but saved no figure. Nothing was copied.")
  figs
}
cmd_render <- function(a) {
  out <- "nature_figures"
  i <- match("--out", a)
  if (!is.na(i)) { out <- a[i + 1]; a <- a[-c(i, i + 1)] }
  if (!length(a) || is.na(out)) usage()
  figs <- run_script(a[1], if (length(a) > 1) a[2])
  say("Script checks: PASS")
  pdfs <- list.files(figs, "\\.pdf$", full.names = TRUE)
  e <- load_kit()
  bad <- unlist(lapply(pdfs, function(p) { r <- audit_one(p, e); if (length(r)) basename(p) }))
  if (length(bad)) fail("E4002", "the independent audit fails for ", paste(bad, collapse = ", "),
                        ". Nothing was copied.")
  dir.create(out, showWarnings = FALSE, recursive = TRUE)
  ok <- file.copy(list.files(figs, full.names = TRUE), out, overwrite = TRUE)
  if (!all(ok)) fail("E9001", "could not copy every file into ", out, ".")
  say("")
  say("Kit unchanged ............................ PASS")
  say("Figure rules (script checks + PDF audit) . PASS")
  say("Statistics and study design .............. REVIEW BY A PERSON")
  say("  data2fig checks how the figure is drawn, not whether the test suits the design: read the")
  say("  legend (n, what one point is, the test, excluded rows) before you use the figure.")
  say("Files copied to ", normalizePath(out), " only after every check passed.")
}

## ---- reproduce: run again and compare with the saved figure --------------------------
cmd_reproduce <- function(a) {
  if (length(a) < 2) usage()
  script <- a[1]; prov_f <- a[2]; data <- if (length(a) > 2) a[3]
  if (!file.exists(prov_f)) fail("E2003", "no file at ", prov_f, ".")
  prov <- read_provenance(prov_f)
  e <- load_kit()
  say("Recorded: kit ", prov$get("data2fig_kit"), ", ", prov$get("r_version"), ", ggplot2 ",
      prov$get("ggplot2"), "; this computer: kit ", e$KIT_VERSION, ", ", R.version.string, ", ggplot2 ",
      as.character(utils::packageVersion("ggplot2")))
  if (!is.null(data)) {
    same <- identical(e$file_hash(data), prov$data_hash)
    row("Data file is the recorded one", if (same) "PASS" else "FAIL", if (!same) "D2F-E4005: its hash differs" else "")
    if (!same) fail("E4005", "the data file is not the one the figure was made from.")
  }
  figs <- run_script(script, data)
  orig <- dirname(prov_f)
  stem <- sub("_provenance\\.json$", "", basename(prov_f))
  want <- list.files(orig, paste0("^", gsub("([.()+])", "\\\\\\1", stem), "(\\.svg|_source_data.*\\.csv)$"))
  differ <- character(0)
  for (f in want) {
    new <- file.path(figs, f)
    same <- file.exists(new) && identical(unname(tools::md5sum(new)), unname(tools::md5sum(file.path(orig, f))))
    row(f, if (same) "SAME" else "DIFFERS")
    if (!same) differ <- c(differ, f)
  }
  say("(PDF, PNG and TIFF files hold a creation time or depend on the font renderer, so the SVG and the")
  say(" source data are what is compared.)")
  if (!length(want)) fail("E4005", "no SVG or source data next to ", prov_f, " to compare with.")
  if (length(differ)) fail("E4005", "the rerun differs from the saved figure: ", paste(differ, collapse = ", "),
                           ". Different R or package versions can cause this.")
  say("Reproduced: the SVG and source data are byte-identical to the saved ones.")
}

## ---- dispatch ---------------------------------------------------------------------
if (!length(args)) usage()
switch(args[1],
       doctor = cmd_doctor(),
       verify = if (length(args) >= 2) cmd_verify(args[-1]) else usage(),
       audit = cmd_audit(args[-1]),
       render = cmd_render(args[-1]),
       reproduce = cmd_reproduce(args[-1]),
       usage())
