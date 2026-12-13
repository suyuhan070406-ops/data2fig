# Test results (2026-12-13 09:21, R 4.6.2)

Solution commit: `bded93d`. Cases file: `tests/cases.csv`. R 4.6.2. Run started 2026-12-13 08:50 UTC.

464 of 464 checks pass.

| id | mode | expect | verdict | exit | seconds | non_ascii | width_mm | height_mm | sizes_pt | S2_size | S3_family | S4_embedded_truetype | S5_text_5_7pt | S6_no_overlap |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| logic_recursion_tree | - | pass | PASS |  0 |  6.3 |  0 |  89.0 |  50.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response | sql | pass | PASS |  0 |  6.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response | r | pass | PASS |  0 |  5.1 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| bio_survival | sql | pass | PASS |  0 |  7.9 |  0 |  89.0 |  69.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| bio_survival | r | pass | PASS |  0 |  5.7 |  0 |  89.0 |  69.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| bio_survival | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| broken_tiny_text | - | blocked | PASS (blocked) |  1 |  2.7 |  0 |  |  |  |  |  |  |  |  |
| broken_wrong_width | - | blocked | PASS (blocked) |  1 |  2.8 |  0 |  |  |  |  |  |  |  |  |
| broken_overlap | - | blocked | PASS (blocked) |  1 |  3.5 |  0 |  |  |  |  |  |  |  |  |
| broken_cut_off_title | - | blocked | PASS (blocked) |  1 |  3.5 |  0 |  |  |  |  |  |  |  |  |
| broken_off_page | - | blocked | PASS (blocked) |  1 |  2.6 |  0 |  |  |  |  |  |  |  |  |
| broken_superscript | - | blocked | PASS (blocked) |  1 |  2.7 |  0 |  |  |  |  |  |  |  |  |
| broken_symbol_font | - | blocked | PASS (blocked) |  1 |  3.9 |  0 |  |  |  |  |  |  |  |  |
| broken_big_title | - | blocked | PASS (blocked) |  1 |  3.0 |  0 |  |  |  |  |  |  |  |  |
| broken_richtext_tiny | - | blocked | PASS (blocked) |  1 |  3.5 |  0 |  |  |  |  |  |  |  |  |
| broken_clipped_label | - | blocked | PASS (blocked) |  1 |  3.0 |  0 |  |  |  |  |  |  |  |  |
| broken_dropped_data | - | blocked | PASS (blocked) |  1 |  2.4 |  0 |  |  |  |  |  |  |  |  |
| logic_state_machine | - | pass | PASS |  0 |  4.2 |  0 |  89.0 |  24.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_dp_table | - | pass | PASS |  0 |  5.1 |  0 |  89.0 |  73.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_scatter_regression | sql | pass | PASS |  0 |  4.9 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_scatter_regression | r | pass | PASS |  0 |  4.8 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_scatter_regression | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_time_course | sql | pass | PASS |  0 |  5.7 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_time_course | r | pass | PASS |  0 |  6.0 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_time_course | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_field_map | sql | pass | PASS |  0 |  8.5 |  0 |  89.0 | 101.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_field_map | r | pass | PASS |  0 |  7.2 |  0 |  89.0 | 101.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_field_map | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_loglog_powerlaw | sql | pass | PASS |  0 |  7.6 |  0 |  89.0 |  70.0 | 5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_loglog_powerlaw | r | pass | PASS |  0 |  7.0 |  0 |  89.0 |  70.0 | 5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_loglog_powerlaw | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_coefficient_plot | sql | pass | PASS |  0 |  5.5 |  0 |  89.0 |  50.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_coefficient_plot | r | pass | PASS |  0 |  5.1 |  0 |  89.0 |  50.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_coefficient_plot | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| logic_graph_algorithms | - | pass | PASS |  0 |  8.5 |  0 | 183.0 |  50.0 | 5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_topological_order | - | pass | PASS |  0 |  6.1 |  0 |  89.0 |  26.0 | 5.5/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_graph_colouring | - | pass | PASS |  0 |  5.8 |  0 |  89.0 |  60.0 | 7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_box_points | sql | pass | PASS |  0 |  7.3 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_box_points | r | pass | PASS |  0 |  7.0 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_box_points | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_histogram_density | sql | pass | PASS |  0 |  5.3 |  0 |  89.0 |  55.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_histogram_density | r | pass | PASS |  0 |  5.3 |  0 |  89.0 |  55.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_histogram_density | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_forest_plot | sql | pass | PASS |  0 |  8.7 |  0 |  89.0 |  63.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_forest_plot | r | pass | PASS |  0 |  8.2 |  0 |  89.0 |  63.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_forest_plot | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_ml_evaluation | sql | pass | PASS |  0 | 10.0 |  0 | 183.0 |  62.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_ml_evaluation | r | pass | PASS |  0 |  9.1 |  0 | 183.0 |  62.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_ml_evaluation | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_pca_scores | sql | pass | PASS |  0 |  5.6 |  0 |  89.0 |  73.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_pca_scores | r | pass | PASS |  0 |  4.4 |  0 |  89.0 |  73.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_pca_scores | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_dose_response_4pl | sql | pass | PASS |  0 |  4.6 |  0 |  89.0 |  65.0 | 5/5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response_4pl | r | pass | PASS |  0 |  4.2 |  0 |  89.0 |  65.0 | 5/5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response_4pl | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_paired_slopes | sql | pass | PASS |  0 |  4.0 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_paired_slopes | r | pass | PASS |  0 |  4.4 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_paired_slopes | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_grouped_bars | sql | pass | PASS |  0 |  4.8 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_grouped_bars | r | pass | PASS |  0 |  4.7 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_grouped_bars | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_timeseries_band | sql | pass | PASS |  0 |  5.8 |  0 |  89.0 |  55.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_timeseries_band | r | pass | PASS |  0 |  4.8 |  0 |  89.0 |  55.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_timeseries_band | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_band_overlay | sql | pass | PASS |  0 |  4.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_band_overlay | r | pass | PASS |  0 |  4.7 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_band_overlay | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_clustered_heatmap | sql | pass | PASS |  0 |  7.0 |  0 |  89.0 | 142.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_clustered_heatmap | r | pass | PASS |  0 |  7.9 |  0 |  89.0 | 142.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_clustered_heatmap | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_benchmark_dots | sql | pass | PASS |  0 |  5.0 |  0 |  89.0 |  65.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_benchmark_dots | r | pass | PASS |  0 |  5.1 |  0 |  89.0 |  65.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_benchmark_dots | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| broken_panel_letter_6pt | - | blocked | PASS (blocked) |  1 |  2.5 |  0 |  |  |  |  |  |  |  |  |
| broken_gridlines | - | blocked | PASS (blocked) |  1 |  2.8 |  0 |  |  |  |  |  |  |  |  |
| broken_no_axis_line | - | blocked | PASS (blocked) |  1 |  3.4 |  0 |  |  |  |  |  |  |  |  |
| broken_rainbow | - | blocked | PASS (blocked) |  1 |  3.7 |  0 |  |  |  |  |  |  |  |  |
| broken_red_green | - | blocked | PASS (blocked) |  1 |  2.9 |  0 |  |  |  |  |  |  |  |  |
| broken_coloured_text | - | blocked | PASS (blocked) |  1 |  2.6 |  0 |  |  |  |  |  |  |  |  |
| broken_redgreen_gradient | - | blocked | PASS (blocked) |  1 |  2.9 |  0 |  |  |  |  |  |  |  |  |
| broken_rich_text_colour | - | blocked | PASS (blocked) |  1 |  2.9 |  0 |  |  |  |  |  |  |  |  |
| broken_zero_ticks | - | blocked | PASS (blocked) |  1 |  2.6 |  0 |  |  |  |  |  |  |  |  |
| broken_flip_no_value_axis | - | blocked | PASS (blocked) |  1 |  2.7 |  0 |  |  |  |  |  |  |  |  |
| edge_tricky_layouts | - | pass | PASS |  0 |  6.2 |  0 | 183.0 |  55.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| broken_orange_green | - | blocked | PASS (blocked) |  1 |  3.2 |  0 |  |  |  |  |  |  |  |  |
| broken_title_letters | - | blocked | PASS (blocked) |  1 |  3.1 |  0 |  |  |  |  |  |  |  |  |
| edge_tricky_real | - | pass | PASS |  0 |  5.4 |  0 | 183.0 |  55.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| broken_text_on_line | - | blocked | PASS (blocked) |  1 |  3.5 |  0 |  |  |  |  |  |  |  |  |
| edge_text_masks | - | pass | PASS |  0 |  6.3 |  0 | 183.0 |  55.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| broken_errorbar_through_text | - | blocked | PASS (blocked) |  1 |  3.2 |  0 |  |  |  |  |  |  |  |  |
| broken_hyphen_minus | - | blocked | PASS (blocked) |  1 |  3.1 |  0 |  |  |  |  |  |  |  |  |
| edge_marks_pass | - | pass | PASS |  0 |  7.0 |  0 | 183.0 |  55.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_timeline | - | pass | PASS |  0 |  4.1 |  0 |  89.0 |  39.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_binned_scatter | sql | pass | PASS |  0 |  6.2 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_binned_scatter | r | pass | PASS |  0 |  4.8 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_binned_scatter | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_clausius_clapeyron | sql | pass | PASS |  0 |  5.8 |  0 |  89.0 | 100.0 | 5/5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_clausius_clapeyron | r | pass | PASS |  0 |  5.5 |  0 |  89.0 | 100.0 | 5/5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_clausius_clapeyron | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_fit_residuals | sql | pass | PASS |  0 |  5.8 |  0 |  89.0 |  90.0 | 5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_fit_residuals | r | pass | PASS |  0 |  4.4 |  0 |  89.0 |  90.0 | 5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_fit_residuals | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_learning_curves | sql | pass | PASS |  0 |  7.7 |  0 |  89.0 |  62.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_learning_curves | r | pass | PASS |  0 |  6.6 |  0 |  89.0 |  62.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_learning_curves | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_michaelis_menten | sql | pass | PASS |  0 | 10.3 |  0 |  89.0 | 100.0 | 5/5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_michaelis_menten | r | pass | PASS |  0 |  9.1 |  0 |  89.0 | 100.0 | 5/5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_michaelis_menten | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_stacked_spectra | sql | pass | PASS |  0 |  3.9 |  0 |  89.0 |  90.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_stacked_spectra | r | pass | PASS |  0 |  4.6 |  0 |  89.0 |  90.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_stacked_spectra | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_xy_errorbars | sql | pass | PASS |  0 |  4.7 |  0 |  89.0 |  72.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_xy_errorbars | r | pass | PASS |  0 |  4.9 |  0 |  89.0 |  72.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_xy_errorbars | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_superplot | sql | pass | PASS |  0 |  4.7 |  0 |  89.0 |  72.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_superplot | r | pass | PASS |  0 |  4.2 |  0 |  89.0 |  72.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_superplot | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_volcano | sql | pass | PASS |  0 |  5.9 |  0 |  89.0 |  72.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_volcano | r | pass | PASS |  0 |  7.8 |  0 |  89.0 |  72.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_volcano | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_phylo_tree | sql | pass | PASS |  0 |  5.0 |  0 |  89.0 |  79.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_phylo_tree | r | pass | PASS |  0 |  4.7 |  0 |  89.0 |  79.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_phylo_tree | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_tsne_embedding | sql | pass | PASS |  0 |  7.8 |  0 | 183.0 |  55.3 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_tsne_embedding | r | pass | PASS |  0 |  5.6 |  0 | 183.0 |  55.3 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_tsne_embedding | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_marker_dotplot | sql | pass | PASS |  0 |  5.7 |  0 |  89.0 |  50.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_marker_dotplot | r | pass | PASS |  0 |  6.2 |  0 |  89.0 |  50.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_marker_dotplot | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_qpcr_ddct | sql | pass | PASS |  0 |  8.0 |  0 |  89.0 |  75.0 | 5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_qpcr_ddct | r | pass | PASS |  0 |  7.5 |  0 |  89.0 |  75.0 | 5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_qpcr_ddct | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_event_study | sql | pass | PASS |  0 |  7.1 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_event_study | r | pass | PASS |  0 |  5.6 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_event_study | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_anomaly_map | sql | pass | PASS |  0 |  6.7 |  0 | 183.0 |  77.0 | 6 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_anomaly_map | r | pass | PASS |  0 |  4.9 |  0 | 183.0 |  77.0 | 6 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_anomaly_map | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_manhattan_qq | sql | pass | PASS |  0 |  9.6 |  0 | 183.0 |  70.0 | 5/5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_manhattan_qq | r | pass | PASS |  0 |  9.6 |  0 | 183.0 |  70.0 | 5/5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_manhattan_qq | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| logic_binary_search_tree | - | pass | PASS |  0 |  4.3 |  0 |  89.0 |  56.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_hasse_diagram | - | pass | PASS |  0 |  3.2 |  0 |  89.0 |  58.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_logic_circuit | - | pass | PASS |  0 |  3.5 |  0 | 183.0 |  44.0 | 5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_sorting_network | - | pass | PASS |  0 |  3.3 |  0 | 183.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_max_flow | - | pass | PASS |  0 |  5.4 |  0 |  89.0 |  40.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_exclusion_flowchart | sql | pass | PASS |  0 |  4.0 |  0 |  89.0 |  52.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_exclusion_flowchart | r | pass | PASS |  0 |  4.0 |  0 |  89.0 |  52.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_exclusion_flowchart | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| showcase_demo | - | pass | PASS |  0 |  4.3 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_gel_blot_noinput | - | needs_input | PASS (stops, asks for files) |  1 |  1.5 |  0 |  |  |  |  |  |  |  |  |
| byod_gel_blot | sql | pass | PASS |  0 |  6.0 |  0 |  89.0 |  64.9 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_gel_blot | r | pass | PASS |  0 |  5.8 |  0 |  89.0 |  64.9 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_gel_blot | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_microscopy_plate_noinput | - | needs_input | PASS (stops, asks for files) |  1 |  1.8 |  0 |  |  |  |  |  |  |  |  |
| byod_microscopy_plate | sql | pass | PASS |  0 |  7.6 |  0 |  89.0 |  77.6 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_microscopy_plate | r | pass | PASS |  0 |  7.3 |  0 |  89.0 |  77.6 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_microscopy_plate | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_enrichment_noinput | - | needs_input | PASS (stops, asks for files) |  1 |  1.8 |  0 |  |  |  |  |  |  |  |  |
| byod_enrichment | sql | pass | PASS |  0 |  4.9 |  0 |  89.0 | 115.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_enrichment | r | pass | PASS |  0 |  5.0 |  0 |  89.0 | 115.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_enrichment | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_xrd_noinput | - | needs_input | PASS (stops, asks for files) |  1 |  2.0 |  0 |  |  |  |  |  |  |  |  |
| byod_xrd | sql | pass | PASS |  0 |  5.4 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_xrd | r | pass | PASS |  0 |  5.2 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_xrd | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_diagram | - | pass | PASS |  0 |  4.3 |  0 | 156.0 |  63.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_plot | sql | pass | PASS |  0 |  5.1 |  0 | 165.0 |  78.0 | 8/9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_plot | r | pass | PASS |  0 |  4.7 |  0 | 165.0 |  78.0 | 8/9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_plot | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_tiny_text | - | blocked | PASS (blocked) |  1 |  2.6 |  0 |  |  |  |  |  |  |  |  |
| doc_too_wide | - | blocked | PASS (blocked) |  1 |  2.6 |  0 |  |  |  |  |  |  |  |  |
| logic_stars_and_bars | - | pass | PASS |  0 |  3.4 |  0 |  89.0 |  29.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_set_partitions | - | pass | PASS |  0 |  3.2 |  0 |  89.0 |  36.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| logic_slot_counting | - | pass | PASS |  0 |  3.1 |  0 |  89.0 |  43.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_microscopy_plate_bin3 | sql | pass | PASS |  0 |  3.9 |  0 |  89.0 |  77.6 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_microscopy_plate_bin3 | r | pass | PASS |  0 |  3.9 |  0 |  89.0 |  77.6 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_microscopy_plate_bin3 | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_microscopy_plate_bin3 | sql | pass | PASS |  0 |  4.4 |  0 | 133.5 | 116.4 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_microscopy_plate_bin3 | r | pass | PASS |  0 |  4.2 |  0 | 133.5 | 116.4 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_microscopy_plate_bin3 | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_microscopy_plate_bin_frac | - | blocked | PASS (blocked) |  1 |  1.5 |  0 |  |  |  |  |  |  |  |  |
| byod_band_overlay_force | sql | pass | PASS |  0 |  4.2 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_band_overlay_force | r | pass | PASS |  0 |  3.7 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_band_overlay_force | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_band_overlay_force | sql | pass | PASS |  0 |  4.7 |  0 | 133.5 |  90.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_band_overlay_force | r | pass | PASS |  0 |  5.5 |  0 | 133.5 |  90.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_band_overlay_force | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_band_overlay_five | - | blocked | PASS (blocked) |  1 |  2.1 |  0 |  |  |  |  |  |  |  |  |
| byod_band_overlay_shade_outside | - | blocked | PASS (blocked) |  1 |  1.9 |  0 |  |  |  |  |  |  |  |  |
| broken_no_arial | - | blocked | PASS (blocked) |  1 |  1.5 |  0 |  |  |  |  |  |  |  |  |
| broken_no_arial_check_only | - | blocked | PASS (blocked) |  1 |  3.3 |  0 |  |  |  |  |  |  |  |  |
| math_phase_portrait | - | pass | PASS |  0 |  6.7 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_phase_portrait_pendulum | - | pass | PASS |  0 |  6.4 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_phase_portrait_vdp | - | pass | PASS |  0 | 14.3 |  0 | 133.5 | 120.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_phase_portrait_bad_range | - | blocked | PASS (blocked) |  1 |  1.9 |  0 |  |  |  |  |  |  |  |  |
| byod_phase_portrait_nonfinite | - | blocked | PASS (blocked) |  1 |  1.9 |  0 |  |  |  |  |  |  |  |  |
| byod_phase_portrait_lyapunov | - | pass | PASS |  0 |  6.4 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_phase_portrait_options | - | pass | PASS |  0 |  6.2 |  0 | 133.5 | 120.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_phase_portrait_linear_centre | - | pass | PASS |  0 |  5.4 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_phase_portrait_bad_highlight | - | blocked | PASS (blocked) |  1 |  2.5 |  0 |  |  |  |  |  |  |  |  |
| byod_phase_portrait_bad_start | - | blocked | PASS (blocked) |  1 |  2.1 |  0 |  |  |  |  |  |  |  |  |
| math_slope_field | - | pass | PASS |  0 |  5.1 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_slope_field_linear | - | pass | PASS |  0 |  4.4 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_slope_field_semistable | - | pass | PASS |  0 |  5.1 |  0 | 133.5 | 112.5 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_slope_field_bad_start | - | blocked | PASS (blocked) |  1 |  1.7 |  0 |  |  |  |  |  |  |  |  |
| byod_slope_field_zero | - | blocked | PASS (blocked) |  1 |  1.9 |  0 |  |  |  |  |  |  |  |  |
| byod_phase_portrait_not_vectorised | - | pass | PASS |  0 |  7.0 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_phase_portrait_saddle_node | - | pass | PASS |  0 |  5.6 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_phase_portrait_line_eq | - | blocked | PASS (blocked) |  1 |  1.8 |  0 |  |  |  |  |  |  |  |  |
| byod_phase_portrait_pole | - | pass | PASS |  0 |  6.2 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_slope_field_gompertz | - | pass | PASS |  0 |  4.5 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_slope_field_pole | - | pass | PASS |  0 |  4.2 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_slope_field_constant | - | pass | PASS |  0 |  3.9 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| math_graph_properties | - | pass | PASS |  0 |  4.0 |  0 |  89.0 |  53.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_konigsberg | - | pass | PASS |  0 |  3.8 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_petersen_hamilton | - | pass | PASS |  0 |  4.3 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_cube_hamilton | - | pass | PASS |  0 |  4.0 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_cube_bipartite | - | pass | PASS |  0 |  3.6 |  0 |  89.0 |  43.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_odd_cycle | - | pass | PASS |  0 |  5.5 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_cut | - | pass | PASS |  0 |  5.8 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_petersen_matching | - | pass | PASS |  0 |  5.5 |  0 |  89.0 |  75.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_loop | - | blocked | PASS (blocked) |  1 |  2.0 |  0 |  |  |  |  |  |  |  |  |
| byod_graph_properties_bad_task | - | blocked | PASS (blocked) |  1 |  2.1 |  0 |  |  |  |  |  |  |  |  |
| doc_byod_graph_properties_euler | - | pass | PASS |  0 |  5.3 |  0 | 133.5 | 112.5 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_tda_persistence | sql | pass | PASS |  0 | 10.2 |  0 | 183.0 |  64.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_tda_persistence | r | pass | PASS |  0 |  9.2 |  0 | 183.0 |  64.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_tda_persistence | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_tda_two_loops | sql | pass | PASS |  0 |  9.3 |  0 | 183.0 |  64.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_tda_two_loops | r | pass | PASS |  0 |  9.8 |  0 | 183.0 |  64.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_tda_two_loops | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_tda_sphere | sql | pass | PASS |  0 | 11.1 |  0 | 165.0 | 168.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_sphere | r | pass | PASS |  0 | 12.4 |  0 | 165.0 | 168.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_sphere | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_tda_one_feature | - | blocked | PASS (blocked) |  1 |  2.0 |  0 |  |  |  |  |  |  |  |  |
| byod_graph_properties_dodecahedron | - | pass | PASS |  0 |  7.7 |  0 | 183.0 |  95.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_blossom | - | pass | PASS |  0 |  9.4 |  0 | 183.0 |  95.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_graph_properties_components | - | pass | PASS |  0 |  5.1 |  0 |  89.0 |  61.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_demo | sql | pass | PASS |  0 | 11.4 |  0 | 165.0 | 168.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_demo | r | pass | PASS |  0 | 10.0 |  0 | 165.0 | 168.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_demo | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| math_bifurcation | - | pass | PASS |  0 |  5.8 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_bifurcation_pitchfork | - | pass | PASS |  0 |  5.8 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_bifurcation_transcritical | - | pass | PASS |  0 |  6.5 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_bifurcation_subcritical | - | pass | PASS |  0 |  6.1 |  0 | 133.5 | 105.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_bifurcation_bad_range | - | blocked | PASS (blocked) |  1 |  2.6 |  0 |  |  |  |  |  |  |  |  |
| byod_bifurcation_none | - | blocked | PASS (blocked) |  1 |  2.3 |  0 |  |  |  |  |  |  |  |  |
| data_network | sql | pass | PASS |  0 |  7.5 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_network | r | pass | PASS |  0 |  6.6 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_network | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_network_two_groups | sql | pass | PASS |  0 |  6.8 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_network_two_groups | r | pass | PASS |  0 |  5.9 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_network_two_groups | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_network | sql | pass | PASS |  0 |  8.2 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_network | r | pass | PASS |  0 |  6.9 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_network | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_network_bad_cols | - | blocked | PASS (blocked) |  1 |  1.9 |  0 |  |  |  |  |  |  |  |  |
| data_mapper | sql | pass | PASS |  0 |  6.7 |  0 | 183.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_mapper | r | pass | PASS |  0 |  7.3 |  0 | 183.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_mapper | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_mapper_circle | sql | pass | PASS |  0 |  6.7 |  0 | 183.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_mapper_circle | r | pass | PASS |  0 |  4.4 |  0 | 183.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_mapper_circle | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_mapper | sql | pass | PASS |  0 |  5.0 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_mapper | r | pass | PASS |  0 |  5.7 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_mapper | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_mapper_bad_lens | - | blocked | PASS (blocked) |  1 |  1.9 |  0 |  |  |  |  |  |  |  |  |
| data_spatial | sql | pass | PASS |  0 | 10.8 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_spatial | r | pass | PASS |  0 | 12.3 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_spatial | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_spatial_clustered | sql | pass | PASS |  0 |  6.8 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_spatial_clustered | r | pass | PASS |  0 |  5.7 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_spatial_clustered | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_spatial_labels | sql | pass | PASS |  0 |  8.8 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_spatial_labels | r | pass | PASS |  0 |  9.1 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_spatial_labels | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_spatial_outside | - | blocked | PASS (blocked) |  1 |  1.7 |  0 |  |  |  |  |  |  |  |  |
| byod_network_cycle | sql | pass | PASS |  0 |  5.4 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_network_cycle | r | pass | PASS |  0 |  5.1 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_network_cycle | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_network_decimal_names | sql | pass | PASS |  0 |  4.8 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_network_decimal_names | r | pass | PASS |  0 |  4.9 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_network_decimal_names | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_mapper_two_clouds | sql | pass | PASS |  0 |  4.4 |  0 | 183.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_mapper_two_clouds | r | pass | PASS |  0 |  4.0 |  0 | 183.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_mapper_two_clouds | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_spatial_precise | sql | pass | PASS |  0 |  4.2 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_spatial_precise | r | pass | PASS |  0 |  4.1 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_spatial_precise | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_spatial_line | - | blocked | PASS (blocked) |  1 |  1.6 |  0 |  |  |  |  |  |  |  |  |
| byod_bifurcation_none_mu_x3 | - | pass | PASS |  0 |  4.2 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| math_epidemic | - | pass | PASS |  0 |  5.0 |  0 |  89.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_epidemic_sir | - | pass | PASS |  0 |  5.2 |  0 | 133.5 | 120.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_epidemic_immune | - | pass | PASS |  0 |  4.9 |  0 |  89.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_epidemic_bad_model | - | blocked | PASS (blocked) |  1 |  1.5 |  0 |  |  |  |  |  |  |  |  |
| data_pk | sql | pass | PASS |  0 |  5.9 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_pk | r | pass | PASS |  0 |  4.8 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_pk | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_pk_oral | sql | pass | PASS |  0 |  5.1 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_pk_oral | r | pass | PASS |  0 |  5.9 |  0 | 183.0 |  70.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_pk_oral | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_pk | sql | pass | PASS |  0 |  7.9 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_pk | r | pass | PASS |  0 |  8.5 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_pk | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_pk_bad_cols | - | blocked | PASS (blocked) |  1 |  2.3 |  0 |  |  |  |  |  |  |  |  |
| math_isomorphism | - | pass | PASS |  0 |  7.7 |  0 | 183.0 |  66.0 | 6/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_isomorphism_prism | - | pass | PASS |  0 |  5.9 |  0 | 183.0 |  66.0 | 6/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_isomorphism_cycles | - | pass | PASS |  0 |  4.6 |  0 | 183.0 |  66.0 | 6/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_isomorphism_bad | - | blocked | PASS (blocked) |  1 |  1.6 |  0 |  |  |  |  |  |  |  |  |
| math_simplicial | - | pass | PASS |  0 |  4.2 |  0 |  89.0 |  75.0 | 6 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_simplicial_sphere | - | pass | PASS |  0 |  3.3 |  0 |  89.0 |  75.0 | 6 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_simplicial_mixed | - | pass | PASS |  0 |  3.7 |  0 |  89.0 |  75.0 | 6 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_simplicial_bad | - | blocked | PASS (blocked) |  1 |  1.6 |  0 |  |  |  |  |  |  |  |  |
| math_hopf | - | pass | PASS |  0 |  8.7 |  0 | 183.0 |  66.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_hopf_subcritical | - | pass | PASS |  0 |  8.0 |  0 | 183.0 |  66.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_hopf_supercritical | - | pass | PASS |  0 |  9.0 |  0 | 165.0 | 210.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_hopf_bad_show | - | blocked | PASS (blocked) |  1 |  1.5 |  0 |  |  |  |  |  |  |  |  |
| math_power | - | pass | PASS |  0 |  3.7 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_power_prop | - | pass | PASS |  0 |  3.9 |  0 | 133.5 | 105.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_power_paired | - | pass | PASS |  0 |  4.1 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_power_bad | - | blocked | PASS (blocked) |  1 |  2.0 |  0 |  |  |  |  |  |  |  |  |
| data_calibration | sql | pass | PASS |  0 |  5.7 |  0 |  89.0 |  96.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_calibration | r | pass | PASS |  0 |  6.2 |  0 |  89.0 |  96.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_calibration | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_calibration_overfit | sql | pass | PASS |  0 |  6.5 |  0 |  89.0 |  96.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_calibration_overfit | r | pass | PASS |  0 |  6.1 |  0 |  89.0 |  96.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_calibration_overfit | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_calibration | sql | pass | PASS |  0 |  6.0 |  0 | 133.5 | 144.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_calibration | r | pass | PASS |  0 |  6.0 |  0 | 133.5 | 144.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_calibration | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_calibration_percent | - | blocked | PASS (blocked) |  1 |  1.9 |  0 |  |  |  |  |  |  |  |  |
| math_gillespie | - | pass | PASS |  0 |  9.0 |  0 | 183.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_gillespie_poisson | - | pass | PASS |  0 |  8.9 |  0 | 165.0 | 138.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_gillespie_short | - | pass | PASS |  0 |  5.9 |  0 | 183.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_gillespie_bad | - | blocked | PASS (blocked) |  1 |  1.7 |  0 |  |  |  |  |  |  |  |  |
| data_mcmc | sql | pass | PASS |  0 |  9.4 |  0 | 183.0 |  90.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_mcmc | r | pass | PASS |  0 | 10.2 |  0 | 183.0 |  90.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_mcmc | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_mcmc_linear | sql | pass | PASS |  0 |  9.1 |  0 | 183.0 |  90.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_mcmc_linear | r | pass | PASS |  0 |  9.0 |  0 | 183.0 |  90.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_mcmc_linear | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_mcmc | sql | pass | PASS |  0 | 13.0 |  0 | 165.0 | 198.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_mcmc | r | pass | PASS |  0 | 11.7 |  0 | 165.0 | 198.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_mcmc | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_mcmc_bad | - | blocked | PASS (blocked) |  1 |  1.6 |  0 |  |  |  |  |  |  |  |  |
| data_spectrum | sql | pass | PASS |  0 |  6.4 |  0 | 183.0 |  98.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_spectrum | r | pass | PASS |  0 |  6.7 |  0 | 183.0 |  98.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_spectrum | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_spectrum_tremor | sql | pass | PASS |  0 |  7.4 |  0 | 183.0 |  98.0 | 5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_spectrum_tremor | r | pass | PASS |  0 |  6.5 |  0 | 183.0 |  98.0 | 5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_spectrum_tremor | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_spectrum | sql | pass | PASS |  0 |  7.8 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_spectrum | r | pass | PASS |  0 |  9.1 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_spectrum | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_spectrum_gap | - | blocked | PASS (blocked) |  1 |  2.2 |  0 |  |  |  |  |  |  |  |  |
| byod_excel_box | sql | pass | PASS |  0 |  4.8 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_excel_box | r | pass | PASS |  0 |  9.1 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_excel_box | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_excel_title | sql | pass | PASS |  0 |  4.2 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_excel_title | r | pass | PASS |  0 |  3.8 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_excel_title | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_excel_noskip | - | blocked | PASS (blocked) |  1 |  1.6 |  0 |  |  |  |  |  |  |  |  |
| byod_excel_bad_sheet | - | blocked | PASS (blocked) |  1 |  1.5 |  0 |  |  |  |  |  |  |  |  |
| byod_dialect_euro | sql | pass | PASS |  0 |  3.8 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_dialect_euro | r | pass | PASS |  0 |  3.4 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_dialect_euro | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_dialect_bom | sql | pass | PASS |  0 |  3.7 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_dialect_bom | r | pass | PASS |  0 |  4.4 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_dialect_bom | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_wide_box | sql | pass | PASS |  0 |  4.3 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_wide_box | r | pass | PASS |  0 |  5.1 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_wide_box | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_wide_bad | - | blocked | PASS (blocked) |  1 |  2.2 |  0 |  |  |  |  |  |  |  |  |
| byod_colours_own | sql | pass | PASS |  0 |  6.0 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_colours_own | r | pass | PASS |  0 |  5.9 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_colours_own | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_colours_redgreen | - | blocked | PASS (blocked) |  1 |  3.9 |  0 |  |  |  |  |  |  |  |  |
| adapt_existing_ggplot | - | pass | PASS |  0 |  5.2 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_adapt_matplotlib | - | pass | PASS |  0 |  3.5 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_adapt_facets | - | pass | PASS |  0 |  3.7 |  0 | 183.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_adapt_patchwork | - | pass | PASS |  0 |  4.1 |  0 | 183.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_adapt_rainbow | - | blocked | PASS (blocked) |  1 |  2.3 |  0 |  |  |  |  |  |  |  |  |
| byod_adapt_base | - | blocked | PASS (blocked) |  1 |  1.5 |  0 |  |  |  |  |  |  |  |  |
| byod_combine_two | - | pass | PASS |  0 |  7.8 |  0 | 183.0 |  60.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_combine_lettered | - | pass | PASS |  0 | 12.1 |  0 | 183.0 | 112.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_combine_missing | - | blocked | PASS (blocked) |  1 |  1.8 |  0 |  |  |  |  |  |  |  |  |
| byod_group_colours_scatter | sql | pass | PASS |  0 |  4.2 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_group_colours_scatter | r | pass | PASS |  0 |  3.8 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_group_colours_scatter | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_group_colours_epidemic | - | pass | PASS |  0 |  4.8 |  0 |  89.0 |  80.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_group_colours_typo | - | blocked | PASS (blocked) |  1 |  2.3 |  0 |  |  |  |  |  |  |  |  |
| byod_group_colours_none | - | blocked | PASS (blocked) |  1 |  2.5 |  0 |  |  |  |  |  |  |  |  |
| data_bland_altman | sql | pass | PASS |  0 |  4.3 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_bland_altman | r | pass | PASS |  0 |  4.4 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_bland_altman | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_bland_altman_percent | sql | pass | PASS |  0 |  5.9 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_bland_altman_percent | r | pass | PASS |  0 |  4.5 |  0 | 183.0 |  75.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_bland_altman_percent | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_bland_altman | sql | pass | PASS |  0 |  5.1 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_bland_altman | r | pass | PASS |  0 |  5.5 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_bland_altman | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_bland_altman_bad | - | blocked | PASS (blocked) |  1 |  1.8 |  0 |  |  |  |  |  |  |  |  |
| data_waterfall_swimmer | sql | pass | PASS |  0 |  5.7 |  0 | 183.0 |  95.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_waterfall_swimmer | r | pass | PASS |  0 |  5.8 |  0 | 183.0 |  95.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_waterfall_swimmer | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_waterfall_given | sql | pass | PASS |  0 |  4.8 |  0 | 183.0 |  95.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_waterfall_given | r | pass | PASS |  0 |  5.0 |  0 | 183.0 |  95.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_waterfall_given | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_waterfall_dup | - | blocked | PASS (blocked) |  1 |  1.3 |  0 |  |  |  |  |  |  |  |  |
| data_upset | sql | pass | PASS |  0 |  5.1 |  0 | 183.0 |  85.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_upset | r | pass | PASS |  0 |  5.7 |  0 | 183.0 |  85.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_upset | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_upset_empty | sql | pass | PASS |  0 |  5.0 |  0 | 183.0 |  85.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_upset_empty | r | pass | PASS |  0 |  5.1 |  0 | 183.0 |  85.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_upset_empty | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_upset_bad | - | blocked | PASS (blocked) |  1 |  2.2 |  0 |  |  |  |  |  |  |  |  |
| data_raincloud | sql | pass | PASS |  0 |  4.0 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_raincloud | r | pass | PASS |  0 |  3.7 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_raincloud | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_raincloud_violin | sql | pass | PASS |  0 |  3.3 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_raincloud_violin | r | pass | PASS |  0 |  3.6 |  0 |  89.0 |  80.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_raincloud_violin | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_raincloud | sql | pass | PASS |  0 |  3.6 |  0 | 133.5 | 120.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_raincloud | r | pass | PASS |  0 |  4.1 |  0 | 133.5 | 120.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_raincloud | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_raincloud_small | - | blocked | PASS (blocked) |  1 |  1.9 |  0 |  |  |  |  |  |  |  |  |
| data_corr_matrix | sql | pass | PASS |  0 |  4.4 |  0 |  89.0 |  82.0 | 6 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_corr_matrix | r | pass | PASS |  0 |  3.9 |  0 |  89.0 |  82.0 | 6 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_corr_matrix | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_corr_pearson | sql | pass | PASS |  0 |  4.0 |  0 |  89.0 |  82.0 | 6 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_corr_pearson | r | pass | PASS |  0 |  3.9 |  0 |  89.0 |  82.0 | 6 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_corr_pearson | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_corr | sql | pass | PASS |  0 |  4.2 |  0 | 133.5 | 123.0 | 9 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_corr | r | pass | PASS |  0 |  4.1 |  0 | 133.5 | 123.0 | 9 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_corr | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_corr_bad | - | blocked | PASS (blocked) |  1 |  1.6 |  0 |  |  |  |  |  |  |  |  |
| byod_units_stop | - | blocked | PASS (blocked) |  1 |  1.6 |  0 |  |  |  |  |  |  |  |  |
| byod_units_means | sql | pass | PASS |  0 |  3.5 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_means | r | pass | PASS |  0 |  3.4 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_means | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_units_paired | - | blocked | PASS (blocked) |  1 |  1.5 |  0 |  |  |  |  |  |  |  |  |
| broken_too_tall | - | blocked | PASS (blocked) |  1 |  2.4 |  0 |  |  |  |  |  |  |  |  |
| doc_save_too_wide | - | blocked | PASS (blocked) |  1 |  1.7 |  0 |  |  |  |  |  |  |  |  |
| broken_grob_tiny_text | - | blocked | PASS (blocked) |  1 |  2.8 |  0 |  |  |  |  |  |  |  |  |
| broken_plotmath_operator | - | blocked | PASS (blocked) |  1 |  2.2 |  0 |  |  |  |  |  |  |  |  |
| edge_soft_warnings | - | pass | PASS |  0 |  3.4 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_scatter | sql | pass | PASS |  0 |  4.1 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_scatter | r | pass | PASS |  0 |  3.8 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_scatter | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_units_xy | sql | pass | PASS |  0 |  4.8 |  0 |  89.0 |  72.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_xy | r | pass | PASS |  0 |  4.5 |  0 |  89.0 |  72.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_xy | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_units_bars | sql | pass | PASS |  0 |  3.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_bars | r | pass | PASS |  0 |  3.6 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_bars | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_units_mm | sql | pass | PASS |  0 |  8.3 |  0 |  89.0 | 100.0 | 5/5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_mm | r | pass | PASS |  0 |  8.7 |  0 |  89.0 | 100.0 | 5/5.5/6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_units_mm | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_units_mm_stop | - | blocked | PASS (blocked) |  1 |  1.5 |  0 |  |  |  |  |  |  |  |  |
| broken_fidelity_dropped | - | blocked | PASS (blocked) |  1 |  3.2 |  0 |  |  |  |  |  |  |  |  |
| broken_fidelity_changed | - | blocked | PASS (blocked) |  1 |  3.5 |  0 |  |  |  |  |  |  |  |  |
| edge_fidelity_declared | - | pass | PASS |  0 |  2.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| edge_richtext_family | - | pass | PASS |  0 |  3.1 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
