# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

data2fig is a Claude skill that turns your data, or a description of a diagram, into **one R script**. Paste the
script into RStudio and press *Source*: it draws a figure that meets *Nature*'s figure standard (89 or 183 mm wide,
5–7 pt Arial, 8 pt bold panel letters, colours that colour-blind readers can tell apart, editable PDF and SVG),
checks the figure against those rules, and **saves nothing if any rule fails**. The data step is written in R, or in SQL mode in DuckDB SQL; both
give the same figure. A document mode prints the same figure larger for homework, reports and theses.

> **Only edit the top of a script.** Every script starts with a short settings block: `MODE` ("r" or "sql"), `DATA_FILE` (your CSV or Excel file), the column names and the axis titles. Optional lines you can add there: `SHEET` and `SKIP` (Excel), `WIDE_COLS` (a table with one column per group or time point), `COLOURS` (your own colours) or `GROUP_COLOURS` (one colour for a named group; the checks still apply) and `TARGET <- "document"` (larger text for reports and theses). Leave everything below the settings as it is. When Claude writes a script, it ends its reply with the exact lines to change.

| Data figure | Biology figure | Algorithm diagram |
|---|---|---|
| ![Scatter with fitted lines](gallery/scatter_regression.png) | ![Survival curves](gallery/survival.png) | ![Graph colouring](gallery/graph_colouring.png) |

**[Figure menu: 77 figure types in 74 example scripts, each with a picture and a request to copy →](docs/figure-menu.md)**

## What you get

- **One self-contained script:** package installs, rules, checks, data step and drawing in one `.R` file.
- **A check table** in the console: each rule with PASS, WARN or FAIL and the measured value. Any FAIL stops the
  script before it saves.
- **Four figure files** in `nature_figures/`: PDF (vector, Arial embedded, editable text; the file to submit), SVG,
  PNG (600 dpi preview) and TIFF (300 dpi, for Extended Data).
- **Source data:** the plotted numbers as CSV.
- **A draft legend** built from the computed values: n, the test and exact P, 95 % confidence intervals where an
  estimate is reported, and the rows excluded for missing values.
- **R = SQL:** switching `MODE` gives byte-identical source data; the tests check this for every data example.

## How to use it

1. **Add the skill.** The skill is the folder [`skill/data2fig`](skill/data2fig). In Claude Code, copy it into
   `~/.claude/skills/`. In the Claude app, upload it as a custom skill (a `.zip` of the folder).
2. **Ask in four lines.** If something is missing, or you just say "make me a Nature figure", the skill shows the
   figure menu and asks for the rest:
   ```
   Make a Nature figure with data2fig.
   Data: tumours.csv (columns: mouse, group, day, volume_mm3)
   Message: treated mice grow smaller tumours than controls.
   Mode: SQL. Width: single column (89 mm).
   ```
   When it can read your file, the skill checks it first (columns, n per group, missing values). It says which
   figure type it chose and why, and never invents data.
3. **Open the script in RStudio and press *Source*.** The skill gives it as one `.R` file where it can, otherwise as
   one code block to paste. The files appear in `nature_figures/` in R's working directory; if a rule fails, the
   script names it and saves nothing.

**Reuse it without AI.** The script is yours. Point `DATA_FILE` at another CSV with the same columns, or change
`MODE`, and press *Source* again.

## Try it in two minutes, without AI

You need R and RStudio. The tests ran on R 4.5.2; the penguins demo data in steps 2–4 ship with R 4.5 or later.
Scripts install missing packages from CRAN on their first run, which takes longer; [`setup.R`](setup.R) installs
everything at once and checks Arial and the PDF device.

1. **A diagram:** open [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) and press *Source*.
2. **A data figure, R mode:** open
   [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) and press *Source*.
   `DATA_FILE <- NULL` uses the built-in demo data.
3. **The same figure, SQL mode:** near the top, change `MODE <- "r"` to `MODE <- "sql"` and press *Source* again.
   DuckDB now prepares the data; the figure and the source data are identical.
4. **Watch it refuse:** [`examples/showcase_demo.R`](examples/showcase_demo.R) saves a correct figure, then edits it
   to red–green colours, 4 pt text and gridlines. The kit blocks the edited figure and names each broken rule.

## Document mode

For homework, reports and thesis chapters set in 11–12 pt, add "document size" to the request. The script then sets
`TARGET <- "document"` and prints the same design larger; every other check runs unchanged.

