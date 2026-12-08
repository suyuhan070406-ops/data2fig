# Figure menu: what you can ask for

This page lists every figure data2fig can draw. Each entry shows a picture, when to use
the figure, the data it needs and a request you can copy. Each example in the gallery
was drawn from a built-in demo dataset. Swap in your own file and columns.

## Start with your message, not the chart

Write down the one sentence your figure should prove, for example "treated mice grow
smaller tumours" or "price rises with carat as a power law". Then find the row below
that matches what that sentence does:

| My sentence… | Go to |
|---|---|
| compares groups or conditions | [Compare groups](#compare-groups) |
| says how one thing changes with another | [Show a relationship](#show-a-relationship) |
| shows how species or sequences are related | [Trees and phylogenies](#trees-and-phylogenies) |
| compares spectra or signals | [Spectra and signals](#spectra-and-signals) |
| describes how values are spread | [Show a distribution](#show-a-distribution) |
| follows something over time | [Follow change over time](#follow-change-over-time) |
| reads a grid, a map or a matrix | [Grids, maps and matrices](#grids-maps-and-matrices) |
| judges a model or classifier | [Evaluate a model](#evaluate-a-model) |
| asks how a network is organised (hubs, modules), or what shape many measurements form (loops, clusters, voids) | [Networks and the shape of data](#networks-and-the-shape-of-data) |
| explains an algorithm, a structure, a process or a study design | [Diagrams of algorithms and logic](#diagrams-of-algorithms-and-logic) |
| shows my own blot, micrograph, enrichment table or XRD pattern | [Bring your own data](#bring-your-own-data) |

## How to ask

Give the skill four things. It will ask for any you leave out.

```
Make a Nature figure with data2fig.
Data: my_file.csv (columns: ...)          <- or "no data: it is a diagram of ..."
Message: <the one sentence the figure must show>
Mode: R  (or SQL, if you want the data step written as SQL)
Width: single column (89 mm)  (or double column, 183 mm)
```

**For homework, a report or a thesis chapter**, add "document size" to the request. The
script then sets `TARGET <- "document"`: the same figure printed larger, about 134 mm wide
with 8–11 pt text, so it reads well next to 11–12 pt body text. Every check still runs.

You get back **one R script**. Paste it into RStudio and press *Source*. A folder
`nature_figures/` appears with:

- the figure as a PDF (the file to submit), SVG, PNG and TIFF;
- the plotted numbers as a CSV (source data);
- a draft figure legend and a short description of the figure for screen readers (alt text);
- the figure as an `.rds` file, for combining several figures into one with `tools/combine_panels.R`.

The script checks itself and saves nothing if a rule is broken: text size, width,
colours, gridlines, labels crossing lines and so on. To reuse it later without AI, change
`DATA_FILE` at the top to another file with the same columns and press *Source* again.

---

## Compare groups

| Figure | Use it when | Your data | Ask like this |
|---|---|---|---|
| <img src="../gallery/box_points.png" width="240"><br>**Box plot with every point** ([script](../examples/data_box_points_r_or_sql.R)) | a few groups, and readers should see every measurement, not just the mean | one row per measurement: a group column and a number column | *Data: insects.csv (spray, count). Message: sprays C, D and E leave far fewer insects than A, B and F. R mode, 89 mm.* |
| <img src="../gallery/grouped_bars.png" width="240"><br>**Grouped bars with points** ([script](../examples/data_grouped_bars_r_or_sql.R)) | two factors (e.g. wool type × tension), comparing means | one row per measurement: two group columns and a number column | *Data: looms.csv (wool, tension, breaks). Message: breaks fall as tension rises, most clearly for wool A. SQL mode, 89 mm.* |
| <img src="../gallery/paired_slopes.png" width="240"><br>**Paired before–after** ([script](../examples/data_paired_slopes_r_or_sql.R)) | the same subjects measured twice | subject id, condition, value | *Data: sleep.csv (id, drug, extra_hours). Message: drug 2 adds more sleep than drug 1 in the same patients. R mode.* |
| <img src="../gallery/forest_plot.png" width="240"><br>**Forest plot** ([script](../examples/data_forest_plot_r_or_sql.R)) | an effect (hazard or odds ratio) with its confidence interval in each subgroup | one row per subject with outcome, time and subgroup columns, or a table of estimates | *Data: trial.csv (time, status, treatment, sex, age_group). Message: the treatment effect is similar across subgroups. R mode, 89 mm.* |
| <img src="../gallery/power.png" width="240"><br>**Power curve (sample size)** ([script](../examples/math_power.R)) | planning a study: how many per group a t-test or a comparison of two proportions needs for 80% power at each assumed effect | the test, the effect sizes and the significance level | *No data: power against sample size per group for d = 0.2, 0.5 and 0.8, two-sided 5%. 89 mm.* |
| <img src="../gallery/coefficient_plot.png" width="240"><br>**Regression coefficients** ([script](../examples/data_coefficient_plot_r_or_sql.R)) | which predictors matter in one model, on a common scale | outcome and predictor columns | *Data: swiss.csv. Message: which social factors predict fertility, and in which direction. R mode.* |
| <img src="../gallery/event_study.png" width="240"><br>**Event study (dynamic difference-in-differences)** ([script](../examples/data_event_study_r_or_sql.R)) | a policy or treatment starts at different times for different units, and the effect is followed year by year | a panel: unit id, year, outcome, year first treated (0 = never) | *Data: counties.csv (county, year, log_teen_emp, first_treated). Message: teen employment fell after minimum-wage increases. R mode.* |
| <img src="../gallery/benchmark_dots.png" width="240"><br>**Method benchmark** ([script](../examples/data_benchmark_dots_r_or_sql.R)) | several methods compared over repeated runs or folds | method, repeat, score | *Data: cv_scores.csv (method, fold, accuracy). Message: method B beats the others in every fold. SQL mode.* |
| <img src="../gallery/superplot.png" width="240"><br>**SuperPlot (replicates and their means)** ([script](../examples/data_superplot_r_or_sql.R)) | measurements are nested in biological replicates (cells in mice, repeats per worker), and the test must use replicate means | one row per measurement: condition, replicate id, value | *Data: scores.csv (machine, worker, score). Message: productivity differs between machines, tested on worker means. R mode.* |
| <img src="../gallery/qpcr_ddct.png" width="240"><br>**qPCR relative expression (2^−ΔΔCt)** ([script](../examples/data_qpcr_ddct_r_or_sql.R)) | gene expression from qPCR, relative to a control group and a reference gene | one row per well: condition (and time), biological replicate, Ct of target and reference | *Data: qpcr.csv (protocol, day, replicate, APOE, GAPDH). Message: APOE falls during neural induction under every protocol. R mode.* |
| <img src="../gallery/volcano.png" width="240"><br>**Volcano plot** ([script](../examples/data_volcano_r_or_sql.R)) | thousands of features tested at once (genes, proteins), showing effect size and significance | one row per sample with a group column and one column per feature, or a long table | *Data: expression.csv (sample, group, gene columns). Message: which genes differ between cancer and healthy tissue at 5% FDR. SQL mode.* |
| <img src="../gallery/manhattan_qq.png" width="240"><br>**Manhattan and QQ plot (GWAS)** ([script](../examples/data_manhattan_qq_r_or_sql.R)) | a genome-wide association scan: where the hits are, and whether P values are inflated | one row per SNP: chromosome, position, P value | *Data: gwas.csv (snp, chr, bp, p). Message: one locus on chromosome 3 passes genome-wide significance. SQL mode, 183 mm.* |

## Show a relationship

| Figure | Use it when | Your data | Ask like this |
|---|---|---|---|
| <img src="../gallery/scatter_regression.png" width="240"><br>**Scatter with fitted lines** ([script](../examples/data_scatter_regression_r_or_sql.R)) | two measurements per subject, possibly per group | x, y and an optional group column | *Data: penguins.csv (species, flipper_len, body_mass). Message: heavier penguins have longer flippers in every species. R mode.* |
| <img src="../gallery/bland_altman.png" width="240"><br>**Bland–Altman agreement plot** ([script](../examples/data_bland_altman_r_or_sql.R)) | two methods measure the same thing: do they agree, and how far apart can they be? | one row per subject: the measurement by each method | *Data: meters.csv (wright, mini_wright). Message: the new meter agrees within about 80 l/min. R mode, 183 mm.* |
| <img src="../gallery/loglog_powerlaw.png" width="240"><br>**Log–log power law** ([script](../examples/data_loglog_powerlaw_r_or_sql.R)) | quantities spanning orders of magnitude, scaling as a power | x and y (positive), optional labels | *Data: animals.csv (species, body_kg, brain_g). Message: brain mass scales with body mass as a power law. R mode.* |
| <img src="../gallery/pk.png" width="240"><br>**Pharmacokinetics: concentration–time curve and AUC** ([script](../examples/data_pk_r_or_sql.R)) | drug concentrations sampled over time after one oral dose: the one-compartment model and its rates, every subject's curve, the AUC, and Cmax, Tmax and half-life per subject | one row per sample: subject, time, concentration, dose | *Data: pk.csv (subject, time_h, conc_mg_l, dose_mg_kg). Message: the drug peaks within 2 h and has a half-life of about 8 h. SQL mode, 183 mm.* |
| <img src="../gallery/dose_response.png" width="240"><br>**Dose response by group** ([script](../examples/data_dose_response_r_or_sql.R)) | an outcome measured at a few doses in two or more groups | dose, group, value | *Data: teeth.csv (dose, supplement, length). Message: orange juice works better than ascorbic acid at low doses. SQL mode.* |
| <img src="../gallery/dose_response_4pl.png" width="240"><br>**Dose–response with fitted curve (EC50)** ([script](../examples/data_dose_response_4pl_r_or_sql.R)) | a sigmoid response over concentrations, with EC50 | concentration, response, optional run | *Data: elisa.csv (conc, density, run). Message: the fitted curve and its EC50 for this assay. R mode.* |
| <img src="../gallery/pca_scores.png" width="240"><br>**PCA scores** ([script](../examples/data_pca_scores_r_or_sql.R)) | many measurements per sample; do the samples separate? | one row per sample: numeric columns and a group | *Data: penguins.csv. Message: Gentoo penguins separate from the other two species. R mode.* |
| <img src="../gallery/tsne_embedding.png" width="240"><br>**Single-cell embedding (t-SNE or UMAP) with a marker gene** ([script](../examples/data_tsne_embedding_r_or_sql.R)) | cells in an embedding, coloured by cluster and by one gene | one row per cell: two embedding coordinates, cluster, gene expression | *Data: cells.csv (cell, tsne1, tsne2, cluster, MS4A1). Message: MS4A1 marks the B-cell cluster. R mode, 183 mm.* |
| <img src="../gallery/marker_dotplot.png" width="240"><br>**Marker-gene dot plot** ([script](../examples/data_marker_dotplot_r_or_sql.R)) | which genes mark which clusters, by the share of cells expressing and the level | one row per cell and gene: cluster, gene, expression (or a cells × genes matrix) | *Data: expression.csv (cell, cluster, gene, value). Message: each cluster has its own markers. SQL mode.* |
| <img src="../gallery/binned_scatter.png" width="240"><br>**Binned scatter for very large n** ([script](../examples/data_binned_scatter_r_or_sql.R)) | tens of thousands of points would hide each other | x and y for every row (any number of rows) | *Data: diamonds.csv (carat, price). Message: price rises with carat as a power law. SQL mode (DuckDB counts the bins).* |
| <img src="../gallery/xy_errorbars.png" width="240"><br>**Group means with error bars on both axes** ([script](../examples/data_xy_errorbars_r_or_sql.R)) | each group has a mean and spread in two measurements | one row per individual: two numbers and one or two group columns | *Data: penguins.csv (species, sex, bill_len, bill_dep). Message: species differ in bill shape, and males have larger bills. R mode.* |
| <img src="../gallery/michaelis_menten.png" width="240"><br>**Saturation kinetics (Michaelis–Menten)** ([script](../examples/data_michaelis_menten_r_or_sql.R)) | a rate that levels off with substrate, compared between conditions | substrate concentration, rate, condition | *Data: enzyme.csv (conc_ppm, rate, state). Message: treatment raises the maximum rate; Km changes little. R mode.* |
| <img src="../gallery/clausius_clapeyron.png" width="240"><br>**Linearised physical law with residuals** ([script](../examples/data_clausius_clapeyron_r_or_sql.R)) | a law that becomes a straight line after a transform (Arrhenius, Clausius–Clapeyron) | the two measured quantities (e.g. temperature and pressure) | *Data: vapour.csv (temp_C, pressure_mmHg). Message: the enthalpy of vaporisation from the slope. R mode.* |
| <img src="../gallery/fit_residuals.png" width="240"><br>**Model fit with aligned residuals** ([script](../examples/data_fit_residuals_r_or_sql.R)) | showing how well a fitted curve describes the data, and where it misses | x, y, optional subject column | *Data: pk.csv (subject, time_h, conc). Message: a two-phase elimination fits the concentrations. R mode.* |

## Trees and phylogenies

| Figure | Use it when | Your data | Ask like this |
|---|---|---|---|
| <img src="../gallery/phylo_tree.png" width="240"><br>**Phylogenetic tree** ([script](../examples/data_phylo_tree_r_or_sql.R)) | relationships between species or sequences, with branch lengths | a Newick tree file (.nwk, .tre) | *Data: birds.nwk. Message: the bird orders split early and quickly. 89 mm.* |

## Spectra and signals

| Figure | Use it when | Your data | Ask like this |
|---|---|---|---|
| <img src="../gallery/spectrum.png" width="240"><br>**Power spectrum and spectrogram (EEG, signals)** ([script](../examples/data_spectrum_r_or_sql.R)) | which frequencies a recording contains and when they change: Welch spectrum with EEG bands, spectrogram | one evenly sampled signal: time (s) and value | *Data: eeg.csv (time_s, eeg_uv). Message: alpha power at 10 Hz appears when the eyes close. R mode, 183 mm.* |
| <img src="../gallery/stacked_spectra.png" width="240"><br>**Stacked (offset) spectra** ([script](../examples/data_stacked_spectra_r_or_sql.R)) | several spectra compared in shape, ordered by a property | one row per sample and wavelength (or one column per wavelength) and the property | *Data: nir.csv (sample, wavelength_nm, absorbance, octane). Message: spectra change gradually with octane number. SQL mode.* |

## Show a distribution

| Figure | Use it when | Your data | Ask like this |
|---|---|---|---|
| <img src="../gallery/histogram_density.png" width="240"><br>**Histogram with density** ([script](../examples/data_histogram_density_r_or_sql.R)) | the shape of one variable matters (e.g. two peaks) | one number column | *Data: geyser.csv (eruption_min). Message: eruptions come in two types, short and long. R mode.* |
| <img src="../gallery/raincloud.png" width="240"><br>**Raincloud or violin plot** ([script](../examples/data_raincloud_r_or_sql.R)) | the shape of each group's distribution together with every value | one row per observation: value and group | *Data: chicks.csv (weight, feed). Message: casein and sunflower feeds give the heaviest chicks. R mode, 89 mm.* |

The box plot under [Compare groups](#compare-groups) also shows distributions per group.

## Follow change over time

| Figure | Use it when | Your data | Ask like this |
|---|---|---|---|
| <img src="../gallery/time_course.png" width="240"><br>**Time course (mean ± band, individual lines)** ([script](../examples/data_time_course_r_or_sql.R)) | repeated measurements of the same subjects in groups | subject, group, time, value | *Data: chicks.csv (chick, diet, day, weight). Message: diet 3 chicks grow fastest. SQL mode.* |
| <img src="../gallery/timeseries_band.png" width="240"><br>**Time series with uncertainty band** ([script](../examples/data_timeseries_band_r_or_sql.R)) | one long series with a trend and its uncertainty | time and value | *Data: lake.csv (year, level_ft). Message: the lake level fell over the century. R mode.* |
| <img src="../gallery/band_overlay.png" width="240"><br>**Several curves with bands in one panel** ([script](../examples/data_band_overlay_r_or_sql.R)) | two to four curves compared directly on one axis, each a mean with a shaded band (95 % CI, s.d. or s.e.m.), optionally with one x range shaded and named, e.g. force components over a pedal stroke | x, curve, value, and the individual if you have one | *Data: pedal.csv (rider, component, crank_deg, force_N). Message: effective force turns negative in the upstroke. Band: s.d. Shade the upstroke, 180–360°. R mode.* |
| <img src="../gallery/survival.png" width="240"><br>**Survival curves (Kaplan–Meier) with numbers at risk** ([script](../examples/bio_survival_r_or_sql.R)) | time until an event, compared between groups | time, event (0/1), group | *Data: lung.csv (time, status, sex). Message: women survive longer than men. R mode, 89 mm.* |
| <img src="../gallery/waterfall_swimmer.png" width="240"><br>**Waterfall and swimmer plots (tumour response)** ([script](../examples/data_waterfall_swimmer_r_or_sql.R)) | best tumour shrinkage per patient and time on treatment, coloured by response | one row per patient: best % change, time on treatment, still on treatment (0/1), optional response | *Data: trial.csv (patient, best_change, months, ongoing). Message: responders stay on treatment longest. R mode, 183 mm.* |

## Grids, maps and matrices

| Figure | Use it when | Your data | Ask like this |
|---|---|---|---|
| <img src="../gallery/spatial.png" width="240"><br>**Spatial point pattern: Voronoi, Ripley's L and cross-type L** ([script](../examples/data_spatial_r_or_sql.R)) | positions of cells (or other objects) in a field: are they clustered, regularly spaced or random, and do two types attract, avoid or ignore each other? | one row per point: x, y and optionally a type; the field's rectangle if known | *Data: cells.csv (x_um, y_um, cell_type), field 1060 × 662 µm. Message: each type is regularly spaced and the two types are independent. R mode, 183 mm.* |
| <img src="../gallery/field_map.png" width="240"><br>**Colour map with contours** ([script](../examples/data_field_map_r_or_sql.R)) | a value over a 2D grid (elevation, temperature, intensity) | x, y, value on a grid | *Data: grid.csv (x_m, y_m, elevation_m). Message: where the crater lies relative to the summit. R mode.* |
| <img src="../gallery/clustered_heatmap.png" width="240"><br>**Clustered heatmap** ([script](../examples/data_clustered_heatmap_r_or_sql.R)) | many samples × many variables; which group together? | one row per sample, numeric columns | *Data: cars.csv. Message: cars split into a heavy, powerful cluster and a light, efficient one. R mode, 89 mm.* |
| <img src="../gallery/upset.png" width="240"><br>**UpSet plot (overlap of sets)** ([script](../examples/data_upset_r_or_sql.R)) | which combinations of 3 to 8 sets occur and how often (where Venn diagrams fail) | one row per item, one 0/1 column per set | *Data: patients.csv (obstruction, perforation, adherence, nodes). Message: nodal involvement mostly comes alone. R mode, 183 mm.* |
| <img src="../gallery/corr_matrix.png" width="240"><br>**Correlation matrix** ([script](../examples/data_corr_matrix_r_or_sql.R)) | how many numeric variables relate to each other, pair by pair | one row per subject, numeric columns | *Data: pima.csv (glucose, bmi, age, ...). Message: glucose, BMI and age go together. R mode, 89 mm.* |
| <img src="../gallery/anomaly_map.png" width="240"><br>**Global anomaly map with projection** ([script](../examples/data_anomaly_map_r_or_sql.R)) | a value over the globe, shown as departures from a reference, on an equal-area map | longitude, latitude, value (a regular grid) | *Data: temp500.csv (lon, lat, air_K). Message: where 500 hPa temperature departs most from its zonal mean. SQL mode, 183 mm.* |

## Evaluate a model

| Figure | Use it when | Your data | Ask like this |
|---|---|---|---|
| <img src="../gallery/ml_evaluation.png" width="240"><br>**Classifier evaluation (ROC, confusion matrix, probabilities)** ([script](../examples/data_ml_evaluation_r_or_sql.R)) | a yes/no prediction tested on held-out data | true class and predictor columns, or predicted probabilities | *Data: patients.csv (diabetes, glucose, bmi, age). Message: the model separates diabetic patients well on held-out data. R mode, 183 mm.* |
| <img src="../gallery/calibration.png" width="240"><br>**Calibration of predicted risks** ([script](../examples/data_calibration_r_or_sql.R)) | whether a clinical prediction model's risks match what happened: observed against predicted risk by group, calibration intercept and slope, C statistic | one row per patient: predicted probability and the outcome (0 or 1) | *Data: validation.csv (predicted, outcome). Message: the model is well calibrated in new patients. R mode, 89 mm.* |
| <img src="../gallery/mcmc.png" width="240"><br>**Bayesian regression by MCMC (traces and posteriors)** ([script](../examples/data_mcmc_r_or_sql.R)) | a Bayesian estimate with its uncertainty and a visible check that the chains converged | one row per subject: outcome (0/1 or numeric) and 1 to 3 predictors | *Data: births.csv (low, smoke, ht). Message: smoking about doubles the odds of low birth weight. R mode, 183 mm.* |
| <img src="../gallery/learning_curves.png" width="240"><br>**Learning curves** ([script](../examples/data_learning_curves_r_or_sql.R)) | whether more training data would still help a model | outcome and predictor columns (the script resamples) | *Data: houses.csv (price, living_area, year_built, quality, ...). Message: test error levels off as the training set grows. R mode.* |

The benchmark figure under [Compare groups](#compare-groups) compares several models.

## Networks and the shape of data

How a network is organised (hubs, modules), and topological data analysis: which loops,
clusters or voids a cloud of points forms (cells in expression space, protein conformations,
patients), at every scale at once.

| Figure | Use it when | Your data | Ask like this |
|---|---|---|---|
| <img src="../gallery/network.png" width="240"><br>**Network: modules, degree distribution and hubs** ([script](../examples/data_network_r_or_sql.R)) | an interaction or connection network (proteins, genes, brain regions, contacts): its modules, how unequal the connections are, and which nodes are hubs | an edge list: two columns naming the two ends of each edge | *Data: ppi.csv (from, to). Message: a few hub proteins have far more interactions than most, and the network falls into modules. SQL mode, 183 mm.* |
| <img src="../gallery/tda_persistence.png" width="240"><br>**Persistent homology: barcode and persistence diagram** ([script](../examples/data_tda_persistence_r_or_sql.R)) | many numeric measurements per sample, and the question is whether the samples form a loop (a cycle, a periodic process) or separate clusters, at which scale, and how robustly | one row per point with two or more numeric columns, optionally a group column | *Data: cells.csv (cell, phase, CCNE2, CCNB1, MKI67). Message: the cells form one loop, the cell cycle. R mode, 183 mm.* |
| <img src="../gallery/mapper.png" width="240"><br>**Mapper graph** ([script](../examples/data_mapper_r_or_sql.R)) | many measurements per sample, and the question is the overall shape: does a trajectory branch (cell differentiation), loop back, or split into separate groups (patient subtypes)? | one row per point with two or more numeric columns, optionally a column to colour by (pseudotime, a score) | *Data: cells.csv (cell, pseudotime, 5 gene columns). Message: the cells form one stem that splits into two lineages. R mode, 183 mm.* |

## Diagrams of algorithms and logic

No data file is needed: describe the structure, and the script computes the layout
and the algorithm's result.

| Figure | Use it when | Describe | Ask like this |
|---|---|---|---|
| <img src="../gallery/recursion_tree.png" width="240"><br>**Recursion tree** ([script](../examples/logic_recursion_tree.R)) | showing how a recursive call unfolds and what it costs | the recursion (e.g. T(n) = 2T(n/2) + n, or fib(5)) | *No data: a diagram. Message: merge sort does n work per level over log n levels. 89 mm.* |
| <img src="../gallery/state_machine.png" width="240"><br>**State machine (automaton)** ([script](../examples/logic_state_machine.R)) | states, transitions and accepting states | states, alphabet, transitions | *No data: the DFA for binary numbers divisible by 3. 89 mm.* |
| <img src="../gallery/dp_table.png" width="240"><br>**Dynamic-programming table** ([script](../examples/logic_dp_table.R)) | a DP table with the optimal path traced | the problem and its inputs | *No data: the edit-distance table for "kitten" and "sitting", with the path. 89 mm.* |
| <img src="../gallery/graph_algorithms.png" width="240"><br>**Graph algorithms side by side** ([script](../examples/logic_graph_algorithms.R)) | one graph, several algorithms (MST, shortest paths, BFS) | vertices, weighted edges, start vertex | *No data: Kruskal, Dijkstra from A and BFS layers on this graph: (edge list). 183 mm.* |
| <img src="../gallery/topological_order.png" width="240"><br>**Topological order of a DAG** ([script](../examples/logic_topological_order.R)) | dependencies and a valid order | tasks and "must come before" pairs | *No data: course prerequisites (list) in topological order. 89 mm.* |
| <img src="../gallery/graph_colouring.png" width="240"><br>**Graph colouring** ([script](../examples/logic_graph_colouring.R)) | a proper colouring with the fewest colours | vertices and edges | *No data: a minimum colouring of the Petersen graph. 89 mm.* |
| <img src="../gallery/binary_search_tree.png" width="240"><br>**Binary search tree** ([script](../examples/logic_binary_search_tree.R)) | how a BST is built from an insertion order, its in-order traversal and one search | the keys in insertion order and a key to search | *No data: the BST from inserting 50, 30, 70, 20, 40, 60, 80, 35, 45, 65, 10, 85, with the search for 45. 89 mm.* |
| <img src="../gallery/hasse_diagram.png" width="240"><br>**Hasse diagram of a partial order** ([script](../examples/logic_hasse_diagram.R)) | the structure of a partial order (divisibility, subsets) with its ranks and a chain | the set and the order (or just a number n for the divisors of n) | *No data: the divisors of 60 ordered by divisibility, with one maximal chain. 89 mm.* |
| <img src="../gallery/logic_circuit.png" width="240"><br>**Logic circuit with truth table** ([script](../examples/logic_logic_circuit.R)) | a gate-level circuit and its computed truth table, one input row traced through the gates | the gates and how they connect | *No data: a full adder from two XOR, two AND and one OR gate, with its truth table. 183 mm.* |
| <img src="../gallery/sorting_network.png" width="240"><br>**Sorting network with a traced input** ([script](../examples/logic_sorting_network.R)) | a comparator network, its parallel layers and one input traced through it | the network (or n for Batcher's network) and an input | *No data: Batcher's odd–even merge network for 8 inputs, tracing 5 2 7 1 8 3 6 4. 183 mm.* |
| <img src="../gallery/max_flow.png" width="240"><br>**Maximum flow and minimum cut** ([script](../examples/logic_max_flow.R)) | flow on a directed network, with the cut that limits it | nodes, directed edges with capacities, source and sink | *No data: max flow and min cut on this network: (edge list with capacities). 89 mm.* |
| <img src="../gallery/stars_and_bars.png" width="240"><br>**Stars and bars** ([script](../examples/logic_stars_and_bars.R)) | counting ways to put n identical items into k bins (whole-number solutions of x1 + ... + xk = n), shown with one arrangement and its 0/1 string | n, k and one arrangement (items per bin), or just n and k | *No data: stars and bars for 7 identical items in 3 bins, showing the arrangement 3, 0, 4 and C(9, 2) = 36. 89 mm.* |
| <img src="../gallery/set_partitions.png" width="240"><br>**Set partitions (Stirling and Bell numbers)** ([script](../examples/logic_set_partitions.R)) | listing every way to split {1, ..., n} into k non-empty blocks, with S(n, k) explained by its recurrence and the Bell number | n and k (small: the script refuses inputs too large to draw and says which width or n to use) | *No data: all partitions of {1, 2, 3, 4} into 2 blocks, grouped by where 4 goes, with S(4, 2) and B4. 89 mm.* |
| <img src="../gallery/slot_counting.png" width="240"><br>**Product-rule slot counting** ([script](../examples/logic_slot_counting.R)) | counting codes, passwords or arrangements position by position, with or without repeats, with the product and a small decision tree | the sets the positions draw from, the set of each position and whether symbols may repeat | *No data: 4-character codes, a letter then three digits, no symbol repeated: 26 x 10 x 9 x 8, with the decision tree. 89 mm.* |
| <img src="../gallery/phase_portrait.png" width="240"><br>**Phase portrait (phase plane)** ([script](../examples/math_phase_portrait.R)) | a system of two differential equations, dx/dt = f(x, y) and dy/dt = g(x, y): where its equilibria are, what kind each is (node, spiral, saddle, centre) and where trajectories go; optionally the level curves of a Lyapunov function V with the sign of dV/dt, a highlighted trajectory and reference lines | the two equations, the x and y ranges, and optionally points the trajectories should pass through, and V | *No data: the phase portrait of dx/dt = x(3 − x − 2y), dy/dt = y(2 − x − y) for x from 0 to 3.5 and y from 0 to 2.5. Message: which species survives depends on where it starts. 89 mm.* |
| <img src="../gallery/slope_field.png" width="240"><br>**Slope field (direction field) with solutions** ([script](../examples/math_slope_field.R)) | a first-order equation dy/dt = F(t, y): the slope field and the solutions from given initial values; for an autonomous equation also its equilibrium solutions and phase line, each equilibrium stable, unstable or semi-stable | the equation, the t and y ranges, and the initial values | *No data: the slope field of dy/dt = −y(1 − y)(1 − y/3) for t from 0 to 4 and y from 0 to 4, with its phase line. Message: populations below the threshold 1 die out. Document size.* |
| <img src="../gallery/bifurcation.png" width="240"><br>**Bifurcation diagram** ([script](../examples/math_bifurcation.R)) | how the equilibria of dx/dt = F(x, μ) change with a parameter: stable branches solid, unstable dashed, the bifurcation points found and named (saddle-node, transcritical, super- or subcritical pitchfork), and the parameter ranges with two stable states (bistability, hysteresis), e.g. a genetic switch | the equation and the parameter and state ranges | *No data: the bifurcation diagram of dx/dt = s + x²/(1 + x²) − 0.4x for s from 0 to 0.08. Message: the gene switches on above a threshold and stays on. 89 mm.* |
| <img src="../gallery/hopf.png" width="240"><br>**Hopf bifurcation and limit cycle** ([script](../examples/math_hopf.R)) | when a two-variable system starts to oscillate as a parameter changes: equilibrium stability against the parameter, the limit cycle's range, the phase plane and the time course | two equations dx/dt, dy/dt with a parameter | *No data: glycolysis (Sel'kov's model) oscillates only for a middle range of input flux. 183 mm.* |
| <img src="../gallery/gillespie.png" width="240"><br>**Stochastic simulation of gene expression (Gillespie)** ([script](../examples/math_gillespie.R)) | how much protein numbers vary from cell to cell: single-cell trajectories, the deterministic average and the noise distribution against theory | the reaction rates (transcription, translation, decay) | *No data: bursty expression of one gene, 30 cells; how far above Poisson is the noise? 183 mm.* |
| <img src="../gallery/epidemic.png" width="240"><br>**Epidemic compartment model (SIR/SEIR)** ([script](../examples/math_epidemic.R)) | the course of an epidemic for given parameters: the compartment diagram with its rates and the share of the population susceptible, exposed, infectious and recovered over time, with R0, the doubling time, the peak and the final size | the model (SIR or SEIR) and its rates | *No data: an SEIR model with R0 = 2.5, latent period 2 days, infectious period 3 days. Message: the epidemic peaks after about a month. 89 mm.* |
| <img src="../gallery/graph_properties.png" width="240"><br>**Graph properties: matching, Euler, Hamilton, bipartite, cuts** ([script](../examples/math_graph_properties.R)) | one graph with the structure behind a property highlighted and the property decided: a maximum matching (and the set that breaks Hall's condition), an Euler circuit or trail numbered in order (or the odd-degree vertices that rule it out), a Hamiltonian cycle or path (or an exhaustive search showing none), the two sides of a bipartite graph (or a shortest odd cycle), cut vertices and bridges | the edges as u-v pairs and the property | *No data: is there a perfect matching of students to projects? Edges: Ana-P1, Ana-P2, Ben-P1, Ben-P2, Cai-P1, Cai-P2, Dev-P2, Dev-P3, Dev-P4, Eli-P4, Eli-P5. 89 mm.* |
| <img src="../gallery/isomorphism.png" width="240"><br>**Graph isomorphism** ([script](../examples/math_isomorphism.R)) | two graphs that may be the same graph drawn differently: an isomorphism shown by redrawing one on the other's layout, or the invariant that proves they differ | the two edge lists | *No data: is the Kneser graph K(5,2) the Petersen graph? Edges of each. 183 mm.* |
| <img src="../gallery/simplicial.png" width="240"><br>**Simplicial complex and Euler characteristic** ([script](../examples/math_simplicial.R)) | vertices, edges and filled triangles of a triangulated shape, with V − E + F and the Betti numbers (pieces, holes, cavities) | the triangles, edges and vertices, as vertex names | *No data: a triangulated ring has Euler characteristic 0 and one hole. 89 mm.* |
| <img src="../gallery/exclusion_flowchart.png" width="240"><br>**Sample flow diagram (CONSORT style)** ([script](../examples/data_exclusion_flowchart_r_or_sql.R)) | how many records were read, excluded (and why) and analysed, per group | the data file itself: the script counts missing values and groups | *Data: penguins.csv. Message: the flow from records read to records analysed per species. SQL mode, 89 mm.* |
| <img src="../gallery/timeline.png" width="240"><br>**Study design timeline** ([script](../examples/logic_timeline.R)) | the schedule of an experiment: groups, sample sizes, measurement days, drop-outs | the measurement table (the script reads days, groups and drop-outs from it) | *Data: chicks.csv (chick, diet, day, weight). Message: the design: four diets, weighed every two days to day 21. 89 mm.* |

## Bring your own data

Four figure types cannot be shown with public demo data: a blot, a micrograph, an
enrichment result or a diffraction pattern cannot be made up. Each is a **template with no
demo data**. Until you set your files at the top, the script stops before drawing,
lists exactly what it needs, and writes nothing. The test suite runs each one on a
synthetic test input labelled "not data" (in `tests/byod/`), so there are no gallery
pictures here.

| Figure | Use it when | Your files | Ask like this |
|---|---|---|---|
| **Gel or western blot with densitometry** ([template](../examples/byod_gel_blot_r_or_sql.R)) | showing bands and quantifying them against a loading control from the same membrane | the uncropped image (PNG or TIFF); a lane table (lane, sample, group); band boxes in pixels (as Fiji shows them); your ladder (kDa, pixel row). Optional: your own densitometry | *Data: blot.tif with lanes.csv, bands.csv and markers.csv; loading control GAPDH, same blot. Message: drug X lowers p-ERK relative to vehicle. R mode, 89 mm.* |
| **Microscopy plate (channels and merge)** ([template](../examples/byod_microscopy_plate_r_or_sql.R)) | single-channel panels with a merge and a scale bar, from your raw exports | a CSV listing the image files, one row per channel (file, channel; optional plane, page, colour), and the pixel size in micrometres | *Data: channels.csv (dapi.tif, phalloidin.tif), 0.108 µm per pixel. Message: actin rings form around the nuclei. SQL mode, 183 mm.* |
| **Gene-set enrichment dot plot** ([template](../examples/byod_enrichment_r_or_sql.R)) | showing which pathways or GO terms your enrichment tool found | the results table your tool wrote (clusterProfiler, GSEA, fgsea, g:Profiler, DAVID …); the script draws it and never runs a test itself | *Data: enrichGO_results.csv from clusterProfiler. Message: the up-regulated genes are enriched for interferon signalling. R mode, 89 mm.* |
| **Powder XRD pattern with reference sticks** ([template](../examples/byod_xrd_r_or_sql.R)) | comparing a measured diffraction pattern with reference reflections | your pattern (.xy or .csv: 2θ and intensity) and either a peak list (2θ or d, intensity, hkl) or a cubic lattice constant and structure | *Data: sample.xy and the ICDD peak list ref.csv. Message: the film is single-phase cubic. R mode, 89 mm.* |

---

**Not listed yet?** Ask anyway. The skill tells you the nearest figure type it can
draw. It never invents data, and if you send only a picture of a chart, it asks for the
numbers. The menu has 77 figure types with demo data plus the four templates above;
[figure-catalogue.md](figure-catalogue.md) is the wider planning list of figure types in
Nature papers; the ones built are those on this page.
