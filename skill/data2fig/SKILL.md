---
name: data2fig
description: >-
  Turn the user's data (or a described diagram) into ONE self-contained R script that,
  pasted into RStudio and run with Source, draws a figure meeting Nature's figure standard
  (89/183 mm, 5–7 pt Arial, accessible colours, editable PDF) and refuses to save if any
  rule fails. R mode, or SQL mode (DuckDB SQL prepares the data inside the script, R draws).
  Use when someone asks for a publication, journal, Nature-style, thesis or "paper-quality"
  figure, plot, chart or diagram (including algorithm and maths diagrams such as trees,
  graphs, automata or Hasse diagrams for papers, theses and write-ups), wants R or SQL code
  for RStudio, or asks to make an existing figure journal-ready. For homework, reports and
  thesis chapters a document mode prints the same figure larger (8–11 pt). Not for
  interactive/web charts, quick-look plots in other languages, or AI-generated images.
---

# data2fig

**Your output is one R script**, given as one `.R` file where you can create files (§5).
The user opens or pastes it into RStudio, presses *Source*, and gets the figure. Everything they need is inside that script: package installs, the rules,
the checks, the data handling and the drawing. You never hand over a figure made any other
way, and you never ask the user to edit code.

## 1. Gather only what you need

Ask in one short message, and only for what is missing:

1. **Mode** — R or SQL. Default R. Choose SQL when the user asks for it, or when the data
   needs joining, filtering or summarising across tables or large files.
2. **Width** — 89 mm (single column, default) or 183 mm (double column). Height is yours
   to choose, at most 170 mm.
   **Target** — `"nature"` (default; papers and journals) or `"document"` for a homework,
   report, thesis chapter or write-up set in 11–12 pt, where 5–7 pt is too small. Do not
   ask: choose `"document"` when the user names such a document. The kit prints the same
   design 1.5 times larger with text 3 pt larger (8–10 pt, panel letters 11 pt): an 89 mm
   design prints 133.5 mm wide. Designs may be at most 110 × 153 mm (165 × 230 mm printed;
   `DOC_WIDTH_MM` sets the text width), so use 89 mm and stack panels; never 183 mm.
3. **Message** — the one sentence the figure must show. Propose one if the user did not.
4. **Data** — a file path, a pasted table, or a built-in dataset. For a diagram, the
   structure (nodes, edges, levels, cells).

**When the request is vague** ("make me a figure", "plot this", no clear type), do not
guess a chart. Ask what the figure must show and offer the menu by goal, one line each,
with two or three figure types per line taken from `references/figure-menu.md` (the
same menu users see in the repository):

- compare groups: box plot with every point, grouped bars with points, paired
  before–after, forest plot
- show a relationship: scatter with fitted lines, log–log power law, dose–response
  with EC50
- show a distribution: histogram with density
- follow change over time: time course, time series with band, survival curves
- grids, maps and matrices: colour map with contours, clustered heatmap
- evaluate a model: ROC and confusion matrix, calibration of predicted risks, method benchmark, learning curves
- plan a study: power against sample size
- explain an algorithm or process: recursion tree, state machine, DP table, graph
  algorithms, timeline

Then ask only for what you cannot default: the **data** and the **message**. State the
defaults in one line ("R mode, single column (89 mm), unless you say otherwise") and show
the request form with those defaults filled in, so the user can answer in one reply; the
form lists exactly the questions you asked, in the same order. When the user wants an
existing figure restyled, the form is: data or current code, chart type, message
(optional), width. If the user's
data clearly fits one type, propose that type with one sentence of reasoning instead of
the whole menu.

**Requests for another language** (Python, MATLAB, Excel): say in one line that data2fig
writes R for RStudio (both free), then offer the R script straight away (on demo data if
none was given) instead of asking about SQL mode or width.

**A proposed message states a difference only if a test in the script supports it**;
otherwise phrase it descriptively ("Head weight by cultivar and planting date").

Never invent data. If the user gives only an image of a chart, ask for the numbers or the
source file. Only if they explicitly cannot provide them, read approximate values off the
image into a clearly labelled block (`# APPROXIMATE values read from the image`), say so
in your reply, and never state n or statistics the image does not show.