| | Nature (default) | Document |
|---|---|---|
| Lengths | as designed: 89 or 183 mm wide | × 1.5: an 89 mm design prints 133.5 mm wide |
| Text | 5–7 pt; panel letters 8 pt bold | + 3 pt: 8–10 pt; panel letters 11 pt bold |
| Largest figure | 183 × 170 mm | 165 × 230 mm printed (`DOC_WIDTH_MM <- 160` for A4; `DOC_HEIGHT_MM` leaves room for a caption) |
| Files | PDF, SVG, PNG, TIFF | PDF, SVG, PNG at the printed size: insert at 100 % |

A design too large for the page stops with advice, such as stacking the panels.

## Every figure type

Each name opens its script (paste it into RStudio and press *Source*). Data templates (`data_`, `bio_`, `byod_`) run in R mode or SQL mode; the maths and diagram templates are R only, because there is no data step for SQL to do. The [figure menu](docs/figure-menu.md) adds a picture and a request to copy for each.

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

## Bring your own data

A blot, a micrograph, an enrichment result or a diffraction pattern cannot be made up, so these four figure types
are templates with no demo data. Until you set your files at the top, a template stops before drawing, lists the
files it needs and writes nothing.

| Template | Your files |
|---|---|
| [Gel or western blot with densitometry](examples/byod_gel_blot_r_or_sql.R) | the uncropped image (PNG or TIFF), a lane table, band boxes in pixels, your ladder |
| [Microscopy plate (channels and merge)](examples/byod_microscopy_plate_r_or_sql.R) | a CSV listing one image file per channel, and the pixel size in µm |
| [Gene-set enrichment dot plot](examples/byod_enrichment_r_or_sql.R) | the results table your enrichment tool wrote (the script runs no test itself) |
| [Powder XRD with reference sticks](examples/byod_xrd_r_or_sql.R) | your pattern (`.xy` or `.csv`) and a peak list or a cubic lattice constant |

The image templates crop, lay out and label your raw images and apply one linear display range to the whole image;
they make no other pixel edits.

## Mathematics and models: equations, graphs, topology and simulation

Nine templates draw from equations or an edge list instead of data. Set them at the top of the script; there is no
data file and no SQL mode.

