# data2fig figure spec (v0.3, 2026-11-07)

The contract the AI follows whenever a figure is requested: **one self-contained R
script**, in **R mode** or **SQL mode**, that is pasted into RStudio, run with *Source*,
and writes a Nature-standard figure at final size. Two kinds of figure are covered:
**computer-logic figures** (trees, graphs, grids, state machines, flowcharts) and **data
figures** (bars, lines, scatter, heatmaps, multi-panel layouts).

## 1. Rules the kit enforces

Sources: **A** = Nature, *Preparing figures: our specifications*
(research-figure-guide.nature.com/figures/preparing-figures-our-specifications/);
**B** = Nature, *Building and exporting figure panels*
(research-figure-guide.nature.com/figures/building-and-exporting-figure-panels/).
Both read on 2026-11-07. **Kit** = our own convention where Nature gives no number.

| Rule | Value | Source | Where in the kit |
|---|---|---|---|
| Width | 89 mm single column, 183 mm double column; 120–136 mm (1.5 columns) allowed with a warning | B; final-submission guide (as reported by the research check) | `NATURE$width_mm`, check *Width* |
| Height | ≤ 170 mm (room for the legend) | B | check *Height* |
| Typeface | Arial or Helvetica (sans-serif) | A | `nature_font()`, check *Font* |
| Text size | 5–7 pt at final size; kit default 7 pt, 6 pt secondary | A, B | checks *Text floor/ceiling* |
| Glyph floor | super/subscripts count too (plotmath shrinks them to 70 %) | A (5 pt minimum) | check *Text floor* |
| Panel letters | 8 pt bold, upright, lowercase a, b, c | A | `NATURE$tag_pt`, check *Panel letters* |
| One typeface | no plotmath operators that pull Symbol glyphs into Latin text (Nature allows Symbol only for Greek) | Kit | check *One typeface* (warning) |
| Line weights | 0.25–1 pt (grid 0.25, outlines 0.5, structure 1) | Final-submission guide (as reported by the research check; the figure guide itself only asks that strokes stay editable) | check *Line weights* (warning) |
| Axes | axis lines and tick marks; units in parentheses; no gridlines; axis labels in sentence case without a full stop | A; Nature formatting guide (as reported by the research check) | `theme_nature()`, check *Axis labels* (warning) |
| Colour | accessible palette: Nature's example set (Wong 2011) = Okabe–Ito, used in `nature_pal`; no red/green pairs, no rainbow scales | A, B | `nature_pal`, `scale_*_nature()` |
| Decoration | no drop shadows, patterns, decorative icons, overlapping or coloured text | A, B | by construction; check *Labels inside figure* |
| Main-figure files | editable vector: PDF (fonts embedded as TrueType, not outlined) and plain SVG | B | `save_nature()` |
| Other files | PNG 600 dpi preview (not a Nature main-figure format); TIFF 300 dpi RGB for Extended Data | B | `save_nature()` |

Two gates, both blocking:

1. `nature_check(plot or list(panels), w, h)` audits the ggplot source (sizes, fonts,
   line weights, labels inside an mm canvas) and prints PASS/WARN/FAIL per rule.
2. `save_nature()` first renders the PDF to a temporary file and runs
   `nature_audit_pdf()` on it (via `pdftools`): every embedded font must be
   Arial/Helvetica and no two words may overlap. Only then are PDF, SVG, PNG and TIFF
   written.

Tested: gate 1 rejects 4 pt text and a label that runs off the page, and warns on a
Symbol-font operator and a non-standard width. Gate 2 caught what gate 1 could not: in
the first survival figure the numbers-at-risk "90" and "138" sat on top of the row labels
(2 and 4 pt overlaps); the figure was blocked, fixed and re-run. Known gap: neither gate
detects text crossing a *line* (the first "Male" label crossed its curve); that is left to
visual review.

## 2. R mode and SQL mode

| | R mode | SQL mode |
|---|---|---|
| Reads the data | `read.csv()` | DuckDB `read_csv_auto()` inside the R script |
| Cleans and summarises | base R | SQL views and `GROUP BY` |
| Draws | ggplot2 + kit | ggplot2 + kit (identical code) |
| Extra packages | none | `DBI`, `duckdb` (installed on first run) |

SQL cannot draw, so SQL mode means: SQL prepares the numbers, R draws. Both modes
report rows read, used and excluded, write the summary as source data, and give the
same figure. Tested on the dose–response demo (ToothGrowth) and the survival demo
(NCCTG lung cancer cohort): identical summary tables in both modes (and identical to an
independent `aggregate()`), byte-identical SVG output.

## 3. Shape of every generated script

```
## Settings      MODE ("r"/"sql"), DATA_FILE           (data scripts only)
## 0. Packages   install.packages() for anything missing, then library()
## 1. Spec       NATURE <- list(...)                     (never edited per figure)
## 2. Palette    nature_pal, scale_*_nature(), tint()
## 3. Theme      theme_nature() for data, nature_canvas() for logic diagrams
## 4. Check/save nature_check(), nature_pdf_device(), save_nature()
## 5. Figure     data → plot → nature_check() → save_nature() → legend text
```

Sections 0–4 are the fixed kit (`src/kit.R`), pasted verbatim by `build.sh`; only section 5 and the
settings change per request. Logic diagrams use `nature_canvas(w, h)`, whose coordinates
are millimetres of the final figure, so box sizes, gaps and text are exact.

Writing rules for section 5:

1. State the one-sentence message of the figure in a comment first.
2. Pick the width (89 or 183) before drawing; give every size in mm or pt.
3. Never invent or drop data silently; report excluded rows and write source data.
4. Math in labels: `italic(n)*"/2"`, `italic(n)*" calls"`, `"−"` for minus; avoid bare
   plotmath operators (`/`, `-`, `~`, `%*%`) and `^` superscripts at ≤ 7 pt.
5. Direct labels or a small key instead of a detached legend; no coloured text.
6. British spelling in labels (*colour*, *centre*).
7. End with `nature_check()`, `save_nature()`, a draft legend (< 250 words: n, what
   points and bars show), and `if (interactive()) print(fig)`.

## 4. Platform notes

* PDF: `cairo_pdf` where it works; on Macs whose R lacks Cairo the kit falls back to
  the built-in Quartz PDF device, which also embeds Arial as TrueType (checked: only
  `ArialMT`, `Arial-ItalicMT`, `Arial-BoldMT` in the files).
* Packages: `ggplot2`, `svglite`, `ragg`, `systemfonts`, `pdftools`; `DBI` + `duckdb` in
  SQL mode; `survival` + `patchwork` for the survival example.
* Tested with R 4.5.2 and ggplot2 4.0.1 on macOS (arm64).

## 5. How to ask for a figure

> Nature-style figure, R mode (or SQL mode), single column (89 mm).
> Message: <one sentence>. Data: <attach a CSV or paste a small table>.

The reply is one script. Paste it into RStudio and press *Source*; the files appear in
`nature_figures/` under RStudio's working directory (`getwd()`).
