# CLAUDE.md — working on data2fig

data2fig is a Claude skill whose only output is one self-contained R script (R mode or SQL mode) that draws a
figure meeting Nature's figure standard and blocks saving if any rule fails. Rules and sources:
`docs/nature-rules.md`. Figure types: `docs/figure-menu.md` and `docs/figure-catalogue.md`.

## Map

- `src/kit.R` — **the single source of truth** for the kit (spec, palette, theme, mm canvas, helpers,
  `nature_check()`, `nature_audit_pdf()`, `save_nature()`).
- `src/*_header.R`, `src/*_body.R` — example figures. `build.sh` concatenates them into `examples/` and copies the
  kit and templates into `skill/data2fig/references/`. **Never edit `examples/` or `skill/data2fig/references/` by hand.**
- `src/phase_portrait_*`, `src/slope_field_*`, `src/graph_properties_*`, `src/bifurcation_*`, `src/epidemic_*`, `src/isomorphism_*`, `src/simplicial_*`, `src/hopf_*`, `src/power_*`, `src/gillespie_*` — the maths templates (`examples/math_*.R`): their header holds the
  equations and ranges instead of `MODE` and `DATA_FILE`; there is no data file and no SQL mode.
- `src/adapt_existing_ggplot_*` and `src/combine_panels_*` — the "adapt an existing ggplot" and "combine figures into one" scripts;
  `build.sh` builds them into `tools/adapt_existing_ggplot.R` and `tools/combine_panels.R` (and the skill's `references/templates/`). `tools/excel_to_csv.R` is a standalone converter. The kit's sections 7 and 8
  read Excel (`SHEET`, `SKIP`), European/BOM/tab CSVs, wide tables (`WIDE_COLS`) and own colours (`COLOURS`) before any
  template code runs, and section 9 applies `GROUP_COLOURS` inside `nature_check()` and `save_nature()`, so templates
  need no changes for them. `save_nature()` also saves `<name>.rds` (for `combine_panels.R`), and `write_text()` writes
  `<name>_alt_text.txt` next to every `<name>_legend.txt`.
- `skill/data2fig/SKILL.md` — the skill itself.
- `skill/data2fig/scripts/assemble.sh` — joins header + kit + Section 5; `--verify` refuses a script whose kit
  differs from `references/kit.R` or that redefines a kit function or rule. `build.sh` runs it on every built
  script. Never make a failing figure pass by changing the checks.
- `skill/data2fig/scripts/data2fig.R` — the command-line tool (doctor, verify, audit, render, reproduce); `assemble.sh`
  and `build.sh` call its `verify`. `Dockerfile` + `docs/docker.md` run it locked down; `.github/workflows/docker.yml`
  tests the image.
- Every `stop()` message starts with a code from `skill/data2fig/references/error-codes.md` (`"D2F-E2001: "`);
  give new messages a code too.
- `tests/cases.csv`, `tests/broken/src/`, `tests/edge/src/` — the suite: figures broken on purpose must be blocked,
  tricky correct figures must pass. `tools/run_tests.R` runs it; `.github/workflows/tests.yml` runs it on macOS,
  Windows and Linux after every push to `main` (results as downloadable artifacts).
- `tools/mutation_test.R` — switches off each kit rule in turn (in a copy of the repository) and checks that a broken
  figure is then saved; every mutant must be killed. Add a mutant when you add a check (results/mutation.md).
- `renv.lock` — exact package versions of the tested setup (R 4.5.2); refresh it when `setup.R` changes.
- `benchmark/` — Claude with and without the skill on 8 real datasets, 3 runs per arm (`runs/`, `usage.csv`,
  `review.csv`); `Rscript benchmark/grade.R [stem]` regrades them, `benchmark.yml` does it on Linux. The runs are a
  record: never edit or regenerate them to improve a result; `pilot/` is the first, one-run version.
- Kit section 11, data fidelity: `write_source()` compares every source-data table whose columns are all columns
  of the user's file with that file (D2F-E4006); rows left out on purpose need `exclude_rows(n, "reason")`. Keep
  per-observation source data under the file's own column names so the check can run.
- Kit section 12: `check_assumptions()` (Shapiro-Wilk, Brown-Forsythe) and `p_family()` record findings that the
  kit appends to the legend and the provenance record (`statistics_checks`); call them after any parametric test.
- `unit_guard()` (kit section 10) — the experimental-unit check (`UNIT_COL`, D2F-E3003); call it in any template
  that tests groups of rows.
- `CHANGELOG.md` — what changed in each release; `gallery/` (built by `tools/make_gallery.sh`) — one PDF and PNG per
  example.

## Every change

1. Edit `src/` or `skill/data2fig/SKILL.md`, then `./build.sh`.
2. Run `Rscript tools/run_tests.R` from the repository root. All rows must pass; a new check needs a new broken
   figure in `tests/broken/src/` that proves it can fail, a line in `tests/broken/expected_rules.csv` naming the rule
   that must stop it (its printed line is in `tools/rule_signatures.R`), and a mutant in `tools/mutation_test.R`. After pushing, the GitHub Actions run must pass on all three
   systems (Linux writes PDFs with cairo, which places text slightly differently).
3. Update all six READMEs (English first), `docs/figure-menu.md`, `CHANGELOG.md` and the gallery when what users see
   changes.

## Rules that are easy to break

- R source must be pure ASCII: write non-ASCII as `\u` escapes or `intToUtf8()`.
- Never move data along a quantitative axis; never hard-code axis limits for one dataset; legends are built from
  computed results.
- R mode and SQL mode must give identical source data.
- Do not weaken a check to make a figure pass; fix the figure.