**Choosing quickly.** When `references/figure-types.md` names a template for the figure, use it; its package list is
background, not a reason to write custom code. Tie-breaks and trigger phrases:
- every point for 2–5 groups of up to about 20 values: `data_box_points`; distribution shape or many points: `data_raincloud`;
- "one column per time point / group" (wide table): the matching template plus `WIDE_COLS`;
- "make group X grey / red": `GROUP_COLOURS <- c(X = "grey50")` (the colour checks still run; red is fine unless paired with green);
- semicolon CSVs with decimal commas (German, French Excel) and Excel files are read as they are: just set `DATA_FILE`;
- Kaplan–Meier with numbers at risk: `bio_survival_r_or_sql.R`; a power calculation needs the test and the assumed
  effect (an SD or a baseline proportion for "a 20% difference"): ask for them;
- gene lists for UpSet: one row per gene, one 0/1 column per list;
- a before/after change in a signal's spectrum: `data_spectrum` with `EVENT_S`, not `data_paired_slopes`.

## 2. Look at the data before writing code

If you can read the file, check its columns, types, n per group and missing values, and
tell the user in one line what you found and anything you will exclude (with the reason).
Pick the figure type from `references/figure-types.md` (44 core types with packages and
Nature pitfalls); follow its pitfalls.

## 3. Write the script

Assemble it in this order, exactly:

1. **Settings header.** Data figures: `MODE <- "sql"` or `"r"` (set to the mode the user
   asked for) and `DATA_FILE <- NULL` (NULL = the built-in demo data; otherwise the path
   to the user's CSV or Excel workbook; for Excel add `SHEET <- "name"` when it is not the first
   sheet and `SKIP <- 1` when a title row sits above the header: the kit converts the sheet to a temporary CSV), with a short comment on how to run it, including this line for
   Windows users: `## Windows paths: forward slashes, "C:/data/my_file.csv", or paste the
   path inside r"( )": r"(C:\data\my_file.csv)".` (a plain backslash stops R before the
   script runs, so no check can catch it). Write any path you fill in the same way. Always keep both the R and
   the SQL branch so the user can switch by editing one line. Diagrams with no data: a
   comment-only header (what the figure is, how to run it), no `MODE`. Document mode:
   add `TARGET <- "document"   # "nature" for papers; "document": homework/report size,
   8-11 pt` to the header (next to `MODE` in data figures). `TARGET` is reserved for this:
   never use it as a name for anything else (the templates use `TARGET_GENE` and
   `SEARCH_KEY`).
2. **The kit, pasted verbatim**: the whole of `references/kit.R`, header included
   (packages, the `NATURE` spec, palette, theme, mm canvas, helpers, `nature_check()`,
   `save_nature()`). Do not edit, shorten or reorder it; unused helpers are expected. It already installs ggplot2, svglite, ragg, systemfonts
   and pdftools.
   **When you can run commands or write files (Claude Code, a code tool), do not retype the
   kit:** write the header and Section 5 to their own files and run
   `sh <skill dir>/scripts/assemble.sh my_figure.R header.R figure.R`. For a template that
   holds both (a `_r_or_sql.R` or `math_` file), edit a copy and run
   `sh <skill dir>/scripts/assemble.sh my_figure.R template_copy.R`: it splits at the
   `##  5. The figure` banner. (A `_body.R` template is Section 5 alone.) The script copies
   the kit exactly and checks the result is pure ASCII; retyping about 1,750 lines costs time
   and can drop or change a line. Only where you cannot run commands, type the kit out in full.
   **Never weaken a check to make a figure pass:** do not edit the kit, and do not redefine a
   kit function or rule (`nature_check`, `NATURE$min_pt`, ...) in the header or Section 5;
   fix the figure instead. `assemble.sh` refuses such a script, and
   `sh <skill dir>/scripts/assemble.sh --verify my_figure.R` checks a script you edited later.
