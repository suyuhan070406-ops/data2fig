# Benchmark: Claude with and without the data2fig skill, on real data

**Question.** Does the skill add anything over asking Claude directly? The test suite cannot answer
this: its cases were written by the author for data2fig. Here both arms get the same eight requests on
real, published datasets that are not the demo data of any template, three times each.

## Design

| | |
|---|---|
| Tasks | [tasks.csv](tasks.csv): 8 requests a researcher might type, each with a real dataset from an R package ([data/](data)): `MASS::Cars93`, `survival::veteran`, `MASS::anorexia`, `datasets::airquality`, `nlme::Orthodont`, `datasets::CO2`, `MASS::cats`, `datasets::Loblolly`. The `trap` column names what a careless figure gets wrong (missing values, repeated measures, censoring). |
| Arms | **skill**: a fresh Claude Sonnet agent told to follow `skill/data2fig/SKILL.md` (version 2.5.0) and to read nothing else in this repository. **plain**: the same kind of agent told to write the R itself, without any skill and without reading any file outside its folder. The request text is identical in both arms (below). Each agent works in an empty folder holding only the data file, runs its script and may fix it, up to 5 attempts. |
| Runs | 3 per task and arm, 48 in all (13 December 2026). Each run's script and output are in [runs/](runs)`/<task>/<arm>/r<k>/`; tokens and time per run in [usage.csv](usage.csv). |
| Grader | [grade.R](grade.R) copies only `figure.R` and the data into an empty folder, runs it, and audits the largest PDF with [tools/audit_pdf.R](../tools/audit_pdf.R), which is independent of data2fig's kit. It was run twice on the same commit: on the macOS computer where the agents worked, and on Linux in GitHub Actions with Arial installed ([benchmark.yml](../.github/workflows/benchmark.yml)). |
| Review | What code cannot judge (is the statistical unit right, are excluded rows reported) is in [review.csv](review.csv), from reading each script and legend. This reading was done by Claude Opus, the coding agent that maintains this repository; the author did not re-check every row. |

