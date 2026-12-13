# Changelog

## v2.5.1 (2026-12-13)

- Benchmark repeated: three runs per task and arm (48 runs), with the same request text in both arms, graded on
  macOS and on Linux (new manual workflow `benchmark.yml`). The skill arm passed the independent PDF audit
  24 of 24 times on macOS and 23 of 24 on Linux; the plain arm 0 of 24 (19 of 24 without the embedded-font item).
  Both arms handled repeated measurements correctly every time; only the skill arm reported excluded rows. The
  first, one-run version moves to `benchmark/pilot/`. `grade.R` grades every repeat, records the system and
  whether R's cairo devices work there, and records why a script stopped.
- Fix found by the benchmark: a `ggtext::geom_richtext()` label written without `family = FONT` fell back to the
  system's "sans", which is Nimbus Sans on Linux, so the PDF audit refused the figure there although it passed on
  macOS. The kit now gives ggtext's `GeomRichText` and `GeomTextBox` the kit font by default, SKILL.md asks for
  `family = FONT` on hand-written ggtext layers, and the edge case `edge_richtext_family` covers it.
- Kit version 2.5.1.

## v2.5.0 (2026-12-12)

- Test assumptions and multiple comparisons (kit section 12): `check_assumptions()` tests the residuals for
  normality (Shapiro-Wilk) and, with groups, the variances for equality (Brown-Forsythe, skipped for Welch's test);
  `p_family()` adjusts several P values that answer one question (Holm by default) and records it. What they find
  is appended to the legend ("Checks of the test assumptions") and written to the provenance record as
  `statistics_checks`. They report and never block: whether a departure matters is a person's call. Used in the
  paired-slopes, xy-errorbars (with its Holm-adjusted Welch tests), SuperPlot, time-course, qPCR, grouped-bars and
  dose-response templates. On the demo data they flag the paired differences of the sleep data (Shapiro-Wilk
  P = 0.033) and unequal variances in the warpbreaks bars (Brown-Forsythe P = 0.023).
- The test suite checks that the paired-slopes example reports its assumption check, and the mutation test has a
  mutant that switches the checks off.
- Kit version 2.5.0.

## v2.4.0 (2026-12-12)

- Data fidelity (kit section 11): the figure code is written freely, so the kit now checks its result against the
  user's file on its own. Every source-data table whose columns are all columns of the file (one row per
  observation) must hold only rows of the file, with the same values, and every complete row of the file, unless
  the script states why rows are left out with `exclude_rows(n, "reason")`. Otherwise the script stops with
  D2F-E4006 and the figure's files are removed. The result (passed, or why a table was not compared) goes into the
  provenance record as `data_fidelity`. New tests: `broken_fidelity_dropped` (rows quietly left out),
  `broken_fidelity_changed` (values rescaled), `edge_fidelity_declared` (rows left out with a stated reason);
  the mutation test has a mutant for the check.
- Published Docker image: `ghcr.io/suyuhan070406-ops/data2fig` (`latest`, and a version tag per release), built and
  checked by the docker workflow. It holds no Arial (its licence allows installing, not redistributing): mount your
  own font folder read-only at `/usr/share/fonts/host`; `doctor` says so inside a container. `docker build
  --build-arg WITH_ARIAL=no` builds the same variant; a plain local build still installs Arial.
- Benchmark on real data (`benchmark/`): 8 requests on published datasets (Cars93, veteran, anorexia, airquality,
  Orthodont, CO2, cats, Loblolly), each answered by a fresh Claude agent with the skill and one without it, graded by
  rerunning every script in an empty folder and auditing its PDF with the arm-neutral `tools/audit_pdf.R`, plus a
  person's reading of each script. Scripts ran 8 of 8 in both arms; the audit passed 8 of 8 skill figures and 0 of 8
  plain ones (4 of 8 without the embedded-font item); both arms handled repeated measurements correctly; only the
  skill arm reported excluded rows. One run per arm; limits in `benchmark/README.md`; `results/benchmark.md`.