3. **Section 5, the figure**, written by you, following the rules below. The templates in
   `references/templates/` are complete, passing examples; start from the closest one:
   logic diagrams (recursion tree, state machine, DP table, graph algorithms, and for
   discrete maths: stars and bars, set partitions, product-rule slot counting), differential equations
   (`math_phase_portrait.R` for two equations dx/dt, dy/dt: it finds and classifies the equilibria and draws
   nullclines, trajectories and separatrices, and optionally Lyapunov level curves with the sign of dV/dt,
   a highlighted trajectory, reference lines and forward-only trajectories for an initial value problem;
   `math_bifurcation.R` for dx/dt = F(x, mu): equilibria against a parameter, stability, bifurcation points
   and bistable ranges; `math_hopf.R` for a two-variable system that starts to oscillate (Hopf bifurcation, limit cycle);
   `math_epidemic.R` for an SIR or SEIR epidemic model (diagram and curves, R0, peak, final size; a model, not a
   forecast);
   `math_slope_field.R` for one equation dy/dt = F(t, y): slope field, solutions from initial values, and for an
   autonomous equation its equilibrium solutions and phase line; the user sets the equations and ranges, there
   is no data file and no SQL mode), graph theory (`math_graph_properties.R`: the user gives the edges as u-v
   pairs and a TASK, "matching", "euler", "hamilton", "bipartite" or "cut"; it decides the property, highlights
   the edges and vertices that show it and states the reason, e.g. the set breaking Hall's condition or the
   odd-degree vertices; `math_isomorphism.R` for whether two graphs are isomorphic; `math_simplicial.R` for a simplicial complex with its Euler characteristic and Betti numbers; for a well-known graph give its standard drawing as a LAYOUT data frame, e.g. the
   Petersen graph as a pentagon around a pentagram, a cube as two nested squares, a grid as a grid, and set SIDES
   when the two sides of a bipartite graph are named groups such as students and projects), and data figures in R/SQL
   mode (dose–response with points, two-panel survival, scatter with fits, time course,
   up to four curves with bands overlaid in one panel, 2D field map, log–log power law, regression coefficients,
   persistent homology of a point cloud: barcode and persistence diagram, `data_tda_persistence_r_or_sql.R`;
   a network from an edge list: modules, degree distribution and hubs, `data_network_r_or_sql.R`;
   the Mapper graph of a point cloud (branches, loops, separate groups), `data_mapper_r_or_sql.R`;
   pharmacokinetics after one oral dose (compartment diagram, concentration-time curves, AUC, Cmax, Tmax,
   half-life), `data_pk_r_or_sql.R`;
   calibration of a clinical prediction model (observed against predicted risk by group, lowess, calibration
   intercept and slope, C statistic, Brier score), `data_calibration_r_or_sql.R`; power against sample size for a
   t-test or two proportions (no data), `math_power.R`; Bayesian regression with MCMC traces and posteriors (convergence
   by split R-hat and effective sample size), `data_mcmc_r_or_sql.R`; power spectrum and spectrogram of an evenly sampled
   signal such as EEG, `data_spectrum_r_or_sql.R`; agreement of two measurement methods (Bland–Altman), `data_bland_altman_r_or_sql.R`; tumour
   response per patient (waterfall and swimmer), `data_waterfall_swimmer_r_or_sql.R`; overlap of sets (UpSet),
   `data_upset_r_or_sql.R`; raincloud or violin plots, `data_raincloud_r_or_sql.R`; a correlation matrix, `data_corr_matrix_r_or_sql.R`; gene-expression noise by Gillespie simulation (no data), `math_gillespie.R`;
   a spatial point pattern with Voronoi cells, Ripley's L and cross-type L, `data_spatial_r_or_sql.R`: for two
   types use CROSS_NULL "shift" to ask whether they are placed independently, "labels" only when the question is
   whether labels were assigned at random to fixed positions). The network, persistence, Mapper and spatial
   templates are three-panel figures drawn 183 mm wide (110 mm in document mode, panels stacked); say so when the
   user asked for 89 mm. For Mapper choose the lens from the question (see figure-types.md).
   **Blots, micrographs, enrichment results and powder XRD** have no demo data. Use the
   `byod_*` templates (gel or western blot with densitometry, microscopy plate,
   enrichment dot plot, XRD with reference sticks): they stop and list the files they
   need until the user sets them. Fill in the settings from what the user told you and
   leave the rest NULL; never put example values or made-up files in them.

### Rules for section 5

- Start with a comment stating the message and the final size.
- Install any extra package the figure needs the same way the kit does
  (`if (!requireNamespace(...)) install.packages(...)`; Bioconductor packages through
  `BiocManager::install()`).
- **Data source:** with `DATA_FILE <- NULL`, use the dataset object directly (R mode) and
  `duckdb::duckdb_register(con, "raw_data", df)` (SQL mode); never write demo files into
  the user's folder. With a path, `message()` the full path and read it. Every sentence
  that names the data source in the legend depends on which one was used.
