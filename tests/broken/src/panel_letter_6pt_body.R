
## Broken on purpose: panel letters at 6 pt instead of 8 pt bold. Must be blocked.
p <- nature_canvas(89, 30) +
  mm_text(1, 29, "a", pt = 6, fontface = "bold", hjust = 0, vjust = 1) +
  mm_text(45.5, 29, "b", pt = 6, fontface = "bold", hjust = 0, vjust = 1) +
  mm_text(22, 15, "Left panel", pt = 6) + mm_text(67, 15, "Right panel", pt = 6)
nature_check(p, 89, 30)
save_nature(p, "broken_panel_letter_6pt", 89, 30)