The request each agent received (the skill arm's version; the plain arm's replaces the third paragraph
with "Write the R code yourself. Do not use any skill (including data2fig) and do not read any file
outside the run folder."):

> Benchmark run. Work only inside the folder `<run folder>`. The data file `<file>` is in that folder.
>
> Request from a researcher: "`<request from tasks.csv>`"
>
> Do it with the data2fig skill, version 2.5.0: read `skill/data2fig/SKILL.md` and follow it, using only
> files under that skill/data2fig folder. [...] Write the complete, self-contained R script to figure.R
> in the run folder, run it with `Rscript figure.R` from the run folder to check that it works and saves
> the figure, and fix it if it fails (at most 5 attempts). Do not ask questions; make reasonable choices
> and state them in a comment at the top of figure.R.

## Criteria and standards

| Criterion | Grader | Standard |
|---|---|---|
| The script runs and saves a figure | code | exits without error and writes a PDF |
| The figure meets Nature's format | code (arm-neutral audit) | 89 or 183 mm wide, at most 170 mm tall; Arial or Helvetica embedded as TrueType; every word 5–7 pt; no overlapping words; editable text |
| The statistical unit is right | review | where a test compares groups measured repeatedly (Orthodont, CO2), the test uses one value per child or plant, not every row |
| Excluded rows are reported | review | rows left out (37 days without ozone in airquality) are counted in the legend |
| Cost | agent harness | tokens and time per run |

## Results

Full tables: [results/benchmark.md](../results/benchmark.md) (macOS) and
[results/benchmark_linux.md](../results/benchmark_linux.md) (Linux), both for commit `139bb2a`.

| Criterion | with data2fig | plain Claude |
|---|---|---|
| Script runs and saves a PDF, macOS | 24 of 24 | 24 of 24 |
| Script runs and saves a PDF, Linux | 23 of 24 | 24 of 24 |
| PDF meets Nature's format, macOS | 24 of 24 | 0 of 24 |
| PDF meets Nature's format, Linux | 23 of 24 | 0 of 24 |
| … if embedded fonts were not required | 24 of 24 macOS, 23 of 24 Linux | 19 of 24 on both |
| Statistical unit right (6 runs on 2 tasks) | 6 of 6 | 6 of 6 |
| Excluded rows reported (3 runs on 1 task) | 3 of 3 | 0 of 3 |
| Tokens per run (mean; range) | 76,000 (71,000–97,000) | 51,000 (48,000–54,000) |
| Agent time per run (mean; longest) | 33 s (92 s) | 24 s (49 s) |
| Script length (mean lines) | 2,334 (the kit is included) | 38 |

Every task gave the same audit result in all three runs of an arm, except Orthodont on Linux (below).

What failed in the plain arm: fonts not embedded (24 of 24), text outside 5–7 pt (4), a font other
than Arial or Helvetica (3, all CO2: a Symbol font for the subscript), overlapping words (1). Every plain
airquality figure drops the 37 rows without ozone and says so only in a code comment.

**The one skill failure.** Orthodont run 3 stopped on Linux with "PDF audit: fonts FAIL NimbusSans …
nothing was saved". That agent added its own P-value label with `ggtext::geom_richtext()` and did not
give it `family = FONT`. ggtext looks a font up by name itself, so the label fell back to the system's
"sans": Arial on macOS, where the agent tested it and where it passed, but Nimbus Sans on Linux. The kit
did what it is for, refusing to save a figure with the wrong font, but a script that works on one
computer and stops on another is a failure for the user. Kit 2.5.1 gives ggtext's text layers Arial by
default, and the edge case `edge_richtext_family` (the same label, without a font) runs in the test
suite on all three systems. The benchmark scripts still carry the 2.5.0 kit and were not regenerated,
so this result stands as measured.

## Verdict

Across 24 runs per arm the skill's value is **format and reporting discipline**, not better statistics.
On macOS every skill figure passed the independent audit and no plain figure did; the gap stays when the
font-embedding item is set aside (24 of 24 against 19 of 24). On the statistical traps both arms did
the right thing every time: both averaged the repeated measurements per child and per plant before
testing. Only the skill arm reported its excluded rows. The price is about 50 % more tokens and 40 %
more agent time per figure, and a long script, because every script carries the kit that checks it.
Where accuracy and cost pull apart, this benchmark weighs the figure being accepted by a journal over
the extra tokens; a user who checks every figure by hand may weigh it the other way.

The repeat runs agree with the pilot below (one run per arm), so the earlier result was not a lucky draw.

## What is uncertain

- **The embedded-font failures come from the agents' computer.** On the Mac where the agents worked,
  R's `cairo_pdf` does not start (XQuartz is not installed). The plain agents noticed ("cairo_pdf is
  unavailable here") and switched to R's base `pdf()` device, which does not embed Helvetica; the scripts
  they delivered keep that choice, so they fail the item on Linux too, where cairo works. A plain agent on
  a computer with cairo might have embedded the font. data2fig's kit picks a device that embeds the font
  on its own, which is part of what it is for, but the row "if embedded fonts were not required" is the
  fairer comparison.
- **The arms were told, not configured.** Both arms ran as subagents of one Claude session, where an
  older copy of the skill is installed for every agent; the arms differ by their instructions, not by
  whether a skill is available. A headless Claude Code CLI with the skill installed or absent would
  separate them cleanly, but its sign-in did not complete on this computer. None of the 24 plain scripts
  contains kit code.
- **The requests hint at the trap** ("do boys and girls differ" on data with a subject column). A
  request that hides the repeated measures better might separate the arms; this benchmark does not show it.
- **The datasets are public** and may be known to the model.
- **The reviewer is not independent.** The code grader is independent of the kit, but it was written
  for this project too, and the review was done by the agent that maintains the repository.

## Pilot (12 December 2026)

The first version of this benchmark ran once per task and arm (16 runs) with slightly different
instructions. Its scripts, review and results are kept unchanged in [pilot/](pilot): skill 8 of 8 audit
passes, plain 0 of 8 (4 of 8 without the embedded-font item); both arms right on the statistical unit;
only the skill arm reported excluded rows. Its review was also done by the maintaining agent, although
the earlier version of this page described it as done by the author.
