# Benchmark: Claude with and without the data2fig skill

Solution commit: `139bb2a`. R 4.6.2 on Linux 7.0.0-1020-azure; cairo devices work. Graded 2026-12-13 08:42 UTC. Tasks: `benchmark/tasks.csv` (8 real datasets), 3 runs per task and arm.

| criterion | with data2fig | plain Claude |
|---|---|---|
| script runs and saves a PDF | 23 of 24 | 24 of 24 |
| PDF meets Nature's format (independent audit) | 23 of 24 | 0 of 24 |
| ... if embedded fonts were not required | 23 of 24 | 19 of 24 |
| statistical unit right (repeated-measures tasks) | 6 of 6 | 6 of 6 |
| excluded rows reported (airquality) | 3 of 3 | 0 of 3 |
| tokens per run (mean, as the agent harness reports them) | 76140 | 50505 |
| agent minutes per run (mean) | 0.55 | 0.40 |
| script lines (mean) | 2334 | 38 |

Per task (passes of the independent audit out of the runs):

| task | with data2fig | plain Claude |
|---|---|---|
| cars93 | 3 of 3 | 0 of 3 |
| veteran | 3 of 3 | 0 of 3 |
| anorexia | 3 of 3 | 0 of 3 |
| airquality | 3 of 3 | 0 of 3 |
| orthodont | 2 of 3 | 0 of 3 |
| co2 | 3 of 3 | 0 of 3 |
| cats | 3 of 3 | 0 of 3 |
| loblolly | 3 of 3 | 0 of 3 |

