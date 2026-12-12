# Mutation test of the kit's checks

Solution commit: `3fdd570`. Cases: the 30 figures in `tests/broken` expected to be blocked. R 4.5.2. 2026-12-12 14:08 CST, 5.8 min.

12 of 24 mutants killed, 12 survived. Baseline: baseline: all blocked.

A mutant is one rule switched off. KILLED: a broken figure that it should block is now saved, so a test
depends on that rule. SURVIVED: every broken figure is still blocked (by another layer, or no test covers it).

| mutant | layer | status | broken figures now saved |
|---|---|---|---|
| none (unchanged kit) | - | baseline: all blocked | - |
| nature_check: Width | nature_check (before drawing) | KILLED | wrong_width |
| nature_check: Height | nature_check (before drawing) | SURVIVED | - |
| nature_check: Font | nature_check (before drawing) | SURVIVED | - |
| nature_check: Text floor | nature_check (before drawing) | SURVIVED | - |
| nature_check: Text ceiling | nature_check (before drawing) | SURVIVED | - |
| nature_check: Panel letters | nature_check (before drawing) | KILLED | panel_letter_6pt, title_letters |
| nature_check: Line weights | nature_check (before drawing) | SURVIVED | - |
| nature_check: Axis labels | nature_check (before drawing) | SURVIVED | - |
| nature_check: One typeface | nature_check (before drawing) | SURVIVED | - |
| nature_check: Axes and grid | nature_check (before drawing) | KILLED | gridlines, no_axis_line, zero_ticks, flip_no_value_axis |
| nature_check: Text colour | nature_check (before drawing) | KILLED | coloured_text, rich_text_colour |
| nature_check: Palette | nature_check (before drawing) | SURVIVED | - |
| nature_check: Red-green pair | nature_check (before drawing) | KILLED | red_green, redgreen_gradient, orange_green |
| nature_check: No rainbow scale | nature_check (before drawing) | KILLED | rainbow |
| nature_check: Light marks | nature_check (before drawing) | SURVIVED | - |
| nature_check: No data dropped | nature_check (before drawing) | KILLED | dropped_data |
| nature_check: Labels inside figure | nature_check (before drawing) | SURVIVED | - |
| PDF audit: fonts | save_nature (rendered PDF) | KILLED | symbol_font, no_arial_check_only |
| PDF audit: text sizes | save_nature (rendered PDF) | SURVIVED | - |
| PDF audit: text overlaps | save_nature (rendered PDF) | KILLED | overlap |
| PDF audit: text cut off at the edge | save_nature (rendered PDF) | KILLED | cut_off_title, clipped_label |
| PDF audit: hyphen as minus | save_nature (rendered PDF) | KILLED | hyphen_minus |
| PDF audit: text over lines or marks | save_nature (rendered PDF) | KILLED | text_on_line, errorbar_through_text |
| document size limit | save_nature (document mode) | SURVIVED | - |