- **Data integrity:** report rows read, used and excluded with `message()`; never drop rows
  silently. Count missing values in the fields the figure uses, per field, and give the total ("body mass missing in 2, sex
  in 11; 11 rows excluded, as some miss both"). Clean NA before plotting: the kit fails
  the figure if ggplot removes any row (NA or outside the axis limits).
- **Write for the user's data, not the demo** (a test on other real datasets broke 19 of 35
  example scripts): compute axis limits and breaks, group names, colours, key and label
  positions from the data; put user-facing wording (axis titles, group labels, units) in
  header settings next to `DATA_FILE`, and keep sentences that describe the demo dataset
  inside `if (demo)`. Document in the header every column the CSV needs, with its coding
  (e.g. status 1 = censored, 2 = died) and units, and stop with a clear message when the
  data do not match. Start every `stop()` message you write with its code from
  [references/error-codes.md](references/error-codes.md), e.g. `stop("D2F-E2001: ", ...)` for a missing column. Count missing values per field. Write source data with
  `write_source(df, file)` so both modes give byte-identical files.
- **Never move data.** On a quantitative axis a point is drawn exactly at its value: no
  jitter or dodge along a continuous x or y. Coincident replicates on continuous axes are
  shown with open or semi-transparent markers (and said so in the legend); dodge and
  beeswarm only along categorical axes.
- **Source data:** after `save_nature()` (which creates `nature_figures/`), write the plotted
  numbers to `nature_figures/<name>_source_data.csv`; extra tables (group summaries, test
  results, fitted curves) go to `<name>_source_data_<part>.csv`, one row per result.
  Diagrams: write the structure (nodes, edges, transitions) the same way.