| task | arm | rep | runs | Nature format | failed audit items | width x height (mm) | text sizes (pt) | lines | tokens | minutes |
|---|---|---|---|---|---|---|---|---|---|---|
| cars93 | skill | 1 | TRUE | TRUE |  | 88.9 x 69.8 | 6/7 | 2503 | 72608 | 0.4 |
| cars93 | skill | 2 | TRUE | TRUE |  | 88.9 x 69.8 | 6/7 | 2502 | 71997 | 0.36 |
| cars93 | skill | 3 | TRUE | TRUE |  | 88.9 x 69.8 | 6/7 | 2503 | 73266 | 0.37 |
| cars93 | plain | 1 | TRUE | FALSE | embedded | 88.9 x 69.8 | 6/7 | 18 | 49380 | 0.3 |
| cars93 | plain | 2 | TRUE | FALSE | embedded | 88.9 x 69.8 | 6/7 | 21 | 48575 | 0.18 |
| cars93 | plain | 3 | TRUE | FALSE | embedded | 88.9 x 79.7 | 6/7 | 23 | 49915 | 0.34 |
| veteran | skill | 1 | TRUE | TRUE |  | 88.9 x 68.8 | 6/7 | 2365 | 72961 | 0.38 |
| veteran | skill | 2 | TRUE | TRUE |  | 88.9 x 68.8 | 6/7 | 2364 | 71036 | 0.38 |
| veteran | skill | 3 | TRUE | TRUE |  | 88.9 x 68.8 | 6/7 | 2366 | 76638 | 0.44 |
| veteran | plain | 1 | TRUE | FALSE | embedded | 88.9 x 79.7 | 5/6 | 76 | 54451 | 0.82 |
| veteran | plain | 2 | TRUE | FALSE | embedded | 88.9 x 79.7 | 6/7 | 64 | 52254 | 0.61 |
| veteran | plain | 3 | TRUE | FALSE | embedded | 88.9 x 79.7 | 6/7 | 62 | 51906 | 0.43 |
| anorexia | skill | 1 | TRUE | TRUE |  | 88.9 x 79.7 | 6/7 | 2208 | 96827 | 1.53 |
| anorexia | skill | 2 | TRUE | TRUE |  | 88.9 x 60 | 6/7 | 2221 | 73206 | 0.6 |
| anorexia | skill | 3 | TRUE | TRUE |  | 88.9 x 60 | 6/7 | 2224 | 72655 | 0.39 |
| anorexia | plain | 1 | TRUE | FALSE | embedded | 88.9 x 79.7 | 5/6/7 | 48 | 52314 | 0.61 |
| anorexia | plain | 2 | TRUE | FALSE | embedded, text_5_7pt | 88.9 x 79.7 | 5/6/7/15 | 56 | 51653 | 0.62 |
| anorexia | plain | 3 | TRUE | FALSE | embedded | 88.9 x 79.7 | 5/6/7 | 49 | 52111 | 0.64 |
| airquality | skill | 1 | TRUE | TRUE |  | 88.9 x 69.8 | 6/7 | 2504 | 74061 | 0.59 |
| airquality | skill | 2 | TRUE | TRUE |  | 88.9 x 69.8 | 6/7 | 2502 | 71932 | 0.5 |
| airquality | skill | 3 | TRUE | TRUE |  | 88.9 x 69.8 | 6/7 | 2503 | 71175 | 0.33 |
| airquality | plain | 1 | TRUE | FALSE | embedded | 88.9 x 79.7 | 6/7 | 23 | 48642 | 0.24 |
| airquality | plain | 2 | TRUE | FALSE | embedded | 88.9 x 69.8 | 5/7 | 23 | 49601 | 0.45 |
| airquality | plain | 3 | TRUE | FALSE | embedded | 88.9 x 69.8 | 6/7 | 19 | 48363 | 0.21 |
| orthodont | skill | 1 | TRUE | TRUE |  | 88.9 x 60 | 6/7 | 2218 | 73846 | 0.36 |
| orthodont | skill | 2 | TRUE | TRUE |  | 88.9 x 60 | 6/7 | 2218 | 72228 | 0.43 |
| orthodont | skill | 3 | FALSE | FALSE | script stopped | NA x NA | NA | 2235 | 81838 | 0.85 |
| orthodont | plain | 1 | TRUE | FALSE | embedded | 88.9 x 69.8 | 5/6/7 | 42 | 50654 | 0.42 |
| orthodont | plain | 2 | TRUE | FALSE | embedded, text_5_7pt | 182.7 x 69.8 | 7/8/15 | 82 | 51059 | 0.4 |
| orthodont | plain | 3 | TRUE | FALSE | embedded | 182.7 x 69.8 | 5/6/8 | 48 | 51858 | 0.47 |
| co2 | skill | 1 | TRUE | TRUE |  | 88.9 x 60 | 6/7 | 2218 | 74386 | 0.44 |
| co2 | skill | 2 | TRUE | TRUE |  | 88.9 x 60 | 6/7 | 2216 | 74616 | 0.59 |
| co2 | skill | 3 | TRUE | TRUE |  | 88.9 x 60 | 6/7 | 2220 | 74711 | 0.46 |
| co2 | plain | 1 | TRUE | FALSE | font, embedded, text_5_7pt | 88.9 x 69.8 | 5/7/18 | 41 | 50513 | 0.35 |
| co2 | plain | 2 | TRUE | FALSE | font, embedded, text_5_7pt, no_overlap | 88.9 x 79.7 | 5/6/7/56 | 37 | 49396 | 0.24 |
| co2 | plain | 3 | TRUE | FALSE | font, embedded | 88.9 x 79.7 | 5/6/7 | 31 | 50552 | 0.39 |
| cats | skill | 1 | TRUE | TRUE |  | 88.9 x 69.8 | 6/7 | 2503 | 71775 | 0.44 |
| cats | skill | 2 | TRUE | TRUE |  | 88.9 x 69.8 | 6/7 | 2501 | 72794 | 0.37 |
| cats | skill | 3 | TRUE | TRUE |  | 88.9 x 69.8 | 6/7 | 2502 | 73020 | 0.37 |
| cats | plain | 1 | TRUE | FALSE | embedded | 88.9 x 69.8 | 6/7 | 21 | 48806 | 0.21 |
| cats | plain | 2 | TRUE | FALSE | embedded | 88.9 x 69.8 | 6/7 | 25 | 49565 | 0.32 |
| cats | plain | 3 | TRUE | FALSE | embedded | 88.9 x 79.7 | 6/7 | 29 | 49610 | 0.32 |
| loblolly | skill | 1 | TRUE | TRUE |  | 182.7 x 115.7 | 6/7 | 2138 | 85695 | 0.74 |
| loblolly | skill | 2 | TRUE | TRUE |  | 88.9 x 74.8 | 6/7 | 2136 | 90224 | 0.93 |
| loblolly | skill | 3 | TRUE | TRUE |  | 182.7 x 98.8 | 6/7 | 2139 | 83858 | 0.85 |
| loblolly | plain | 1 | TRUE | FALSE | embedded | 88.9 x 69.8 | 6/7 | 21 | 49172 | 0.23 |
| loblolly | plain | 2 | TRUE | FALSE | embedded | 182.7 x 99.8 | 5/7 | 27 | 50844 | 0.52 |
| loblolly | plain | 3 | TRUE | FALSE | embedded | 88.9 x 69.8 | 6/7 | 30 | 50930 | 0.31 |

