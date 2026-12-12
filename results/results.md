# Test results (2026-12-12 11:11, R 4.5.2)

Solution commit: `c13917c-dirty`. Cases file: `cases_sub.csv`. R 4.5.2. Run started 2026-12-12 11:07 CST.

115 of 115 checks pass.

| id | mode | expect | verdict | exit | seconds | non_ascii | width_mm | height_mm | sizes_pt | S2_size | S3_family | S4_embedded_truetype | S5_text_5_7pt | S6_no_overlap |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| logic_recursion_tree | - | pass | PASS |  0 | 2.1 |  0 |  89.0 |  50.0 | 5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response | sql | pass | PASS |  0 | 2.6 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response | r | pass | PASS |  0 | 2.2 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| broken_tiny_text | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_wrong_width | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_overlap | - | blocked | PASS (blocked) |  1 | 1.5 |  0 |  |  |  |  |  |  |  |  |
| broken_cut_off_title | - | blocked | PASS (blocked) |  1 | 1.4 |  0 |  |  |  |  |  |  |  |  |
| broken_off_page | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_superscript | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_symbol_font | - | blocked | PASS (blocked) |  1 | 1.5 |  0 |  |  |  |  |  |  |  |  |
| broken_big_title | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_richtext_tiny | - | blocked | PASS (blocked) |  1 | 1.3 |  0 |  |  |  |  |  |  |  |  |
| broken_clipped_label | - | blocked | PASS (blocked) |  1 | 1.4 |  0 |  |  |  |  |  |  |  |  |
| broken_dropped_data | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| data_box_points | sql | pass | PASS |  0 | 2.0 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_box_points | r | pass | PASS |  0 | 1.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_box_points | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| data_dose_response_4pl | sql | pass | PASS |  0 | 2.1 |  0 |  89.0 |  65.0 | 5/5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response_4pl | r | pass | PASS |  0 | 2.0 |  0 |  89.0 |  65.0 | 5/5.5/6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| data_dose_response_4pl | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| broken_panel_letter_6pt | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_gridlines | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_no_axis_line | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_rainbow | - | blocked | PASS (blocked) |  1 | 1.3 |  0 |  |  |  |  |  |  |  |  |
| broken_red_green | - | blocked | PASS (blocked) |  1 | 1.3 |  0 |  |  |  |  |  |  |  |  |
| broken_coloured_text | - | blocked | PASS (blocked) |  1 | 1.3 |  0 |  |  |  |  |  |  |  |  |
| broken_redgreen_gradient | - | blocked | PASS (blocked) |  1 | 1.3 |  0 |  |  |  |  |  |  |  |  |
| broken_rich_text_colour | - | blocked | PASS (blocked) |  1 | 1.3 |  0 |  |  |  |  |  |  |  |  |
| broken_zero_ticks | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_flip_no_value_axis | - | blocked | PASS (blocked) |  1 | 1.2 |  0 |  |  |  |  |  |  |  |  |
| broken_orange_green | - | blocked | PASS (blocked) |  1 | 1.3 |  0 |  |  |  |  |  |  |  |  |
| broken_title_letters | - | blocked | PASS (blocked) |  1 | 1.3 |  0 |  |  |  |  |  |  |  |  |
| broken_text_on_line | - | blocked | PASS (blocked) |  1 | 1.5 |  0 |  |  |  |  |  |  |  |  |
| broken_errorbar_through_text | - | blocked | PASS (blocked) |  1 | 1.6 |  0 |  |  |  |  |  |  |  |  |
| broken_hyphen_minus | - | blocked | PASS (blocked) |  1 | 1.5 |  0 |  |  |  |  |  |  |  |  |
| doc_byod_microscopy_plate_bin3 | sql | pass | PASS |  0 | 2.5 |  0 | 133.5 | 116.4 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_microscopy_plate_bin3 | r | pass | PASS |  0 | 2.5 |  0 | 133.5 | 116.4 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_microscopy_plate_bin3 | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_band_overlay_force | sql | pass | PASS |  0 | 2.7 |  0 | 133.5 |  90.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_band_overlay_force | r | pass | PASS |  0 | 2.5 |  0 | 133.5 |  90.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_band_overlay_force | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| broken_no_arial | - | blocked | PASS (blocked) |  1 | 0.6 |  0 |  |  |  |  |  |  |  |  |
| broken_no_arial_check_only | - | blocked | PASS (blocked) |  1 | 1.5 |  0 |  |  |  |  |  |  |  |  |
| doc_byod_phase_portrait_vdp | - | pass | PASS |  0 | 6.8 |  0 | 133.5 | 120.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_slope_field_semistable | - | pass | PASS |  0 | 2.7 |  0 | 133.5 | 112.5 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_graph_properties_euler | - | pass | PASS |  0 | 2.4 |  0 | 133.5 | 112.5 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_sphere | sql | pass | PASS |  0 | 4.9 |  0 | 165.0 | 168.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_sphere | r | pass | PASS |  0 | 4.7 |  0 | 165.0 | 168.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_sphere | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_tda_demo | sql | pass | PASS |  0 | 4.7 |  0 | 165.0 | 168.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_demo | r | pass | PASS |  0 | 4.6 |  0 | 165.0 | 168.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_tda_demo | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_bifurcation_subcritical | - | pass | PASS |  0 | 2.7 |  0 | 133.5 | 105.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_network | sql | pass | PASS |  0 | 3.6 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_network | r | pass | PASS |  0 | 3.5 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_network | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_mapper | sql | pass | PASS |  0 | 3.2 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_mapper | r | pass | PASS |  0 | 3.1 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_mapper | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_spatial_labels | sql | pass | PASS |  0 | 5.0 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_spatial_labels | r | pass | PASS |  0 | 5.1 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_spatial_labels | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_epidemic_sir | - | pass | PASS |  0 | 2.9 |  0 | 133.5 | 120.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_pk | sql | pass | PASS |  0 | 3.8 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_pk | r | pass | PASS |  0 | 3.5 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_pk | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_hopf_supercritical | - | pass | PASS |  0 | 5.6 |  0 | 165.0 | 210.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_power_prop | - | pass | PASS |  0 | 2.1 |  0 | 133.5 | 105.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_calibration | sql | pass | PASS |  0 | 2.9 |  0 | 133.5 | 144.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_calibration | r | pass | PASS |  0 | 2.8 |  0 | 133.5 | 144.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_calibration | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_gillespie_poisson | - | pass | PASS |  0 | 3.9 |  0 | 165.0 | 138.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_mcmc | sql | pass | PASS |  0 | 6.5 |  0 | 165.0 | 198.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_mcmc | r | pass | PASS |  0 | 6.4 |  0 | 165.0 | 198.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_mcmc | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_spectrum | sql | pass | PASS |  0 | 4.0 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_spectrum | r | pass | PASS |  0 | 3.9 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_spectrum | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_excel_box | sql | pass | PASS |  0 | 2.0 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_excel_box | r | pass | PASS |  0 | 1.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_excel_box | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_excel_title | sql | pass | PASS |  0 | 2.0 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_excel_title | r | pass | PASS |  0 | 1.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_excel_title | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_excel_noskip | - | blocked | PASS (blocked) |  1 | 0.9 |  0 |  |  |  |  |  |  |  |  |
| byod_excel_bad_sheet | - | blocked | PASS (blocked) |  1 | 0.9 |  0 |  |  |  |  |  |  |  |  |
| byod_dialect_euro | sql | pass | PASS |  0 | 2.0 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_dialect_euro | r | pass | PASS |  0 | 1.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_dialect_euro | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_dialect_bom | sql | pass | PASS |  0 | 2.0 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_dialect_bom | r | pass | PASS |  0 | 1.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_dialect_bom | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_wide_box | sql | pass | PASS |  0 | 2.0 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_wide_box | r | pass | PASS |  0 | 1.9 |  0 |  89.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_wide_box | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| byod_wide_bad | - | blocked | PASS (blocked) |  1 | 0.9 |  0 |  |  |  |  |  |  |  |  |
| adapt_existing_ggplot | - | pass | PASS |  0 | 2.2 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_adapt_matplotlib | - | pass | PASS |  0 | 1.8 |  0 |  89.0 |  70.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_adapt_facets | - | pass | PASS |  0 | 2.1 |  0 | 183.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_adapt_patchwork | - | pass | PASS |  0 | 2.3 |  0 | 183.0 |  60.0 | 6/7 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_adapt_rainbow | - | blocked | PASS (blocked) |  1 | 1.3 |  0 |  |  |  |  |  |  |  |  |
| byod_adapt_base | - | blocked | PASS (blocked) |  1 | 0.9 |  0 |  |  |  |  |  |  |  |  |
| byod_combine_two | - | pass | PASS |  0 | 4.3 |  0 | 183.0 |  60.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_combine_lettered | - | pass | PASS |  0 | 6.7 |  0 | 183.0 | 112.0 | 6/7/8 | TRUE | TRUE | TRUE | TRUE | TRUE |
| byod_combine_missing | - | blocked | PASS (blocked) |  1 | 0.9 |  0 |  |  |  |  |  |  |  |  |
| doc_byod_bland_altman | sql | pass | PASS |  0 | 3.1 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_bland_altman | r | pass | PASS |  0 | 3.2 |  0 | 165.0 | 225.0 | 9/10/11 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_bland_altman | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_raincloud | sql | pass | PASS |  0 | 2.2 |  0 | 133.5 | 120.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_raincloud | r | pass | PASS |  0 | 2.1 |  0 | 133.5 | 120.0 | 9/10 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_raincloud | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
| doc_byod_corr | sql | pass | PASS |  0 | 2.3 |  0 | 133.5 | 123.0 | 9 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_corr | r | pass | PASS |  0 | 2.2 |  0 | 133.5 | 123.0 | 9 | TRUE | TRUE | TRUE | TRUE | TRUE |
| doc_byod_corr | sql = r | identical | PASS |  |  |  |  |  |  |  |  |  |  |  |
