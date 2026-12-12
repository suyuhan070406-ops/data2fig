
## =========================================================================
##  5. The figure: recursion tree of merge sort, T(n) = 2T(n/2) + n
##     Message: every level does n work in total, and there are log2(n) + 1
##     levels, so merge sort does n(log2(n) + 1) = n log2(n) + n work.
##     (89 x 50 mm canvas; every position is computed from the canvas size
##     and the measured label widths, so the side margins are equal.)
## =========================================================================
ink <- nature_pal[["ink"]]
TREE_W <- 89; TREE_H <- 50
MARGIN <- 1.5                           # equal margin on every side (mm)
BH <- 4.4                               # box height (mm)
BOX_W <- c(6.5, 8, 8, 4.4)              # box widths: levels 0, 1, 2 and the base cases
HDR_PT <- NATURE$small_pt               # column header and level label size

## ---- labels and their measured widths ---------------------------------------
work_lab <- c('italic(n)',                                      # parsed (plotmath) labels
              '"2 \u00d7 "*italic(n)*"/2 = "*italic(n)',
              '"4 \u00d7 "*italic(n)*"/4 = "*italic(n)',
              'italic(n)*" \u00d7 1 = "*italic(n)')
work_plain <- c("n", "2 \u00d7 n/2 = n", "4 \u00d7 n/4 = n", "n \u00d7 1 = n")  # same text, for widths
total_rich  <- paste0("Total = *n*(log", md_sub(2), " *n* + 1)")
total_plain <- "Total = n(log2n + 1)"        # gridtext sets no space after a subscript
lev_rich  <- c(paste0("log", md_sub(2), " *n* + 1"), "levels")
lev_plain <- c("log2n + 1", "levels")
hdr_work <- "Work per level"

w_work  <- max(text_width_mm(c(work_plain, total_plain), NATURE$text_pt))  # rule length
w_right <- max(w_work, text_width_mm(hdr_work, HDR_PT))                     # right column
w_left  <- max(text_width_mm(lev_plain, HDR_PT))                            # level label
GAP <- 1.2                              # label to bracket, bracket to tree (mm)
LEADER_ROOM <- 4.5                      # tree to work column, room for the leader lines

## ---- horizontal layout: [margin | level label | bracket | tree | leaders | work | margin]
x_lev   <- MARGIN + w_left / 2                       # centre of the level label
x_brack <- MARGIN + w_left + GAP                     # bracket line
tree_a  <- x_brack + GAP + 0.8                       # left edge of the leftmost base case
x_work  <- TREE_W - MARGIN - w_right                 # left edge of the work column
tree_b  <- x_work - LEADER_ROOM                      # right edge of the rightmost base case
if (tree_b - tree_a < 8 * BOX_W[4] + 7) stop("D2F-E4003: ", "The canvas is too narrow for the tree.")

## ---- vertical layout ---------------------------------------------------------
y_hdr   <- TREE_H - MARGIN                           # top of the column header
y_top   <- y_hdr - 2.2 - 1.6 - BH / 2                # level 0 row (below the header)
y_rule  <- MARGIN + 3.2 + 1.2                        # rule above the total
y_leaf  <- y_rule + 1.6 + BH / 2                     # base-case row
dy      <- (y_top - y_leaf) / 3.75                   # rows 0-2, then a gap with dots
ys      <- y_top - dy * (0:2)

## ---- structure: base-case slots fix the x of every call above them ----------
slot_x <- tree_a + BOX_W[4] / 2 + (tree_b - tree_a - BOX_W[4]) * (0:7) / 7
lev_x  <- list(slot_x)                               # 8 slots under level 2
for (k in 1:3) { p <- lev_x[[1]]; lev_x <- c(list((p[c(TRUE, FALSE)] + p[c(FALSE, TRUE)]) / 2), lev_x) }
nodes <- do.call(rbind, lapply(1:3, function(k) data.frame(
  level = k - 1, call = seq_len(2^(k - 1)), x = lev_x[[k]], y = ys[k], w = BOX_W[k],
  input_size = c("n", "n/2", "n/4")[k],
  lab = c("italic(n)", 'italic(n)*"/2"', 'italic(n)*"/4"')[k], base_case = FALSE)))
leaf_slots <- c(1:3, 6:8)                            # base cases drawn; dots stand for the rest
leaves <- data.frame(level = NA, call = leaf_slots, x = slot_x[leaf_slots], y = y_leaf,
                     w = BOX_W[4], input_size = "1", lab = "1", base_case = TRUE)
nodes$id <- paste0("L", nodes$level, "_", nodes$call)
leaves$id <- paste0("base_", leaves$call)
edges <- do.call(rbind, lapply(1:2, function(k) {
  p <- nodes[nodes$level == k - 1, ]; ch <- nodes[nodes$level == k, ]
  data.frame(from = rep(p$id, each = 2), to = ch$id, kind = "call",
             x = rep(p$x, each = 2), y = ys[k] - BH / 2, xend = ch$x, yend = ys[k + 1] + BH / 2)
}))
r3 <- nodes[nodes$level == 2, ]                      # stubs: the recursion continues
stub_len <- min(2.4, (ys[3] - y_leaf) / 3)
stubs <- data.frame(from = rep(r3$id, each = 2), to = NA, kind = "stub (levels not drawn)",
                    x = rep(r3$x, each = 2), y = ys[3] - BH / 2,
                    xend = rep(r3$x, each = 2) + c(-1, 1) * stub_len,
                    yend = ys[3] - BH / 2 - stub_len)
