# Trying data2fig on your own (independent user trial)

The test suite was written by the author, so it cannot show whether someone else can use data2fig
without help. This trial asks two or three people who did not build it, ideally from different
fields, to make one figure from their own data, alone, and to report what happened. Every report is
published as a GitHub issue and summarised in [results/user-trials.md](../results/user-trials.md),
failures included.

**Status:** no trial has been run yet. The table in results/user-trials.md stays empty until reports
arrive; nothing is claimed about other users before then.

## Who and what you need

- Someone who makes figures for papers, theses or reports, and who has not worked on data2fig.
- Your own data: one table (CSV or Excel), anything you would really plot. Do not send it to anyone;
  only your report is shared.
- R (4.3 or newer) and RStudio, or Docker. Claude is optional (task 3).
- About 45 minutes. The author does not help during the trial; note where you would have asked.

## The tasks

1. **Install and check (10 min).** Follow the Quick start in the README. Run `setup.R`, then
   `Rscript skill/data2fig/scripts/data2fig.R doctor` (or the Docker command in docs/docker.md).
2. **A figure from your data without AI (20 min).** Pick the closest example in
   [docs/figure-menu.md](figure-menu.md), set `DATA_FILE` and the column settings, and press Source.
   Fix what the script reports until it saves, or stop after 20 minutes.
3. **The same with Claude, if you use it (15 min).** Install the skill zip from the latest release
   and ask Claude, in your own words, for the figure you want from your file.

Write down, as you go: the time each task took, every message that stopped you (copy its
`D2F-E...` code), whether the message told you what to do, and anything that surprised you.

## How to report

Open an issue with the **Trial report** form:
<https://github.com/suyuhan070406-ops/data2fig/issues/new?template=trial-report.yml>. Attach the
saved PNG only if you are happy to publish it. Never attach your data.

## What counts

| Criterion | Standard |
|---|---|
| Installs alone | `doctor` reports *Ready* within 15 minutes, without the author's help |
| First figure alone | a figure from the tester's own data is saved within 30 minutes (task 2) |
| Messages help | for at least 80 % of the stops, the tester says the message told them what to do |
| Figure is usable | the tester would put the figure in a paper or thesis as it is, or after only label changes |

The author records each report in results/user-trials.md with a link to its issue, and opens an issue
for every problem a tester hit, linked from the report.