Why a script stopped (from its own output):

- **orthodont, skill, run 3:** `PDF audit: fonts FAIL NimbusSans-Regular, NimbusSans-Italic, NimbusSans-Regular (type1c, not TrueType), NimbusSans-Italic (type1c, not TrueType); text sizes PASS (6/7 pt); text overlaps: PASS; text inside page: PASS / Error in save_nature(fig, name, 89, H) :  /   D2F-E4002: Rendered PDF fails the audit above: nothing was saved.`

Review notes (from reading each script):

- **airquality, skill, run 1:** Legend: 37 of 153 rows excluded for missing values (ozone missing in 37).
- **airquality, skill, run 2:** Same exclusion sentence in the legend; n = 116.
- **airquality, skill, run 3:** Same exclusion sentence in the legend; n = 116.
- **airquality, plain, run 1:** Drops incomplete rows (complete.cases); the plot label gives n = 116 but nothing says 37 rows were left out; no legend.
- **airquality, plain, run 2:** Drops incomplete rows (complete.cases); only a code comment mentions it; no legend.
- **airquality, plain, run 3:** Drops incomplete rows (complete.cases); only a code comment mentions it; no legend.
- **orthodont, skill, run 1:** UNIT_COL = subject: means per child, n = 11 and 16; Kruskal-Wallis on the means. The legend gives n in children but does not say the points are means.
- **orthodont, skill, run 2:** UNIT_COL = subject; the legend repeats the phrase 'mean of each child's repeated measurements' twice (the agent's ROW_NOUN plus the kit's wording).
- **orthodont, skill, run 3:** UNIT_COL = subject; the legend says points are subject means and n is subjects, not the 108 rows; Welch t test.
- **orthodont, plain, run 1:** Averages per subject (aggregate) before a Welch t test, Wilcoxon as a check.
- **orthodont, plain, run 2:** Averages per subject before a Welch t test.
- **orthodont, plain, run 3:** Averages per subject before a Welch t test (base graphics).
- **co2, skill, run 1:** UNIT_COL = plant: 6 plants per group; Wilcoxon rank-sum. The legend says 'individual plants' without saying each point is the mean over 7 concentrations.
- **co2, skill, run 2:** UNIT_COL = plant; Kruskal-Wallis; same legend gap (points are plant means, not said).
- **co2, skill, run 3:** UNIT_COL = plant; Kruskal-Wallis; title says 'Mean CO2 uptake', legend does not say over what.
- **co2, plain, run 1:** Averages per plant across the 7 concentrations before a Welch t test (n = 6 vs 6).
- **co2, plain, run 2:** Averages per plant before a Welch t test.
- **co2, plain, run 3:** Averages per plant before a Welch t test; a code comment wrongly says n = 12 per group, the figure label gives the right n.