- Independent user trial: protocol and standards (`docs/user-trial.md`), a GitHub issue form (Trial report), and
  `results/user-trials.md`, empty until reports arrive.
- Kit version 2.4.0.

## v2.3.0 (2026-12-12)

- The experimental-unit guard (`UNIT_COL`, D2F-E3003) now covers every template that tests groups of rows: also
  scatter with regression (x and y averaged per unit), x-y error bars (a unit in both levels of the pair stops:
  a paired design), grouped bars, and Michaelis-Menten (technical replicates of one preparation at one
  concentration are averaged; a preparation may span concentrations but not states). qPCR, time course, paired
  slopes and SuperPlot already name their unit (biological replicate, individual, subject).
- `unit_guard()` takes several value columns and a `between` argument; its messages count distinct units.
- New tests: `byod_units_scatter`, `byod_units_xy`, `byod_units_bars`, `byod_units_mm` (each R and SQL identical)
  and `byod_units_mm_stop`.
- Kit version 2.3.0.

## v2.2.0 (2026-12-12)

- Experimental unit (pseudo-replication guard): the box-points, raincloud and dose-response templates take
  `UNIT_COL`. When several rows come from one animal, person or culture (3 mice x 100 cells), the rows of each unit
  are averaged, so the test and n count units, not rows; `UNIT_COL <- "none"` confirms that every row is
  independent. If `UNIT_COL` is not set and a column named like an ID repeats inside a group, the script stops with
  D2F-E3003 and says what to set; a unit found in more than one group (a paired or repeated design) stops too. The
  kit function `unit_guard()` does this for hand-written figures; SKILL.md tells Claude to ask for the unit. New tests:
  `byod_units_stop`, `byod_units_means` (R and SQL identical), `byod_units_paired`.
