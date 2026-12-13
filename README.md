# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

data2fig is a Claude skill that turns your data, or a description of a diagram, into **one R script**. Paste the script into RStudio and press *Source*: it draws a figure that meets *Nature*'s figure standard (89 or 183 mm wide, 5–7 pt Arial, 8 pt bold panel letters, colours that colour-blind readers can tell apart, editable PDF and SVG), checks it against those rules, and **saves nothing if any rule fails**.
The data step is written in R or, in SQL mode, in DuckDB SQL; both give the same figure. A document mode prints the same figure larger for homework, reports and theses.

| Data figure | Biology figure | Algorithm diagram |
|---|---|---|
| ![Scatter with fitted lines](gallery/scatter_regression.png) | ![Survival curves](gallery/survival.png) | ![Graph colouring](gallery/graph_colouring.png) |

**[Figure menu: 77 figure types in 74 example scripts, each with a picture and a request to copy →](docs/figure-menu.md)**

## Quick start

**With Claude.** Add the skill once: copy the folder [`skill/data2fig`](skill/data2fig) into `~/.claude/skills/` (Claude Code), or upload it as a custom skill, a `.zip` of the folder (Claude app). The ready-made zip is `data2fig-skill.zip` on the [latest release](https://github.com/suyuhan070406-ops/data2fig/releases/latest). What changed in each version: [CHANGELOG.md](CHANGELOG.md).

1. **Send a request** such as:
   ```
   Make a Nature figure with data2fig.
   Data: tumours.csv (columns: mouse, group, day, volume_mm3)
   Message: treated mice grow smaller tumours than controls.
   Mode: SQL. Width: single column (89 mm).
   ```
   If something is missing, or you only say "make me a Nature figure", the skill shows the figure menu and asks for the rest. When it can read your file it checks it first (columns, n per group, missing values), says which figure type it chose and why, and never invents data.
2. **You get** one `.R` script (as a file where it can, otherwise one code block to paste) and a reply that ends with the exact lines to change at the top.
3. **Open it in RStudio and press *Source*.** The files appear in `nature_figures/` in R's working directory; if a rule fails, the script names it and saves nothing.

**Without AI.** The script is yours to reuse. You need R and RStudio. The tests ran on R 4.5.2; the penguins demo data in steps 2–4 ship with R 4.5 or later. Scripts install missing packages from CRAN on their first run, which takes longer; [`setup.R`](setup.R) installs everything at once and checks Arial and the PDF device.

1. **A diagram:** open [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) and press *Source*.
2. **A data figure, R mode:** open [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) and press *Source*. `DATA_FILE <- NULL` uses the built-in demo data; point `DATA_FILE` at another CSV with the same columns to use your own.
3. **The same figure, SQL mode:** near the top, change `MODE <- "r"` to `MODE <- "sql"` and press *Source* again. DuckDB now prepares the data; the figure and the source data are identical (byte for byte; the tests check this for every data example).
4. **Watch it refuse:** [`examples/showcase_demo.R`](examples/showcase_demo.R) saves a correct figure, then edits it to red–green colours, 4 pt text and gridlines. The kit blocks the edited figure and names each broken rule.

## What it can draw

77 figure types in 74 example scripts. Each name opens its script (paste it into RStudio and press *Source*); the [figure menu](docs/figure-menu.md) adds a picture and a request to copy for each.

| Topic | Figure types |
|---|---|
| **Compare groups** | [Box plot with every point](examples/data_box_points_r_or_sql.R) · [Grouped bars with points](examples/data_grouped_bars_r_or_sql.R) · [Paired before–after](examples/data_paired_slopes_r_or_sql.R) · [SuperPlot (replicates)](examples/data_superplot_r_or_sql.R) · [Forest plot](examples/data_forest_plot_r_or_sql.R) · [Regression coefficients](examples/data_coefficient_plot_r_or_sql.R) · [Event study](examples/data_event_study_r_or_sql.R) · [Method benchmark](examples/data_benchmark_dots_r_or_sql.R) · [qPCR relative expression (ΔΔCt)](examples/data_qpcr_ddct_r_or_sql.R) · [Volcano plot](examples/data_volcano_r_or_sql.R) · [Manhattan and QQ plot (GWAS)](examples/data_manhattan_qq_r_or_sql.R) · [UpSet plot (overlap of sets)](examples/data_upset_r_or_sql.R) |
| **Relationships and fits** | [Scatter with fitted lines](examples/data_scatter_regression_r_or_sql.R) · [Log–log power law](examples/data_loglog_powerlaw_r_or_sql.R) · [Binned scatter (very large n)](examples/data_binned_scatter_r_or_sql.R) · [Means with error bars on both axes](examples/data_xy_errorbars_r_or_sql.R) · [PCA scores](examples/data_pca_scores_r_or_sql.R) · [Model fit with residuals](examples/data_fit_residuals_r_or_sql.R) · [Linearised physical law](examples/data_clausius_clapeyron_r_or_sql.R) · [Correlation matrix](examples/data_corr_matrix_r_or_sql.R) |
| **Biology and medicine** | [Kaplan–Meier survival curves with numbers at risk](examples/bio_survival_r_or_sql.R) · [Pharmacokinetics: concentration–time curve and AUC](examples/data_pk_r_or_sql.R) · [Dose response by group](examples/data_dose_response_r_or_sql.R) · [Dose–response curve with EC50](examples/data_dose_response_4pl_r_or_sql.R) · [Michaelis–Menten kinetics](examples/data_michaelis_menten_r_or_sql.R) · [Calibration of a clinical prediction model](examples/data_calibration_r_or_sql.R) · [Power curve (sample size)](examples/math_power.R) · [Single-cell embedding (t-SNE/UMAP)](examples/data_tsne_embedding_r_or_sql.R) · [Marker-gene dot plot](examples/data_marker_dotplot_r_or_sql.R) · [Phylogenetic tree](examples/data_phylo_tree_r_or_sql.R) · [Power spectrum and spectrogram (EEG)](examples/data_spectrum_r_or_sql.R) · [Gene-expression noise (Gillespie)](examples/math_gillespie.R) · [Epidemic model (SIR/SEIR)](examples/math_epidemic.R) · [Bland–Altman agreement plot](examples/data_bland_altman_r_or_sql.R) · [Waterfall and swimmer plots (tumour response)](examples/data_waterfall_swimmer_r_or_sql.R) |
| **Time, distributions and spectra** | [Time course (mean ± band)](examples/data_time_course_r_or_sql.R) · [Time series with uncertainty band](examples/data_timeseries_band_r_or_sql.R) · [Several curves with bands in one panel](examples/data_band_overlay_r_or_sql.R) · [Histogram with density](examples/data_histogram_density_r_or_sql.R) · [Raincloud or violin plot](examples/data_raincloud_r_or_sql.R) · [Stacked (offset) spectra](examples/data_stacked_spectra_r_or_sql.R) |
| **Maps, grids and space** | [Colour map with contours](examples/data_field_map_r_or_sql.R) · [Clustered heatmap](examples/data_clustered_heatmap_r_or_sql.R) · [Global anomaly map](examples/data_anomaly_map_r_or_sql.R) · [Spatial point pattern (Voronoi, Ripley's L)](examples/data_spatial_r_or_sql.R) |
| **Evaluate a model** | [Classifier evaluation (ROC, confusion matrix)](examples/data_ml_evaluation_r_or_sql.R) · [Learning curves](examples/data_learning_curves_r_or_sql.R) · [Bayesian regression by MCMC](examples/data_mcmc_r_or_sql.R) |
| **Networks and the shape of data** | [Network: modules, degrees, hubs](examples/data_network_r_or_sql.R) · [Persistent homology](examples/data_tda_persistence_r_or_sql.R) · [Mapper graph](examples/data_mapper_r_or_sql.R) |
| **Mathematics (no data)** | [Phase portrait](examples/math_phase_portrait.R) · [Slope field](examples/math_slope_field.R) · [Bifurcation diagram](examples/math_bifurcation.R) · [Hopf bifurcation](examples/math_hopf.R) · [Graph properties (matching, Euler, Hamilton)](examples/math_graph_properties.R) · [Graph isomorphism](examples/math_isomorphism.R) · [Simplicial complex](examples/math_simplicial.R) |
| **Algorithms, logic and counting** | [Recursion tree](examples/logic_recursion_tree.R) · [State machine](examples/logic_state_machine.R) · [Dynamic-programming table](examples/logic_dp_table.R) · [Graph algorithms](examples/logic_graph_algorithms.R) · [Topological order](examples/logic_topological_order.R) · [Graph colouring](examples/logic_graph_colouring.R) · [Binary search tree](examples/logic_binary_search_tree.R) · [Hasse diagram](examples/logic_hasse_diagram.R) · [Logic circuit with truth table](examples/logic_logic_circuit.R) · [Sorting network](examples/logic_sorting_network.R) · [Maximum flow and minimum cut](examples/logic_max_flow.R) · [Stars and bars](examples/logic_stars_and_bars.R) · [Set partitions (Stirling, Bell)](examples/logic_set_partitions.R) · [Product-rule counting](examples/logic_slot_counting.R) |
| **Study design** | [Sample flow diagram (CONSORT style)](examples/data_exclusion_flowchart_r_or_sql.R) · [Study design timeline](examples/logic_timeline.R) |
| **Bring your own data** | [Gel or western blot with densitometry](examples/byod_gel_blot_r_or_sql.R) · [Microscopy plate (channels and merge)](examples/byod_microscopy_plate_r_or_sql.R) · [Gene-set enrichment dot plot](examples/byod_enrichment_r_or_sql.R) · [Powder XRD with reference sticks](examples/byod_xrd_r_or_sql.R) |

- **Data and no data.** Data templates (`data_`, `bio_`, `byod_`) run in R mode or SQL mode. The `math_` and `logic_` templates are R only and need no data: you set equations, an edge list or a diagram's contents at the top, because there is no data step for SQL to do.
- **Computed, not drawn by hand.** Everything is computed (Newton's method, fourth-order Runge–Kutta, zero contours on a grid, augmenting paths, Hierholzer's and Tarjan's algorithms, backtracking search) and the legend says how and why the result holds. A grid check of dV/dt supports a Lyapunov argument but does not replace the proof; the epidemic model is deterministic, not a forecast.
- **Bring your own data.** A blot, a micrograph, an enrichment result or a diffraction pattern cannot be made up, so the four `byod_` templates have no demo data: until you set your files at the top, they stop before drawing, list the files they need and write nothing. They need: gel or blot, the uncropped image (PNG or TIFF), a lane table, band boxes in pixels and your ladder; microscopy plate, a CSV listing one image file per channel and the pixel size in µm; enrichment, the results table your tool wrote (the script runs no test itself); XRD, your pattern (`.xy` or `.csv`) and a peak list or a cubic lattice constant. The image templates crop, lay out and label your raw images and apply one linear display range to the whole image; they make no other pixel edits.
- **Structure rather than group differences.** The network, persistent-homology, Mapper and spatial templates answer questions about structure (demos: the yeast protein interaction network; on and off amacrine cells in a rabbit retina; persistence is computed with Ripser). Persistence and Mapper describe shape and make no test of significance; the spatial template gives Monte Carlo tests. The legends say what was computed.

## Your data and settings

Every script starts with a short settings block. Change only that, and add the column names and axis titles there. The settings you may change:

| Setting | What it does |
|---|---|
| `MODE` | `"r"` or `"sql"`: whether the data step is written in R or in DuckDB SQL (same figure) |
| `DATA_FILE` | your CSV or Excel (.xlsx, .xlsm, .xls) file; `NULL` uses the built-in demo data |
| `SHEET`, `SKIP` | Excel only: the sheet (a name such as `"Tumours"`, or a number; the first sheet by default) and the number of title rows above the header (`SKIP <- 1`) |
| `WIDE_COLS` | for a table with one column per group or time point: `WIDE_COLS <- c("Control", "Treated")` stacks it into two columns, `group` and `value`, which you then name in the settings |
| `COLOURS` | your own colours in series order, `c("#1B9E77", "#D95F02", "#7570B3")`, or by name, `c(blue = "#1B9E77")`; a red–green pair or a rainbow scale is still refused |
| `GROUP_COLOURS` | one colour for a named group, `c(Control = "grey50", Treated = "#D55E00")`, in its legend, curves or points and diagram boxes; the checks still apply; a name that is not a group stops the script and lists the groups |
| `UNIT_COL` | box points, raincloud, dose–response, scatter with regression, x–y error bars, grouped bars, Michaelis–Menten: the column that names the experimental unit when several rows come from one (`"mouse_id"` for 100 cells from each mouse): rows are averaged per unit, so the test and n count units, not rows; `"none"` confirms that every row is independent. If it is not set and a column named like an ID repeats inside a group, the script stops and asks (D2F-E3003) |
| `TARGET <- "document"` | larger text for reports and theses (Document mode, below) |

- **Leave everything below the settings as it is.** When Claude writes a script, it ends its reply with the exact lines to change.
- **Tidy table.** One header row at the top (short names, no merged cells), then one row per observation (a mouse, a patient, a sample) and one column per variable; no totals or notes rows; only numbers in number columns (`0.05`, not `<0.05` or `5%`). For an Excel sheet the script writes it to a temporary CSV, removes empty rows and columns, writes dates as `2026-12-07`, and stops with advice if the sheet or header looks wrong; R and SQL mode then read the same table.
- **CSV formats are detected.** A CSV saved by a European Excel (semicolons, decimal commas, Windows text), Excel's "CSV UTF-8", a CSV with a byte-order mark and a tab-separated file are read correctly without any setting. Compressed files (`.csv.gz`, `.tsv.gz`) work too.
- **Windows paths.** A plain backslash in an R path stops the script before any check can run. Use forward slashes, `"C:/data/my_file.csv"`, or put the path inside `r"( )"`, as in `r"(C:\data\my_file.csv)"`. Every data script repeats this in its header.

### Document mode

For homework, reports and thesis chapters set in 11–12 pt, add "document size" to the request. The script then sets
`TARGET <- "document"` and prints the same design larger; every other check runs unchanged.

| | Nature (default) | Document |
|---|---|---|
| Lengths | as designed: 89 or 183 mm wide | × 1.5: an 89 mm design prints 133.5 mm wide |
| Text | 5–7 pt; panel letters 8 pt bold | + 3 pt: 8–10 pt; panel letters 11 pt bold |
| Largest figure | 183 × 170 mm | 165 × 230 mm printed (`DOC_WIDTH_MM <- 160` for A4; `DOC_HEIGHT_MM` leaves room for a caption) |
| Files | PDF, SVG, PNG, TIFF | PDF, SVG, PNG at the printed size: insert at 100 % |

A design too large for the page stops with advice, such as stacking the panels.

## Tools

| File | What it does |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Turns each sheet of an Excel workbook into a CSV and checks the layout (the figure scripts also read .xlsx directly) |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | Makes your own ggplot2 figure Nature-standard |
| [`tools/combine_panels.R`](tools/combine_panels.R) | Combines figures made by several scripts into one multi-panel figure |
| [`tools/run_tests.R`](tools/run_tests.R), [`tools/audit_pdf.R`](tools/audit_pdf.R), [`tools/make_gallery.sh`](tools/make_gallery.sh) | For maintainers: the test suite, the PDF audit and the gallery |

To keep a CSV copy of a workbook, or to check it first, open [`tools/excel_to_csv.R`](tools/excel_to_csv.R), set `EXCEL_FILE` and press *Source*: it writes one CSV per sheet next to the workbook and reports repeated column names and text in number columns. With the skill you can give Claude the workbook itself.

### Adapting an existing figure

- **ggplot2 code:** paste it into the marked block of [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R), set the size and press *Source*. The script moves the title into the legend, applies the Nature theme, thins lines, shrinks points and labels, swaps up to seven discrete colours for colour-blind-safe ones, and runs every check.
- **Python (matplotlib or seaborn):** give the code to Claude; the skill translates it to ggplot2 (keeping your data reading and statistics), adapts it the same way and tells you what could not be carried over.
- **Only an image (PNG, JPG, screenshot):** it cannot be edited reliably, and journals do not allow it. Redraw it from the data with the matching template.

### Combining figures into one

1. Run each figure script first, in the same folder: every script also saves its figure as `nature_figures/<name>.rds`.
2. Open [`tools/combine_panels.R`](tools/combine_panels.R), list those files in `PANELS` and arrange them in `LAYOUT` (one letter per figure, one line per row, e.g. `"AB\nCC"`; `#` leaves a gap), then press *Source*.

The panels are re-lettered a, b, c … (a figure that already had panels a–c keeps one letter per panel), the combined figure is checked like any other, and a draft legend is assembled from the panels' own legends. A panel that gets too little room is refused rather than squeezed. Diagrams that draw their letters inside the drawing (epidemic model, Gillespie, graph isomorphism) keep those letters: put them first, or edit the letters.

### Command line, Docker and error codes

[`skill/data2fig/scripts/data2fig.R`](skill/data2fig/scripts/data2fig.R) runs from a terminal on macOS, Linux and Windows (`Rscript skill/data2fig/scripts/data2fig.R <command>`):

| Command | What it does |
|---|---|
| `doctor` | Checks this computer: R version, packages, Arial, a PDF device that embeds fonts |
| `verify SCRIPT.R` | Refuses a script whose kit was changed or that redefines a kit function or rule |
| `audit FIGURE.pdf` | Checks a finished PDF with the trusted kit, outside the script that made it (size, fonts, text sizes, overlaps, minus signs), and that no file changed since its provenance record |
| `render SCRIPT.R [DATA]` | Verifies, runs the script in an empty temporary folder, audits its PDFs, and only then copies the files to `nature_figures/`; the report keeps the statistics as a separate item for a person to review |
| `reproduce SCRIPT.R PROVENANCE.json [DATA]` | Runs the script again and compares the SVG and source data with the saved ones byte for byte |

[`Dockerfile`](Dockerfile) builds the same tools into an isolated environment: no network, read-only data, one writable folder, no root, CPU, memory and time limits ([docs/docker.md](docs/docker.md)). Every stop message starts with a code such as `D2F-E2001` (a column is missing); [the table of codes](skill/data2fig/references/error-codes.md) says what each means and what to do.

The published image `ghcr.io/suyuhan070406-ops/data2fig` needs no build; it holds no Arial (its licence forbids redistribution), so you mount your own font folder read-only ([docs/docker.md](docs/docker.md)). Without Docker, [`renv.lock`](renv.lock) records the exact package versions the tests ran with (R 4.5.2): `renv::restore()` installs them in a project library.

## How each script checks itself

Every script carries the same kit, [`src/kit.R`](src/kit.R), and checks in five stages:

| Stage | What is checked | If it fails |
|---|---|---|
| Before drawing | the font the devices will really use: Arial or Helvetica | stops and says how to install Arial |
| The plot, `nature_check()` | width and height; text 5–7 pt, super- and subscripts included; panel letters 8 pt bold lowercase; no gridlines; axis lines and ticks on continuous axes; no coloured text; red–green pairs a colour-blind reader cannot tell apart (simulated); rainbow scales; rows dropped from the plot; labels outside the figure | FAIL: nothing is saved |
| | line weights 0.25–1 pt; sentence-case axis titles with units; Okabe–Ito palette; point size | WARN: reported, does not block |
| The rendered PDF, `save_nature()` | fonts Arial or Helvetica, embedded as TrueType; every word 5–7 pt (panel letters 8 pt); no overlapping words; nothing cut off at the edge; no word crossed by a line, curve, point or border; true minus signs, not hyphens | nothing is saved |
| The source data, `write_source()` | every table of single rows (one per observation) is compared with your file by the kit itself: no value changed or invented, and no complete row left out unless the script said why with `exclude_rows(n, "reason")`; the result goes into the provenance record | D2F-E4006: the figure's files are removed |
| The statistics, `check_assumptions()`, `p_family()` | after a t test, ANOVA or regression: normality of the residuals (Shapiro–Wilk) and equal variances (Brown–Forsythe); several P values for one question adjusted (Holm by default) | reported in the legend and the provenance record; never blocks, a person decides |

Excerpt from `showcase_demo.R` after the bad edits (the other 12 rows pass):

```
Nature check: bad  (89 x 60 mm)
 check           status  detail
 Text floor      FAIL    smallest glyph 4.0 pt (min 5; plotmath scripts count at 70%)
 Axes and grid   FAIL    gridlines drawn: panel.grid.major.x, panel.grid.major.y
 Palette         WARN    outside Okabe-Ito and its tints: #E41A1C, #2CA02C
 Red-green pair  FAIL    red/orange and green not distinguishable for colour-blind readers: #E41A1C/#2CA02C (colour-blind distance 5)
BLOCKED: Figure fails the Nature spec: fix the FAIL rows above before saving.
```

The checks test measurable rules. They cannot tell whether the statistics are right, whether the figure answers your
question or whether it looks good, so look at the PNG preview. Rules and sources:
[docs/nature-rules.md](docs/nature-rules.md).

## Output files

Everything is written to `nature_figures/` in R's working directory:

- **The figure:** `<name>.pdf` (vector, Arial embedded, editable text; the file to submit), `.svg`, `.png` (600 dpi preview) and `.tiff` (300 dpi, for Extended Data).
- **`<name>_legend.txt`:** a draft legend built from the computed values: n, the test and exact P, 95 % confidence intervals where an estimate is reported, and the rows excluded for missing values.
- **`<name>_alt_text.txt`:** a short description of the figure for screen readers and journal submission systems.
- **`<name>_source_data.csv`:** the plotted numbers (R and SQL mode give byte-identical files).
- **`<name>.rds`:** the figure object, for combining figures.
- **`<name>_provenance.json`:** how the files were made: the data file's name and SHA-256 hash (MD5 on R before 4.5), the hash of each figure file, the R and package versions, the kit version and the time. Written only after every check passes.

The console shows a check table: each rule with PASS, WARN or FAIL and the measured value. Any FAIL stops the script before it saves.

## Tests and status

From the repository root, `Rscript tools/run_tests.R` runs each case in an empty folder with `Rscript --vanilla`: every example, in both modes where it has them, with identical R and SQL source data and SVG required; figures broken on purpose, which must all be blocked, and tricky but correct figures, which must all pass; the templates, which must stop cleanly without input and pass on synthetic inputs labelled "not data"; and document-mode figures, checked against the document bounds. Latest run: [results/results.md](results/results.md), 464 of 464 checks pass.

- **macOS:** the test suite passes, 464 of 464 checks (R 4.6.2, Apple silicon). The author also tested by hand in RStudio on 2026-12-07 (US Central Time): the new examples in R and SQL mode, document mode, a figure that must be refused, and the skill in Claude.
- **Windows:** the test suite passes, 464 of 464 checks, on [GitHub Actions](.github/workflows/tests.yml) (Windows Server, current R release). One user also followed the steps by hand and saved a figure.
- **Linux:** the test suite passes, 464 of 464 checks, on [GitHub Actions](.github/workflows/tests.yml) (Ubuntu, current R release, Arial installed). Many Linux systems lack Arial; the kit then stops before drawing and says how to install it.
- **Docker:** [a separate workflow](.github/workflows/docker.yml) builds the image and, with no network, read-only data and no root, checks the environment, draws, audits and reproduces one figure, and confirms that a script which weakens a rule is refused. It passes.
- **Benchmark on real data:** 8 requests on published datasets, each answered three times by Claude with the skill and three times without it ([benchmark/](benchmark/README.md)). On macOS all 48 scripts ran; the independent PDF audit passed 24 of 24 skill figures and 0 of 24 plain ones (19 of 24 if embedded fonts were not required). On Linux one skill script stopped because a label the agent added by hand lost Arial; kit 2.5.1 fixes that. Both arms handled repeated measurements correctly every time; only the skill arm reported excluded rows. The skill costs about 50 % more tokens per figure. Results: [macOS](results/benchmark.md), [Linux](results/benchmark_linux.md).
- **Independent users:** none yet. The protocol, standards and report form are in [docs/user-trial.md](docs/user-trial.md); reports will be listed in [results/user-trials.md](results/user-trials.md).
- **Mutation test:** [`tools/mutation_test.R`](tools/mutation_test.R) switches off each of the kit's 27 rules in turn and runs the figures broken on purpose; each must be stopped by the rule [listed for it](tests/broken/expected_rules.csv), so a rule that stops working is noticed. All 27 mutants are noticed ([results/mutation.md](results/mutation.md)). The first run noticed only 12 of 24: two checking layers hid each other and eight rules had no test; the new test cases closed those gaps.
- **Not covered:** interactive or web charts, other plotting languages, AI-generated images. Amino-acid sequences need a monospaced font, which the PDF audit rejects.
- **Other figure types:** [docs/figure-catalogue.md](docs/figure-catalogue.md) lists 119, many not in the menu yet. Ask anyway: the skill names the nearest type it can draw.

## Data notice

The scripts run on your computer. They read the data files you name (or a built-in demo dataset) and no others,
write their output into `nature_figures/` in R's working directory, and send your data nowhere. On the first run
they download missing R packages from CRAN (the repository set in R, otherwise `cloud.r-project.org`), which sees those download requests, not your
data. SQL mode runs DuckDB inside the R process. When you use the skill in Claude, whatever you give it (data, column
names, messages) is sent to Anthropic under your Claude account's terms; retention details beyond Anthropic's
published policies are not known to this project.

**Scripts are code.** A figure script is ordinary R code that runs with your user's permissions: read it before running it, as with any code an AI writes. To confirm that a script's kit (the rules and checks) is unchanged and that no line redefines a rule, run `Rscript skill/data2fig/scripts/data2fig.R verify your_script.R`. The provenance file records the data file's name, not its folder. To run a script isolated from your computer, use the Docker image ([docs/docker.md](docs/docker.md)).

## Repository map

| Path | What it is |
|---|---|
| [`skill/data2fig/`](skill/data2fig) | The Claude skill: `SKILL.md`, the kit and the templates |
| [`docs/`](docs) | Figure menu, rules and sources, figure catalogue |
| [`examples/`](examples) | One paste-into-RStudio script per figure, built by [`build.sh`](build.sh) |
| [`src/`](src) | The kit and the figure sources (edit these, then run `./build.sh`) |
| [`gallery/`](gallery) | Rendered figures: PNG preview and PDF |
| [`tests/`](tests), [`tools/`](tools), [`results/`](results) | Test cases, the runner and the latest results |
| [`setup.R`](setup.R), [`CLAUDE.md`](CLAUDE.md) | One-time package setup; notes for changing the code with Claude Code |
| [`Dockerfile`](Dockerfile), [`docs/docker.md`](docs/docker.md) | The isolated environment (no network, read-only data) |
| [`renv.lock`](renv.lock), [`tools/mutation_test.R`](tools/mutation_test.R) | Exact package versions; the mutation test of the checks |
| [`benchmark/`](benchmark/README.md) | Real-data benchmark against Claude without the skill: tasks, scripts, grader |

## Credits

- Figure rules: *Nature*'s figure guide. Colours: the Okabe and Ito palette, with colour-vision simulation after
  Machado, Oliveira and Fernandes (2009). Demo datasets: the R packages each example names in its header.
- Designed, specified and tested by Yuhan Su; code written with Claude Code.
- To cite data2fig, use **Cite this repository** on the GitHub page (from [CITATION.cff](CITATION.cff)).

## License

MIT: see [LICENSE](LICENSE).
