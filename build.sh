#!/bin/sh
# Builds each self-contained example script (header + shared kit + figure body)
# into examples/. Each built script is what a user pastes into RStudio.
set -e
cd "$(dirname "$0")"
cat src/kit.R src/recursion_tree_body.R                              > examples/logic_recursion_tree.R
cat src/kit.R src/state_machine_body.R                              > examples/logic_state_machine.R
cat src/kit.R src/dp_table_body.R                                   > examples/logic_dp_table.R
for f in graph_algorithms topological_order graph_colouring timeline binary_search_tree hasse_diagram logic_circuit sorting_network max_flow stars_and_bars set_partitions slot_counting; do
  cat src/kit.R src/${f}_body.R > examples/logic_${f}.R
done
for f in scatter_regression time_course field_map loglog_powerlaw coefficient_plot box_points histogram_density forest_plot ml_evaluation pca_scores dose_response_4pl paired_slopes grouped_bars timeseries_band clustered_heatmap benchmark_dots binned_scatter clausius_clapeyron fit_residuals learning_curves michaelis_menten stacked_spectra xy_errorbars superplot volcano phylo_tree tsne_embedding marker_dotplot qpcr_ddct event_study anomaly_map manhattan_qq exclusion_flowchart band_overlay tda_persistence network mapper spatial pk calibration mcmc spectrum bland_altman waterfall_swimmer upset raincloud corr_matrix; do
  cat src/${f}_header.R src/kit.R src/${f}_body.R > examples/data_${f}_r_or_sql.R
done
cat src/dose_response_header.R src/kit.R src/dose_response_body.R   > examples/data_dose_response_r_or_sql.R
cat src/survival_header.R src/kit.R src/survival_body.R             > examples/bio_survival_r_or_sql.R
cat src/kit.R src/showcase_demo_body.R > examples/showcase_demo.R
# maths diagram with settings at the top (two equations, no data file, so no SQL mode)
cat src/phase_portrait_header.R src/kit.R src/phase_portrait_body.R > examples/math_phase_portrait.R
cat src/slope_field_header.R src/kit.R src/slope_field_body.R > examples/math_slope_field.R
cat src/graph_properties_header.R src/kit.R src/graph_properties_body.R > examples/math_graph_properties.R
cat src/bifurcation_header.R src/kit.R src/bifurcation_body.R > examples/math_bifurcation.R
cat src/epidemic_header.R src/kit.R src/epidemic_body.R > examples/math_epidemic.R
cat src/isomorphism_header.R src/kit.R src/isomorphism_body.R > examples/math_isomorphism.R
cat src/simplicial_header.R src/kit.R src/simplicial_body.R > examples/math_simplicial.R
cat src/hopf_header.R src/kit.R src/hopf_body.R > examples/math_hopf.R
cat src/power_header.R src/kit.R src/power_body.R > examples/math_power.R
cat src/gillespie_header.R src/kit.R src/gillespie_body.R > examples/math_gillespie.R
# bring-your-own-data templates: no demo data, they stop and list the files they need
for f in gel_blot microscopy_plate enrichment xrd; do
  cat src/byod_${f}_header.R src/kit.R src/byod_${f}_body.R > examples/byod_${f}_r_or_sql.R