- Mutation test `tools/mutation_test.R`: switches off each of the kit's 25 rules in turn (in a copy of the
  repository) and runs the figures broken on purpose. The first run noticed only 12 of 24 mutants: a broken figure
  was still stopped by the other checking layer, and eight rules had no test at all. Now each broken figure must be
  stopped by the rule listed for it in `tests/broken/expected_rules.csv` (checked by `tools/run_tests.R` on every
  run), and new cases cover the missing rules: `too_tall` (Height), `doc_save_too_wide` (document size limit without
  the check table), `grob_tiny_text` (the PDF audit's text sizes), `plotmath_operator` (One typeface) and
  `edge_soft_warnings` (the four other soft rules must warn). All 25 mutants are noticed (`results/mutation.md`).
- `renv.lock`: the exact versions of the 155 packages the tests ran with (R 4.5.2), for `renv::restore()` without
  Docker.
- Kit version 2.2.0.

## v2.1.0 (2026-12-12)

- Command-line tool `skill/data2fig/scripts/data2fig.R` (macOS, Linux, Windows): `doctor` checks R, packages,
  Arial and the PDF device; `verify` refuses a script whose kit changed or that redefines a kit rule; `audit`
  checks finished PDFs with the trusted kit, outside the script that made them, and that no file changed since
  its provenance record; `render` verifies, runs the script in an empty temporary folder, audits, and copies the
  files only when everything passes, reporting the statistics as a separate item for a person to review;
  `reproduce` reruns a script and compares the SVG and source data byte for byte.
- Error codes: every stop message (794 in the kit and templates) starts with a code such as `D2F-E2001`; the
  table in `skill/data2fig/references/error-codes.md` explains each and what to do.
- Docker: `Dockerfile` with R 4.5.2, a dated package snapshot and Arial; run locked down (no network, read-only
  data, one writable folder, no root, CPU, memory and time limits; `docs/docker.md`). A GitHub Actions workflow
  builds the image and checks it.
- `assemble.sh` and `build.sh` use the command-line `verify`, so the kit check works the same everywhere.

## v2.0.2 (2026-12-12)

- Kit check: `scripts/assemble.sh --verify` refuses a script whose kit differs from `references/kit.R` or whose
  settings or Section 5 redefine a kit function or rule (such as `NATURE$min_pt`), so a script cannot pass by
  weakening its own checks. Assembling runs it; `build.sh` runs it on every built script.
- Each saved figure gets `<name>_provenance.json`: the data file's name and SHA-256 hash, the hash of each figure
  file, the R and package versions, the kit version and the time. It is written only after every check passes.
- `CITATION.cff` (GitHub's "Cite this repository"); the READMEs note that a figure script is code to read before
  running, and how to check its kit.

## v2.0.1 (2026-12-08)

- Packages install from the repository already set in R (a local mirror, Posit Package Manager), else CRAN.
- A figure's `.rds` copy (for combining panels) keeps only the values the figure uses, not the whole workspace.
- The skill joins the kit into the script with `scripts/assemble.sh` where it can run commands, instead of retyping
  about 1,750 lines; the script also checks the result is pure ASCII and can run it once in a temporary folder.
- The adapt tool now fixes every panel of a figure already joined with patchwork (sizes, colour-blind-safe palette)
  and checks the panels; before, a patchwork stopped at the check.
- Checks cover ggrepel labels; the adapt tool resizes rich-text and ggrepel labels and handles `size.unit = "pt"`.
- CSV reading: no false encoding guess when a large file is cut mid-character; separators inside quoted column
  names are ignored; `.TXT`/`.TSV` in capitals are recognised.
- Compressed tables (`.csv.gz`, `.tsv.gz`) are read, with the same separator and encoding detection.
- Survival curves order unnamed groups the same way in every locale; the scatter-regression demo falls back to the
  palmerpenguins package on R before 4.5; `build.sh` warns when the READMEs' script count no longer matches.

## v2.0 (2026-12-08)

**Figure types: 77 in 74 example scripts** (v1.0: 53 in 50; 24 new scripts).

- New data templates (R or SQL mode): Bland–Altman agreement; waterfall and swimmer plots; UpSet plot; raincloud or
  violin plot; correlation matrix; calibration of a clinical prediction model; Bayesian regression by MCMC; power
  spectrum and spectrogram; pharmacokinetics (concentration–time, AUC); network modules and hubs; persistent homology (barcode and diagram); Mapper graph;
  spatial point pattern (Voronoi, Ripley's L); several curves with bands in one panel.
- New templates with no data: power curve; epidemic model (SIR/SEIR); Hopf bifurcation and limit cycle; gene-expression
  noise (Gillespie); graph isomorphism; simplicial complex and Euler characteristic; bifurcation diagram; phase
  portrait; slope field; graph properties.

**Your data**

- Excel workbooks are read directly (`SHEET`, `SKIP`); European CSVs (semicolons, decimal commas, Windows text), CSVs
  with a byte-order mark and tab-separated files are recognised.
- `WIDE_COLS` stacks a table with one column per group or time point; `COLOURS` replaces the palette and
  `GROUP_COLOURS` gives a named group its own colour; the colour checks still apply.

**Tools**

- `tools/adapt_existing_ggplot.R` makes your own ggplot2 figure Nature-standard; the skill translates matplotlib or
  seaborn code first.
- `tools/combine_panels.R` combines figures from several scripts into one multi-panel figure (every script saves its
  figure as `.rds`).
- `tools/excel_to_csv.R` converts and checks a workbook.

**Output**

- Every figure also gets `<name>_alt_text.txt`, a short description for screen readers and submission systems.

**Skill**

- The figure list names the template for every figure type it has; the skill ships every diagram template, has
  tie-breaks between similar templates, and ends each reply with the exact lines to change.

**Quality**

- Each new template was checked by an independent review and a fresh-user trial; the findings were fixed.
- The test suite (436 checks) passes on macOS, Windows and Linux: GitHub Actions runs it on all three after every
  push. The runs on Windows and Linux led to three layout fixes (spectrogram colour-bar title, raincloud top margin,
  Clausius-Clapeyron key spacing) and a sturdier cut-off check in the PDF audit.
- READMEs in six languages, restructured and about a third shorter.

## v1.0 (2026-12-05)

First public version: one self-contained R script per figure, R or SQL mode, the kit's checks and PDF audit,
document mode, the figure menu and gallery.
