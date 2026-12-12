
## =========================================================================
##  5. The figure: dynamic-programming table for the edit distance between
##     two words, with one optimal alignment path shaded    (89 mm wide; height
##     follows from the table so the canvas fits the drawing)
##     Message: the outlined bottom-right cell holds the edit distance; the
##     shaded path reads off the edits.
## =========================================================================
A <- "kitten"; B <- "sitting"   # the two words (rows: A, columns: B); change them to redraw
WIDTH_MM <- 89                  # 89 (single column) or 183 (double column) for long words
if (!is.character(A) || !is.character(B) || length(A) != 1 || length(B) != 1 ||
    !nzchar(A) || !nzchar(B))
  stop("D2F-E2005: ", "A and B must each be one non-empty word, e.g. A <- \"kitten\"; B <- \"sitting\".")
ink <- nature_pal[["ink"]]
a <- strsplit(A, "")[[1]]; b <- strsplit(B, "")[[1]]
n <- length(a); m <- length(b)
D <- matrix(0L, n + 1, m + 1); D[, 1] <- 0:n; D[1, ] <- 0:m
for (i in seq_len(n)) for (j in seq_len(m))
  D[i + 1, j + 1] <- min(D[i, j + 1] + 1L, D[i + 1, j] + 1L, D[i, j] + (a[i] != b[j]))
# backtrack one optimal path from the bottom-right cell (ties: diagonal first, then up)
path <- list(c(n, m)); i <- n; j <- m
while (i > 0 || j > 0) {
  if (i > 0 && j > 0 && D[i + 1, j + 1] == D[i, j] + (a[i] != b[j])) { i <- i - 1; j <- j - 1 }
  else if (i > 0 && D[i + 1, j + 1] == D[i, j + 1] + 1L) i <- i - 1
  else j <- j - 1
  path[[length(path) + 1]] <- c(i, j)
}
path <- do.call(rbind, rev(path))
# what each step of the path does (the first row of `path` is the empty start cell)
step <- c("start", vapply(2:nrow(path), function(k) {
  di <- path[k, 1] - path[k - 1, 1]; dj <- path[k, 2] - path[k - 1, 2]
  if (di == 1 && dj == 1) { if (a[path[k, 1]] == b[path[k, 2]]) "match" else "substitute" }
  else if (di == 1) "delete" else "insert"
}, ""))
path_df <- data.frame(order = seq_len(nrow(path)) - 1L, i = path[, 1], j = path[, 2],
                      step = step, value = D[path + 1])
path_df$letter_from <- ifelse(path_df$i > 0, a[pmax(path_df$i, 1)], "")
path_df$letter_to   <- ifelse(path_df$j > 0, b[pmax(path_df$j, 1)], "")

## ---- layout on the mm canvas (computed from the canvas width) -------------
# left to right: row title (rotated), row index i, row letter, then the m + 1 columns;
# top to bottom: column title, column index j, column letter, then the n + 1 rows
W <- WIDTH_MM; edge <- 1.5; t_w <- 3.5; idx_w <- 3.2; let_f <- 0.8
cell <- min(8, (W - 2 * edge - t_w - idx_w) / (m + 1 + let_f),
            (NATURE$max_height_mm - 2 * edge - t_w - idx_w) / (n + 1 + let_f))
num_pt <- if (cell >= 5) NATURE$text_pt else if (cell >= 4) NATURE$small_pt else NATURE$min_pt
if (cell < 3)
  stop("D2F-E1001: ", sprintf("The words have %d and %d letters: too long for a %g mm wide table. Use WIDTH_MM <- 183 or shorter words.",
               n, m, W))
draw_w <- t_w + idx_w + cell * (m + 1 + let_f)
row_title <- sprintf('"Prefix of %s, length "*italic(i)', A)
col_title <- sprintf('"Prefix of %s, length "*italic(j)', B)
title_len <- text_width_mm(sprintf("Prefix of %s, length i", A), NATURE$small_pt)
draw_h <- max(t_w + idx_w + cell * (n + 1 + let_f), title_len)   # short A: the rotated title sets the height
H <- ceiling(draw_h + 2 * edge)
left <- (W - draw_w) / 2; top <- H - (H - draw_h) / 2           # centred both ways
gx0 <- left + t_w + idx_w + cell * let_f                         # left edge of column j = 0
gy0 <- top - t_w - idx_w - cell * let_f                          # top edge of row i = 0
cx <- function(j) gx0 + cell * (j + 0.5)
cy <- function(i) gy0 - cell * (i + 0.5)
let_x <- gx0 - cell * let_f / 2; let_y <- gy0 + cell * let_f / 2
idx_x <- left + t_w + idx_w / 2;  idx_y <- top - t_w - idx_w / 2
cells <- expand.grid(i = 0:n, j = 0:m)
cells$value <- D[cbind(cells$i + 1, cells$j + 1)]
pk <- match(paste(cells$i, cells$j), paste(path_df$i, path_df$j))
cells$step <- ifelse(is.na(pk), "", path_df$step[pk])
cells$shade <- ifelse(cells$step == "", "off",
                      ifelse(cells$step %in% c("start", "match"), "free", "edit"))
