# Figure catalogue

Figure types that appear in Nature-family papers, with the R packages that draw them, a real public dataset to demonstrate each, and a tier: **core** types belong in the test set and the gallery, **extended** types are added if time allows, **stretch** types need special data or tools. Compiled by a research workflow on 2026-11-07 (two cataloguing agents and a completeness check); package and dataset names are as reported and are re-verified when each example is built. This is the planning list: the figure types that are built, each with its script, are in [figure-menu.md](figure-menu.md).

**119 figure types**: 44 core, 60 extended, 15 stretch.

| Family | Types | Core |
|---|---|---|
| Computer-logic diagrams | 8 | 3 |
| General data figures | 13 | 7 |
| Life sciences and medicine | 56 | 20 |
| Physical and earth sciences | 24 | 9 |
| Social sciences | 9 | 2 |
| Computer science and machine learning (data) | 9 | 3 |

**Corrections from the completeness check** (to apply when each example is built):

- Powder XRD pattern (Chemistry/materials, core): WRONG DATASET. aqp::rruff.sample does not exist. aqp's NEWS lists 'removal of rruff.sample example XRD patterns' under aqp 2.0 (2023-08-28), and the data/ folder of CRAN aqp 2.3.3 has no rruff file. powdR was on CRAN but was archived on 2025-06-02 (it required the archived package baseline; baseline is back as 1.3-8 but powdR is not). CRAN rxylib 0.2.14 ships no XRD example (its extdata holds ExampleSpectrum.CNF, ExampleChiPlot.chi and TLSpectrum.xsyg; whether the .chi file is an integrated diffraction pattern is unverified). Fix: drop aqp from the packages and compute the reference stick pattern in the script (Bragg's law plus extinction rules, e.g. Si diamond-cubic a = 5.431 Å with Cu Kα1 1.5406 Å, peak-broadened for the 'measured' trace), or read a user or RRUFF .xy file (RRUFF reuse terms unverified). Demote the tier to extended, since no real packaged data exists.
- Forest plot (Social/medical science, extended): WRONG NAMESPACE. metafor::dat.bcg errors because metafor 5.2-1 ships no data/ folder. The data lives in metadat (dat.bcg is present in metadat 1.6-0). library(metafor) attaches metadat, so plain dat.bcg works, but the :: form fails. Use metadat::dat.bcg. Also merge this entry with the clinical forest-plot entry: it is the same figure listed with conflicting tiers (core vs extended). Keep one core entry.
- Time course (growthcurver::growthdata): the dataset is documented as 'Simulated growth curve data' (145 time points × 96 wells), not real plate-reader data. Label it simulated. datasets::ChickWeight remains the real-data demo.
- Duplicates and tier conflicts to merge: (a) ROC/PR appears twice (clinical core and CS core). (b) Scatter with regression appears twice (ecology core and general core). (c) Paired before-after appears three times (paired variant of the bar/dot entry, core; general paired slope chart, core; Gardner-Altman/Cumming estimation plot, extended); make it one core 'paired/estimation' entry with dabestr optional. (d) The UMAP/t-SNE entry (core) duplicates 'Embedding scatter (PCA, UMAP, t-SNE)' (extended). (e) 'Stacked composition bars' (extended) overlaps 'Grouped or stacked bars ... incl. stacked-area composition' (core). (f) CONSORT appears both in the clinical entry and in the 'Flowchart, CONSORT diagram, causal DAG' entry.
- Spike raster + PSTH (neuroscience): the tier should be extended, not stretch. Drawing is ordinary ggplot (geom_segment or geom_tile plus patchwork). Only real data is missing, and Poisson spike trains can be simulated in the script. The claim that STAR was archived on 2022-05-23 is verified on CRAN.
- Gel/western blot panel (stretch): very common in molecular-biology Nature papers, so the tier should reflect frequency (core, but only partly scriptable because it needs the user's scan). Nature-specific rules the skill must encode, from the image-integrity policy: life-science papers must supply unprocessed original gel/blot images, which are published in Supplementary Information. Loading controls must be run on the same blot. Re-arranged non-adjacent lanes need a visible boundary and a statement in the legend. Cross-gel quantitative comparison is strongly discouraged. Cropped gels must retain all important bands.
- Flowchart/CONSORT/DAG and pipeline/architecture entries: DiagrammeR renders through htmlwidgets, so writing an editable vector PDF or SVG needs DiagrammeRsvg + rsvg (and V8). These are listed only under the state-machine entry; add them to these two entries as well. nomnoml (pipeline entry) is also a JavaScript htmlwidget, and whether it can produce a font-embedded vector PDF from a plain Rscript is unverified. Drop it or mark it doubtful.
- Manhattan + regional (LocusZoom-style) plot: locuszoomr 1.2.0 needs a Bioconductor EnsDb for the gene track (EnsDb.Hsapiens.v75 is in its Suggests, plus ensembldb) and LDlinkR for LD colouring, which requires a personal LDlink token. Add these packages and note the token. locuszoomr::SLE_gwas_sub is verified (data/SLE_gwas_sub.rdata).
- Bioconductor version (all Bioc entries): the user's R 4.5.2 maps to Bioconductor 3.22. The current release is 3.23, which needs R 4.6.0 (bioconductor.org/config.yaml). Every Bioc package in the catalogue (including scDotPlot, speckle, GenVisR, ggmanh, plotgardener, OmicCircos, STexampleData) is present in the 3.22 index, so scripts must call BiocManager::install() without pinning 3.23.
- Sequence logo / MSA entry: the Nature final-submission guide requires amino-acid sequences in one-letter code in Courier (the formatting guide says 'Courier (or other monospaced)', in lines of 50 or 100 characters). The skill's Arial/Helvetica-only rule needs an exception for sequence text.
- Confusion-matrix and ablation heatmaps (numbers inside cells): the Nature formatting guide says reversed type (white lettering on a coloured background) and type layered over shaded areas 'should be avoided where possible'. Cap the colour scale so dark text stays legible, or move the numbers to the legend or Source Data.
- Enrichment (msigdbr): msigdbr 26.1.1 downloads gene sets at run time (NEWS 24.1.0: 'Updated the package to download the data'), so the script needs internet. For offline tests use DOSE::geneList (verified in DOSE 4.4.0) with clusterProfiler GO via org.Hs.eg.db.
- Global sizing assumption (affects every entry): the Nature formatting guide gives 90/180 mm widths and a 170 mm page depth. The final-submission guide gives 89/183 mm, 120-136 mm for 1.5 columns, a 247 mm full depth, and line weights of 0.25-1 pt at final size. Extended Data figures follow different rules: JPEG or TIFF, at most 300 ppi, RGB, at most 18 × 24 cm, at most 10 MB. So the catalogue's vector-PDF-only output is wrong for Extended Data. The skill should also enforce a 0.25 pt minimum line weight and sentence-case axis labels ('lower-case type, with the first letter capitalized and no full stop').
- Volcano (EnhancedVolcano): its defaults (gridlines, red/blue/green category colours, boxed legend, large title and caption) break the target style. The script must override the theme or build the plot directly with ggplot2 + ggrepel + ggrastr. The airway data is verified as the vignette data.
- Global anomaly map (metR::temperature): this is a single-day field (2017-07-09, NCEP reanalysis, with levels) whose longitudes run 0-360. The 'anomaly' must be defined against something, such as the zonal mean, and longitudes must be rotated to −180..180 before overlaying Natural Earth. The dataset is fine, but the entry should state both points.
- Time series with uncertainty band (HadCRUT5): it needs a download. The 5.1.0.0 page is marked 'previous version' and the current version number is unverified. The download page shows only '© Crown Copyright' with no explicit licence. Prefer a packaged series for offline tests.
- Ternary (ggtern): ggtern 4.0.0 now Depends on ggplot2 (>= 4.0.0), so it works with current ggplot2. It still replaces ggplot2 internals, and composing ggtern panels with patchwork is unverified. Keep it stretch, with Ternary (base graphics to cairo_pdf) as the fallback.
- Timeline/Gantt (vistime): vistime's default output is plotly HTML. Use gg_vistime() for ggplot output (the function name is from memory, not re-checked).
- Verified, so remove the 'unverified' notes: hyperSpec::paracetamol is present in CRAN hyperSpec 0.100.3 (data/paracetamol.rda). The Epoch AI models data is Creative Commons Attribution ('free to use, distribute, and reproduce provided the source and authors are credited'; CSV at epoch.ai/data/all_ai_models.csv). datasets::penguins in R 4.5.2 has columns species, island, bill_len, bill_dep, flipper_len, body_mass, sex, year. ggvegan is now on CRAN (0.2.1). openair 3.1.0 is ggplot2-based (it imports ggplot2 >= 4.0.0 and patchwork, not lattice). Also confirmed present in the current package versions: dabestr non_proportional_data, swimplot ClinicalTrial.Arm/AE/Response, predicts inst/ex/bradypus.csv, metR temperature and geopotential, ggtern Feldspar and USDA, forestploter example_data.csv, EBImage nuclei.tif and cells.tif, Gviz cpgIslands and geneModels, flowCore GvHD, phyloseq GlobalPatterns, circlize cytoBand.txt.

## Computer-logic diagrams

| Figure type | Tier | R packages | Demo dataset |
|---|---|---|---|
| Tree (recursion tree, search tree, dendrogram, hierarchy) | core | ggraph, igraph, tidygraph, ggdendro, dendextend, ape, ggtree (Bioc) | generated in the script (a Fibonacci or merge-sort call tree). Dendrogram: hclust(dist(scale(mtcars))) |
| Graph / network diagram | core | ggraph, igraph, tidygraph, igraphdata, ggnetwork, qgraph | igraphdata::karate (Zachary's karate club) or ggraph::highschool |
| Matrix / grid diagram (DP table, tiling grid, adjacency matrix) | core | ggplot2, ggforce, patchwork, igraph | generated in the script (an edit-distance DP table for two words, or a domino tiling). Adjacency: igraphdata::karate |
| State machine (DFA, NFA, Markov chain) | extended | DiagrammeR, DiagrammeRsvg, rsvg, V8, ggraph, igraph, ggforce, ggarrow | defined in the script (e.g. a DFA accepting binary strings divisible by 3) |
| Flowchart, CONSORT diagram, causal DAG | extended | ggflowchart, DiagrammeR, ggdag, dagitty, consort, flowchart | defined in the script. For CONSORT, counts derived from any trial-like table, e.g. pROC::aSAH |
| Timeline / Gantt | extended | ggplot2, vistime, ggrepel | ggplot2::presidential (US presidents' terms) |
| Pipeline / architecture diagram | stretch | DiagrammeR, ggplot2, ggforce, nomnoml | none (structure typed in the script) |
| Boolean logic-gate or quantum circuit diagram | stretch | ggplot2, ggforce, grid | None. The circuit is typed in the script. |

<details><summary>What each shows, SQL role, Nature pitfalls</summary>

**Tree (recursion tree, search tree, dendrogram, hierarchy)** (Computer logic / schematic). Parent-child structure such as recursive calls with arguments and return values, or hierarchical clustering  
*SQL mode:* Strong and distinctive. WITH RECURSIVE generates the recursion-tree edges (e.g. fib(n) calls with depth) or walks a parent-child table  
*Nature pitfalls:* ggraph::theme_graph() defaults to base_family = 'Arial Narrow' and base_size = 11, so override it to Arial and 5-7 pt. Node text uses size = 6/.pt (mm units) or, in geom_text, size.unit = 'pt' (ggplot2 >= 3.5.0). Depth above about 5 rarely fits at 89 mm. Vector output keeps text editable.  
*Fully scriptable:* yes

**Graph / network diagram** (Computer logic / network science). Nodes and edges, with communities, centrality or weights  
*SQL mode:* Strong. Filter the edge list, compute degree (GROUP BY node COUNT(*)), join node attributes, and find two-hop paths via self-joins  
*Nature pitfalls:* Fix and report the seed and layout algorithm. Edge-width and node-size mappings need legends. Okabe-Ito for at most 8 communities. Label only the key nodes. Override theme_graph fonts. visNetwork and networkD3-style HTML widgets are not acceptable output.  
*Fully scriptable:* yes

**Matrix / grid diagram (DP table, tiling grid, adjacency matrix)** (Computer logic / algorithms). Cells with values or states, possibly with a highlighted path or tiling  
*SQL mode:* Moderate. Generate the grid with range() CROSS JOIN, compute cell values with a recursive CTE (small DP tables), and build an adjacency matrix from an edge list with a GROUP BY pivot  
*Nature pitfalls:* 5-7 pt cell text limits the grid to about 20 columns at 89 mm. Highlight a path with a thicker outline, not coloured text or patterns. Use coord_fixed with row and column index labels.  
*Fully scriptable:* yes

**State machine (DFA, NFA, Markov chain)** (Computer logic / theory of computation). States with labelled transitions, a start arrow, accepting states and self-loops  
*SQL mode:* Little. A transition table can be checked for determinism with GROUP BY state, symbol HAVING COUNT(*) > 1  
*Nature pitfalls:* Graphviz defaults to Times-Roman 14 pt (from Graphviz docs; not re-checked here), so set fontname = 'Arial' and fontsize = 7 at graph, node and edge level; Graphviz sizes are points. grViz renders an htmlwidget: a file needs DiagrammeRsvg::export_svg (uses V8) and then rsvg::rsvg_pdf, or DiagrammeR::export_graph (png, pdf, svg, ps). SVG keeps <text> editable. Whether the PDF fonts are TrueType rather than Type 3 is unverified; check with pdftools::pdf_fonts(). The pure-ggplot route (ggraph geom_edge_loop/geom_edge_arc with arrows) inherits the Nature theme directly.  
*Fully scriptable:* yes

**Flowchart, CONSORT diagram, causal DAG** (Computer logic / methods). Process steps and decisions, participant flow with counts, or causal assumptions between variables  
*SQL mode:* Moderate for CONSORT. COUNT(*) with CASE WHEN on exclusion criteria produces the box counts. Little for plain flowcharts.  
*Nature pitfalls:* No drop shadows, icons or 3D (the guide names them). Light box fills with black text, never coloured text. Use the same arrowhead style throughout. At 5-7 pt, about 12 boxes fit at 89 mm. Graphviz-based tools need explicit font settings.  
*Fully scriptable:* yes

**Timeline / Gantt** (Computer logic / history of science / project figures). Events or intervals on a time axis, possibly in lanes  
*SQL mode:* Moderate. Date arithmetic for durations, overlap detection with a self-join (a.start < b.end AND a.end > b.start), and lane assignment  
*Nature pitfalls:* Use sensible date breaks and keep labels from overlapping (ggrepel) at 5-7 pt. Okabe-Ito categories with keys, no gridlines. vistime::gg_vistime returns a ggplot, so the Nature theme still applies.  
*Fully scriptable:* yes

**Pipeline / architecture diagram** (Computer logic / systems / machine learning). Modules, data flow and tensor shapes for a system or model (encoder, decoder, loss)  
*SQL mode:* Little  
*Nature pitfalls:* Supply vector output with editable text; Nature artists may redraw schematics. Avoid clip art and icons. Reuse the palette of the data panels. The guide asks for Greek symbols in a Symbol font. Keep the layout readable at 183 mm. Whether nomnoml can export to PDF is unverified.  
*Fully scriptable:* partly: boxes and arrows yes, but good layout needs hand-set coordinates, and photos or icons need user files

**Boolean logic-gate or quantum circuit diagram** (Computer logic, digital electronics, quantum computing). Gates and wires (AND/OR/NOT, or qubit lines with gates and measurements)  
*SQL mode:* Not much.  
*Nature pitfalls:* Use standard gate symbols, 0.25-1 pt line weights and clear qubit or input labels. No R package provides gate shapes.  
*Fully scriptable:* partly. Gates must be hand-built in ggplot. LaTeX circuitikz/quantikz or Python (Qiskit, schemdraw) draw them natively.

</details>

## General data figures

| Figure type | Tier | R packages | Demo dataset |
|---|---|---|---|
| Scatter with regression line and confidence band | core | ggplot2, broom, ggpmisc, ggrepel | datasets::penguins (flipper length against body mass by species) |
| Grouped or stacked bars with individual points (including stacked-area composition) | core | ggplot2, ggbeeswarm, ggsignif, ggpubr, rstatix, emmeans | datasets::penguins (body mass by species and sex) or ggplot2::mpg |
| Histogram / density plot | core | ggplot2, ggdist | datasets::faithful (272 Old Faithful eruptions; bimodal durations) |
| Paired before-after / slope chart (estimation plot) | core | ggplot2, ggbeeswarm, rstatix, patchwork, dabestr | datasets::sleep (10 patients, two drugs, extra hours of sleep; ID marks the pairs) |
| Multi-panel composite with a hero panel | core | patchwork, cowplot, ggplot2, gtable | datasets::penguins (hero scatter plus three supporting distribution and bar panels) |
| Hexbin or 2D-density scatter for very large n | core | ggplot2, hexbin, ggpointdensity, ggdensity, ggrastr, scattermore | ggplot2::diamonds (53,940 rows, carat vs price). nycflights13::flights (336,776 rows, CC0). |
| Experimental design or timeline schematic (Nature panel a) | core | ggplot2, ggforce, ggarrow, ggtext | None needed. The schedule is typed in. |
| Ridgeline plot | extended | ggridges, ggdist, ggplot2 | ggridges::lincoln_weather (Lincoln, Nebraska weather in 2016) |
| Bubble chart | extended | ggplot2, scales, ggrepel, gapminder | gapminder::gapminder (2007 GDP per capita, life expectancy and population by country) |
| Correlation matrix heatmap | extended | ggcorrplot, GGally, corrplot, ggplot2 | datasets::mtcars or datasets::penguins |
| Inset and zoom panels | extended | patchwork, ggforce, ggplot2 | datasets::faithful or ggplot2::diamonds |
| Broken axes and dual-axis alternatives | extended | ggbreak, ggh4x, patchwork, ggplot2 | ggplot2::economics (unemployment and personal saving rate over time: stack the two panels instead of using twin y axes) |
| Dumbbell or Cleveland dot plot | extended | ggplot2, dumbbell, ggrepel | gapminder::gapminder (life expectancy in 1952 vs 2007) |

<details><summary>What each shows, SQL role, Nature pitfalls</summary>

**Scatter with regression line and confidence band** (General data figures). The relation between two continuous variables, with a fitted model and uncertainty  
*SQL mode:* Little to moderate. Filtering NAs, joining group labels and per-group summaries  
*Nature pitfalls:* Say whether the band is the CI of the mean (the geom_smooth default is 95%) or a prediction interval. Report r or the slope with CI and n. Watch for Simpson's paradox: fit per group where it matters. Use semi-transparent points. Use an equal aspect ratio if both axes measure the same quantity.  
*Fully scriptable:* yes

**Grouped or stacked bars with individual points (including stacked-area composition)** (General data figures). Group means or compositions across categories, overlaid with raw observations  
*SQL mode:* Strong. GROUP BY aggregations and within-group percentages via SUM() OVER (PARTITION BY group)  
*Nature pitfalls:* Bars start at zero. Overlay the independent data points and define error bars and n. Stack only when the sum is meaningful. Give exact P values and name the test.  
*Fully scriptable:* yes

**Histogram / density plot** (General data figures). The distribution of a continuous variable, possibly for several groups  
*SQL mode:* Strong. Bin with FLOOR(x / w) * w and COUNT(*) before plotting  
*Nature pitfalls:* State the bin width or kernel bandwidth. The y axis is 'Count' or 'Density' with the reciprocal unit of x. Overlapping groups need transparency plus Okabe-Ito and a key. Add a rug or points when n is small.  
*Fully scriptable:* yes

**Paired before-after / slope chart (estimation plot)** (General data figures). Within-subject change between two conditions, with lines joining each pair  
*SQL mode:* Moderate. PIVOT long to wide to compute each pair's difference, and join on the subject ID  
*Nature pitfalls:* Connect the pairs and state the paired test and the number of pairs. Show the mean difference with CI in a side panel rather than two independent bars. Units, e.g. 'Extra sleep (h)'.  
*Fully scriptable:* yes

**Multi-panel composite with a hero panel** (General data figures (all disciplines)). One figure-level claim told through a dominant panel plus smaller supporting panels labelled a, b, c  
*SQL mode:* Moderate. One set of CTEs prepares the data for every panel, so panels share filters and groups  
*Nature pitfalls:* Width 89 or 183 mm; the Nature final-artwork guide also allows 1.5 columns at 120 or 136 mm. Height <= 170 mm (the project spec). Panel tags: 8 pt bold lowercase upright, via plot_annotation(tag_levels = 'a') and theme(plot.tag = element_text(size = 8, face = 'bold')). Use the same font and sizes in every panel, align the axes, collect a shared legend once, and keep white space minimal.  
*Fully scriptable:* yes

**Hexbin or 2D-density scatter for very large n** (All fields (genomics, single-cell QC, physics, ML)). Point density when an ordinary scatter would overplot  
*SQL mode:* Large. This is the showcase SQL-mode figure: DuckDB bins the data (FLOOR(x/w), log10 transforms) and returns COUNT(*) per bin, so only bins reach R.  
*Nature pitfalls:* Label the count colour bar and use a log scale with a perceptually uniform sequential palette. State the bin width. Keep the vector PDF small.  
*Fully scriptable:* yes

**Experimental design or timeline schematic (Nature panel a)** (All experimental fields (animal studies, trials, field work)). Treatment schedule, sampling time points and groups along a time axis  
*SQL mode:* None.  
*Nature pitfalls:* Give doses with units and n per group.  
*Fully scriptable:* yes

**Ridgeline plot** (General data figures). Many distributions stacked along a categorical axis, such as by month or condition  
*SQL mode:* Moderate. Unit conversion (°F to °C), month extraction and filtering  
*Nature pitfalls:* Overlap hides data, so keep scale <= about 1 and state the bandwidth. Use SI units, e.g. 'Mean temperature (°C)'. A gradient fill along x only repeats x; use one fill or a uniform map. About 12 rows fit 89 x 60 mm at 5-7 pt.  
*Fully scriptable:* yes

**Bubble chart** (General data figures). Three variables: x, y and a size-encoded magnitude, optionally coloured by group  
*SQL mode:* Moderate. Filter one year, join region metadata and aggregate  
*Nature pitfalls:* Use scale_size_area() so area is proportional to value, with a size legend that has units. Use a log x axis for GDP. Handle overplotting with transparency. Okabe-Ito for at most 8 groups. Label only a few bubbles, in black.  
*Fully scriptable:* yes

**Correlation matrix heatmap** (General data figures). Pairwise correlations among many variables  
*SQL mode:* Strong and a good SQL demo. UNPIVOT, self-join on observation ID, then GROUP BY var1, var2 with CORR(x, y)  
*Nature pitfalls:* Use a diverging palette fixed to -1..1 and centred at 0; avoid red/green. State Pearson or Spearman and n, and the multiple-testing correction if significance is marked. Show only the lower triangle, with numbers at >= 5 pt. corrplot is base graphics, so ggcorrplot or GGally are easier to bring to Nature spec.  
*Fully scriptable:* yes

**Inset and zoom panels** (General data figures). A magnified view of a sub-range, or a small secondary plot inside the main panel  
*SQL mode:* Little. Filter the zoom window (WHERE x BETWEEN a AND b)  
*Nature pitfalls:* Inset text is still >= 5 pt, and the inset has its own axis ticks and units. Mark the zoomed region with a thin rectangle, without shadows. Do not cover data. ggmagnify is not on CRAN (as of 2026-11-07), so use patchwork::inset_element or ggforce::facet_zoom.  
*Fully scriptable:* yes

**Broken axes and dual-axis alternatives** (General data figures). Data spanning very different ranges, or two quantities that share an x axis  
*SQL mode:* Little  
*Nature pitfalls:* The common dual-axis trick of colouring each y label to match its series breaks 'avoid coloured text'; Prefer two aligned stacked panels (patchwork) or a log scale. Use sec_axis only when it shows the same quantity transformed, e.g. °C and K. A broken axis must carry explicit break marks; ggbreak builds on aplot, and its compatibility with patchwork is unverified.  
*Fully scriptable:* yes

**Dumbbell or Cleveland dot plot** (General data, global health, social science). Two values per category (before/after or two groups), connected and sorted  
*SQL mode:* Pivot years to columns, compute the change, and rank.  
*Nature pitfalls:* Sort by value, direct-label, and give units. ggalt (geom_dumbbell) was archived on 2025-08-02, so do not use it.  
*Fully scriptable:* yes

</details>

## Life sciences and medicine

| Figure type | Tier | R packages | Demo dataset |
|---|---|---|---|
| Bar or dot plot with every point shown (mean ± s.d./s.e.m.), with a paired before-after variant | core | ggplot2, ggbeeswarm, rstatix, emmeans, ggsignif, ggpubr | datasets::ToothGrowth (guinea-pig odontoblast length by vitamin C dose and supplement, n = 10 per cell, real data). datasets::sleep for the paired version. |
| Box, violin or raincloud plot with individual points | core | ggplot2, ggbeeswarm, ggdist, ggrain, rstatix | datasets::penguins (ships with base R 4.5+, so it is on the user's R 4.5.2; palmerpenguins::penguins on older R). Real Palmer LTER data. |
| SuperPlot (cell-level points coloured by biological replicate, with replicate means overlaid) | core | ggplot2, ggbeeswarm, lme4, emmeans | none known (no SuperPlot dataset ships with a package; simulate nested data with set.seed) |
| Time course or longitudinal plot (mean ± error ribbon plus individual trajectories) | core | ggplot2, nlme, lme4, emmeans, growthcurver | datasets::ChickWeight (chick weights over 21 days on 4 diets, real). growthcurver::growthdata (simulated growth curves). |
| Dose-response curve with fitted 4-parameter log-logistic model and EC50/IC50 | core | drc, ggplot2, scales | drc::ryegrass (ryegrass root length against ferulic acid concentration, real). drc::S.alba as an alternative. |
| Volcano and MA plots (differential expression) | core | DESeq2 (Bioc), airway (Bioc), EnhancedVolcano (Bioc), apeglm (Bioc), AnnotationDbi (Bioc), org.Hs.eg.db (Bioc), ggplot2, ggrepel, ggrastr | airway (Bioc): RNA-seq of 4 airway smooth-muscle cell lines with and without dexamethasone (used by the EnhancedVolcano vignette) |
| Clustered heatmap with dendrograms and annotation bars | core | ComplexHeatmap (Bioc), circlize, pheatmap, dendextend, DESeq2 (Bioc), airway (Bioc) | airway (Bioc), after vst, top variable genes |
| PCA of samples (omics QC and structure) | core | DESeq2 (Bioc), PCAtools (Bioc), ggplot2, ggrepel | airway (Bioc) |
| UMAP/t-SNE embedding of single cells, with feature or pseudotime overlays | core | Seurat, SeuratObject, scater (Bioc), scran (Bioc), SingleCellExperiment (Bioc), TENxPBMCData (Bioc), uwot, slingshot (Bioc), ggrastr, scattermore, ggrepel | SeuratObject::pbmc_small (CRAN, 80-cell subset of 10x PBMC 3k with precomputed PCA and t-SNE). TENxPBMCData(dataset = 'pbmc3k') (Bioc, downloaded through ExperimentHub on first use). |
| Marker-gene dot plot (plus stacked violins) | core | Seurat, scater (Bioc), scDotPlot (Bioc), ggplot2, ggtext | SeuratObject::pbmc_small |
| Kaplan-Meier or cumulative-incidence curves with numbers-at-risk table | core | survival, ggsurvfit, survminer, tidycmprsk, cmprsk | survival::lung (NCCTG advanced lung cancer, real). ggsurvfit::df_lung. tidycmprsk::trial (simulated) for competing risks. |
| Forest plot (subgroup HR/OR or meta-analysis) | core | forestploter, forestplot, metafor, metadat, survival, broom, ggplot2 | metadat::dat.bcg (13 BCG vaccine trials, real; used with metafor::rma). survival::colon (adjuvant chemotherapy trial) for subgroup Cox HRs. The forestploter extdata example_data.csv. |
| ROC curve with AUC (plus precision-recall, calibration and decision curves) | core | pROC, precrec, plotROC, dcurves, CalibrationCurves, rms, ggplot2 | pROC::aSAH (aneurysmal subarachnoid haemorrhage outcome against s100b/ndka, real). dcurves::df_binary (simulated) for decision curves. |
| Manhattan plot plus QQ plot (and regional LocusZoom-style plot) | core | qqman, ggmanh (Bioc), CMplot, locuszoomr, ggplot2, ggrastr, ggrepel | qqman::gwasResults (simulated, ships with qqman). locuszoomr::SLE_gwas_sub (real SLE GWAS subset from Bentham et al. 2015, 3 loci) for regional plots. |
| Enrichment bar or dot plot (GO/KEGG/Reactome) and GSEA running-score plot | core | clusterProfiler (Bioc), enrichplot (Bioc), DOSE (Bioc), org.Hs.eg.db (Bioc), fgsea (Bioc), msigdbr, ggplot2 | DOSE::geneList (Bioc; ranked fold-change gene list from a breast cancer expression dataset) |
| Microscopy image plate (multichannel fluorescence, merges, insets, scale bars) | core | EBImage (Bioc), magick, tiff, ggplot2, patchwork, grid | EBImage bundled images nuclei.tif and cells.tif (real fluorescence images, under inst/images). No pixel calibration ships with them, so the script must take µm per pixel as user input. |
| Phylogenetic tree with tip annotations or trait heatmap | core | ape, ggtree (Bioc), treeio (Bioc), tidytree, phytools, phangorn | ape::bird.orders (real Sibley-Ahlquist bird orders tree). ape::woodmouse (real cytochrome b sequences, for an NJ tree built in the script). |
| Gel or western blot panel with densitometry quantification | core | magick, EBImage (Bioc), ggplot2, patchwork, grid | none known |
| Enzyme kinetics: Michaelis-Menten saturation curve (with inhibitor comparison) | core | stats (nls with SSmicmen), drc, renz, broom, ggplot2 | datasets::Puromycin (Treloar 1974: rate in counts/min/min against substrate concentration in ppm, puromycin-treated and untreated cells, 23 rows, real) |
| qPCR relative expression (2^-ΔΔCt) dot plot | core | rtpcr, RQdeltaCT, ggplot2, ggbeeswarm, rstatix, emmeans | rtpcr::data_Lee_etal2020qPCR (APOE vs GAPDH Ct values with technical replicates, Lee et al. 2020 F1000Research) and rtpcr::data_Yuan2006PMCBioinf (control vs treatment, 24 rows) |
| Community ordination (NMDS/PCoA) with group ellipses or environmental vectors | extended | vegan, ggvegan, ggplot2, phyloseq (Bioc) | vegan::dune and vegan::dune.env (real Dutch dune meadow vegetation) |
| Diversity: rarefaction/extrapolation curves and alpha-diversity | extended | iNEXT, vegan, ggplot2 | iNEXT::spider (real spider abundances under two forest treatments). iNEXT::ciliates. |
| Oncoprint plus mutation lollipop plot | extended | maftools (Bioc), ComplexHeatmap (Bioc), trackViewer (Bioc), GenVisR (Bioc) | maftools extdata tcga_laml.maf.gz with tcga_laml_annot.tsv (real TCGA AML). ComplexHeatmap extdata tcga_lung_adenocarcinoma_provisional_ras_raf_mek_jnk_signalling.txt. |
| Sequence logo (optionally with multiple-sequence-alignment panel) | extended | ggseqlogo, ggmsa (Bioc), Biostrings (Bioc), universalmotif (Bioc) | ggseqlogo sample data (data(ggseqlogo_sample) gives seqs_dna, aligned TF binding sites; seqs_aa, kinase-substrate sequences; pfms_dna) |
| Sankey or alluvial diagram | extended | ggalluvial, ggsankeyfier, easyalluvial | ggalluvial::vaccinations (real influenza vaccination survey responses across three waves) |
| UpSet plot (or Venn/Euler diagram for 3 or fewer sets) | extended | UpSetR, ComplexUpset, ComplexHeatmap (Bioc), ggVennDiagram, eulerr | UpSetR extdata mutations.csv and movies.csv (used for package syntax). For biology, derive DE gene lists from airway (Bioc) contrasts. |
| Flow cytometry plots (pseudocolour or contour plots with gates and % values) | extended | flowCore (Bioc), ggcyto (Bioc), flowWorkspace (Bioc), openCyto (Bioc), CytoML (Bioc) | flowCore::GvHD (real flowSet from a graft-versus-host disease study; used in the ggcyto examples) |
| Map of sampling sites or occurrences | extended | sf, rnaturalearth, rnaturalearthdata, ggspatial, ggplot2, terra, tidyterra, predicts | predicts bundled bradypus.csv (real GBIF occurrence records of the brown-throated sloth; system.file('ex/bradypus.csv', package = 'predicts')). Countries from rnaturalearthdata (works offline). |
| Epidemic curve (incidence over time) | extended | incidence2, outbreaks, EpiEstim, ggplot2 | outbreaks::fluH7N9_china_2013 (real line list). outbreaks::ebola_sim_clean (simulated). |
| Swimmer and waterfall plots (treatment response) | extended | swimplot, ggplot2 | swimplot::ClinicalTrial.Arm, ClinicalTrial.AE and ClinicalTrial.Response (simulated trial). Waterfall: none known. |
| Spike raster plus PSTH, and trial-aligned ΔF/F heatmaps | extended | ggplot2, patchwork, ComplexHeatmap (Bioc), ggrastr | none known among maintained packages (CRAN STAR, which shipped spike-train data, was archived on 2022-05-23) |
| Pharmacokinetic concentration-time curves (semi-log) with NCA summary | extended | PKNCA, NonCompart, nlme, ggplot2, scales | datasets::Theoph (theophylline, 12 subjects, real) and datasets::Indometh |
| Drug-combination dose matrix and synergy map (Bliss, ZIP, Loewe or HSA) | extended | synergyfinder (Bioc), BIGL, drc, ggplot2, scico | synergyfinder::mathews_screening_data (ibrutinib combination screen in ABC-DLBCL cells, Mathews Griner et al. 2014 PNAS). synergyfinder::ONEIL_screening_data as an alternative. |
| Mutational signature SBS-96 spectrum (plus exposure bars) | extended | MutationalPatterns (Bioc), sigminer, mSigPlot, cosmicsig, BSgenome.Hsapiens.UCSC.hg19 (Bioc), ggplot2 | The MutationalPatterns file inst/extdata/signatures/snv_COSMIC_v3.2_reference_GRCh37.txt (COSMIC SBS reference profiles, plots without any genome download). The bundled sample VCFs need BSgenome.Hsapiens.UCSC.hg19, a large download. COSMIC reuse terms are unverified. |
| Genome-wide copy-number (log2 ratio) plot with segments | extended | DNAcopy (Bioc), karyoploteR (Bioc), GenomicRanges (Bioc), ggplot2, ggrastr | DNAcopy::coriell (array CGH of two Coriell cell lines, Snijders et al. 2001, real) |
| Ancestry or admixture bar plot (STRUCTURE/ADMIXTURE style) | extended | adegenet, LEA (Bioc), mapmixture, ggplot2 | adegenet::microbov (microsatellite genotypes of 704 cattle from 15 breeds, real), using DAPC posterior membership with adegenet::compoplot. LEA tutorial data is simulated. |
| TSS- or peak-centred signal heatmap (tornado) with mean profile | extended | EnrichedHeatmap (Bioc), ComplexHeatmap (Bioc), genomation (Bioc), ChIPseeker (Bioc), GenomicRanges (Bioc) | EnrichedHeatmap inst/extdata/chr21_test_data.RData (Roadmap Epigenomics human lung, chr21: H3K4me3 coverage, DNA methylation, genes) |
| Mendelian randomisation scatter plot | extended | MendelianRandomization, ggplot2 | MendelianRandomization ldlc, ldlcse, chdlodds, chdloddsse (28 variants: lipid effects on coronary artery disease) |
| Bland-Altman agreement plot | extended | blandr, BlandAltmanLeh, MethComp, ggplot2 | blandr::bland.altman.PEFR.1986 (peak expiratory flow, Wright vs mini-Wright meter, Bland & Altman 1986) |
| Restricted-cubic-spline exposure-response curve (hazard ratio against continuous exposure) | extended | rms, survival, splines, ggplot2, patchwork | survival::flchain (serum free light chains and mortality in an Olmsted County cohort, Dispenzieri et al. 2012, real) |
| Spectrogram with oscillogram | extended | seewave, tuneR, signal, ggplot2 | seewave::tico (song of Zonotrichia capensis, 1.795 s at 22,050 Hz) |
| Bipartite interaction network (web plot) | extended | bipartite, igraph, ggraph | bipartite::Safariland (plant-pollinator network, Vázquez & Simberloff 2003) |
| Age-structured contact matrix heatmap | extended | socialmixr, ggplot2, scico | socialmixr::polymod (POLYMOD contact survey, Mossong et al. 2008) |
| Annotated mass spectrum and chromatogram traces | extended | MALDIquant, Spectra (Bioc), MSnbase (Bioc), chromConverter, ggplot2, ggrepel | MALDIquant::fiedler2009subset (subset of MALDI-TOF serum spectra, Fiedler et al. 2009) |
| Structure validation panels: FSC curve, Ramachandran plot, per-residue B-factor | extended | bio3d, xml2, ggplot2 | bio3d inst/examples/1hel.pdb (lysozyme, PDB 1HEL; PDB data reuse presumed CC0, unverified). EMDB FSC XML files are a download. |
| Microscopy quantification: line-scan intensity profile and colocalisation scatter | extended | EBImage (Bioc), ggplot2, patchwork | EBImage inst/images nuclei.tif and cells.tif (verified in EBImage 4.52.0, no pixel calibration) |
| Representative electrophysiology or calcium traces with L-shaped scale bars | extended | ggplot2, patchwork, grid, readABF | None known in packages. Simulate a trace or read the user's ABF files. |
| Psychometric function | extended | quickpsy, stats (binomial glm), ggplot2 | quickpsy::qpdat (6,240 trials from Linares et al. 2007 J. Vision) |
| Gene arrow map (operons, biosynthetic gene clusters) | extended | gggenes, rtracklayer (Bioc), ggplot2 | gggenes::example_genes (illustrative example data shipped with the package) |
| Brain atlas region map | extended | ggseg, ggseg.formats, ggplot2, scico | ggseg's Desikan-Killiany (dk) atlas geometry via ggseg.formats. No real region values are packaged (ggseg's FreeSurfer stats files are test files only). |
| Genome browser tracks (ideogram, gene models, coverage, peaks, Hi-C) | stretch | Gviz (Bioc), plotgardener (Bioc), plotgardenerData (Bioc), karyoploteR (Bioc), trackViewer (Bioc), rtracklayer (Bioc), GenomicRanges (Bioc), TxDb.Hsapiens.UCSC.hg38.knownGene (Bioc), locuszoomr | Gviz bundled data cpgIslands and geneModels. plotgardenerData (Bioc; example signal and Hi-C data). locuszoomr::SLE_gwas_sub. |
| Circos (circular genome) plot | stretch | circlize, OmicCircos (Bioc), RCircos | circlize bundled hg19 cytoBand.txt (inst/extdata), with random BED tracks for the demo (circlize::generateRandomBed) |
| Spatial spot or cell maps over a tissue image | stretch | SpatialExperiment (Bioc), ggspavis (Bioc), STexampleData (Bioc), Seurat | STexampleData::Visium_humanDLPFC() (Bioc; real 10x Visium human DLPFC; downloaded through ExperimentHub) |
| 3D protein structure rendering (cartoon or surface with highlighted residues or ligands) | stretch | bio3d, r3dmol, NGLVieweR | bio3d 1hel.pdb, or any PDB entry |
| RNA-velocity stream plot on an embedding | stretch | velociraptor (Bioc), scater (Bioc), zellkonverter (Bioc) | None packaged in R. The scVelo example datasets are Python-side (licence unverified). |
| Chord diagram | stretch | circlize, ggplot2 | igraphdata::UKfaculty (faculty friendship network across 3 schools, aggregated to school-to-school flows) |

<details><summary>What each shows, SQL role, Nature pitfalls</summary>

**Bar or dot plot with every point shown (mean ± s.d./s.e.m.), with a paired before-after variant** (Molecular/cell biology, physiology, pharmacology (all fields)). Group means or medians with every independent replicate overlaid. In paired designs, lines join each subject's two values.  
*SQL mode:* GROUP BY group (and pair_id) to get n, avg, stddev_samp and s.e.m. = sd/sqrt(n). Joins sample metadata and checks that every pair is complete. Raw rows pass through for the points. Tested on the local DuckDB with ToothGrowth.  
*Nature pitfalls:* Nat Biomed Eng 2017 'Show the dots in plots' asks for individual points. The Reporting Summary requires: exact n per group as a number with its unit; whether samples were distinct or measured repeatedly; the test and whether it is one- or two-sided; centre plus spread; and exact P values. The formatting guide says all error bars and statistics must be defined in the legend. A bar must start at 0, so use dot ± error bar when the axis is truncated. Do not report significance with stars alone.  
*Fully scriptable:* yes

**Box, violin or raincloud plot with individual points** (Cell biology, neuroscience, ecology, clinical (all fields)). Distribution shape and quartiles per group, with the raw independent observations on top.  
*SQL mode:* quantile_cont and median per group to cross-check box hinges (tested). Count n per group for axis labels. Flag outliers beyond 1.5×IQR with CASE.  
*Nature pitfalls:* The legend must define the centre line (median), box bounds (25th-75th percentile), the whisker rule (ggplot2 defaults to 1.5×IQR, so say so) and how outliers are shown. Set outlier.shape = NA when jittered points are overlaid, or points are drawn twice. Violins with small n invent a shape. If the points are cells rather than animals, state the independent unit. Use Okabe-Ito colours, axis lines and ticks, no gridlines.  
*Fully scriptable:* yes

**SuperPlot (cell-level points coloured by biological replicate, with replicate means overlaid)** (Cell biology, imaging, neuroscience (nested designs)). Every technical or cell-level measurement coloured by biological replicate, with large symbols for the replicate means. Statistics are done on the replicate means or with a mixed model.  
*SQL mode:* Central step: GROUP BY condition, replicate gives the replicate means and cell counts that the test uses. Also gives the n-cells and n-replicates table for the legend.  
*Nature pitfalls:* Pseudoreplication: n must be the independent unit (animals or cultures), not the cells. For hierarchical designs the Reporting Summary asks you to identify the level at which tests are done. Encode replicates with Okabe-Ito colour plus shape (8 or fewer replicates). Give the number of cells per replicate in the legend or Source Data.  
*Fully scriptable:* yes

**Time course or longitudinal plot (mean ± error ribbon plus individual trajectories)** (Physiology, pharmacology, microbiology (growth curves), behaviour). Response over real time per group, optionally with spaghetti lines for each subject.  
*SQL mode:* Aggregates per time and group (avg, stddev_samp, count). Baseline normalisation with FIRST_VALUE() OVER (PARTITION BY subject ORDER BY time). generate_series plus LEFT JOIN exposes missing time points. Joins dosing events.  
*Nature pitfalls:* State whether the same units were followed over time and analyse with repeated-measures or mixed models, not t-tests at each time point. Define the ribbon or error bars. Give n at each time point if there is dropout. Use a continuous x-axis with real spacing and the unit in parentheses, e.g. Time (days). Encode groups with colour plus shape.  
*Fully scriptable:* yes

**Dose-response curve with fitted 4-parameter log-logistic model and EC50/IC50** (Pharmacology, toxicology, cell biology). Response against log concentration, with the fitted sigmoid, a confidence band and the replicate points.  
*SQL mode:* Normalises to plate controls (% of vehicle) by joining on plate_id. Takes log10 of dose, with CASE for the 0-dose control. Averages technical wells into replicate means. The curve fit itself stays in R (drc::drm with LL.4).  
*Nature pitfalls:* Use a log dose axis with the unit in parentheses, e.g. (µM). Show the zero-dose control as a separate point or axis break and state it. Report EC50/IC50 with 95% CI and the model used. n is independent experiments, not wells. Show the points and do not extend the curve beyond the tested range.  
*Fully scriptable:* yes

**Volcano and MA plots (differential expression)** (Genomics/transcriptomics, proteomics). Volcano: log2 fold change against -log10 adjusted P, with significant features highlighted and labelled. MA: log2FC against mean expression.  
*SQL mode:* CASE assigns up/down/ns from padj and log2FC thresholds. Computes -log10(padj), with NULL and 0 handling. Joins gene symbols. Picks the top-N labels with ROW_NUMBER() OVER (ORDER BY padj).  
*Nature pitfalls:* State the thresholds (BH-adjusted FDR and |log2FC|) in the legend and draw them as dashed lines. Say whether the y-axis is raw or adjusted P. State the test (e.g. DESeq2 Wald, two-sided) and n biological replicates per group. Avoid the classic red/green up/down colours (the Nature figure guide bans red/green): use Okabe-Ito vermillion/blue with grey. State how labelled genes were chosen and any capped P values. Gene symbols follow agreed nomenclature (italic). For MA plots, state if fold changes are shrunk. Deposit raw data (GEO).  
*Fully scriptable:* yes (DESeq2 runs inside the script; the first run needs BiocManager installs)

**Clustered heatmap with dendrograms and annotation bars** (Genomics, proteomics, metabolomics, immunology). A feature × sample matrix (usually row z-scores), hierarchically clustered, with sample annotation bars (condition, batch) and a colour key.  
*SQL mode:* Strong role. Selects top-variance features (var_samp GROUP BY gene ORDER BY DESC LIMIT n). Row z-scores with AVG and STDDEV OVER (PARTITION BY gene). PIVOT turns long into wide (tested). Joins sample annotations.  
*Nature pitfalls:* The legend states normalisation and scaling (row z-score), distance and linkage, how rows were selected (post hoc?) and the FDR. Use a diverging scale centred at 0 with a labelled key, never rainbow or red-green (Nature figure guide). Annotation colours must be accessible and have a legend. Rasterise the heatmap body for big matrices (ComplexHeatmap use_raster) but keep text vector. Keep row labels at 5 pt or larger, or drop them.  
*Fully scriptable:* yes (ComplexHeatmap is grid-based, so it needs grid.grabExpr or wrap_elements for patchwork assembly)

**PCA of samples (omics QC and structure)** (Genomics, metabolomics, population genetics). Samples projected on PC1/PC2, coloured by condition and shaped by batch.  
*SQL mode:* Little: selects top-variance features and joins metadata. PCA itself runs in R (prcomp).  
*Nature pitfalls:* Axis labels give % variance explained. Use coord_equal because PC units are comparable. State the transform and feature set (e.g. vst, top 500 genes). Define any ellipse. Give n samples. Use colour plus shape for condition × batch.  
*Fully scriptable:* yes

**UMAP/t-SNE embedding of single cells, with feature or pseudotime overlays** (Single-cell genomics, immunology, neuroscience atlases). Cells in a 2D embedding coloured by cluster, condition or gene expression. Optionally slingshot trajectories or pseudotime.  
*SQL mode:* Joins cell metadata to embedding coordinates. Places cluster labels at GROUP BY cluster median(x), median(y). Counts cells per sample and cluster. Downsamples for display with USING SAMPLE (tested).  
*Nature pitfalls:* UMAP axes are arbitrary: label them UMAP 1/2 and drop tick values or state arbitrary units. Distances between clusters cannot be interpreted. More than 8 clusters is beyond Okabe-Ito, so use direct cluster labels, avoid rainbow, and pair colour with labels. Rasterise only the point layer when there are many cells. Give n cells and n donors. Never compare conditions using cells as n (pseudoreplication). Put PCs, n_neighbors and min_dist in Methods.  
*Fully scriptable:* yes (pbmc_small works offline; pbmc3k needs a one-time download)

**Marker-gene dot plot (plus stacked violins)** (Single-cell genomics, immunology). Gene × cluster grid. Dot size is the % of cells expressing the gene; colour is scaled mean expression.  
*SQL mode:* Very strong role: this is the whole data contract. From a long table (cell, gene, expr, cluster) compute pct = AVG(CASE WHEN expr > 0 THEN 1 ELSE 0 END) and the mean per cluster × gene, then scale per gene with window functions.  
*Nature pitfalls:* The legend defines dot size and colour scaling (z-score or 0-1). Use a sequential perceptually uniform palette (viridis), not rainbow. Gene symbols italic per agreed nomenclature (ggtext or plotmath). Give n cells per cluster. Justify the gene and cluster order.  
*Fully scriptable:* yes

**Kaplan-Meier or cumulative-incidence curves with numbers-at-risk table** (Clinical, oncology, epidemiology, animal survival studies). Survival or event probability over time by group, with censor marks, CI bands, a risk table, log-rank P and Cox HR.  
*SQL mode:* Derives time-to-event and the status indicator from dates with date_diff (tested) and applies administrative censoring. Defines groups. Counts at risk at each axis tick with COUNT(*) FILTER (WHERE time >= t) per group (a cross-check of the risk table). Event counts per arm. Estimation stays in R (survival, survfit2).  
*Nature pitfalls:* Put numbers at risk under the axis, aligned to the ticks (ggsurvfit::add_risktable). Show censor marks. Report two-sided log-rank P and/or HR with 95% CI, plus n and events per group. Truncate the x-axis when few remain at risk. Label the y-axis as a probability or % with the unit. With competing risks use cumulative incidence, not 1-KM (ggcuminc). For clinical studies the Reporting Summary requires a completed CONSORT checklist.  
*Fully scriptable:* yes

**Forest plot (subgroup HR/OR or meta-analysis)** (Clinical trials, epidemiology, genetics (MR), ecology meta-analysis). Effect estimates with CIs per subgroup or study against a null line, with text columns (n, events, estimate, P interaction) and an optional pooled diamond.  
*SQL mode:* Builds per-subgroup n and events tables (GROUP BY subgroup, arm). Assembles and orders rows with header rows. Joins model estimates computed in R.  
*Nature pitfalls:* Plot ratios on a log axis with the reference line at 1. State the CI level, the model and its covariates. Support subgroup claims with interaction tests, not P values within subgroups. Give n and events for each row. For meta-analysis, state that square size is the weight, give heterogeneity (I²) and say fixed or random effects. Keep text columns at 5-7 pt (forestploter returns a gtable, so size it explicitly).  
*Fully scriptable:* yes

**ROC curve with AUC (plus precision-recall, calibration and decision curves)** (Clinical diagnostics, biomarkers, medical ML; also machine learning). Sensitivity against 1 - specificity across thresholds, with AUC and 95% CI. Calibration plots and decision curves extend it to prediction models.  
*SQL mode:* Can build the whole ROC table: cumulative SUM() OVER (ORDER BY score DESC) of positives and negatives gives TPR and FPR. Calibration bins come from NTILE(10) OVER (ORDER BY pred) with AVG(outcome) and AVG(pred) (tested). AUC CI and DeLong tests stay in R.  
*Nature pitfalls:* Report AUC with 95% CI and the method (DeLong or bootstrap). Draw the diagonal reference and use coord_equal on 0-1 axes. Give n positives and n negatives. Show performance on an independent test or validation cohort, not training data. Comparing AUCs needs a paired test. With class imbalance, add a PR curve. Use colour plus line type for models.  
*Fully scriptable:* yes

**Manhattan plot plus QQ plot (and regional LocusZoom-style plot)** (Human, plant and animal genetics (GWAS/QTL/EWAS)). -log10 P for each variant along the genome with significance lines, and observed against expected -log10 P with λGC.  
*SQL mode:* Strong role. Cumulative genome position from SUM(chr_len) OVER (ORDER BY chr) joined back. Chromosome midpoints for labels. Thinning: keep all P < 1e-3 and sample the rest, to shrink the PDF. QQ expected values are -log10(ROW_NUMBER() / (n + 1)).  
*Nature pitfalls:* Draw the genome-wide line (5 × 10^-8) and say so. Label the axis -log10(P). Alternate two accessible colours by chromosome (no rainbow). State the genome build. Report λGC on the QQ plot. Rasterise millions of points while keeping axes vector. Italicise lead genes. qqman draws in base graphics, so either rebuild in ggplot2 or capture it for patchwork.  
*Fully scriptable:* yes (locuszoomr gene tracks need an EnsDb annotation package)

**Enrichment bar or dot plot (GO/KEGG/Reactome) and GSEA running-score plot** (Genomics, proteomics, immunology). Top enriched terms by gene ratio or -log10 FDR, with dot size for gene count and colour for adjusted P. GSEA shows the enrichment-score curve and gene hits.  
*SQL mode:* Overlap counts: JOIN the gene list to gene-set membership and GROUP BY term to get k, set size K and universe N, which feed phyper in R. Picks the top-N terms by padj. Converts '12/200' gene ratios to numbers.  
*Nature pitfalls:* State the database and version, the background universe, the test (hypergeometric, one-sided), the multiple-testing correction (BH) and the cutoff. Label the axis (gene ratio or -log10 FDR). Collapse redundant terms. Use a sequential colour scale. For GSEA, report NES and FDR. KEGG queries need internet; GO with org.Hs.eg.db works offline.  
*Fully scriptable:* yes

**Microscopy image plate (multichannel fluorescence, merges, insets, scale bars)** (Cell biology, neuroscience, developmental biology, pathology). A grid of representative images (single channels plus merge) across conditions, with zoom insets, editable scale bars and channel labels.  
*SQL mode:* Little: at most a metadata table (file, channel, condition, µm per pixel) used to compute scale-bar length in pixels.  
*Nature pitfalls:* From the image integrity policy: adjust brightness and contrast over the whole image and equally on controls; no cloning or healing; disclose gamma and pseudocolouring; note channel adjustments on merges; demarcate juxtaposed images; give the LUT. Use scale bars, not magnification, on an editable layer (draw the bar as a vector, never burn it into pixels). Images need at least 300 dpi (450 preferred) in RGB. Use magenta/green or cyan/magenta instead of red/green, and add greyscale single channels. Pair the image with quantification and n.  
*Fully scriptable:* partly (layout, contrast and scale bars are scriptable, but real figures need the user's raw images and pixel size)

**Phylogenetic tree with tip annotations or trait heatmap** (Evolution, microbiology, virology, ecology). A rooted or unrooted tree with branch lengths, support values, clade colours and an aligned trait or metadata heatmap.  
*SQL mode:* Little: joins tip labels to a trait or metadata table and aggregates traits per clade. Tree building stays in R.  
*Nature pitfalls:* Add a branch-length scale bar with its unit (substitutions per site, or Myr). Define the support values (bootstrap % or posterior) and the rooting. Italicise species names. Colour clades accessibly. Deposit tree and alignment files.  
*Fully scriptable:* yes

**Gel or western blot panel with densitometry quantification** (Molecular/cell biology, biochemistry). Cropped blot strips with lane labels and molecular-weight markers, next to a quantified bar or dot plot normalised to a loading control.  
*SQL mode:* Little: the densitometry table is normalised to the loading control by a per-lane join and summarised per condition for the adjacent plot.  
*Nature pitfalls:* The image integrity policy: unprocessed original gels and blots are required at acceptance for life-science papers and published in the SI. Cropped gels must keep all important bands. Rearranged non-adjacent lanes must be clearly delineated and stated. Loading controls must be on the same blot. Quantitative comparisons across different gels are strongly discouraged. High-contrast blots are discouraged. Labelling markers in kDa is standard practice but is not stated as a Nature rule (unverified).  
*Fully scriptable:* partly: needs the user's unprocessed scan; layout, labels and quantification are scripted

**Enzyme kinetics: Michaelis-Menten saturation curve (with inhibitor comparison)** (Biochemistry, enzymology, pharmacology). Initial velocity against substrate concentration with the fitted Michaelis-Menten curve per condition, giving Km and Vmax with uncertainty  
*SQL mode:* Average replicate rates per substrate concentration and condition, and join condition labels. Not much else.  
*Nature pitfalls:* Fit the curve on untransformed data. A Lineweaver-Burk plot can be a supplement but never the main panel. Report Km and Vmax with s.e. or 95% CI and n, show every replicate point, put units in parentheses, and state the test used to compare conditions.  
*Fully scriptable:* yes

**qPCR relative expression (2^-ΔΔCt) dot plot** (Molecular biology, cell biology, plant biology). Fold change of a target gene against reference gene(s) across conditions, one point per biological replicate  
*SQL mode:* Large. Average technical replicates (GROUP BY sample and gene), pivot target and reference Ct values, compute ΔCt, then ΔΔCt against the control-group mean with a window AVG, then log2 fold change.  
*Nature pitfalls:* Run statistics on ΔCt (log scale), not on fold change, and use a log2 y axis. Points are biological replicates and n must be defined (technical replicates are not n). Name the reference gene(s) and the efficiency assumption (MIQE). Never show bars without points. Note: the CRAN package pcr was archived on 2025-11-07, so do not use it.  
*Fully scriptable:* yes

**Community ordination (NMDS/PCoA) with group ellipses or environmental vectors** (Ecology, microbiome). Sites in reduced dissimilarity space, grouped by treatment, with fitted environmental vectors.  
*SQL mode:* PIVOT turns long species counts into a site × species matrix. Joins environmental metadata. Ordination runs in R.  
*Nature pitfalls:* Report NMDS stress or PCoA % variance and the distance metric (e.g. Bray-Curtis). Give PERMANOVA (adonis2) results with permutation count and a dispersion check (betadisper). Use equal aspect. Define the ellipses (SE or 95% CI). Give n sites.  
*Fully scriptable:* yes

**Diversity: rarefaction/extrapolation curves and alpha-diversity** (Ecology, microbiome). Species richness or Hill numbers against sampling effort, with CI bands. Interpolated and extrapolated parts are shown separately.  
*SQL mode:* Per-sample richness and total abundance. Shannon index as -SUM(p*ln(p)) GROUP BY sample. Sampling-effort summaries. Extrapolation runs in R.  
*Nature pitfalls:* Define the CI method (bootstrap). Draw rarefied parts solid and extrapolated parts dashed. Report sample coverage and the diversity order q. Use colour plus line type.  
*Fully scriptable:* yes

**Oncoprint plus mutation lollipop plot** (Cancer genomics). Oncoprint: gene × sample matrix of alteration types with frequency bars. Lollipop: mutation positions along protein domains.  
*SQL mode:* Strong role: a MAF file is a table. Filter out silent classes, COUNT(DISTINCT sample) per gene to get the top N, collapse multiple hits per gene × sample (string_agg or 'Multi_Hit'), then PIVOT to a gene × sample matrix. For the lollipop, counts per protein position.  
*Nature pitfalls:* There are often more than 8 variant classes, so merge classes and keep the legend accessible. Frequency denominators must include unmutated samples (state n). State the genome build, transcript and the source of protein domains. maftools draws in base graphics, so fonts must be set with par().  
*Fully scriptable:* yes

**Sequence logo (optionally with multiple-sequence-alignment panel)** (Molecular biology, gene regulation, protein biochemistry). Per-position information content or letter probabilities for a motif or alignment.  
*SQL mode:* Builds the position frequency matrix: generate_series over positions, substring(seq, pos, 1), then GROUP BY pos, letter COUNT. Information content is computed in R.  
*Nature pitfalls:* Say whether the y-axis is bits or probability. The classic nucleotide colours (A green, T red) clash with the no red/green rule, so supply a custom palette. Give n sequences. The Nature guide asks for amino-acid sequences set in Courier.  
*Fully scriptable:* yes

**Sankey or alluvial diagram** (Single-cell (cluster mapping), clinical (patient flows), ecology). Flows of units between categorical states across stages or time.  
*SQL mode:* Very strong role: GROUP BY source_state, target_state COUNT is exactly the alluvium input. Also fixes a consistent stratum order.  
*Nature pitfalls:* State whether flow widths are n or %. Too many strata become unreadable. Use accessible fills with black text. Avoid HTML-only widgets (networkD3) because they do not export editable vector PDF.  
*Fully scriptable:* yes

**UpSet plot (or Venn/Euler diagram for 3 or fewer sets)** (Genomics (DE overlaps), multi-omics). Sizes of set intersections, e.g. DE genes shared across contrasts.  
*SQL mode:* From a long (element, set) table: a membership matrix via PIVOT, and intersection sizes by grouping on string_agg(set ORDER BY set) per element (tested).  
*Nature pitfalls:* Prefer UpSet over Venn for more than 3 sets. State whether intersections are exclusive or inclusive. Show set sizes. No coloured text. Note that ComplexUpset was last updated in 2021, while UpSetR was updated in 2026.  
*Fully scriptable:* yes

**Flow cytometry plots (pseudocolour or contour plots with gates and % values)** (Immunology, haematology). Two-marker density plots per sample with gates and the percentage in each gate, plus a gating-strategy panel.  
*SQL mode:* Works on an exported events table: asinh(x / cofactor) transform (DuckDB asinh, tested), rectangular gates via WHERE, % in gate per sample with GROUP BY. FCS parsing and compensation stay in R (flowCore).  
*Nature pitfalls:* The Reporting Summary flow section requires: axis labels with marker and fluorochrome (e.g. CD4-FITC); visible axis scales, with numbers only on the bottom-left plot of a group; contour plots with outliers or pseudocolour plots; a numerical cell count or % with statistics; and a gating-strategy figure in the Supplementary Information. Pseudocolour density must not use rainbow (the figure guide asks to avoid rainbow scales), so use viridis-type maps.  
*Fully scriptable:* yes (with the demo data; real use needs the user's FCS files and gates)

**Map of sampling sites or occurrences** (Ecology, epidemiology, population genetics). Site locations or occurrence points on a base map, optionally sized by n, with an inset locator.  
*SQL mode:* Deduplicates and aggregates occurrences per site (GROUP BY rounded lon/lat) and filters by year or quality. The DuckDB spatial extension is optional. Projection and CRS handling stays in sf.  
*Nature pitfalls:* Springer Nature 'remains neutral with regard to jurisdictional claims in published maps', so use a neutral base map and do not assert disputed borders. Include a distance scale bar and the stated CRS or projection, and label axes in degrees (°N/°E). Cite the base-map source (Natural Earth is public domain). Use accessible symbols. Do not show identifiable locations for human subjects.  
*Fully scriptable:* yes

**Epidemic curve (incidence over time)** (Infectious-disease epidemiology). Case counts per day or week by onset date, optionally stratified, with an optional Rt panel.  
*SQL mode:* Very strong role: GROUP BY date_trunc('week', onset) COUNT (tested), with generate_series plus LEFT JOIN to fill zero weeks. Stratifies by region or outcome.  
*Nature pitfalls:* State the bin width and which date is used (onset or report). Bars should touch because time is continuous. Flag right-truncation from reporting delay. Define the ISO week. Stacked strata need accessible colours.  
*Fully scriptable:* yes

**Swimmer and waterfall plots (treatment response)** (Clinical oncology). Swimmer: one bar per patient's time on treatment, with event markers. Waterfall: each patient's best % change from baseline, sorted.  
*SQL mode:* Best % change from baseline per patient (MIN over follow-up, GROUP BY patient). Ordering. Event-time table for the markers.  
*Nature pitfalls:* Draw and state the response thresholds (e.g. RECIST -30% / +20%). One bar per patient, with n. Accessible colours for response categories. Do not truncate bars. Do not use CRAN 'waterfalls', which is a finance waterfall chart.  
*Fully scriptable:* yes

**Spike raster plus PSTH, and trial-aligned ΔF/F heatmaps** (Neuroscience (electrophysiology, calcium imaging)). Spikes per trial aligned to an event, the peri-stimulus firing rate, and per-neuron response heatmaps.  
*SQL mode:* Strong role. Aligns spikes to events: JOIN WHERE spike_t BETWEEN event_t - pre AND event_t + post. PSTH bins from floor((spike_t - event_t) / bin) GROUP BY. ΔF/F baseline from AVG over the pre-stimulus window per trial.  
*Nature pitfalls:* Give n neurons and n animals and analyse at the right level (nested). Define the shaded error (s.e.m. across neurons or across animals). State bin width and smoothing. Mark the event at t = 0. Use perceptually uniform colour maps.  
*Fully scriptable:* yes (once the user supplies spike or trace tables)

**Pharmacokinetic concentration-time curves (semi-log) with NCA summary** (Clinical pharmacology, toxicology). Plasma concentration against time after dose for each subject plus the mean, with Cmax, Tmax, AUC and half-life  
*SQL mode:* Large. Compute AUC per subject with the trapezoidal rule using LAG(), get Cmax and Tmax with arg_max, and select terminal-phase points.  
*Nature pitfalls:* Use a log10 y axis with an LLOQ line, time in h, and show individual profiles. Give dose and route in the legend and say whether summaries are geometric or arithmetic means ± s.d.  
*Fully scriptable:* yes

**Drug-combination dose matrix and synergy map (Bliss, ZIP, Loewe or HSA)** (Cancer pharmacology, antimicrobial combinations). Percent response across a 2D concentration grid, plus a synergy-score surface for each drug pair  
*SQL mode:* Reshape the screen to a dose grid per block_id, and compute Bliss expectations from single-agent rows with self-joins.  
*Nature pitfalls:* State the reference model. Use a diverging scale centred on zero synergy that avoids red-green. Put concentrations on log axes with units and state the number of replicates.  
*Fully scriptable:* yes

**Mutational signature SBS-96 spectrum (plus exposure bars)** (Cancer genomics, DNA repair, mutagenesis). Trinucleotide-context substitution profile per sample or signature, and signature contributions  
*SQL mode:* Pivot contexts to long format, normalise counts to proportions per sample with a window SUM, parse the substitution class from the context string, and join COSMIC reference signatures.  
*Nature pitfalls:* The field-standard six substitution colours (blue, black, red, grey, green, pink) are not colour-blind safe, so direct-label the classes. 96 x labels only fit at 5 pt monospaced, so drop them and use class bands instead. State the genome build and COSMIC version.  
*Fully scriptable:* yes from the reference profiles. Only partly from VCFs, because of the large genome download.

**Genome-wide copy-number (log2 ratio) plot with segments** (Cancer genomics, cytogenetics, medical genetics). Probe log2 ratios along concatenated chromosomes with segmented means, showing gains and losses  
*SQL mode:* Large. Build cumulative genome coordinates with a window SUM over chromosome lengths, aggregate segment means, and compute chromosome midpoints for labels.  
*Nature pitfalls:* Alternate chromosome shading in grey, not colour. Use blue and orange for gains and losses, not red and green. State the genome build. Rasterise probe points but keep text vector.  
*Fully scriptable:* yes

**Ancestry or admixture bar plot (STRUCTURE/ADMIXTURE style)** (Population genetics, ancient DNA, conservation genetics). Per-individual membership proportions in K clusters, grouped by population  
*SQL mode:* Reshape the Q matrix to long format, order individuals within each population by their dominant cluster with ROW_NUMBER(), and compute population label positions.  
*Nature pitfalls:* Justify K with a cross-entropy or CV curve in Extended Data. Keep cluster colours consistent across K. More than 8 clusters exceeds Okabe-Ito, so direct-label them. Name the software and K in the legend. pophelper is GitHub-only.  
*Fully scriptable:* yes

**TSS- or peak-centred signal heatmap (tornado) with mean profile** (Epigenomics (ChIP-seq, ATAC-seq, CUT&RUN), gene regulation). Binned signal around every TSS or peak, sorted by signal, with the average profile on top  
*SQL mode:* Large. Range-join signal intervals to TSS windows with a DuckDB inequality join, take the mean per bin, and order rows by total signal.  
*Nature pitfalls:* State the normalisation (CPM or RPGC), window and bin size, row-ordering rule and colour cap quantile. Give the colour bar units. Rasterise the heatmap body and keep labels vector.  
*Fully scriptable:* yes

**Mendelian randomisation scatter plot** (Genetic epidemiology). Per-variant effects on outcome against exposure, with 95% CI on both axes and IVW, MR-Egger and weighted-median lines  
*SQL mode:* Harmonise alleles by joining exposure and outcome tables and flipping signs where effect alleles differ, then compute Wald ratios.  
*Nature pitfalls:* Orient every variant to the exposure-increasing allele. Report estimates with CI, heterogeneity and pleiotropy tests, and the number of variants. TwoSampleMR is GitHub-only.  
*Fully scriptable:* yes

**Bland-Altman agreement plot** (Clinical measurement, diagnostics, physiology). Difference against mean of two measurement methods, with bias and 95% limits of agreement  
*SQL mode:* Compute the mean and difference per subject, then aggregate the bias and SD for the limits.  
*Nature pitfalls:* Give CIs on the limits and check for proportional bias. Never use correlation as evidence of agreement. Both axes need the same units.  
*Fully scriptable:* yes

**Restricted-cubic-spline exposure-response curve (hazard ratio against continuous exposure)** (Epidemiology, clinical cohorts). Adjusted hazard ratio across a continuous exposure, with a 95% CI band and the exposure distribution  
*SQL mode:* Filter the cohort and derive exposure and covariate columns. Not much else.  
*Nature pitfalls:* Use a log HR axis and state the reference value, knot number and knot positions, and the adjustment set. Show data density with a rug or histogram so readers can judge extrapolation.  
*Fully scriptable:* yes

**Spectrogram with oscillogram** (Bioacoustics, neuroscience (LFP/EEG), seismology). Time-frequency power of a signal above its waveform  
*SQL mode:* Not much.  
*Nature pitfalls:* Use a perceptually uniform scale with a dB reference, units of kHz and s, and state the window length and overlap.  
*Fully scriptable:* yes

**Bipartite interaction network (web plot)** (Ecology (plant-pollinator, host-parasite), microbiome). Interactions between two species levels, with link widths showing frequency  
*SQL mode:* Aggregate the edge list and compute degree and ordering.  
*Nature pitfalls:* Give a link-width key, italicise species names, order nodes by degree or compartment, and limit colours.  
*Fully scriptable:* yes

**Age-structured contact matrix heatmap** (Infectious-disease epidemiology, modelling). Mean daily contacts between age groups  
*SQL mode:* Large. Join participants to contacts, assign age bands with CASE, and average per participant group.  
*Nature pitfalls:* State whether the matrix is symmetrised, label the bands, give colour-bar units (contacts per day), and name the survey country and year.  
*Fully scriptable:* yes

**Annotated mass spectrum and chromatogram traces** (Proteomics, metabolomics, analytical chemistry). Intensity against m/z as sticks or a profile with labelled ions, and retention-time traces  
*SQL mode:* Filter peak tables, take the top N peaks per spectrum, and join annotations.  
*Nature pitfalls:* Italicise m/z, use relative intensity (%), annotate ions, and state the instrument and mode.  
*Fully scriptable:* yes

**Structure validation panels: FSC curve, Ramachandran plot, per-residue B-factor** (Structural biology (cryo-EM, crystallography)). Map resolution from Fourier shell correlation, plus model geometry and quality  
*SQL mode:* Not much.  
*Nature pitfalls:* Nature requires its standard cryo-EM/NMR/X-ray data tables as Extended Data. Mark the FSC 0.143 threshold, give resolution in Å and say whether the map is masked or unmasked. Cite the source of the Ramachandran region definitions.  
*Fully scriptable:* partly. Ramachandran and B-factor are fully scriptable from the PDB file. FSC needs EMDB files.

**Microscopy quantification: line-scan intensity profile and colocalisation scatter** (Cell biology, neuroscience, microbiology imaging). Channel intensities along a line, and a pixel scatter with Pearson or Manders coefficients  
*SQL mode:* Aggregate per-cell measurements and join condition metadata.  
*Nature pitfalls:* Apply identical processing to compared images and state background subtraction. Distance in µm needs calibration. n cells is not n biological replicates.  
*Fully scriptable:* partly. It needs the image and the user's µm-per-pixel value.

**Representative electrophysiology or calcium traces with L-shaped scale bars** (Neuroscience, cardiac physiology). Example voltage, current or ΔF/F traces drawn without axes, aligned to stimuli  
*SQL mode:* Decimate long traces and align them to stimulus onsets with window functions.  
*Nature pitfalls:* This conflicts with the skill's 'axis lines + ticks' rule: Nature routinely uses scale bars for traces, so the skill needs an exception. Label the scale-bar values, disclose how representative traces were chosen, and mark stimulus timing.  
*Fully scriptable:* partly

**Psychometric function** (Behavioural neuroscience, psychophysics). Proportion of responses against stimulus level, with fitted sigmoids, thresholds and PSE  
*SQL mode:* Large. Aggregate trials to counts and proportions per subject, condition and level.  
*Nature pitfalls:* Show binomial CIs, say whether fits are per subject or pooled, and state the lapse rate and trials per point.  
*Fully scriptable:* yes

**Gene arrow map (operons, biosynthetic gene clusters)** (Microbiology, synthetic biology, comparative genomics). Genes as oriented arrows along aligned loci across genomes  
*SQL mode:* Compute coordinates relative to an anchor gene and flip strands per genome with CASE.  
*Nature pitfalls:* Italicise gene names, add a kb scale bar, and colour by homology group with direct labels.  
*Fully scriptable:* yes

**Brain atlas region map** (Neuroimaging). Region-wise statistics painted on cortical or subcortical atlas outlines  
*SQL mode:* Join region stats to atlas labels and aggregate subject values to region means.  
*Nature pitfalls:* Use a diverging scale centred on 0 for t or β maps. Label hemisphere and view, name the atlas, give colour-bar units, and state multiple-comparison correction.  
*Fully scriptable:* partly. It needs the user's region values.

**Genome browser tracks (ideogram, gene models, coverage, peaks, Hi-C)** (Genomics, epigenomics (ChIP/ATAC/RNA coverage), genetics). Stacked tracks over one genomic window, sharing a coordinate axis.  
*SQL mode:* Range joins pick features overlapping the window (start <= win_end AND end >= win_start). Coverage is binned with GROUP BY floor(pos / bin).  
*Nature pitfalls:* State the genome build and label coordinates (chr: Mb). Use the same y-scale for compared tracks, or say they are autoscaled. Italicise gene names and show strand. The Reporting Summary ChIP-seq section requires raw and processed data in GEO, peak files (BED), and a genome browser session link.  
*Fully scriptable:* partly (the demo is scriptable; Gviz IdeogramTrack and UCSC/biomaRt tracks need internet; real use needs BigWig/BED files and large annotation packages; grid output needs capturing for assembly)

**Circos (circular genome) plot** (Genomics (structural variants, synteny, multi-omics)). Chromosomes as a ring, with data tracks and links between regions.  
*SQL mode:* Bins features per chromosome window and builds the region-pair link table with joins.  
*Nature pitfalls:* Hard to read at 89 mm, so consider a linear alternative. Radial tracks need scales. Keep categories within the accessible palette. circlize uses base graphics, so set fonts with par(family) and check vector export.  
*Fully scriptable:* yes

**Spatial spot or cell maps over a tissue image** (Spatial transcriptomics, pathology). Gene expression or cluster labels at spatial coordinates, optionally over an H&E image.  
*SQL mode:* Joins spot coordinates to the selected genes' expression or cluster labels. Aggregates per region.  
*Nature pitfalls:* The tissue image falls under the image integrity rules and needs a scale bar in µm. Use viridis-type scales for continuous expression. Give n sections and donors. Rasterise dense spots.  
*Fully scriptable:* yes (with a large download)

**3D protein structure rendering (cartoon or surface with highlighted residues or ligands)** (Structural biology, biochemistry, drug discovery). Molecular architecture and binding sites  
*SQL mode:* Not much.  
*Nature pitfalls:* Cite the PDB ID, keep chain colours consistent, and note that the images are raster. The text overlay should stay vector.  
*Fully scriptable:* no. R viewers are htmlwidgets that yield raster screenshots. Publication renders are scripted in PyMOL (Python) or ChimeraX command scripts.

**RNA-velocity stream plot on an embedding** (Single-cell genomics, developmental biology). Inferred transcriptional dynamics as arrows or streamlines on UMAP  
*SQL mode:* Not much.  
*Nature pitfalls:* State the spliced/unspliced quantification method, warn against over-interpreting arrows, and rasterise points.  
*Fully scriptable:* partly. velociraptor runs Python scVelo through basilisk.

**Chord diagram** (Immunology (cell-cell communication), migration, gene fusions). Directed flows between groups arranged on a circle  
*SQL mode:* Aggregate edges between groups (GROUP BY source, target).  
*Nature pitfalls:* Use at most 8 sectors with Okabe-Ito, show direction, and give a width key. A heatmap is often clearer. CellChat is GitHub-only.  
*Fully scriptable:* yes

</details>

## Physical and earth sciences

| Figure type | Tier | R packages | Demo dataset |
|---|---|---|---|
| Stacked (offset) spectra / waterfall | core | ggplot2, pls, prospectr, dplyr, tidyr, geomtextpath, viridisLite, scico | pls::gasoline: 60 NIR spectra, 900-1700 nm in 2 nm steps (401 wavelengths), log(1/R), with octane number |
| Powder XRD pattern with reference stick pattern | core | ggplot2, patchwork, ggrepel, aqp, rxylib | none packaged (aqp::rruff.sample was removed in aqp 2.0); use a pattern exported from the RRUFF database or the user's instrument file |
| Linearised kinetics plot (Arrhenius, Clausius-Clapeyron, Tafel) | core | ggplot2, broom, ggpmisc, scales | datasets::pressure (vapour pressure of mercury against temperature; ln p against 1/T is Clausius-Clapeyron linear). No packaged Tafel dataset is known |
| Colour map of a 2D scalar field with contours (including Hovmöller and cross-sections) | core | ggplot2, metR, isoband, scico, viridisLite | datasets::volcano (87 x 61 elevation grid of Maunga Whau) or metR::geopotential (sample geopotential height) |
| Log-log scaling plot with power-law fit | core | ggplot2, scales, broom, ggpmisc | MASS::Animals (brain mass against body mass, 28 species) or NISTnls::DanielWood (radiated energy against temperature) |
| Scatter with error bars on both axes | core | ggplot2, dplyr | datasets::penguins (in base R since 4.5.0; columns bill_len, bill_dep): species-by-sex means ± s.d. Alternatively palmerpenguins::penguins |
| Time series with uncertainty band | core | ggplot2, ggdist, scales, readr | HadCRUT5 global annual summary series CSV (Met Office; anomalies relative to 1961-1990 in °C, with ensemble-based uncertainty). The current version number and exact column names are unverified; 5.1.0.0 is now marked 'previous version'. Crown Copyright. |
| Global or regional anomaly map with a map projection | core | sf, rnaturalearth, rnaturalearthdata, ggplot2, metR, stars, terra, ggspatial, scico | metR::temperature (sample air-temperature data; compute zonal anomalies) plus Natural Earth coastlines from rnaturalearthdata (offline, 1:110m) |
| Data vs model fit with aligned residual panel (including calibration line with LOD) | core | ggplot2, patchwork, broom, minpack.lm, chemCal | NISTnls::Thurber (NIST StRD: semiconductor electron mobility). datasets::pressure. chemCal::massart97ex3 for calibration. |
| Single spectrum with peak assignments (IR, Raman, UV-vis, NMR) | extended | ggplot2, ggrepel, ggpmisc, hyperSpec, ChemoSpec, baseline | hyperSpec::paracetamol (a Raman spectrum; rdrr.io lists it, but whether CRAN hyperSpec 0.100.3 still ships it is unverified), or ChemoSpec::SrE.IR (IR and NMR spectra of saw palmetto oil) |
| Dispersion relation / band structure | extended | ggplot2, dplyr, tidyr | none packaged. Graphene nearest-neighbour tight-binding E(k) = ±t/f(k)/ can be computed in the script, or read a DFT bands output |
| Polar plot (wind rose, angular response, radiation pattern) | extended | ggplot2, openair, dplyr | openair::mydata (hourly Marylebone Road, London, 1998-2005; ws in m/s, wd in degrees) |
| Posterior densities and corner (pair) plot | extended | bayesplot, ggdist, posterior, GGally, ggplot2 | bayesplot::example_mcmc_draws() (simulated draws, 4 chains) |
| Phase portrait, vector field or streamlines | extended | ggplot2, metR, deSolve, ggquiver | None packaged. Compute in the script (e.g. Lotka-Volterra with deSolve). Geophysical demo: metR::geopotential with metR's geostrophic wind and geom_streamline/geom_arrow. |
| Energy-level or reaction-coordinate diagram (free-energy profile, level scheme, Jablonski) | extended | ggplot2, ggrepel, geomtextpath, ggarrow | None known. Energies are typed in from the user's calculations. |
| Electrochemistry set: cyclic voltammograms, charge-discharge curves, capacity retention and Coulombic efficiency, Nyquist (EIS) plot | extended | eChem, ggplot2, dplyr, patchwork | None known as real packaged data. eChem (CRAN, 2018) simulates CVs. Real use needs the user's cycler or potentiostat files. |
| Hertzsprung-Russell or colour-magnitude diagram | extended | ggplot2, dslabs, scales | dslabs::stars (physical properties of selected stars compiled from VizieR) |
| Stratigraphic multi-proxy diagram (depth or age axis) | extended | tidypaleo, rioja, ggplot2, patchwork | tidypaleo::alta_lake_geochem and keji_lakes_plottable (lake-core data). rioja::RLGH (Round Loch of Glenhead diatoms). |
| Phase diagram (T-x binary or P-T) | stretch | ggplot2, geomtextpath, isoband, ggrepel | none known in an R package. Compute a model diagram (e.g. a regular-solution miscibility gap) or use the user's data |
| Ternary composition diagram | stretch | ggtern, Ternary, soiltexture | ggtern::Feldspar (Elkin and Groves feldspar data) and ggtern::USDA (soil texture classes) |
| Light curve, phase-folded curve and periodogram | stretch | ggplot2, lomb, RobPer, FITSio, patchwork | None in a current R package. NASA TESS/Kepler light curves from MAST are NASA data downloaded as FITS. Reuse terms are presumed open but unverified. |
| All-sky map in Mollweide or Aitoff projection | stretch | ggsky, sf, ggplot2, rcosmo | ggsky::artss15 (SRG/ART-XC ARTSS1-5 X-ray source catalogue, VizieR J/A+A/687/A18, with l and b columns) |
| Taylor diagram | stretch | openair, plotrix, ggplot2 | openair::mydata, with simple model predictions computed in the script. No packaged multi-model ensemble is known. |
| Chemical structure drawings and reaction schemes | stretch | rcdk, ChemmineR (Bioc) | PubChem SMILES strings (public domain) |

<details><summary>What each shows, SQL role, Nature pitfalls</summary>

**Stacked (offset) spectra / waterfall** (Chemistry / materials). Many spectra offset vertically to compare a series (temperature, time, composition) without overlap  
*SQL mode:* Strong. UNPIVOT the 401 wavelength columns into long form. Pick a subset of samples, give each an offset with ROW_NUMBER() OVER (ORDER BY octane) * delta, and add it to the intensity  
*Nature pitfalls:* Offsets make absolute y values meaningless: label the axis 'log(1/R) + offset' or draw an intensity scale bar, and say 'offset for clarity' in the legend. Colour an ordered series with a perceptually uniform sequential palette, not a rainbow. Put direct labels in black at the trace ends. Use about 10 traces or fewer at 89 mm.  
*Fully scriptable:* yes: the dataset ships with pls

**Powder XRD pattern with reference stick pattern** (Chemistry / materials). Diffracted intensity against 2θ for samples, with reference peak positions (hkl) as sticks underneath for phase identification  
*SQL mode:* A range join from measured peaks to reference reflections (ON ABS(m.tt - r.tt) < tol) to annotate matched phases, plus normalisation to the maximum and downsampling of dense scans  
*Nature pitfalls:* Label the x axis '2θ (°)' and give the radiation (e.g. Cu Kα) in the legend. Label the y axis 'Intensity (a.u.)'. Put the reference sticks in an aligned panel that shares the x axis, so colour is not the only cue. Write hkl labels upright, e.g. (110), at 5-7 pt. Cite the reference-card source: ICDD PDF cards are proprietary and COD is open.  
*Fully scriptable:* yes for the pattern. Reference sticks need a typed or downloaded card (COD)

**Linearised kinetics plot (Arrhenius, Clausius-Clapeyron, Tafel)** (Chemistry / physical chemistry / electrochemistry). ln(rate) against 1/T, or overpotential against log current density, with a linear fit whose slope gives activation energy or Tafel slope  
*SQL mode:* Moderate. Derived columns (T + 273.15, 1000/T, LN(p)), GROUP BY catalyst or sample, and filtering the linear (Tafel) window  
*Nature pitfalls:* Logs of dimensional quantities need the unit inside the log, e.g. 'ln(k / s^-1)', and the x axis reads '1000/T (K^-1)'. Report slope ± s.e. or CI, the derived Ea, n and the fitting method. Draw the fit only over the fitted range. A secondary top axis showing T is acceptable because it is the same variable transformed (sec_axis). No coloured axis text.  
*Fully scriptable:* yes

**Colour map of a 2D scalar field with contours (including Hovmöller and cross-sections)** (Physics / fluids / earth science). A continuous field z(x, y) such as intensity, potential, elevation or temperature against latitude and pressure, drawn as a raster or filled contours with labelled isolines  
*SQL mode:* Strong. Bin scattered measurements onto a grid (GROUP BY FLOOR(x/dx), FLOOR(y/dy) with AVG(z)), UNPIVOT matrices to (x, y, z), and subtract climatology or group means to get anomalies  
*Nature pitfalls:* No rainbow or jet maps (Crameri et al., Nat. Commun. 2020). Use a uniform sequential map for magnitudes and a diverging map centred on a meaningful zero for signed fields. The colour bar needs a title with units and ticks. Use coord_fixed for physical space. Contour labels in black at 5-7 pt. geom_raster is embedded as an image, so give it enough cells; small grids can be vector geom_tile.  
*Fully scriptable:* yes

**Log-log scaling plot with power-law fit** (Physics / general science). A power-law relation y ∝ x^b on log axes, with the fitted exponent and CI  
*SQL mode:* Moderate. Log-binned averages (GROUP BY FLOOR(LOG10(x) * k)), filtering the fitting range, and per-group counts  
*Nature pitfalls:* Label ticks as powers of ten (scales::label_log()) and add log minor ticks with guide_axis_logticks(), which supersedes annotation_logticks in ggplot2 >= 3.5.0. Report the exponent ± CI, n, the fitting method and the range, and say which points were excluded. Do not extrapolate beyond the data. Units in parentheses, e.g. 'Body mass (kg)'.  
*Fully scriptable:* yes

**Scatter with error bars on both axes** (Physics / general science). Group or measurement means with x and y uncertainties  
*SQL mode:* Strong. GROUP BY group to get AVG, STDDEV_SAMP and COUNT for both variables, which is the whole data-preparation step  
*Nature pitfalls:* The legend must define the bars (s.d., s.e.m. or 95% CI) and give n for each point. ggplot2 4.0.0 deprecated geom_errorbarh(); use geom_errorbar(orientation = 'y'). Keep caps small. Show raw points when n is small.  
*Fully scriptable:* yes

**Time series with uncertainty band** (Earth / climate science). An anomaly or measurement over time, with a shaded confidence or ensemble band and optional smoothed trend  
*SQL mode:* Strong. DuckDB read_csv_auto on the downloaded CSV, rebaselining (subtract the AVG over a reference window in a CTE), and rolling means with AVG() OVER (ORDER BY year ROWS BETWEEN 4 PRECEDING AND 4 FOLLOWING)  
*Nature pitfalls:* State what the band is (e.g. 95% range from the ensemble plus coverage uncertainty) and the baseline in the axis label, e.g. 'Temperature anomaly (°C) relative to 1961-1990'. Use a light band with no outline and a thin zero reference line. If smoothed, state the method and span. Okabe-Ito colours plus legend keys for multiple series.  
*Fully scriptable:* yes once the CSV is downloaded (or read from its URL)

**Global or regional anomaly map with a map projection** (Earth / climate science). A gridded anomaly field (temperature, precipitation) on a projected world or regional map with coastlines  
*SQL mode:* Strong for data preparation. Aggregate station or point data to grid cells, JOIN a monthly climatology ON (cell, month) to compute anomalies, and filter by a lat/lon box. Keep geometry and projection in sf, not SQL.  
*Nature pitfalls:* Use a diverging palette centred at 0 with symmetric limits, and a colour bar with units. Use coord_sf(crs = '+proj=robin') or Equal Earth and state the projection. Graticules are gridlines: keep them minimal or remove them and label edges. Regional maps need a scale bar. Springer Nature stays neutral on jurisdictional claims, so use a neutral basemap and credit it (Natural Earth is public domain). The raster layer needs adequate resolution.  
*Fully scriptable:* yes (sf needs system GDAL, but CRAN macOS binaries bundle it)

**Data vs model fit with aligned residual panel (including calibration line with LOD)** (Physics, physical and analytical chemistry (calibration)). Measured points and model curve, with residuals on a shared x axis below  
*SQL mode:* Join fitted values back to the data. Not much else.  
*Nature pitfalls:* Align the x axes, define the error bars, report χ²/ν or R², draw a zero line in the residual panel, and put units in parentheses.  
*Fully scriptable:* yes

**Single spectrum with peak assignments (IR, Raman, UV-vis, NMR)** (Chemistry / materials). Intensity against wavenumber, wavelength or chemical shift for one or a few samples, with labelled characteristic peaks  
*SQL mode:* UNPIVOT a wide spectra matrix into long form (sample, x, intensity), filter the x window, normalise each sample to its maximum with MAX() OVER (PARTITION BY sample), and join a peak-assignment table to label positions  
*Nature pitfalls:* Units go in parentheses, e.g. 'Wavenumber (cm^-1)' or 'Intensity (a.u.)'. IR axes are usually reversed (scale_x_reverse). Peak labels must be black 5-7 pt text, never coloured. Keep the y axis line and ticks even when units are arbitrary, because the guide requires axis lines and ticks. State baseline correction and smoothing in Methods. No gridlines.  
*Fully scriptable:* yes: one ggplot2 layer stack. Peak picking can use ggpmisc::stat_peaks or a hand-typed table

**Dispersion relation / band structure** (Physics / condensed matter). Energy against wavevector along a high-symmetry path (Γ-K-M-Γ), with the Fermi level, sometimes over an ARPES intensity map  
*SQL mode:* Little. Reshaping band columns to long form and joining k-path segment labels  
*Nature pitfalls:* The y axis reads 'E - E_F (eV)'. Put high-symmetry labels on x ticks and draw thin vertical reference lines only at those points, not a grid. The guide asks for Greek characters in a Symbol font; in R, Unicode Γ in Arial must embed correctly, so check the fonts. Distinguish bands by line type or Okabe-Ito colour with a legend key, never coloured text. An ARPES backdrop needs a perceptually uniform map and a colour bar with units.  
*Fully scriptable:* yes for analytic bands. Experimental bands need user files

**Polar plot (wind rose, angular response, radiation pattern)** (Physics / atmospheric science / engineering). A quantity against direction or angle, such as wind frequency by direction and speed class, or antenna gain  
*SQL mode:* Strong. Bin directions into 16 sectors (FLOOR((wd + 11.25) / 22.5) % 16) and speeds into classes, then take percentages with COUNT(*) / SUM(COUNT(*)) OVER ()  
*Nature pitfalls:* Radial circles act as background gridlines: keep at most a few light ones, or ticks on the r axis only. Use coord_radial() (ggplot2 >= 3.5.0) for control. Label compass points and give r-axis units (%). Speed classes use a sequential palette. openair::windRose is lattice-based, so it needs separate font and size work. Avoid radar charts for method comparisons;  
*Fully scriptable:* yes

**Posterior densities and corner (pair) plot** (Astrophysics and cosmology, Bayesian statistics, ecological and epidemic modelling). Marginal posteriors on the diagonal and joint credible contours off the diagonal  
*SQL mode:* Reshape draws to long format by parameter and compute quantiles. Not much else.  
*Nature pitfalls:* State the credible levels (68% and 95%), HDI vs equal-tailed intervals, and the priors. Put chains, draws and R-hat in Methods. Keep axis ranges consistent between diagonal and off-diagonal panels.  
*Fully scriptable:* yes

**Phase portrait, vector field or streamlines** (Physics, dynamical systems, fluids, theoretical ecology). Direction field or streamlines of a 2D system, with nullclines and trajectories  
*SQL mode:* Not much.  
*Nature pitfalls:* Use equal aspect (coord_fixed) and give an arrow-length key. If magnitude is coloured, include a colour bar. Keep the arrow density readable at 89 mm.  
*Fully scriptable:* yes

**Energy-level or reaction-coordinate diagram (free-energy profile, level scheme, Jablonski)** (Catalysis and computational chemistry (DFT), atomic and quantum physics, photophysics). Horizontal energy levels joined by dashed connectors or arrows, with intermediates and transition states labelled  
*SQL mode:* Not much.  
*Nature pitfalls:* Give energy units (kJ mol−1 or eV) and the reference state, mark transition states with ‡, use real sub- and superscripts, and keep all text at 5-7 pt.  
*Fully scriptable:* yes

**Electrochemistry set: cyclic voltammograms, charge-discharge curves, capacity retention and Coulombic efficiency, Nyquist (EIS) plot** (Electrochemistry, batteries, electrocatalysis). Current against potential, potential against capacity, cycling stability and impedance  
*SQL mode:* Large. Split cycles in raw cycler logs from current sign changes with LAG(), then get per-cycle capacity and Coulombic efficiency with GROUP BY cycle.  
*Nature pitfalls:* Give potential against a named reference (vs Ag/AgCl, Li+/Li or RHE) and state the current sign convention (IUPAC vs US). Give scan rate or current density with units, and mass loading for specific capacity. A Nyquist plot needs equal x and y scaling (coord_fixed) and a −Z″ label.  
*Fully scriptable:* partly. The plot types are fully scriptable, but realistic data must come from the user.

**Hertzsprung-Russell or colour-magnitude diagram** (Astronomy). Luminosity or magnitude against temperature or colour, with spectral classes  
*SQL mode:* Filtering and spectral-class grouping. Not much else.  
*Nature pitfalls:* Reverse the temperature axis (hot on the left), use log scales, avoid rainbow class colours, and give units (K, L☉).  
*Fully scriptable:* yes

**Stratigraphic multi-proxy diagram (depth or age axis)** (Palaeoclimate, palaeoecology, limnology, sedimentology). Several proxies or taxa against a shared depth or age axis, with zone boundaries  
*SQL mode:* Pivot proxies to long format, join the age-depth model, and compute relative abundances.  
*Nature pitfalls:* Depth or age increases downward and all facets share it. Name the zonation method (CONISS) and the age model, and give units (cal yr BP).  
*Fully scriptable:* yes

**Phase diagram (T-x binary or P-T)** (Chemistry / materials). Phase-boundary curves dividing composition/temperature or pressure/temperature space into labelled phase regions, with experimental points  
*SQL mode:* Little. At most filtering or tidying measured transition points by phase  
*Nature pitfalls:* Nature says avoid patterns, so no hatching of two-phase regions: use pale solid fills plus black region labels. Give units, e.g. 'Temperature (K)', 'x (mol fraction)', 'Pressure (GPa)'. Draw computed and measured boundaries differently (line versus points) and explain the difference in the legend. Cite the source of any digitised boundaries.  
*Fully scriptable:* partly: drawing is scriptable, but real boundaries need user or literature data. Label placement inside irregular regions needs hand-tuned coordinates

**Ternary composition diagram** (Earth science / materials (geochemistry, soils, alloys)). Three-component compositions summing to 100% as points or regions in a triangle  
*SQL mode:* Moderate. Normalising three columns to sum 1 (a/(a+b+c)), filtering and grouping samples  
*Nature pitfalls:* Each axis needs a label with units (wt% or mol%) and a reading direction. Triangle guide lines act as gridlines: keep them sparse and light, or use ticks only. Default ggtern and Ternary text is larger than 7 pt and must be set explicitly. Ternary uses base graphics, so fonts are set through cairo_pdf(family = 'Arial').  
*Fully scriptable:* partly: ggtern 4.0.0 (2025-11-26) requires ggplot2 >= 4.0.0 and replaces ggplot internals. Combining it with patchwork in one script is unverified, so assembling a multi-panel figure may be fragile

**Light curve, phase-folded curve and periodogram** (Astronomy (exoplanets, variable stars, transients)). Flux against time, the folded curve with binned means, and Lomb-Scargle power  
*SQL mode:* Large. Phase folding with MOD arithmetic, then phase binning with the median per bin.  
*Nature pitfalls:* State the time system (e.g. BJD_TDB), use normalised flux, add a residual panel, and give the period with uncertainty. astrodatR was archived on 2025-04-08.  
*Fully scriptable:* partly. It needs a download and FITS parsing.

**All-sky map in Mollweide or Aitoff projection** (Astronomy, astroparticle physics). Source positions or binned sky density in Galactic or equatorial coordinates  
*SQL mode:* Filter by flux or type and bin the sky into cells.  
*Nature pitfalls:* Name the coordinate frame and projection. By convention longitude increases to the left. A graticule is a coordinate reference that sits uneasily with the no-gridlines rule, so keep it thin and light.  
*Fully scriptable:* yes

**Taylor diagram** (Climate and hydrological model evaluation, air quality). Model skill against observations as correlation, standard deviation and centred RMS difference in one polar plot  
*SQL mode:* Large. DuckDB corr(), stddev_samp() and centred RMSE per model.  
*Nature pitfalls:* State whether SDs are normalised and mark the reference point. The arcs are data-reference contours, not decorative gridlines. Tell models apart by shape as well as colour.  
*Fully scriptable:* yes

**Chemical structure drawings and reaction schemes** (Chemistry, chemical biology). 2D skeletal formulae  
*SQL mode:* Not much.  
*Nature pitfalls:* Follow the Nature Research Chemical Structures style guide. ChemDraw files are not accepted as figure files and must be converted to EPS or PDF.  
*Fully scriptable:* no. rcdk (needs Java) depictions do not meet the style guide. RDKit (Python) or ChemDraw is the norm.

</details>

## Social sciences

| Figure type | Tier | R packages | Demo dataset |
|---|---|---|---|
| Coefficient (dot-and-whisker) plot | core | ggplot2, broom, modelsummary, dotwhisker, fixest, marginaleffects | wooldridge::wage1 (526 workers, 1976 CPS: wage, educ, exper, tenure, female) |
| Event-study plot (dynamic difference-in-differences) | core | did, fixest, ggfixest, ggplot2, broom | did::mpdta (2,500 rows: 500 US counties, 2003-2007, log teen employment, first.treat). Also fixest::base_stagg |
| Choropleth map | extended | sf, ggplot2, tigris, giscoR, rnaturalearth, ggspatial, viridisLite, scico, cartogram | North Carolina SIDS shapefile shipped with sf: system.file('shape/nc.shp', package = 'sf') (100 counties; BIR74, SID74, ...) |
| Funnel plot (contour-enhanced) | extended | metafor, metadat, meta, ggplot2 | metadat::dat.bcg |
| Covariate balance (Love) plot | extended | cobalt, MatchIt, WeightIt, ggplot2 | cobalt::lalonde (NSW job-training evaluation, real) |
| Regression-discontinuity plot | extended | rdrobust, rddensity, ggplot2 | rdrobust::rdrobust_RDsenate (US Senate elections 1914-2010) |
| Synthetic-control plot (treated vs synthetic, plus placebo gaps) | extended | tidysynth, Synth, ggplot2 | tidysynth::smoking (California Proposition 99 cigarette-sales panel) |
| Diverging stacked Likert bar chart | extended | ggstats, likert, ggplot2 | likert::pisaitems (PISA 2009 questionnaire items, real) |
| Model-predicted values and interaction (marginal-effects) plot | extended | marginaleffects, emmeans, fixest, ggplot2 | wooldridge::wage1 (log wage by education × female) |

<details><summary>What each shows, SQL role, Nature pitfalls</summary>

**Coefficient (dot-and-whisker) plot** (Social science / economics). Regression estimates with confidence intervals for several covariates or models side by side  
*SQL mode:* Moderate. Build derived variables (log wage, dummies, interactions), apply sample restrictions and join covariates. Model fitting stays in R.  
*Nature pitfalls:* State the CI level and the standard-error type (robust or clustered by what) in the legend. Draw a vertical zero line. Use readable variable names, not R column names. Standardise or facet coefficients on different scales. Give exact P values in Source Data rather than only stars.  
*Fully scriptable:* yes

**Event-study plot (dynamic difference-in-differences)** (Social science / economics). Treatment-effect estimates by period relative to treatment, with CIs, pre-trends and the reference period  
*SQL mode:* Strong. Compute event time (year - first_treat), define cohorts, balance the panel (GROUP BY unit HAVING COUNT(*) = T) and join treatment dates to panel rows  
*Nature pitfalls:* Mark the omitted reference period (usually -1, fixed at 0) and the treatment onset with a dashed vertical line. Label the x axis 'Years relative to treatment'. State whether bands are pointwise or simultaneous, and give the estimator (Callaway-Sant'Anna, Sun-Abraham) and clustering. Pre/post colouring needs a legend key, not coloured text.  
*Fully scriptable:* yes (did::att_gt + aggte(type = 'dynamic'), then a hand-built ggplot; or fixest::sunab + ggfixest::ggiplot, which requires ggplot2 >= 4.0.0)

**Choropleth map** (Social science / public health / geography). A rate or proportion by administrative area, shaded on a map  
*SQL mode:* Strong. Join the attribute table to the geometry key (FIPS), compute rates (cases / births * 1000) and class them with NTILE(5) OVER (ORDER BY rate)  
*Nature pitfalls:* Map rates, not raw counts. Say whether the scale is classed or continuous and give the breaks. Use a sequential palette, and put units in the legend title, e.g. 'SIDS per 1,000 births'. Transform to a suitable CRS, keep jurisdictional neutrality, and add a scale bar. Small polygons are unreadable at 89 mm, so add an inset. Thin borders.  
*Fully scriptable:* yes

**Funnel plot (contour-enhanced)** (Meta-analysis (clinical, ecology, psychology)). Study effect sizes against standard error, to show small-study effects or publication bias  
*SQL mode:* Compute log risk ratios and SEs from 2×2 counts per study. Not much else.  
*Nature pitfalls:* Invert the SE axis, state the contour levels, report an Egger-type test and k, and put ratio measures on a log scale.  
*Fully scriptable:* yes

**Covariate balance (Love) plot** (Observational epidemiology, economics, causal inference). Absolute standardised mean differences per covariate before and after matching or weighting  
*SQL mode:* Large. Compute group means and SDs per covariate and the pre-adjustment SMDs with GROUP BY and pivot.  
*Nature pitfalls:* Draw the 0.1 threshold line, use absolute SMDs, order the covariates, and give n before and after adjustment.  
*Fully scriptable:* yes

**Regression-discontinuity plot** (Economics, political science, education policy). Binned outcome means against the running variable, with separate local fits on each side of the cutoff  
*SQL mode:* Large. Bin the running variable on each side of the cutoff (FLOOR or width_bucket) and return bin means and counts.  
*Nature pitfalls:* State the bin-selection method, polynomial order and bandwidth. Show CIs and the cutoff line. Avoid global high-order polynomials.  
*Fully scriptable:* yes

**Synthetic-control plot (treated vs synthetic, plus placebo gaps)** (Economics, public-health policy). Outcome path of the treated unit against its synthetic counterfactual, and the gap compared with placebo units  
*SQL mode:* Reshape the panel, aggregate placebo gaps, and compute pre- and post-period RMSPE ratios.  
*Nature pitfalls:* Mark the treatment date, show pre-treatment fit, draw placebos in grey, and report donor weights.  
*Fully scriptable:* yes

**Diverging stacked Likert bar chart** (Social science, psychology, medical education, surveys). Distribution of ordinal responses per item, centred on the neutral category  
*SQL mode:* Large. Count responses per item and level, convert to percentages with a window SUM, and pivot.  
*Nature pitfalls:* Okabe-Ito is not ordinal, so use a colour-blind-safe diverging palette such as PuOr or BrBG. Give n per item and sort the items.  
*Fully scriptable:* yes

**Model-predicted values and interaction (marginal-effects) plot** (Social science, ecology, epidemiology). Predicted outcome across a moderator, by group, with CI bands  
*SQL mode:* Data preparation only.  
*Nature pitfalls:* State how the other covariates are held, give the CI type, add a raw-data rug, and do not extrapolate.  
*Fully scriptable:* yes

</details>

## Computer science and machine learning (data)

| Figure type | Tier | R packages | Demo dataset |
|---|---|---|---|
| Learning curves (metric against epochs, steps or training-set size) | core | ggplot2, dplyr, scales, glmnet | none packaged. Real use reads the user's training-log CSV. A demo can be computed in the script: fit lm or glmnet on increasing subsets of modeldata::ames with repeated resampling |
| Benchmark comparison (dot or bar chart across methods and datasets) | core | ggplot2, dplyr, forcats, ggbeeswarm, ggdist, ggh4x | yardstick::hpc_cv (4-class predictions over 10 resampling folds; per-fold metrics act as replicate runs) |
| Confusion matrix heatmap | core | yardstick, ggplot2, dplyr | yardstick::hpc_cv (classes VF/F/M/L) or yardstick::two_class_example |
| Ablation table as heatmap | extended | ggplot2, dplyr, forcats, scico, viridisLite | none known. A demo can be computed in the script: drop each predictor of a model on datasets::penguins and record the cross-validated RMSE |
| Scaling-law plot | extended | ggplot2, scales, broom, ggrepel | Epoch AI 'Notable AI Models' CSV (Creative Commons Attribution; the exact version is unverified, a mirror says CC BY 4.0). It has training compute with confidence labels. |
| SHAP summary beeswarm and dependence plot | extended | shapviz, kernelshap, treeshap, xgboost, ggplot2 | shapviz::miami (13,932 Miami-Dade house sales) |
| Empirical cumulative distribution (ECDF) plot | extended | ggplot2, ggdist | nycflights13::flights (departure delay by origin airport, CC0) |
| Pareto-front trade-off plot | extended | ggplot2, ggrepel, dplyr, glmnet | Epoch AI models CSV (Creative Commons Attribution per epoch.ai/data/ai-models). Alternatively a glmnet path on modeldata::ames. |
| Attention or weight matrix map | stretch | ggplot2, ggh4x, scico, viridisLite, patchwork | none known (needs model internals). Only a synthetic toy can be computed in the script |

<details><summary>What each shows, SQL role, Nature pitfalls</summary>

**Learning curves (metric against epochs, steps or training-set size)** (Computer science / machine learning). Training and validation loss or accuracy over training, with variability across seeds  
*SQL mode:* Strong. Aggregate logs across seeds (GROUP BY step, split for AVG and STDDEV), downsample (WHERE step % 100 = 0) and smooth with window averages  
*Nature pitfalls:* The band must be defined (s.d. or 95% CI over n seeds), with n stated. Use a log x axis for steps or data size, and name the metric with units, e.g. 'Validation loss (nats per token)'. Distinguish train and validation by line type plus colour with keys, never coloured text. Say if curves are smoothed. Mark early stopping if it was used.  
*Fully scriptable:* yes (demo computed in the script); a real figure needs the user's logs

**Benchmark comparison (dot or bar chart across methods and datasets)** (Computer science / machine learning). Scores of several methods on several benchmarks, with per-run variability and the proposed method highlighted  
*SQL mode:* Strong. Pivot a results table (method x dataset x seed), compute mean and CI, RANK() OVER (PARTITION BY dataset ORDER BY score DESC), and join method metadata  
*Nature pitfalls:* Bars must start at zero; when the axis cannot start at zero, use dots ± CI. Show the individual runs and state n runs. Highlight the proposed method by marker fill, not coloured text. Sort methods meaningfully, and use no 3D or shadows.  
*Fully scriptable:* yes

**Confusion matrix heatmap** (Computer science / machine learning). Counts or row-normalised rates of true against predicted classes  
*SQL mode:* Strong. COUNT(*) GROUP BY obs, pred, row-normalise with SUM() OVER (PARTITION BY obs), and CROSS JOIN the class lists so empty cells appear as 0  
*Nature pitfalls:* State the normalisation (row-normalised values equal recall). Use a single-hue sequential palette light enough that black cell text stays readable; switching text to white is borderline under 'avoid coloured text'. Use coord_fixed for square cells, label the axes 'True class' and 'Predicted class', and give the colour-bar title.  
*Fully scriptable:* yes

**Ablation table as heatmap** (Computer science / machine learning). How the metric changes when components are removed, across datasets or settings, as an annotated tile grid  
*SQL mode:* Strong. JOIN each ablation row to the full-model row per dataset to compute deltas, then pivot to long form  
*Nature pitfalls:* For deltas, use a diverging palette centred on 0 (the full model). Avoid red/green. Print numbers in black with consistent decimals, ± s.d. where available. Order rows and columns logically and state n seeds. a heatmap or dots is clearer.  
*Fully scriptable:* yes (demo); a real figure needs the user's table

**Scaling-law plot** (Computer science / machine learning). Loss or capability against compute, parameters or data (log-log), or training compute against date, with a fitted power law or frontier  
*SQL mode:* Strong. Filter by domain and date, drop missing compute, take yearly medians, and build a running frontier with MAX() OVER (ORDER BY date ROWS UNBOUNDED PRECEDING)  
*Nature pitfalls:* Use log axes with power-of-ten labels and units (FLOP, parameters). Mark estimated values differently (marker shape by confidence label). State the fitted functional form (e.g. L = aC^-b + c via nls), the range and the CI. Label projections beyond the data clearly. Label only a few models.  
*Fully scriptable:* partly: needs the downloaded CSV or network access at run time

**SHAP summary beeswarm and dependence plot** (Medical ML, ML interpretability, environmental modelling). Per-feature distribution of SHAP values coloured by feature value, plus the dependence of SHAP on a single feature  
*SQL mode:* Aggregate mean |SHAP| per feature for ordering.  
*Nature pitfalls:* Use a colour-blind-safe colour bar with a label. Say that these explain the model, not causal effects. State how many rows were explained. Rasterise dense points.  
*Fully scriptable:* yes

**Empirical cumulative distribution (ECDF) plot** (Computer systems (latency), neuroscience (event amplitudes), ecology). Full cumulative distribution per group, suited to skewed data with many observations  
*SQL mode:* Large. cume_dist() or percent_rank() window per group, and quantile_cont for percentiles.  
*Nature pitfalls:* Name the test (e.g. Kolmogorov-Smirnov), use a log x axis for heavy tails, and give n per group.  
*Fully scriptable:* yes

**Pareto-front trade-off plot** (ML, computer systems, engineering and materials design). Performance against cost (compute, latency, parameters), with non-dominated points highlighted  
*SQL mode:* Large. A non-dominated filter with a NOT EXISTS self-join.  
*Nature pitfalls:* Use log axes for compute, indicate the 'better' direction, direct-label points, and define cost precisely.  
*Fully scriptable:* yes

**Attention or weight matrix map** (Computer science / machine learning). Token-by-token attention weights (or other learned matrices) for chosen layers and heads  
*SQL mode:* Little. Filter by layer and head and unnest the matrix  
*Nature pitfalls:* Token labels at 5-7 pt limit you to about 40 tokens per axis at 89 mm. Use a sequential palette from 0 with a colour bar titled 'Attention weight'; no jet. State how heads and examples were chosen, to avoid cherry-picking. Large matrices drawn with geom_raster are embedded as images.  
*Fully scriptable:* partly: drawing yes, real data no

</details>

## What all these figures share

COMMON (one code generator can serve all 36 types)
1. Every script has the same 7 steps: (0) bootstrap packages: CRAN via install.packages, Bioconductor via BiocManager. Avoid GitHub-only packages such as SeuratData (pbmc3k) or ggsankey in self-contained scripts; use TENxPBMCData or SeuratObject::pbmc_small instead. (1) Load the user file or a demo dataset. (2) Optional DuckDB SQL prep. (3) Statistics. (4) ggplot layer with one shared theme_nature(): Arial 5-7 pt, axis lines and ticks, no grid, units in parentheses. (5) Assemble with patchwork, 8 pt bold lowercase tags. (6) Export cairo_pdf plus svglite at 89 or 183 mm width, at most 170 mm tall, editable text. (7) A legend stub that fills the Reporting Summary statistics items: exact n with its unit, distinct or repeated samples, test and sidedness, multiple-comparison correction, centre plus spread, exact P, effect size with CI, and the level of analysis for nested designs.
2. About 6 data contracts cover the catalogue. Name the contract and validate its columns before plotting:
   - (a) tidy observations: unit_id, biological_replicate, group, x, value. Bar, box, SuperPlot, time course, dose-response, scatter, estimation.
   - (b) per-feature results: feature, effect (log2FC, beta or HR), se or CI, p, padj, plus chr and pos for genomics. Volcano, MA, Manhattan, QQ, forest, enrichment.
   - (c) matrix plus row and column annotations. Heatmap, oncoprint, dot plot, composition, ordination, UpSet.
   - (d) coordinates plus metadata. PCA, UMAP, spatial, maps.
   - (e) time/status/group, or score/outcome. KM, CIF, ROC, calibration, DCA, swimmer.
   - (f) special objects: phylo tree (Newick/Nexus), sequences (DNAStringSet), GRanges/BED/BigWig, FCS flowSet, images (TIFF plus µm per pixel plus a channel map).
3. Statistics fall into 3 families:
   - group comparisons: t, Wilcoxon, ANOVA with post hoc tests, or mixed models when nested;
   - fitted models: 4PL, regression, KM/Cox, AUC with CI;
   - high-dimensional: DE with FDR, enrichment, clustering. These are computed by Bioc packages, so the script must record their parameters for the legend.
4. Colour logic is shared: Okabe-Ito for up to 8 categories (grDevices::palette.colors('Okabe-Ito')); perceptually uniform sequential maps (viridis/cividis) and centred diverging maps for continuous data. Never red/green or rainbow (the Nature figure guide says to avoid both). Types that routinely exceed 8 categories need direct labels, an 'Other' bin or shapes: UMAP clusters, oncoprint variant classes, taxa, cell types.

WHAT GENUINELY DIFFERS
1. Graphics system:
   - ggplot-native: most types.
   - grid: ComplexHeatmap, Gviz, plotgardener, forestploter (gtable).
   - base graphics: qqman, maftools oncoplot/lollipop, circlize, metafor::forest, DESeq2::plotMA.
   Fonts must be set separately for each: theme(); gpar(fontfamily, fontsize) or ht_opt; par(family, ps). Assembly needs patchwork::wrap_elements(grid::grid.grabExpr(...)) or ggplotify. It is often simpler to redraw in ggplot2 from the package's result table (Manhattan, MA, forest).
2. Data volume: scRNA-seq (10^4-10^6 cells), GWAS (10^6-10^7 SNPs) and flow cytometry (10^5 events per sample) bloat vector PDFs. Rasterise only the point or heatmap-body layer (ggrastr::rasterise, scattermore, ComplexHeatmap use_raster) at 300 dpi or more, keep text vector, and thin with SQL.
3. Images (microscopy, gels, H&E underlays) follow the image integrity rules: same adjustment everywhere, disclosed gamma and LUT, unprocessed blots in the SI, scale bars drawn as vectors from a user-supplied µm per pixel. They cannot be generated without the user's files.
4. Genomic figures need the genome build plus annotation packages (TxDb, org.*, EnsDb). These are large downloads, and ExperimentHub/AnnotationHub data (TENxPBMCData, STexampleData), KEGG and Gviz ideograms need internet on first run.
5. Each domain has mandatory furniture:
   - KM: risk table and censor marks.
   - Forest: log axis with a null line at 1.
   - ROC: diagonal and coord_equal.
   - Manhattan: 5e-8 line.
   - Flow: marker-fluorochrome axis labels, axis numbers only on the bottom-left plot, a gating figure.
   - Maps: scale bar, CRS, neutral borders.
   - Trees: branch-length scale.
   - Logos: bits axis.
   - CONSORT: counts that reconcile.
6. Typography: italic gene and species names via ggtext or plotmath, and Courier for amino-acid sequences (Nature guide).

SQL MODE VALUE
High where the figure is an aggregation of a long table: dot-plot % expressing, composition, replicate means for SuperPlot or pseudobulk, epi curves, CONSORT counts, Manhattan cumulative positions and thinning, QQ ranks, ROC cumulative sums, calibration deciles, oncoprint matrices from MAF, logo PFMs, Sankey flows, UpSet intersections, PSTH binning, KM risk-set cross-checks. Low for images, trees, model fitting, ordination and clustering. Tested on the local duckdb R package 1.5.6 (CRAN now has duckdb 2.0.0): GROUP BY ALL, quantile_cont, median, stddev_samp, corr, regr_slope, asinh, log10, PIVOT, FILTER, string_agg, generate_series, row_number/sum/ntile windows, USING SAMPLE, date_trunc, date_diff.

ENVIRONMENT FACTS (verified 2026-11-07)
- Bioconductor release is 3.23, which needs R 4.6; the current R is 4.6.2. The user's R 4.5.2 gets Bioc 3.22 (2025-10-30) from BiocManager. All Bioc packages listed here exist in 3.23, and spot checks (scDotPlot, ggmanh, speckle) also exist in 3.22. Upgrading to R 4.6 is advisable.
- R 4.5+ ships datasets::penguins, with column names bill_len, bill_dep, flipper_len, body_mass, which differ from palmerpenguins.
- Locally installed: only ggplot2, patchwork, svglite, ragg, survival, duckdb, DBI, MASS, scales, viridisLite and RColorBrewer, so the scripts must bootstrap everything else.

NOTE ON OTHER LANGUAGES (for the user's decision)
For life sciences, R plus Bioconductor already covers essentially all of these types. Python would add value mainly for very large single-cell data (scanpy/anndata) and image processing (scikit-image, tifffile); Fiji/ImageJ macros are the norm for microscopy. But .h5ad files can be read into R with zellkonverter (Bioc), and a second plotting language roughly doubles the template and test burden. If a second language is added, Python/matplotlib is the natural one: it is already installed, and the Nature figure guide gives a matplotlib setting (pdf.fonttype = 42).

WHAT IS SHARED (one code generator, one skeleton). Every figure type above reduces to: (1) a data contract, (2) an optional statistics layer, (3) a geometry mapping, (4) one Nature theme and export block. Only step 3 really changes from type to type.

(1) DATA CONTRACT. Use tidy long tables with a small set of column roles: x, y, group, panel, label, plus ymin/ymax, xmin/xmax for uncertainty and n for sample size.
- Spectra and XRD: (sample, x, intensity, offset).
- Fields and maps: (x or lon, y or lat, z) plus an sf geometry.
- Graphs and trees: a nodes table and an edges table (from, to, label).
- Grids and matrices: (row, col, value, label).
- Model outputs: broom-style (term, estimate, conf.low, conf.high).

(2) SQL MODE. DuckDB covers everything before ggplot:
- reading CSV or Parquet (read_csv_auto)
- filters and joins (attributes to geometry keys, reference peaks, treatment dates)
- UNPIVOT/PIVOT (wide spectra or matrices to long)
- window functions: normalisation, offsets, rolling means, cumulative sums for ROC curves and compute frontiers, ranks, NTILE classes
- binning: histograms, wind-rose sectors, gridding
- aggregation: AVG, STDDEV_SAMP, COUNT, CORR
- WITH RECURSIVE for recursion trees and small DP tables

Model fitting stays in R (lm/nls, fixest, did, yardstick/pROC, uwot), and so do projections and geometry (sf).

(3) STATISTICS LAYER. The script must declare what each mark is (mean ± s.d., s.e.m. or 95% CI; median and IQR), what n counts (independent units), the test or model, whether data are paired, the multiple-comparison correction, and exact P values. The script should print a legend stub with these placeholders, matching nature-statistics/figure-statistics.md and the Nature reporting summary ('exact values whenever suitable').

(4) THEME AND EXPORT. Use one theme_nature():
- Arial/Helvetica at 5-7 pt; panel tags 8 pt bold lowercase upright (patchwork plot_annotation(tag_levels = 'a')).
- No gridlines; axis lines and ticks on; units in parentheses; no coloured text (legend keys or keylines instead); no patterns or shadows.
- Okabe-Ito for discrete colours; scico or viridisLite for continuous, diverging maps centred on a meaningful zero, never rainbow.
- In ggplot2 >= 4.0.0, theme(geom = element_geom(...)) passes the font family to geom_text. geom_text(size.unit = 'pt') exists since 3.5.0.
- Export with ggsave(width = 89/120/136/183, height <= 170, units = 'mm', device = cairo_pdf). cairo_pdf embeds TrueType subsets; base pdf() leaves base-14 Helvetica unembedded and fails 'embed TrueType 2/42'. Also write svglite SVG, where text stays <text>.
- QA in the same script: pdftools::pdf_fonts() confirms embedded fonts and no Type 3, and check the page size in mm.

WHAT GENUINELY DIFFERS.
- (a) Coordinate systems: Cartesian, log (guide_axis_logticks), radial (coord_radial, ggplot2 >= 3.5.0), projected (coord_sf with Robinson or Equal Earth CRS), fixed aspect (heatmaps, ROC), and ternary. ggtern 4.0.0 needs ggplot2 >= 4.0.0 and replaces ggplot internals, so composing it with patchwork is a risk.
- (b) Engines outside ggplot need their own font, size and export code: base graphics (metafor::forest, Ternary, corrplot, openair windRose via lattice) and Graphviz (DiagrammeR grViz → DiagrammeRsvg/V8 → rsvg). Set fontname and fontsize = 7 explicitly; Graphviz defaults to Times-Roman 14. ggraph::theme_graph defaults to Arial Narrow 11 and must be overridden.
- (c) Mixed raster and vector output: geom_raster and rasterised dense point layers (ggrastr) are embedded images, so they need enough resolution; text must stay vector.
- (d) Graph layouts are stochastic, so fix and report the seed.
- (e) Each discipline has its own modelling package (fixest/did, yardstick/pROC, uwot/Rtsne, metafor).
- (f) Data access: packaged data runs fully offline. HadCRUT5 and Epoch AI need a download. Attention maps and phase diagrams need user or model data.

VERSIONS (CRAN query on 2026-11-07). ggplot2 4.0.3 on CRAN (local 4.0.1); duckdb 2.0.0 on CRAN (local 1.5.6); Bioconductor 3.22 serves R 4.5 (ggtree 4.0.5, ComplexHeatmap 2.26.1). Not on CRAN: ggsankey, powdR, ggmagnify, ggbump, ggalt, waffle.