mid <- (tree_a + tree_b) / 2
y_dots <- (ys[3] - BH / 2 - stub_len + y_leaf + BH / 2) / 2 + c(1.2, 0, -1.2)
vdots <- data.frame(x = c(rep(mid, 3), rep(x_work + 0.8, 3)), y = rep(y_dots, 2))
hdots <- data.frame(x = mean(slot_x[4:5]) + c(-1.2, 0, 1.2), y = y_leaf)
row_right <- c(tapply(nodes$x + nodes$w / 2, nodes$level, max), max(leaves$x) + BOX_W[4] / 2)
leaders <- data.frame(x = row_right + 1.2, xend = x_work - 1, y = c(ys, y_leaf))
y_b_top <- ys[1] + BH / 2; y_b_bot <- y_leaf - BH / 2           # bracket spans all levels
bracket <- data.frame(x = c(x_brack, x_brack, x_brack), xend = c(x_brack, x_brack + 0.9, x_brack + 0.9),
                      y = c(y_b_bot, y_b_top, y_b_bot), yend = c(y_b_top, y_b_top, y_b_bot))
y_lev <- (y_b_top + y_b_bot) / 2 + c(1.4, -1.4)

inner <- round_boxes(nodes$x, nodes$y, nodes$w, BH)
leafb <- round_boxes(leaves$x, leaves$y, leaves$w, BH)
fig_tree <- nature_canvas(TREE_W, TREE_H) +
  geom_segment(data = leaders, aes(x = x, y = y, xend = xend, yend = y),
               linewidth = pt_line(0.25), colour = nature_pal[["grey_light"]]) +
  geom_segment(data = edges, aes(x = x, y = y, xend = xend, yend = yend),
               linewidth = pt_line(0.5), colour = ink) +
  geom_segment(data = stubs, aes(x = x, y = y, xend = xend, yend = yend),
               linewidth = pt_line(0.5), colour = nature_pal[["grey_mid"]]) +
  geom_segment(data = bracket, aes(x = x, y = y, xend = xend, yend = yend),
               linewidth = pt_line(0.5), colour = ink) +
  geom_polygon(data = inner, aes(x = x, y = y, group = id),
               fill = "white", colour = ink, linewidth = pt_line(0.5)) +
  geom_polygon(data = leafb, aes(x = x, y = y, group = id),
               fill = tint(nature_pal[["blue"]], 0.75), colour = ink,
               linewidth = pt_line(0.5)) +
  geom_point(data = rbind(vdots, hdots), aes(x = x, y = y),
             size = 0.55, colour = ink, shape = 16) +
  mm_text(nodes$x, nodes$y, nodes$lab, parse = TRUE) +
  mm_text(leaves$x, leaves$y, leaves$lab) +
  mm_rich(x_lev, y_lev, lev_rich, pt = HDR_PT) +
  mm_text(x_work, y_hdr, hdr_work, pt = HDR_PT, hjust = 0, vjust = 1) +
  mm_text(x_work, c(ys, y_leaf), work_lab, parse = TRUE, hjust = 0) +
  annotate("segment", x = x_work, xend = x_work + w_work, y = y_rule, yend = y_rule,
           linewidth = pt_line(0.5), colour = ink) +
  mm_rich(x_work, MARGIN, total_rich, hjust = 0, vjust = 0)

nature_check(fig_tree, TREE_W, TREE_H)
save_nature(fig_tree, "fig_recursion_tree", TREE_W, TREE_H)

## ---- source data: the structure as drawn (positions in mm on the canvas) ----
all_nodes <- rbind(nodes, leaves)
write_source(data.frame(id = all_nodes$id,
                        level = ifelse(all_nodes$base_case, "log2(n)", as.character(all_nodes$level)),
                        call = all_nodes$call, input_size = all_nodes$input_size,
                        base_case = all_nodes$base_case, x_mm = all_nodes$x, y_mm = all_nodes$y,
                        box_w_mm = all_nodes$w),
             file.path("nature_figures", "fig_recursion_tree_source_data.csv"))
edge_out <- rbind(edges, stubs)[, c("from", "to", "kind", "x", "y", "xend", "yend")]
names(edge_out)[4:7] <- c("x_mm", "y_mm", "xend_mm", "yend_mm")
write_source(edge_out,
             file.path("nature_figures", "fig_recursion_tree_source_data_edges.csv"))
write_source(data.frame(level = c("0", "1", "2", "log2(n)"), calls = c("1", "2", "4", "n"),
                        input_size_per_call = c("n", "n/2", "n/4", "1"),
                        work_on_level = c("n", "2 x n/2 = n", "4 x n/4 = n", "n x 1 = n")),
             file.path("nature_figures", "fig_recursion_tree_source_data_levels.csv"))

legend_txt <- paste(
  "Fig. 3 | Merge sort does the same total work on every level of its recursion.",
  "Recursion tree for T(n) = 2T(n/2) + n with n a power of two. Each box is one call,",
  "labelled with its input size; shaded boxes are the base cases T(1). Grey stubs and",
  "dots mark the calls and levels not drawn; thin grey lines join each level to the",
  "work it does (right column), which is n on every level. The bracket spans the",
  "log2(n) + 1 levels (0 to log2(n)), so the total work is n(log2(n) + 1) = n log2(n) + n.")
write_text(legend_txt, file.path("nature_figures", "fig_recursion_tree_legend.txt"))
if (interactive()) print(fig_tree)   # preview in the RStudio Plots pane
