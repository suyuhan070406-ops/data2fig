# Mutation test of the kit's checks

Solution commit: `50babc0`. Cases: the 38 in `tests/broken/expected_rules.csv`. R 4.5.2. 2026-12-12 17:09 CST, 8.4 min.

27 of 27 mutants killed, 0 survived. Baseline: baseline: every case passes.

A mutant is one rule switched off. KILLED: a case now fails (a broken figure is saved or stopped only by
another rule, or a warning is missing), so a test needs that rule. SURVIVED: every case still passes.

| mutant | layer | status | cases that noticed |
|---|---|---|---|
| none (unchanged kit) | - | baseline: every case passes | - |
| nature_check: Width | nature_check (before drawing) | KILLED | wrong_width, doc_too_wide |
| nature_check: Height | nature_check (before drawing) | KILLED | too_tall |
| nature_check: Font | nature_check (before drawing) | KILLED | no_arial_check_only |
| nature_check: Text floor | nature_check (before drawing) | KILLED | tiny_text, superscript, richtext_tiny, doc_tiny_text, plotmath_operator |
| nature_check: Text ceiling | nature_check (before drawing) | KILLED | big_title |
| nature_check: Panel letters | nature_check (before drawing) | KILLED | panel_letter_6pt, title_letters |
| nature_check: Line weights | nature_check (before drawing) | KILLED | edge_soft_warnings |
| nature_check: Axis labels | nature_check (before drawing) | KILLED | edge_soft_warnings |
| nature_check: One typeface | nature_check (before drawing) | KILLED | plotmath_operator |
| nature_check: Axes and grid | nature_check (before drawing) | KILLED | gridlines, no_axis_line, zero_ticks, flip_no_value_axis |
| nature_check: Text colour | nature_check (before drawing) | KILLED | coloured_text, rich_text_colour |
| nature_check: Palette | nature_check (before drawing) | KILLED | edge_soft_warnings |
| nature_check: Red-green pair | nature_check (before drawing) | KILLED | red_green, redgreen_gradient, orange_green |
| nature_check: No rainbow scale | nature_check (before drawing) | KILLED | rainbow |
| nature_check: Light marks | nature_check (before drawing) | KILLED | edge_soft_warnings |
| nature_check: No data dropped | nature_check (before drawing) | KILLED | dropped_data |
| nature_check: Labels inside figure | nature_check (before drawing) | KILLED | off_page |
| PDF audit: fonts | save_nature (rendered PDF) | KILLED | symbol_font, no_arial_check_only |
| PDF audit: text sizes | save_nature (rendered PDF) | KILLED | grob_tiny_text |
| PDF audit: text overlaps | save_nature (rendered PDF) | KILLED | overlap |
| PDF audit: text cut off at the edge | save_nature (rendered PDF) | KILLED | cut_off_title, clipped_label |
| PDF audit: hyphen as minus | save_nature (rendered PDF) | KILLED | hyphen_minus |
| PDF audit: text over lines or marks | save_nature (rendered PDF) | KILLED | text_on_line, errorbar_through_text |
| font gate (kit refuses to draw without Arial) | kit, before drawing | KILLED | no_arial, no_arial_check_only |
| data fidelity (source data against your file) | write_source (after saving) | KILLED | fidelity_dropped, fidelity_changed |
| assumption checks (normality, equal variances) | kit section 12 (reported) | KILLED | data_paired_slopes, data_paired_slopes |
| document size limit | save_nature (document mode) | KILLED | doc_save_too_wide |
