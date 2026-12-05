
## =========================================================================
##  5. The figure: DFA accepting binary numbers divisible by 3 (89 x 24 mm)
##     Message: three states track the value read so far modulo 3; reading
##     bit b moves state r to (2r + b) mod 3, and state 0 accepts.
## =========================================================================
ink <- nature_pal[["ink"]]
W <- 89; H <- 24
R  <- 4.6                                    # node radius (mm)
START <- 12                                  # room on the left for the start arrow (mm)
gap <- (W - START - 2 * R - 3) / 2            # centre-to-centre spacing, equal margins
st <- data.frame(id = 0:2, x = START + R + gap * (0:2), y = 9.5)
# transitions: from, to, bit  ->  r' = (2r + b) mod 3
tr <- expand.grid(from = 0:2, bit = 0:1)
tr$to <- (2 * tr$from + tr$bit) %% 3
tr <- tr[order(tr$from, tr$bit), ]

layers_dfa <- function() {
  L <- list(); lab <- data.frame(x = numeric(), y = numeric(), text = character(),
                                 vjust = numeric())
  add_path <- function(e) {
    L[[length(L) + 1]] <<- annotate("path", x = e$line$x, y = e$line$y,
                                    linewidth = pt_line(0.5), colour = ink)
    L[[length(L) + 1]] <<- annotate("polygon", x = e$head$x, y = e$head$y,
                                    fill = ink, colour = NA)
  }
  for (k in seq_len(nrow(tr))) {
    f <- st[st$id == tr$from[k], ]; t <- st[st$id == tr$to[k], ]
    if (tr$from[k] == tr$to[k]) {                       # self-loop above the node
      e <- self_loop(f$x, f$y, R, angle = 90, size = 0.62)
      add_path(e)
      lab[nrow(lab) + 1, ] <- list(e$label_x, e$label_y - 0.4, as.character(tr$bit[k]), 0)
    } else {                                            # arcs: forward above, back below
      e <- edge_arrow(f$x, f$y, t$x, t$y, R, R, bend = 0.22)
      add_path(e)
      mid <- curve_df(f$x, f$y, t$x, t$y, bend = 0.22, n = 3)[2, ]   # true arc midpoint
      up <- t$x > f$x
      lab[nrow(lab) + 1, ] <- list(mid$x, mid$y + if (up) 1.2 else -1.2,
                                   as.character(tr$bit[k]), if (up) 0 else 1)
    }
  }
  # start arrow into q0
  s <- st[st$id == 0, ]
  L[[length(L) + 1]] <- annotate("segment", x = 1.5, xend = s$x - R - 1.3, y = s$y, yend = s$y,
                                 linewidth = pt_line(0.5), colour = ink)
  hd <- arrow_head(s$x - R, s$y, 0)
  L[[length(L) + 1]] <- annotate("polygon", x = hd$x, y = hd$y, fill = ink, colour = NA)
  # nodes: white discs with ink outlines; accepting state as a double circle
  for (i in seq_len(nrow(st))) {
    c1 <- circle_df(st$x[i], st$y[i], R)
    L[[length(L) + 1]] <- annotate("polygon", x = c1$x, y = c1$y, fill = "white",
                                   colour = ink, linewidth = pt_line(0.5))
    if (st$id[i] == 0) {
      c2 <- circle_df(st$x[i], st$y[i], R - 0.9)
      L[[length(L) + 1]] <- annotate("path", x = c2$x, y = c2$y, colour = ink,
                                     linewidth = pt_line(0.5))
    }
  }
  c(L, list(
    mm_rich(st$x, st$y, paste0("*q*", md_sub(st$id))),   # italic q, upright subscript index
    mm_text(lab$x, lab$y, lab$text, pt = NATURE$small_pt, vjust = lab$vjust),
    mm_text(1.5, s$y + 1.2, "Start", pt = NATURE$small_pt, hjust = 0, vjust = 0)))
}

fig_dfa <- nature_canvas(W, H) + layers_dfa()
nature_check(fig_dfa, W, H)
save_nature(fig_dfa, "fig_state_machine", W, H)
write_csv_utf8(tr[, c("from", "bit", "to")],
               file.path("nature_figures", "fig_state_machine_source_data.csv"), row.names = FALSE)
write_text(paste(
  "Fig. 4 | A three-state automaton recognises binary numbers divisible by 3.",
  "State q_r means that the bits read so far, from the left, have value r modulo 3;",
  "reading bit b moves q_r to q_((2r + b) mod 3). Arrows are labelled with the bit read;",
  "the start arrow marks q_0, which is also the only accepting state (double circle)."),
  file.path("nature_figures", "fig_state_machine_legend.txt"))
if (interactive()) print(fig_dfa)   # preview in the RStudio Plots pane
