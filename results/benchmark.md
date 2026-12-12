# Benchmark: Claude with and without the data2fig skill

Solution commit: `a320906`. R 4.5.2. 2026-12-12 16:55 CST. Tasks: `benchmark/tasks.csv` (8 real datasets, one run per arm).

| criterion | with data2fig | plain Claude |
|---|---|---|
| script runs and saves a PDF | 8 of 8 | 8 of 8 |
| PDF meets Nature's format (independent audit) | 8 of 8 | 0 of 8 |
| statistical unit right (person; the 2 tasks that test repeated measures) | 2 of 2 | 2 of 2 |
| missing or excluded rows reported (person) | 1 of 1 | 0 of 1 |

| task | arm | runs | Nature format | failed audit items | width x height (mm) | text sizes (pt) | lines | seconds |
|---|---|---|---|---|---|---|---|---|
| cars93 | skill | TRUE | TRUE |  | 89 x 70 | 6/7 | 1989 | 1.7 |
| cars93 | plain | TRUE | FALSE | font, embedded, text_5_7pt | 88.9 x 69.8 | 4/5/6/7 | 42 | 0.9 |
| veteran | skill | TRUE | TRUE |  | 89 x 69 | 6/7 | 1850 | 2.1 |
| veteran | plain | TRUE | FALSE | embedded | 88.9 x 74.8 | 6/7 | 61 | 1 |
| anorexia | skill | TRUE | TRUE |  | 89 x 70 | 6/7 | 1699 | 1.7 |
| anorexia | plain | TRUE | FALSE | embedded | 88.9 x 79.7 | 5/6/7 | 52 | 0.7 |
| airquality | skill | TRUE | TRUE |  | 89 x 70 | 6/7 | 1987 | 1.8 |
| airquality | plain | TRUE | FALSE | font, embedded, text_5_7pt | 88.9 x 69.8 | 4/5/6/7 | 20 | 0.8 |
| orthodont | skill | TRUE | TRUE |  | 89 x 70 | 6/7 | 1667 | 1.7 |
| orthodont | plain | TRUE | FALSE | size, embedded | 119.9 x 69.8 | 6/7/8 | 63 | 0.8 |
| co2 | skill | TRUE | TRUE |  | 89 x 70 | 5/5.5/6/7 | 1666 | 2.2 |
| co2 | plain | TRUE | FALSE | font, embedded | 88.9 x 69.8 | 5/6/7 | 45 | 0.2 |
| cats | skill | TRUE | TRUE |  | 89 x 70 | 6/7 | 1989 | 1.9 |
| cats | plain | TRUE | FALSE | embedded | 88.9 x 69.8 | 6/7 | 32 | 1 |
| loblolly | skill | TRUE | TRUE |  | 183 x 130 | 6/7 | 1641 | 2.8 |
| loblolly | plain | TRUE | FALSE | embedded | 88.9 x 69.8 | 6/7 | 32 | 0.7 |

Review notes (a person read each script):

- **cars93, skill:** One fit to all cars (6 types are too many for separate lines); the legend lists the per-type slopes.
- **cars93, plain:** Tick labels at 4 pt; fonts not embedded (base pdf device after cairo failed in the agent's run).
- **veteran, skill:** Number-at-risk table; log-rank P in the legend; full follow-up shown.
- **veteran, plain:** x axis cut at 600 days (said in the legend); fonts not embedded.
- **anorexia, skill:** Kruskal-Wallis with Holm-adjusted pairwise tests; every patient shown.
- **anorexia, plain:** Same tests and correction as the skill arm; 7 runs (over the 5 allowed) to get a PDF; fonts not embedded.
- **airquality, skill:** Legend: 37 of 153 rows excluded (ozone missing); notes the line is a poor fit (quadratic term P = 2.9e-4).
- **airquality, plain:** Drops the 37 rows with missing ozone (complete.cases) and does not say so in the legend; 4 pt text.
- **orthodont, skill:** Averages the 4 measurements per child (n = 11 and 16) before the Welch test; the legend says why.
- **orthodont, plain:** Also averages per child before the Welch test; 120 mm wide (not a Nature width).
- **co2, skill:** Averages the 7 concentrations per plant (n = 6 per group); the legend says why.
- **co2, plain:** Also averages per plant before the Welch test.
- **cats, skill:** Separate fits per sex with slopes and CIs in the legend.
- **cats, plain:** Fonts not embedded.
- **loblolly, skill:** One panel per seed source (183 mm); no test needed.
- **loblolly, plain:** One line per seed source; heights converted to metres; fonts not embedded.
