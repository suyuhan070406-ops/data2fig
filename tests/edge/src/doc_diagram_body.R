## Must PASS: a diagram in document mode (TARGET <- "document"), as for a homework or
## report set in 11-12 pt. It is written in Nature units like every other script
## (canvas 104 x 42 mm, text 6-7 pt, lines 0.5-1 pt); the kit prints it 156 x 63 mm with
## 9-10 pt text and 11 pt panel letters. a, a weighted directed graph drawn with
## draw_graph(), the shortest path from s to t highlighted; b, the steps of Dijkstra's
## algorithm in boxes sized from the measured text, with a loop arrow.
TARGET <- "document"
ink <- nature_pal[["ink"]]
W <- 104; H <- 42; R <- 3.2
MARGIN <- 1.5

## ---- a: the graph --------------------------------------------------------
nodes <- data.frame(id = c("s", "a", "b", "c", "t"),
                    x = c(7, 23, 23, 39, 53), y = c(21, 34, 8, 34, 21))
nodes$label <- nodes$id
nodes$fill <- ifelse(nodes$id %in% c("s", "t"), tint(nature_pal[["blue"]], 0.75), "white")
edges <- data.frame(from = c("s", "s", "b", "a", "b", "c", "b"),
                    to   = c("a", "b", "a", "c", "c", "t", "t"),
                    weight = c(4, 1, 2, 1, 5, 3, 9))
edges$highlight <- paste(edges$from, edges$to) %in% c("s b", "b a", "a c", "c t")
fig <- nature_canvas(W, H) +
  draw_graph(nodes, edges, r = R, directed = TRUE) +
  mm_text(MARGIN, H - MARGIN, "a", pt = NATURE$tag_pt, fontface = "bold", hjust = 0, vjust = 1)

## ---- b: the algorithm, boxes sized from the text --------------------------
steps <- c("Set d(s) = 0 and d(v) = \u221e\nfor every other node v",
           "Visit the unvisited node u\nwith the smallest d(u)",
           "For each edge u \u2192 v, set d(v)\nto min(d(v), d(u) + weight)")
stopifnot(all(has_glyph(c("\u221e", "\u2192"))))
lines_of <- strsplit(steps, "\n", fixed = TRUE)
tw <- vapply(lines_of, function(l) max(text_width_mm(l, NATURE$small_pt)), numeric(1))
lh <- NATURE$small_pt * 1.25 * 25.4 / 72              # line spacing (mm); one label per line
bw <- max(tw) + 3; bh <- 2 * lh + 2.6                 # one size for all boxes
x0 <- 61; bx <- x0 + 4 + bw / 2                      # room on the left for the loop arrow
if (bx + bw / 2 > W - MARGIN) stop("Panel b is too narrow for the boxes.")
by <- H - MARGIN - 3.5 - bh / 2 - (0:2) * (bh + 4.2)
boxes <- round_boxes(rep(bx, 3), by, bw, bh)
fig <- fig +
  geom_polygon(data = boxes, aes(x, y, group = id), fill = "white", colour = ink,
               linewidth = pt_line(0.5)) +
  mm_text(bx, rep(by, each = 2) + c(1, -1) * lh / 2, unlist(lines_of), pt = NATURE$small_pt) +
  mm_text(x0, H - MARGIN, "b", pt = NATURE$tag_pt, fontface = "bold", hjust = 0, vjust = 1)
for (k in 1:2) {                                      # straight arrows between the boxes
  y_from <- by[k] - bh / 2; y_to <- by[k + 1] + bh / 2
  fig <- fig + annotate("segment", x = bx, xend = bx, y = y_from, yend = y_to + 1.3,
                        linewidth = pt_line(0.5), colour = ink) +
    annotate("polygon", x = arrow_head(bx, y_to, -90)$x, y = arrow_head(bx, y_to, -90)$y, fill = ink)
}
# loop from the last box back to the second, on the left, with its condition below
xl <- x0 + 1.6
loop <- data.frame(x = c(bx - bw / 2, xl, xl, bx - bw / 2 - 1.3), y = c(by[3], by[3], by[2], by[2]))
fig <- fig + annotate("path", x = loop$x, y = loop$y, linewidth = pt_line(0.5), colour = ink) +
  annotate("polygon", x = arrow_head(bx - bw / 2, by[2], 0)$x, y = arrow_head(bx - bw / 2, by[2], 0)$y,
           fill = ink) +
  mm_text(bx, by[3] - bh / 2 - 1, "Repeat until t is visited", pt = NATURE$small_pt, vjust = 1)

nature_check(fig, W, H)
save_nature(fig, "doc_diagram", W, H)
