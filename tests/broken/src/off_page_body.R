
## Broken on purpose: a label on a mm canvas that runs past the right edge. Must be blocked.
p <- nature_canvas(89, 30) + mm_text(86, 15, "This label runs off the page")
nature_check(p, 89, 30)
save_nature(p, "broken_off_page", 89, 30)