eps <- intToUtf8(0x03B5)
fig_dp <- nature_canvas(W, H) +
  geom_rect(data = cells, aes(xmin = cx(j) - cell / 2, xmax = cx(j) + cell / 2,
                              ymin = cy(i) - cell / 2, ymax = cy(i) + cell / 2,
                              fill = shade), colour = nature_pal[["grey_light"]],
            linewidth = pt_line(0.25)) +
  scale_fill_manual(values = c(off = "white", free = tint(nature_pal[["blue"]], 0.78),
                               edit = tint(nature_pal[["blue"]], 0.42)), guide = "none") +
  annotate("rect", xmin = cx(0) - cell / 2, xmax = cx(m) + cell / 2, ymin = cy(n) - cell / 2,
           ymax = cy(0) + cell / 2, fill = NA, colour = ink, linewidth = pt_line(0.5)) +
  annotate("rect", xmin = cx(m) - cell / 2, xmax = cx(m) + cell / 2, ymin = cy(n) - cell / 2,
           ymax = cy(n) + cell / 2, fill = NA, colour = ink, linewidth = pt_line(0.75)) +
  mm_text(cx(cells$j), cy(cells$i), cells$value, pt = num_pt) +
  # string letters upright; the empty prefix epsilon in italic
  mm_text(cx(1:m), let_y, b, pt = num_pt) +
  mm_text(let_x, cy(1:n), a, pt = num_pt) +
  mm_text(c(cx(0), let_x), c(let_y, cy(0)), eps, pt = num_pt, fontface = "italic") +
  # indices j (columns) and i (rows) and the titles that name them
  mm_text(cx(0:m), idx_y, 0:m, pt = NATURE$small_pt) +
  mm_text(idx_x, cy(0:n), 0:n, pt = NATURE$small_pt) +
  annotate("text", x = (cx(0) + cx(m)) / 2, y = top - t_w / 2, label = col_title, parse = TRUE,
           size = pt_text(NATURE$small_pt), family = FONT, colour = ink) +
  annotate("text", x = left + t_w / 2, y = max((cy(0) + cy(n)) / 2, top - draw_h + title_len / 2),
           angle = 90, label = row_title, parse = TRUE,
           size = pt_text(NATURE$small_pt), family = FONT, colour = ink)

nature_check(fig_dp, W, H)
save_nature(fig_dp, "fig_dp_table", W, H)
src <- cells[, c("i", "j", "value", "step")]
src$row_letter <- ifelse(src$i > 0, a[pmax(src$i, 1)], "")
src$col_letter <- ifelse(src$j > 0, b[pmax(src$j, 1)], "")
write_source(src, file.path("nature_figures", "fig_dp_table_source_data.csv"))
write_source(path_df, file.path("nature_figures", "fig_dp_table_source_data_path.csv"))
edits <- path_df[path_df$step %in% c("substitute", "insert", "delete"), ]
ops <- ifelse(edits$step == "substitute", sprintf("substitute %s with %s", edits$letter_from, edits$letter_to),
       ifelse(edits$step == "delete", sprintf("delete %s", edits$letter_from),
              sprintf("insert %s", edits$letter_to)))
n_match <- sum(path_df$step == "match")
ndash <- intToUtf8(0x2013)
write_text(paste0("Fig. | The edit distance between ", A, " and ", B, " is ", D[n + 1, m + 1], ". ",
  "Dynamic-programming table: cell (i, j) holds the minimum number of single-letter insertions, ",
  "deletions and substitutions that turn the first i letters of ", A, " (rows, i = 0", ndash, n,
  ", numbered at the left) into the first j letters of ", B, " (columns, j = 0", ndash, m,
  ", numbered at the top); ", eps, " marks the empty prefix. Each cell is the smallest of the cell above + 1, ",
  "the cell to the left + 1 and the diagonal cell + 0 (letters match) or + 1. The outlined bottom-right cell ",
  "is the edit distance. Shaded cells trace one optimal alignment back from that cell (ties resolved ",
  "diagonal first): light blue, the start or a matching letter (", n_match, " match", if (n_match != 1) "es",
  ", no cost); darker blue, an edit (",
  if (length(ops)) paste(ops, collapse = ", ") else "none", ")."),
  file.path("nature_figures", "fig_dp_table_legend.txt"))
if (interactive()) print(fig_dp)