| Template | What it draws |
|---|---|
| [Phase portrait](examples/math_phase_portrait.R) | for dx/dt = f(x, y), dy/dt = g(x, y): direction arrows, nullclines, the equilibria with their type (node, spiral, saddle, centre) from the Jacobian's eigenvalues, trajectories and the separatrices of saddles. Optional: level curves of a Lyapunov function V with the sign of dV/dt, a highlighted trajectory, reference lines, trajectories only forwards in time |
| [Slope field](examples/math_slope_field.R) | for dy/dt = F(t, y): the slope field and the solutions from your initial values; for an autonomous equation, its equilibrium solutions and phase line, each equilibrium stable, unstable or semi-stable |
| [Bifurcation diagram](examples/math_bifurcation.R) | for dx/dt = F(x, μ): the equilibria against the parameter, stable solid and unstable dashed, the bifurcation points found and named (saddle-node, transcritical, pitchfork), and the parameter ranges with two stable states (bistability, hysteresis) |
| [Hopf bifurcation](examples/math_hopf.R) | for dx/dt = f(x, y, μ), dy/dt = g(x, y, μ): when the system starts to oscillate as μ changes. The equilibrium against μ (stable solid, unstable dashed), the range of the stable limit cycle, the Hopf points with their frequency and type (supercritical or subcritical), the phase plane with the cycle, and the time course |
| [Epidemic model](examples/math_epidemic.R) | SIR or SEIR: the compartment diagram with its rates and the share of the population in each compartment over time; R0, doubling time, peak, final size and herd-immunity threshold. A deterministic model, not a forecast |
| [Graph properties](examples/math_graph_properties.R) | for a graph given as u-v edges: a maximum matching (and, when it fails, the set that breaks Hall's condition), an Euler circuit or trail numbered in order (or the odd-degree vertices that rule it out), a Hamiltonian cycle or path (or an exhaustive search showing none), the two sides of a bipartite graph (or a shortest odd cycle), cut vertices and bridges |
| [Graph isomorphism](examples/math_isomorphism.R) | for two graphs given as u-v edges: whether they are the same graph. An isomorphism found by VF2 search, shown by redrawing one graph on the other's layout, or the invariant that proves they differ |
| [Simplicial complex](examples/math_simplicial.R) | for triangles, edges and vertices given by name: the complex drawn in the plane, its Euler characteristic V − E + F and its Betti numbers (pieces, holes, cavities) from the boundary matrices over Z/2 |
| [Power curve](examples/math_power.R) | for planning a study: power against sample size for a t-test (two groups or paired) or two proportions, one curve per assumed effect, with the sample size each needs for 80% power (exact noncentral t distribution) |
| [Gene-expression noise (Gillespie)](examples/math_gillespie.R) | for gene → mRNA → protein (or protein made and lost directly) with given rates: single-cell copy numbers over time by exact stochastic simulation, the deterministic average, and the cell-to-cell spread against theory (Fano factor; negative binomial or Poisson) |

Everything is computed (Newton's method, the fourth-order Runge–Kutta method, zero contours on a grid, augmenting
paths, Hierholzer's and Tarjan's algorithms, backtracking search), and the legend says how and why the result holds.
A grid check of dV/dt supports a Lyapunov argument; it does not replace the proof.

## Networks, topology and space

Four data templates (R or SQL mode) for questions about structure rather than differences between groups:

| Template | What it shows |
|---|---|
| [Network](examples/data_network_r_or_sql.R) | from an edge list: the modules, the degree distribution and the hubs (demo: the yeast protein interaction network) |
| [Persistent homology](examples/data_tda_persistence_r_or_sql.R) | whether many measurements per sample (cells, conformations, patients) form loops, clusters or voids: the points, the persistence barcode and the persistence diagram, computed with Ripser |
| [Mapper graph](examples/data_mapper_r_or_sql.R) | the overall shape of a point cloud: whether a trajectory branches, loops back or splits into separate groups |
| [Spatial point pattern](examples/data_spatial_r_or_sql.R) | positions of cells in a field: Voronoi cells, Ripley's L against complete spatial randomness, and whether two types are placed independently (demo: on and off amacrine cells in a rabbit retina) |

The legends say what was computed and how. Persistence and Mapper describe shape and make no test of
significance; the spatial template gives Monte Carlo tests.

## How each script checks itself

Every script carries the same kit, [`src/kit.R`](src/kit.R), and checks in three stages:

| Stage | What is checked | If it fails |
|---|---|---|
| Before drawing | the font the devices will really use: Arial or Helvetica | stops and says how to install Arial |
| The plot, `nature_check()` | width and height; text 5–7 pt, super- and subscripts included; panel letters 8 pt bold lowercase; no gridlines; axis lines and ticks on continuous axes; no coloured text; red–green pairs a colour-blind reader cannot tell apart (simulated); rainbow scales; rows dropped from the plot; labels outside the figure | FAIL: nothing is saved |
| | line weights 0.25–1 pt; sentence-case axis titles with units; Okabe–Ito palette; point size | WARN: reported, does not block |
| The rendered PDF, `save_nature()` | fonts Arial or Helvetica, embedded as TrueType; every word 5–7 pt (panel letters 8 pt); no overlapping words; nothing cut off at the edge; no word crossed by a line, curve, point or border; true minus signs, not hyphens | nothing is saved |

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

## Data from Excel

Data scripts read Excel workbooks (.xlsx, .xlsm, .xls) as well as CSV files.

1. **Tidy the sheet:** one header row at the top (short names, no merged cells), then one row per observation (a mouse, a patient, a sample) and one column per variable; no totals or notes rows; only numbers in number columns (`0.05`, not `<0.05` or `5%`).
2. **Point the script at the workbook:** `DATA_FILE <- "~/Desktop/results.xlsx"`. The first sheet is used; add `SHEET <- "Tumours"` (or a number) for another, and `SKIP <- 1` if a title row sits above the header. The script writes that sheet to a temporary CSV, removes empty rows and columns, writes dates as `2026-12-07`, and stops with advice if the sheet or header looks wrong. R and SQL mode then read the same table.
3. **Set the column names at the top and press *Source*.**

To keep a CSV copy, or to check a workbook first, open [`tools/excel_to_csv.R`](tools/excel_to_csv.R), set `EXCEL_FILE` and press *Source*: it writes one CSV per sheet next to the workbook and reports repeated column names and text in number columns. With the skill you can give Claude the workbook itself.
**Other tables.** A CSV saved by a European Excel (semicolons, decimal commas, Windows text) or Excel's "CSV UTF-8" is read correctly without any setting. A table with one column per group or time point (`Control`, `Treated`, …) is stacked by `WIDE_COLS <- c("Control", "Treated")`: the script then has two columns, `group` and `value`, to name in its settings. `COLOURS <- c("#1B9E77", "#D95F02", "#7570B3")` replaces the colours in series order (or by name: `COLOURS <- c(blue = "#1B9E77")`); a red–green pair or a rainbow scale is still refused. `GROUP_COLOURS <- c(Control = "grey50", Treated = "#D55E00")` gives named groups their own colour, in the legend, the curves or points and any diagram boxes of that group; a name that is not a group stops the script and lists the groups.

## Adapting an existing figure

- **ggplot2 code:** paste it into the marked block of [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R), set the size and press *Source*. The script moves the title into the legend, applies the Nature theme, thins lines, shrinks points and labels, swaps up to seven discrete colours for colour-blind-safe ones, and runs every check.
- **Python (matplotlib or seaborn):** give the code to Claude; the skill translates it to ggplot2 (keeping your data reading and statistics) and then adapts it the same way, telling you what could not be carried over.
- **Only an image (PNG, JPG, screenshot):** it cannot be edited reliably, and journals do not allow it. Redraw it from the data with the matching template.

## Combining figures into one

1. Run each figure script first, in the same folder: every script also saves its figure as `nature_figures/<name>.rds`.
2. Open [`tools/combine_panels.R`](tools/combine_panels.R), list those files in `PANELS` and arrange them in `LAYOUT` (one letter per figure, one line per row, e.g. `"AB\nCC"`; `#` leaves a gap), then press *Source*.

The panels are re-lettered a, b, c … (a figure that already had panels a–c keeps one letter per panel), the combined figure is checked like any other, and a draft legend is assembled from the panels' own legends. A panel that gets too little room is refused rather than squeezed. Diagrams that draw their letters inside the drawing (epidemic model, Gillespie, graph isomorphism) keep those letters: put them first, or edit the letters.

## Tools

| File | What it does |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Turns each sheet of an Excel workbook into a CSV and checks the layout (the figure scripts also read .xlsx directly) |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | Makes your own ggplot2 figure Nature-standard |
| [`tools/combine_panels.R`](tools/combine_panels.R) | Combines figures made by several scripts into one multi-panel figure |
| [`tools/run_tests.R`](tools/run_tests.R), [`tools/audit_pdf.R`](tools/audit_pdf.R), [`tools/make_gallery.sh`](tools/make_gallery.sh) | For maintainers: the test suite, the PDF audit and the gallery |

## Windows paths

A plain backslash in an R path stops the script before any check can run. Use forward slashes,
`"C:/data/my_file.csv"`, or paste the path inside `r"( )"`, as in `r"(C:\data\my_file.csv)"`. Every data script
repeats this in its header.

## Tests

From the repository root, `Rscript tools/run_tests.R` runs each case in an empty folder with `Rscript --vanilla`:

- every example, in both modes where it has them, with identical R and SQL source data and SVG required;
- figures broken on purpose, which must all be blocked, and tricky but correct figures, which must all pass;
- the templates, which must stop cleanly without input and pass on synthetic inputs labelled "not data";
- document-mode figures, checked against the document bounds.

Latest run: [results/results.md](results/results.md), 436 of 436 checks pass.

## Data notice

The scripts run on your computer. They read the data files you name (or a built-in demo dataset) and no others,
write their output into `nature_figures/` in R's working directory, and send your data nowhere. On the first run
they download missing R packages from CRAN (`cloud.r-project.org`), which sees those download requests, not your
data. SQL mode runs DuckDB inside the R process. When you use the skill in Claude, whatever you give it (data, column
names, messages) is sent to Anthropic under your Claude account's terms; retention details beyond Anthropic's
published policies are not known to this project.

## Status and limits

- **macOS:** the test suite passes, 436 of 436 checks (R 4.5.2, Apple silicon). The author also tested by hand in RStudio on 2026-12-07 (US Central Time): the new examples in R and SQL mode, document mode, a figure that must be refused, and the skill in Claude.
- **Windows:** one user followed the steps and saved a figure; the test suite has not been run on Windows.
- **Linux:** untested. Many Linux systems lack Arial; the kit then stops before drawing and says how to install it.
- **Not covered:** interactive or web charts, other plotting languages, AI-generated images. Amino-acid sequences
  need a monospaced font, which the PDF audit rejects.
- **Other figure types:** [docs/figure-catalogue.md](docs/figure-catalogue.md) lists 119, many not in the menu yet.
  Ask anyway: the skill names the nearest type it can draw.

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

## Credits

- Figure rules: *Nature*'s figure guide. Colours: the Okabe and Ito palette, with colour-vision simulation after
  Machado, Oliveira and Fernandes (2009). Demo datasets: the R packages each example names in its header.
- Designed, specified and tested by Yuhan Su; code written with Claude Code.

## License

MIT: see [LICENSE](LICENSE).