done
# "Edit here" note at the top of every example: what to change and where the figure starts
for f in examples/*.R; do
  b=$(basename "$f" .R)
  [ "$b" = "showcase_demo" ] && continue
  win=""; opt=""; nb=4
  case "$b" in
    byod_*) n=$(echo "$b" | sed 's/_r_or_sql$//'); hdr=$(wc -l < "src/${n}_header.R" | tr -d ' ')
       what="This template has no demo data: set your own files and MODE in the settings just below."
       win=yes; opt=yes; nb=7;;
    *_r_or_sql) n=$(echo "$b" | sed 's/_r_or_sql$//; s/^data_//; s/^bio_//'); hdr=$(wc -l < "src/${n}_header.R" | tr -d ' ')
       what="To use your own data, change only MODE and DATA_FILE (CSV or Excel) and the column and label settings just below."
       win=yes; opt=yes; nb=7;;
    math_*) n=$(echo "$b" | sed 's/^math_//'); hdr=$(wc -l < "src/${n}_header.R" | tr -d ' ')
       what="To draw your own equation(s), change only the equations, the ranges and the label settings just below."; nb=5;;
    *) n=$(echo "$b" | sed 's/^logic_//'); hdr=0
       what="To draw your own structure, edit the input at the start of the figure section."; nb=5;;
  esac
  kit_len=$(wc -l < src/kit.R | tr -d ' ')
  first=$(grep -n -m1 '[^[:space:]]' "src/${n}_body.R" | cut -d: -f1)
  fig=$((nb + hdr + kit_len + first))
  { echo "## data2fig: paste this whole file into RStudio and press Source."
    echo "## $what"
    [ -n "$win" ] && printf '%s\n' '## Windows paths: forward slashes, "C:/data/my_file.csv", or paste the path inside r"( )": r"(C:\data\my_file.csv)".'
    [ -n "$opt" ] && printf '%s\n' '## Optional lines under DATA_FILE: SHEET <- "Sheet1" and SKIP <- 1 (Excel); WIDE_COLS <- c("A", "B") (one column per group, stacked into group/value).'
    printf '%s\n' '## Your own colours: add COLOURS <- c("#1B9E77", "#D95F02"), or GROUP_COLOURS <- c(Control = "grey50") for one group (the checks still apply).'
    echo "## The kit (Nature rules and checks) follows the settings: leave it as it is."
    echo "## The figure itself (data step, drawing, legend) starts at line $fig."
    cat "$f"; } > "$f.tmp" && mv "$f.tmp" "$f"
done
echo "built: $(ls examples)"
# a broken case that needs its environment set up before the kit (e.g. Arial simulated
# missing, issue #17) has tests/broken/src/<name>_prekit.R, which goes first
for b in tests/broken/src/*_body.R; do
  n=$(basename "$b" _body.R)
  pre=""; [ -f "tests/broken/src/${n}_prekit.R" ] && pre="tests/broken/src/${n}_prekit.R"
  cat $pre src/kit.R "$b" > "tests/broken/$n.R"
done
echo "built broken-figure suite: $(ls tests/broken/*.R | wc -l | tr -d ' ') scripts"
for e in tests/edge/src/*_body.R; do
  n=$(basename "$e" _body.R)
  pre=""; [ -f "tests/edge/src/${n}_prekit.R" ] && pre="tests/edge/src/${n}_prekit.R"
  cat $pre src/kit.R "$e" > "tests/edge/$n.R"
done
echo "built edge-case suite (must pass): $(ls tests/edge/*.R | wc -l | tr -d ' ') scripts"
# templates run on their synthetic test inputs (tests/byod/<name>/, labelled "not data")
for f in gel_blot microscopy_plate enrichment xrd; do
  cat src/byod_${f}_header.R tests/byod/src/${f}_settings.R src/kit.R src/byod_${f}_body.R > tests/byod/${f}.R
done
# microscopy template variants on the same fixture: BIN 3 (partial edge blocks) in Nature and document mode, and an invalid BIN
for f in microscopy_plate_bin3 microscopy_plate_bin3_doc microscopy_plate_bin_frac; do
  cat src/byod_microscopy_plate_header.R tests/byod/src/${f}_settings.R src/kit.R src/byod_microscopy_plate_body.R > tests/byod/${f}.R
done
# overlaid-bands data template on its synthetic fixture (tests/byod/band_overlay/, "not data"):
# Nature and document mode, and five curves or a shaded range outside the data (must stop)
for f in band_overlay_force band_overlay_force_doc band_overlay_five band_overlay_shade_outside; do
  cat src/band_overlay_header.R tests/byod/src/${f}_settings.R src/kit.R src/band_overlay_body.R > tests/byod/${f}.R
done
# phase-portrait template on other systems (models, not data): a damped pendulum, the Van der
# Pol oscillator in document mode, and a reversed range or equations with no finite value (must stop)
for f in phase_portrait_pendulum phase_portrait_vdp_doc phase_portrait_bad_range phase_portrait_nonfinite \
         phase_portrait_lyapunov phase_portrait_options phase_portrait_linear_centre phase_portrait_bad_highlight \
         phase_portrait_bad_start phase_portrait_not_vectorised phase_portrait_saddle_node \
         phase_portrait_line_eq phase_portrait_pole; do
  cat src/phase_portrait_header.R tests/byod/src/${f}_settings.R src/kit.R src/phase_portrait_body.R > tests/byod/${f}.R
done
# slope-field template on other equations (models, not data): dy/dt = t - y, a semi-stable equilibrium
# in document mode, and an initial value outside the region or dy/dt = 0 everywhere (must stop)
for f in slope_field_linear slope_field_semistable_doc slope_field_bad_start slope_field_zero \
         slope_field_gompertz slope_field_pole slope_field_constant; do
  cat src/slope_field_header.R tests/byod/src/${f}_settings.R src/kit.R src/slope_field_body.R > tests/byod/${f}.R
done
# graph-properties template on other graphs: Konigsberg, the house with a cross (document mode), the
# Petersen and cube graphs, an odd cycle, cut vertices; a loop or an unknown TASK must stop
for f in graph_properties_konigsberg graph_properties_euler_doc graph_properties_petersen_hamilton \
         graph_properties_cube_hamilton graph_properties_cube_bipartite graph_properties_odd_cycle \
         graph_properties_cut graph_properties_petersen_matching graph_properties_loop graph_properties_bad_task \
         graph_properties_dodecahedron graph_properties_blossom graph_properties_components; do
  cat src/graph_properties_header.R tests/byod/src/${f}_settings.R src/kit.R src/graph_properties_body.R > tests/byod/${f}.R
done
# persistent-homology data template on synthetic point clouds (tests/byod/tda/, "not data"): two loops,
# a sphere with a void in document mode, and a single feature (must stop)
for f in tda_two_loops tda_sphere_doc tda_one_feature tda_demo_doc; do
  cat src/tda_persistence_header.R tests/byod/src/${f}_settings.R src/kit.R src/tda_persistence_body.R > tests/byod/${f}.R
done
# bifurcation template on the normal forms (models, not data): pitchfork, transcritical, a subcritical
# pitchfork with folds in document mode; a reversed range or no equilibrium must stop
for f in bifurcation_pitchfork bifurcation_transcritical bifurcation_subcritical_doc bifurcation_bad_range bifurcation_none \
         bifurcation_none_mu_x3; do
  cat src/bifurcation_header.R tests/byod/src/${f}_settings.R src/kit.R src/bifurcation_body.R > tests/byod/${f}.R
done
# network data template on a synthetic edge list (tests/byod/network/, "not data"): Nature and document
# mode; wrong column names must stop
for f in network_two_groups network_doc network_bad_cols network_cycle network_decimal_names; do
  cat src/network_header.R tests/byod/src/${f}_settings.R src/kit.R src/network_body.R > tests/byod/${f}.R
done
# Mapper data template on a synthetic circle (tests/byod/mapper/, "not data"): one loop; document mode;
# a lens column that does not exist must stop
for f in mapper_circle mapper_doc mapper_bad_lens mapper_two_clouds; do
  cat src/mapper_header.R tests/byod/src/${f}_settings.R src/kit.R src/mapper_body.R > tests/byod/${f}.R
done
# spatial data template: a synthetic clustered pattern (tests/byod/spatial/, "not data"); the demo with the
# random-labelling null in document mode; a point outside WINDOW must stop
for f in spatial_clustered spatial_labels_doc spatial_outside spatial_precise spatial_line; do
  cat src/spatial_header.R tests/byod/src/${f}_settings.R src/kit.R src/spatial_body.R > tests/byod/${f}.R
done
# epidemic compartment template (models, not data): SIR in document mode, a vaccinated population; an unknown
# model must stop
for f in epidemic_sir_doc epidemic_immune epidemic_bad_model; do
  cat src/epidemic_header.R tests/byod/src/${f}_settings.R src/kit.R src/epidemic_body.R > tests/byod/${f}.R
done
# pharmacokinetics data template: a synthetic oral-dose fixture (tests/byod/pk/, "not data"); the demo in
# document mode; a wrong column must stop
for f in pk_oral pk_doc pk_bad_cols; do
  cat src/pk_header.R tests/byod/src/${f}_settings.R src/kit.R src/pk_body.R > tests/byod/${f}.R
done
# graph-isomorphism template: Petersen against the prism and a 6-cycle against two triangles (not isomorphic);
# a repeated edge must stop
for f in isomorphism_prism isomorphism_cycles isomorphism_bad; do
  cat src/isomorphism_header.R tests/byod/src/${f}_settings.R src/kit.R src/isomorphism_body.R > tests/byod/${f}.R
done
# simplicial-complex template: a hollow tetrahedron (b2 = 1), three pieces with a hole; a 3-simplex must stop
for f in simplicial_sphere simplicial_mixed simplicial_bad; do
  cat src/simplicial_header.R tests/byod/src/${f}_settings.R src/kit.R src/simplicial_body.R > tests/byod/${f}.R
done
# Hopf template: the subcritical and supercritical normal forms (document mode); MU_SHOW outside MU_RANGE must stop
for f in hopf_subcritical hopf_supercritical_doc hopf_bad_show; do
  cat src/hopf_header.R tests/byod/src/${f}_settings.R src/kit.R src/hopf_body.R > tests/byod/${f}.R
done
# power curve: two proportions one-sided (document mode), a paired t-test at 90%; a negative d must stop
for f in power_prop_doc power_paired power_bad; do
  cat src/power_header.R tests/byod/src/${f}_settings.R src/kit.R src/power_body.R > tests/byod/${f}.R
done
# calibration: synthetic overfitted score (tests/byod/calibration), the demo in document mode; percentages must stop
for f in calibration_overfit calibration_doc calibration_percent; do
  cat src/calibration_header.R tests/byod/src/${f}_settings.R src/kit.R src/calibration_body.R > tests/byod/${f}.R
done
# Gillespie: birth-death (Poisson) in document mode, one cell too short to settle; an unknown model must stop
for f in gillespie_poisson_doc gillespie_short gillespie_bad; do
  cat src/gillespie_header.R tests/byod/src/${f}_settings.R src/kit.R src/gillespie_body.R > tests/byod/${f}.R
done
# MCMC: linear regression, three predictors in document mode; four predictors must stop
for f in mcmc_linear mcmc_doc mcmc_bad; do
  cat src/mcmc_header.R tests/byod/src/${f}_settings.R src/kit.R src/mcmc_body.R > tests/byod/${f}.R
done
# Excel: a workbook read directly (tests/byod/excel), a sheet under a title row with SKIP; no SKIP and a missing sheet must stop
for f in excel_box excel_title excel_noskip excel_bad_sheet; do
  cat src/box_points_header.R tests/byod/src/${f}_settings.R src/kit.R src/box_points_body.R > tests/byod/${f}.R
done
# CSV dialects and wide tables (tests/byod/dialects): European CSV, Excel CSV UTF-8 with a BOM, a wide table; an unknown wide column must stop
for f in dialect_euro dialect_bom wide_box wide_bad; do
  cat src/box_points_header.R tests/byod/src/${f}_settings.R src/kit.R src/box_points_body.R > tests/byod/${f}.R
done
# experimental unit (tests/byod/units): 6 mice x 20 cells; without UNIT_COL it must stop, with it n = mice; mice in both groups must stop
for f in units_stop units_means units_paired; do
  cat src/box_points_header.R tests/byod/src/${f}_settings.R src/kit.R src/box_points_body.R > tests/byod/${f}.R
done
# the same guard in the other templates that test groups of rows
for t in "units_scatter scatter_regression" "units_xy xy_errorbars" "units_bars grouped_bars" "units_mm michaelis_menten" "units_mm_stop michaelis_menten"; do
  set -- $t
  cat src/$2_header.R tests/byod/src/$1_settings.R src/kit.R src/$2_body.R > tests/byod/$1.R
done
# own colours: three colours in series order; a red-green pair must be refused by the colour checks
for f in colours_own colours_redgreen; do
  cat src/scatter_regression_header.R tests/byod/src/${f}_settings.R src/kit.R src/scatter_regression_body.R > tests/byod/${f}.R
done
# adapting an existing ggplot: the demo, the translated matplotlib example, facets; a rainbow scale and a base-R plot must stop
cat src/adapt_existing_ggplot_header.R src/kit.R src/adapt_existing_ggplot_body.R > tools/adapt_existing_ggplot.R
cat src/combine_panels_header.R src/kit.R src/combine_panels_body.R > tools/combine_panels.R
for f in adapt_matplotlib adapt_facets adapt_patchwork adapt_rainbow adapt_base; do
  cat src/adapt_existing_ggplot_header.R tests/byod/src/${f}_settings.R src/kit.R src/adapt_existing_ggplot_body.R > tests/byod/${f}.R
done
# combining figures: two demos side by side, a lettered figure (a-c) above a box plot; a missing saved figure must stop
cat examples/data_box_points_r_or_sql.R examples/data_histogram_density_r_or_sql.R src/combine_panels_header.R tests/byod/src/combine_two_settings.R src/kit.R src/combine_panels_body.R > tests/byod/combine_two.R
cat examples/data_pk_r_or_sql.R examples/data_box_points_r_or_sql.R src/combine_panels_header.R tests/byod/src/combine_lettered_settings.R src/kit.R src/combine_panels_body.R > tests/byod/combine_lettered.R
cat src/combine_panels_header.R tests/byod/src/combine_missing_settings.R src/kit.R src/combine_panels_body.R > tests/byod/combine_missing.R
# colours per group: a species, a compartment (also its diagram box); a misspelt group and a figure with no groups must stop
for f in group_colours_scatter group_colours_typo; do
  cat src/scatter_regression_header.R tests/byod/src/${f}_settings.R src/kit.R src/scatter_regression_body.R > tests/byod/${f}.R
done
cat src/epidemic_header.R tests/byod/src/group_colours_epidemic_settings.R src/kit.R src/epidemic_body.R > tests/byod/group_colours_epidemic.R
cat src/box_points_header.R tests/byod/src/group_colours_none_settings.R src/kit.R src/box_points_body.R > tests/byod/group_colours_none.R
# clinical and distribution templates: Bland-Altman, waterfall/swimmer, UpSet, raincloud, correlation matrix
for f in bland_altman_percent bland_altman_doc bland_altman_bad; do
  cat src/bland_altman_header.R tests/byod/src/${f}_settings.R src/kit.R src/bland_altman_body.R > tests/byod/${f}.R
done
for f in waterfall_given waterfall_dup; do
  cat src/waterfall_swimmer_header.R tests/byod/src/${f}_settings.R src/kit.R src/waterfall_swimmer_body.R > tests/byod/${f}.R
done
for f in upset_empty upset_bad; do
  cat src/upset_header.R tests/byod/src/${f}_settings.R src/kit.R src/upset_body.R > tests/byod/${f}.R
done
for f in raincloud_violin raincloud_doc raincloud_small; do
  cat src/raincloud_header.R tests/byod/src/${f}_settings.R src/kit.R src/raincloud_body.R > tests/byod/${f}.R
done
for f in corr_pearson corr_doc corr_bad; do
  cat src/corr_matrix_header.R tests/byod/src/${f}_settings.R src/kit.R src/corr_matrix_body.R > tests/byod/${f}.R
done
# spectrum: synthetic tremor signal (tests/byod/spectrum), the demo in document mode; a gap in time must stop
for f in spectrum_tremor spectrum_doc spectrum_gap; do
  cat src/spectrum_header.R tests/byod/src/${f}_settings.R src/kit.R src/spectrum_body.R > tests/byod/${f}.R
done
echo "built template tests: $(ls tests/byod/*.R | wc -l | tr -d ' ') scripts"
# keep the skill's reference copies in sync with the sources
cp src/kit.R skill/data2fig/references/kit.R
cp tools/excel_to_csv.R skill/data2fig/references/excel_to_csv.R
cat src/adapt_existing_ggplot_header.R src/adapt_existing_ggplot_body.R > skill/data2fig/references/templates/adapt_existing_ggplot.R
cat src/combine_panels_header.R src/combine_panels_body.R > skill/data2fig/references/templates/combine_panels.R
# in the skill, the menu's links and pictures point at the repository on GitHub
sed -e 's#](\.\./examples/#](https://github.com/suyuhan070406-ops/data2fig/blob/main/examples/#g' \
    -e 's#src="\.\./gallery/#src="https://raw.githubusercontent.com/suyuhan070406-ops/data2fig/main/gallery/#g' \
    -e 's#](figure-catalogue\.md)#](https://github.com/suyuhan070406-ops/data2fig/blob/main/docs/figure-catalogue.md)#g' \
    docs/figure-menu.md > skill/data2fig/references/figure-menu.md
cp src/recursion_tree_body.R skill/data2fig/references/templates/logic_recursion_tree_body.R
cp src/state_machine_body.R skill/data2fig/references/templates/logic_state_machine_body.R
cat src/dose_response_header.R src/dose_response_body.R > skill/data2fig/references/templates/data_dose_response_r_or_sql.R
cat src/survival_header.R src/survival_body.R > skill/data2fig/references/templates/bio_survival_r_or_sql.R
for f in scatter_regression time_course field_map loglog_powerlaw coefficient_plot box_points histogram_density forest_plot ml_evaluation pca_scores dose_response_4pl paired_slopes grouped_bars timeseries_band clustered_heatmap benchmark_dots binned_scatter clausius_clapeyron fit_residuals learning_curves michaelis_menten stacked_spectra xy_errorbars superplot volcano phylo_tree tsne_embedding marker_dotplot qpcr_ddct event_study anomaly_map manhattan_qq exclusion_flowchart band_overlay tda_persistence network mapper spatial pk calibration mcmc spectrum bland_altman waterfall_swimmer upset raincloud corr_matrix; do
  cat src/${f}_header.R src/${f}_body.R > skill/data2fig/references/templates/data_${f}_r_or_sql.R
done
cat src/phase_portrait_header.R src/phase_portrait_body.R > skill/data2fig/references/templates/math_phase_portrait.R
cat src/slope_field_header.R src/slope_field_body.R > skill/data2fig/references/templates/math_slope_field.R
cat src/graph_properties_header.R src/graph_properties_body.R > skill/data2fig/references/templates/math_graph_properties.R
cat src/bifurcation_header.R src/bifurcation_body.R > skill/data2fig/references/templates/math_bifurcation.R
cat src/epidemic_header.R src/epidemic_body.R > skill/data2fig/references/templates/math_epidemic.R
cat src/isomorphism_header.R src/isomorphism_body.R > skill/data2fig/references/templates/math_isomorphism.R
cat src/simplicial_header.R src/simplicial_body.R > skill/data2fig/references/templates/math_simplicial.R
cat src/hopf_header.R src/hopf_body.R > skill/data2fig/references/templates/math_hopf.R
cat src/power_header.R src/power_body.R > skill/data2fig/references/templates/math_power.R
cat src/gillespie_header.R src/gillespie_body.R > skill/data2fig/references/templates/math_gillespie.R
cp src/dp_table_body.R skill/data2fig/references/templates/logic_dp_table_body.R
for f in graph_algorithms topological_order graph_colouring stars_and_bars set_partitions slot_counting binary_search_tree hasse_diagram logic_circuit sorting_network max_flow timeline; do cp src/${f}_body.R skill/data2fig/references/templates/logic_${f}_body.R; done
for f in gel_blot microscopy_plate enrichment xrd; do
  cat src/byod_${f}_header.R src/byod_${f}_body.R > skill/data2fig/references/templates/byod_${f}_r_or_sql.R
done
echo "synced skill references"
# the READMEs' count of example scripts must match examples/ (bring-your-own-data templates and the showcase not counted)
n=$(ls examples/*.R | grep -v -e '/byod_' -e '/showcase_demo' | wc -l | tr -d ' ')
for f in README*.md; do grep -q "$n" "$f" || echo "WARNING: $f does not mention $n (the number of example scripts): update its counts"; done
# every built script must hold the kit unchanged and must not redefine a kit function or rule
Rscript skill/data2fig/scripts/data2fig.R verify $(grep -l '^##  Nature figure kit for R' examples/*.R tools/*.R) > /dev/null ||
  { echo "KIT CHECK FAIL (run: Rscript skill/data2fig/scripts/data2fig.R verify <script>)"; exit 1; }
echo "kit check: every built script holds the kit unchanged"
