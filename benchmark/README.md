# Benchmark: Claude with and without the data2fig skill, on real data

**Question.** Does the skill add anything over asking Claude directly? The test suite cannot answer
this: its cases were written by the author for data2fig. Here both arms get the same eight requests on
real, published datasets that are not the demo data of any template.

## Design

| | |
|---|---|
| Tasks | [tasks.csv](tasks.csv): 8 requests a researcher might type, each with a real dataset from an R package ([data/](data)): `MASS::Cars93`, `survival::veteran`, `MASS::anorexia`, `datasets::airquality`, `nlme::Orthodont`, `datasets::CO2`, `MASS::cats`, `datasets::Loblolly`. The `trap` column names what a careless figure gets wrong (missing values, repeated measures, censoring). |
| Arms | **skill**: a fresh Claude agent told to use the data2fig skill. **plain**: a fresh Claude agent told not to use the skill or read the repository, writing R itself. Same model (Claude Sonnet), same computer, same instructions otherwise; each may run its script and fix it, up to 5 attempts. |
| Runs | one per task and arm, 16 in all (12 December 2026). The scripts and figures are in [runs/](runs). |
| Grader | [grade.R](grade.R) copies only `figure.R` and the data into an empty folder, runs it, and audits the largest PDF with [tools/audit_pdf.R](../tools/audit_pdf.R), which is independent of data2fig's kit. A person (the author) read every script for what code cannot judge: [review.csv](review.csv). |

## Criteria and standards

| Criterion | Grader | Standard |
|---|---|---|
| The script runs and saves a figure | code | exits without error and writes a PDF |
| The figure meets Nature's format | code (arm-neutral audit) | 89 or 183 mm wide, at most 170 mm tall; Arial or Helvetica embedded as TrueType; every word 5–7 pt; no overlapping words; editable text |
| The statistical unit is right | person | where a test compares groups measured repeatedly (Orthodont, CO2), the test uses one value per child or plant, not every row |
| Excluded rows are reported | person | rows left out (37 days without ozone in airquality) are counted in the legend |
| Cost | agent usage | tokens and time per run |

## Results

Full table: [results/benchmark.md](../results/benchmark.md).

| Criterion | with data2fig | plain Claude |
|---|---|---|
| Script runs and saves a PDF | 8 of 8 | 8 of 8 |
| PDF meets Nature's format | 8 of 8 | 0 of 8 |
| … if embedded fonts were not required | 8 of 8 | 4 of 8 |
| Statistical unit right (2 tasks) | 2 of 2 | 2 of 2 |
| Excluded rows reported (1 task) | 1 of 1 | 0 of 1 |
| Tokens per run (mean) | 76,000 | 53,000 |
| Script length (mean lines) | 1,810 (the kit is included) | 43 |

What failed in the plain arm: fonts not embedded (8 of 8; Nature rejects such PDFs), 4 pt tick labels
(2), a font other than Arial or Helvetica (3), a 120 mm width (1). The airquality figure drops 37 rows
without saying so; the survival figure cuts the follow-up at 600 days (stated in its legend).

## Verdict

On these eight tasks the skill's value is **format and reporting discipline**, not better statistics.
Every skill figure passed the independent audit (each passed the kit's own checks on its first run); no plain figure did.
On the statistical traps both arms did the right thing: both averaged the repeated measurements per
child and per plant before testing, and both applied Holm's correction to the pairwise tests. The skill
arm also reported its excluded rows, which the plain arm did not. The price is about 44 % more tokens
per figure and a long script, because every script carries the kit that checks it.

## What is uncertain

- **One run per arm.** Model output varies; a second run could change a count by one or two.
- **The embedded-font failures are partly environmental.** In the agents' environment `cairo_pdf`
  could not start, and every plain agent fell back to R's base `pdf()` device, which does not embed
  Helvetica. On a computer where `cairo_pdf` works, some plain figures might pass that item; the row
  "if embedded fonts were not required" shows the result without it. data2fig's kit chooses a device
  that embeds the font on its own, which is part of what it is for.
- **The requests hint at the trap** ("do boys and girls differ" on data with a subject column). A
  request that hides the repeated measures better might separate the arms; this benchmark does not show it.
- **The datasets are public** and may be known to the model.
- **The person grading is the author.** The code grader is independent of the kit, but it was written
  for this project too.