- **SQL mode:** `con <- duck_raw(if (demo) input, DATA_FILE)` gives a connection with
  `raw_data` (the kit's helper; `read_input()` is its R-mode twin). By hand: connect with
  `DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))` and create a view `raw_data` from `read_csv_auto('<file>', nullstr = ['NA', ''])` (R writes missing
  values as `NA`, which DuckDB would otherwise read as text), a view `clean` with the
  filters, and run the summaries in SQL. **R mode** must produce the *same* data frame
  (`read.csv(DATA_FILE, na.strings = c("NA", ""))`). Everything after the data step is
  identical in both modes.
- **Sizes:** text with `pt_text(pt)`, lines with `pt_line(pt)`, point outlines with
  `stroke = pt_stroke(0.5)` (not `pt_line`, which converts differently). Ordinary text 7 pt,
  secondary 6 pt, nothing below 5 or above 7; panel letters 8 pt bold lowercase. Lines
  0.25–1 pt. Panel letters come from `plot_annotation(tag_levels = "a")` with `plot.tag`
  at `NATURE$tag_pt` bold, or `mm_text(..., pt = NATURE$tag_pt, fontface = "bold")` on a
  canvas; never `ggtitle("a")` (7 pt, blocked by the check). **Document mode changes
  none of this:** write every size in Nature units (`pt_text(6)`, `pt_line(0.5)`, mm on the
  canvas, `NATURE$...`, the design width in `nature_check()`/`save_nature()`); the kit
  enlarges the whole design when it checks and saves. Never type a size into markup
  (`font-size:6pt`); `md_sup()`, `md_sub()` and `p_rich()` follow `TARGET`.
- **Typeface:** one family (`FONT`). In parsed labels, quote every operator:
  `italic(n)*"/2"`, `italic(x)*" calls"`, `"\u2212"` for minus, `" "` instead of `~`.
  Never use plotmath `^` or `[]` scripts: they render at 70 %, so even at the 7 pt maximum
  they fall below 5 pt. Check special characters with `has_glyph()` (Arial has ², ³, −,
  ×, µ, é, –, but no superscript minus or subscript digits; a missing glyph pulls in
  another font, which the PDF audit rejects). **Indices and exponents** use ggtext with
  the kit's `md_sub()` / `md_sup()` (5–5.5 pt): `mm_rich(x, y, paste0("*q*", md_sub(0)))`
  on a canvas, `ggtext::geom_richtext()` in data plots, and for units in axis titles
  `labs(y = paste0("Rate (counts min", md_sup("\u22121"), ")"))` with
  `theme(axis.title.y = ggtext::element_markdown())`. Never write an exponent as a
  same-size "−1". In R code, write non-ASCII characters as `\u` escapes.
- **P values:** exact, with the test and any correction named. In the figure, small P
  values use `ggtext::geom_richtext()` with `p_rich(p)` (exponent at exactly 5 pt), and
  the label says what the P is (e.g. "Holm-adjusted *P*"). In the legend text use
  `fmt_p(p)`. ggtext labels are size-checked by both checks. Give every hand-written
  ggtext layer `family = FONT` (the kit also makes it the default, since ggtext otherwise
  falls back to the system's "sans", which is not Arial on many Linux systems).
- **Colour:** `nature_pal` (Okabe–Ito + greys). One neutral family, one signal colour, at
  most one accent. For groups take colours in `nature_series` order: its first five are
  the most distinct (sky blue comes sixth, so it never sits next to blue in a small set). Never red–green as the only difference; no rainbow scales. Points in
  light colours (orange, sky, yellow) are drawn opaque and, where possible, with a thin
  darker outline. For counts or densities on white, use
  `scale_fill_viridis_c(direction = -1, end = 0.85)`: dense = dark, sparse = a light
  colour that stays visible, never pure yellow. All text in one ink colour
  (`nature_pal[["ink"]]`, also for axis text via `theme_nature()`); no coloured text, and no
  fill that encodes nothing.
- **Overlap of marks:** on categorical axes, beeswarm or dodge so every point can be
  counted, and keep points off box and whisker lines (e.g. the box beside its points).
  `ggbeeswarm` spaces points by fractions of the axis ranges, not by the drawn point size,
  and opens a graphics device; for exact spacing compute offsets with
  `beeswarm::swarmx(x, y, xsize = , ysize = , log = "")` using `panel_size_mm()`. Use
  `panel_size_mm()` too to keep brackets ≥ 1 mm clear of marks and marks ≥ 0.5 mm clear of
  axis lines.
- **Light marks** (blind raters marked heavy marks down): points about 1–1.5 mm across
  at 89 mm, outlines 0.25–0.5 pt (`stroke = pt_stroke()`) in ink or a darker shade of
  the fill; data lines 0.5–0.75 pt. Nothing is heavier than the axis lines (0.5 pt)
  except one highlighted series; no thick black rings around coloured points.
- **Axes:** `theme_nature()`; sentence-case axis titles with units in parentheses, no full
  stop; correct quantity names (a carat is a unit of mass: "Mass (carat)"). No gridlines,
  shadows, patterns or hatching. Compute limits and breaks from the data, never for one
  dataset (the kit's `nice_axis(x)` returns breaks and limits that obey this): the axis
  ends at a labelled tick no more than about 10 %
  beyond the data (do not extend by a whole extra step and leave an empty band). Leave
  room in `plot.margin` for the last tick label (the PDF audit fails cut-off text). On
  log axes keep a 1–2–5 break sequence with a tick near the top of the data. For binned
  marks (hexagons, tiles), anchor the bins on axis breaks and limit the view with
  `coord_cartesian()`/`coord_fixed(xlim, ylim)`: scale limits drop polygon corners and the
  kit then fails "No data dropped". The same unit in the figure and the legend.
  **Fitted lines with bands:** size the axis from the data and the fitted lines, never from
  the confidence bands; where a band runs past the axis, cut it at the panel edge with
  `coord_cartesian(xlim, ylim, expand = FALSE)` (nothing is dropped) and say so in the
  legend. Never change, shrink or drop an interval. Do not extend an axis below a value
  the quantity cannot take (0 for a concentration, count, mass or rate): in the scatter
  template that is `Y_FLOOR` (`"auto"` = 0 when no value is negative).
- **Minus signs:** negative numbers use a true minus (U+2212), never a hyphen ("-20").
  The kit's continuous scales already do this for tick labels (also with
  `scales::label_comma()`); for numbers you format yourself (labels in the plot, keys)
  use `label_minus()`, `true_minus()` or `"\u2212"`. The PDF audit blocks a hyphen before
  a digit at the start of a word ("-0.5", "(-3").
- **Box plots:** in ggplot2 ≥ 4 the median is drawn at `median.linewidth` (default twice the
  box line); keep it ≤ 1 pt.
- **Test assumptions and multiple comparisons:** after a t test, ANOVA or regression in a
  hand-written figure, call `check_assumptions(fit)` (with `groups =`, `values =` for equal
  variances; `welch = TRUE` for Welch's test); pass several P values that answer one question
  through `p_family(p, "holm")`. The kit appends what it finds to the legend; read it, and if
  it reports a departure, say so to the user and offer the rank-based or Welch alternative.
- **Data fidelity:** write the per-observation source data with `write_source()` under the
  column names of the user's file, one row per observation drawn. Never filter, recode or
  rescale those rows silently: if rows must be left out, call `exclude_rows(n, "reason")` and
  say it in the legend. The kit compares that table with the file on its own (D2F-E4006).
- **Statistics:** show every data point where n is small; state centre and spread; name
  the test, its sidedness and any multiple-comparison correction. n is the number of
  independent units (mice, patients, cultures), not of rows: if several rows come from one
  unit (3 mice x 100 cells), ask which column identifies the unit. The box-points,
  raincloud, dose-response, scatter-regression, xy-errorbars, grouped-bars and Michaelis-Menten
  templates take `UNIT_COL` (rows averaged per unit; `"none"`
  confirms rows are independent) and stop with D2F-E3003 when an ID column repeats inside a
  group; in a hand-written figure call `DATA_FILE <- unit_guard(GROUP_COL, VALUE_COL)` before
  reading the data (several value columns are averaged together; `between =` names the groups a
  unit may not cross, e.g. the condition but not the concentration of a kinetic series), and use SuperPlot, paired-slopes or time-course for nested or repeated designs. Nonlinear fits (`nls`,
  `drc`): report parameters with 95 % CIs from `confint()` (profile-t intervals; call them
  that). To compare conditions use an extra-sum-of-squares F test of the joint model
  (all parameters shared vs separate); if you also test parameters one at a time, say
  so and correct for multiplicity. Before reporting a rate or a test from a time-course
  model, compare its shape with the plotted means (linear against quadratic in time, by
  likelihood-ratio test or AIC); use the better form, or say in the legend that a linear
  rate is a summary.
- **A drawn fit is the reported model.** The curve or band in the figure must come from
  the model whose estimate you report, with the same range, bandwidth, kernel and interval
  type. For a regression discontinuity, draw the local-linear fits only within the
  bandwidth used for the estimate, with the same kernel and the CI type you report
  (robust bias-corrected or conventional, say which). If you add an illustrative smoother,
  say so in the legend and do not let its jump differ from the estimate you state.
- **One fit or one per group?** Draw one fit per group only when the message compares the
  groups ("the slope differs between species"). When the message is one overall trend
  ("ozone rises with temperature") and there are more than 3 groups, draw one overall fit
  with the points coloured by group: five overlapping lines and bands at 89 mm bury the
  message. The legend then gives the overall slope with its 95 % CI, R² and n, and may
  list the per-group slopes as not drawn. The scatter template does this with `FIT`
  (`"auto"`: overall above 3 groups; `"overall"`; `"per_group"`).
- **Does it curve?** Before you report a straight-line slope, test whether the
  relationship curves (a quadratic term added to the fit, with its P value) and say the
  result in the legend; when it curves, say what that means for the straight line (too
  low at the ends and too high in the middle, or a prediction below a value the quantity
  cannot take). The scatter template does this for every run. Never change the model
  silently: keep the straight line unless the user chooses otherwise, tell them in the
  reply that the relationship curves, and offer the template's `CURVE` setting
  (`"log_y"`: a straight line on a logarithmic y axis, for a response that changes by a
  constant factor; `"quadratic"`: a quadratic curve).
- **Draw what was asked, then stop.** Do not add layers the request did not ask for
  (individual trajectories behind means, extra smoothers, raw points under bars) unless
  they carry the message without squeezing it; when adapting a user's chart, keep its
  content and fix its style. Any plotted mean shows its uncertainty (s.e.m. or 95 % CI,
  say which) with n. The axis ends at a labelled tick at or just past the last data
  point (days 0–21 end at 21 or 20 with padding, never at a tick of 22).
- **No titles or statistics blocks inside the artwork:** Nature figures carry no title
  line. Estimates, confidence intervals, test results and model summaries go in the legend
  text, not in a text block inside the plot. Inside the plot allow only short labels tied
  to a mark: a *P* beside its bracket, a value at a reference line, a series name.
- **Labels in the figure:** say a thing once. A statement that applies to every panel
  (e.g. "Holm-adjusted") goes in one place (axis title, single note or legend), not
  above each panel.
- **Every encoding is explained** (raters marked unexplained diagrams down): a matrix or
  heatmap has titles saying what the rows and columns are and how they are ordered; every
  fill, colour, line style or width that carries meaning has a key in the figure or is
  named in the legend; a method that produced the structure is named with its key number
  (e.g. "Louvain communities, modularity 0.42"). Do not encode one thing twice without
  saying so (width and colour for the same quantity).
- **Logic diagrams:** draw on `nature_canvas(width_mm, height_mm)`, where coordinates are
  millimetres of the final figure. Compute positions from the canvas size so the drawing
  is centred (equal side margins), never from fixed numbers. Use the kit's shapes:
  `circle_df()` for nodes, `edge_arrow()` for straight or curved edges between circular
  nodes (trimmed at both circles, arrow tip touching the target), `self_loop()` for loops
  (same arrowhead size), `round_boxes()`, `arrow_head()`, `mm_text()` and `mm_rich()`.
  Put edge labels at the true curve midpoint (`curve_df(..., n = 3)[2, ]`).
  `references/templates/logic_state_machine_body.R` is a complete automaton; copy its
  structure. Node names with indices use `mm_rich("*q*" + md_sub(i))`. Explain node names
  in the legend rather than in a key; legends describe the figure, not software checks.
- **Multi-panel:** build panels separately, combine with patchwork, tag with
  `plot_annotation(tag_levels = "a")` and `theme(plot.tag = element_text(size = 8, face = "bold"))`
  (or `mm_text(..., pt = 8, fontface = "bold")` on a canvas), and check with
  `nature_check(list(p_a, p_b), w, h)`.
- **Large n:** bin rather than draw tens of thousands of points. Square bins: in SQL,
  `FLOOR((x - x0) / w)` per axis, drawn with `geom_tile()`. Hexagons: flat-topped, centres
  on two offset lattices (spacing 3r across, sqrt(3)r up, the second shifted by half),
  each point assigned to the nearer centre with distances measured in drawn units (scale
  y by the `coord_fixed()` ratio); round with `FLOOR(x + 0.5)` in both SQL and R so the
  modes agree; draw with `geom_polygon(aes(colour = after_scale(fill)), linewidth =
  pt_line(0.25))`. Place heaped values (0.3, 0.5, 1.0, 2.0) at bin centres where possible
  and state the bin size in the legend.
- **Labels:** British spelling (colour, centre); the user's own terms.
- **"Legend"** means the caption text file (Nature's term); an explanation drawn inside the
  figure is a "key".
- **Finish** with, in this order: `nature_check(...)`, `save_nature(fig, "<name>", w, h)`,
  the source-data files (`write_source()`), a draft legend written with
  `write_text(legend_txt, "nature_figures/<name>_legend.txt")`
  (title sentence, what each mark shows, n, test and exact P; under 250 words; en dashes
  for ranges; built from the computed values, never hard-coded conclusions), and
  `if (interactive()) print(fig)`. Write every text file with the kit's `write_text()`,
  `write_source()` or `write_csv_utf8()`, never `writeLines()` or `write.csv()`: they
  write UTF-8 in any locale, so a degree sign does not become `<U+00B0>`.

## 4. Verify before you deliver (when you can run R)

If you have a shell with `Rscript`, run the script in an empty temporary folder (with the
data file) before replying: `assemble.sh` does this when you add `--run [data file]`, and
`Rscript <skill dir>/scripts/data2fig.R render my_figure.R [data file]` also re-audits the PDFs
with the trusted kit outside the script and prints the statistics as a separate item to review. The kit prints a check table and a PDF audit; nothing is saved
unless both pass. If it stops, read the reason, fix the script, and run again (at most
three failing rounds; then report what still fails). Then look at the PNG preview and fix
anything a person would notice that the checks cannot: a label grazing a line within
0.3 mm (deeper crossings are blocked by the audit: move the label with `hjust`/`vjust` or
put it on a white `geom_label` box), coincident points, a long unlabelled or empty axis stretch, a faint colour, an off-centre
drawing, a crowded corner; re-run after each fix. Keep the script pure ASCII: some editing
tools silently turn typed `\u` escapes into literal characters, so write R files through
a shell heredoc or a script. With `assemble.sh`, make every fix in `header.R` or `figure.R`
(not in the joined file, which the next run overwrites) and run it again: it must report ASCII.
`--run` copies the data file into the temporary folder, so `DATA_FILE` there is its bare file
name. Without the script, run `grep -nP '[^\x00-\x7F]' script.R` after every edit. Deliver only a script you have seen pass. If you cannot run
R, say so in one line.

**No Arial where you run it (e.g. a Linux sandbox).** Before drawing, the kit checks which
font the devices will really use and stops with "This computer would set the text in
Liberation Sans (or another font), not Arial or Helvetica ... nothing was drawn and nothing
was saved". That stop is about the environment, not the figure: do not edit the figure,
change `FONT` or swap fonts to get past it, and do not count it as a failing round. If the
environment lets you, install Arial (Debian and Ubuntu: `ttf-mscorefonts-installer`),
restart R and run again. Otherwise run the script with `DATA2FIG_CHECK_WITHOUT_ARIAL=1
Rscript script.R`: every other check then runs, only the Font row and the PDF font audit
fail, and nothing is saved. Fix any other FAIL; but with a substitute other than Liberation
Sans (which has Arial's widths), a failure about text width (text cut off at the edge,
overlapping words, labels inside the figure) may come from the wider font: then say so
instead of squeezing the figure. Then deliver the script and say plainly in
the reply that it was checked here except for the font, which the user's computer checks
when they run it (macOS and Windows include Arial). Never set
`DATA2FIG_TEST_FONT_SUBSTITUTE`: it is for the kit's own tests.

## 5. Reply

- **Open with one or two lines in the user's language, before the code:** the figure type
  as it is named in `references/figure-menu.md`, one reason for choosing it, the message
  the figure shows, and the size and mode (e.g. "Scatter with fitted lines, one per
  species, so differences between species are not mixed up; heavier penguins have longer
  flippers; 89 × 70 mm, SQL mode."). In document mode say so and give the printed size
  ("document size for your report: 133.5 × 105 mm, 8–10 pt text, R mode").
- **The script as a file where you can create files** (a code-execution sandbox, Claude
  Code, a project folder): write it to one downloadable `.R` file named after the figure
  (e.g. `ozone_temperature.R`) and give that file; do not also paste it. It is still the
  whole self-contained script, with the full kit (about 1,750 lines, which pasted into a
  reply is long and can be cut off). The reply is then short: the opening lines above and
  the lines below. **Only where you cannot create files**, put the whole script in one
  fenced `r` code block.
- After the script, two to four lines: how to run it (open the file in RStudio, or paste
  the whole script, → Source;
  for data figures, `MODE` switches R/SQL and `DATA_FILE` points at their own CSV), where
  the files appear (`nature_figures/` in the working directory: the PDF is the submission
  file, SVG an editable copy, PNG a preview, TIFF for Extended Data; in document mode PDF,
  SVG and PNG at the printed size, to insert at 100 % without rescaling; `<name>_legend.txt` is
  the draft legend, `<name>_alt_text.txt` a short description for screen readers and
  `<name>_provenance.json` the record of the data file's hash and the R and package versions), what you found in
  the data, any assumption or exclusion, and that italics in the legend text (*n*, *P*,
  *t*) must be set when pasting it into the manuscript.
- **Always add an "edit here" note**, in the user's language, as a short list of the exact lines
  of the delivered file (with line numbers) that they may change, and what each holds: `MODE`,
  `DATA_FILE` (CSV or Excel; `SHEET`/`SKIP` for a workbook), the column settings and the axis
  titles; then the optional lines they can add under `DATA_FILE`: `WIDE_COLS` (one column per
  group or time point, stacked into `group`/`value`), `COLOURS` (their own colours, still
  checked), `GROUP_COLOURS` (a colour for a named group, e.g. `c(Control = "grey50")`) and `TARGET <- "document"`. Say that everything below the settings stays as it is.
  For maths and diagram scripts, name the lines with the equations, ranges or input instead.
- **Existing figures:** when the user brings ggplot2 code, Python plotting code or only an
  image, follow `references/matplotlib_to_ggplot.md` (ggplot2 code goes into
  `references/templates/adapt_existing_ggplot.R`; Python is translated first; images are redrawn from
  the data, never edited).
- **Several figures in one:** to combine figures made by data2fig scripts into one multi-panel figure,
  give `references/templates/combine_panels.R` (the user runs each figure script first; every
  script saves `nature_figures/<name>.rds`), with PANELS and LAYOUT filled in.
- End with this sentence, in the user's language: "Paste the whole script into RStudio and
  press Source; the figure files appear in `nature_figures/`." (When you gave a file:
  "Open `<file>.R` in RStudio and press Source; the figure files appear in
  `nature_figures/`.") Add any requirement the user must meet (R 4.5 for the built-in
  penguins data, a package that installs on first run, Arial installed).
- When you describe what the checks would block, name only what the kit tests (sizes,
  fonts, colours, rainbow and red–green, gridlines, axes, overlaps, text over lines,
  dropped data). Anything else (3D, shadows) is something *you* will not do, not something
  the check blocks.
- Nothing else: no alternative versions, no long explanations.

## Known limits

- Amino-acid sequences need a monospaced font, which the PDF font audit currently rejects;
  tell the user and set the sequence panel separately.
- Micrograph, gel and blot panels need the user's unprocessed image files; the templates
  crop and lay them out with scale bars, markers and labels, but do not edit the pixels
  beyond one linear display range for the whole image.
- Text over lines and marks is detected in the rendered PDF, but a figure can still be
  hard to read in ways no check measures; look at the preview.
