
## =========================================================================
##  5. The figure: design of the ChickWeight experiment     (89 x 39 mm canvas)
##     Message: chicks on four diets were weighed from birth (day 0) on a
##     fixed schedule to day 21, and some chicks were not weighed to the end
##     (crosses). Every number drawn (weighing days, chicks per diet, chicks
##     at the end, drop-outs) is computed from the data.
## =========================================================================
ink <- nature_pal[["ink"]]
cw <- as.data.frame(datasets::ChickWeight)
message("Using the built-in data: datasets::ChickWeight")

## ---- 5a. Read and check the design ------------------------------------------
d <- data.frame(chick = as.character(cw$Chick), diet = as.character(cw$Diet),
                day = as.numeric(cw$Time), weight = as.numeric(cw$weight))
n_in <- nrow(d)
d <- d[complete.cases(d), ]                     # a weighing exists only if its weight was recorded
message(sprintf("rows read: %d, used: %d, excluded for missing values: %d",
                n_in, nrow(d), n_in - nrow(d)))
days  <- sort(unique(d$day))                    # the weighing days present in the data
diets <- sort(unique(d$diet))
chicks <- do.call(rbind, lapply(split(d, d$chick), function(s) data.frame(
  chick = s$chick[1], diet = s$diet[1], n_diets = length(unique(s$diet)),
  weighings = length(unique(s$day)), last_day = max(s$day),
  missed = sum(days <= max(s$day)) - length(unique(s$day)))))   # gaps before the last weighing
stopifnot(all(chicks$n_diets == 1))             # every chick stays on one diet
chicks <- chicks[order(chicks$diet, as.numeric(chicks$chick)), c("chick", "diet", "weighings",
                                                                  "last_day", "missed")]
chicks$dropped_out <- chicks$last_day < max(days)
rownames(chicks) <- NULL
# chicks weighed per diet and day
visits <- expand.grid(day = days, diet = diets, stringsAsFactors = FALSE)[, c("diet", "day")]
visits$n_weighed <- mapply(function(g, t) length(unique(d$chick[d$diet == g & d$day == t])),
                           visits$diet, visits$day)
n_start <- vapply(diets, function(g) sum(chicks$diet == g), numeric(1))
n_end   <- visits$n_weighed[visits$day == max(days)][match(diets, visits$diet[visits$day == max(days)])]
# drop-outs: a cross between a chick's last weighing and the next scheduled one
drops <- chicks[chicks$dropped_out, ]
drops <- aggregate(chick ~ diet + last_day, drops, length)
names(drops)[3] <- "n"
drops$x_day <- (drops$last_day + days[match(drops$last_day, days) + 1]) / 2
message(sprintf("%d chicks on %d diets; %d weighing days; %d chicks not weighed on day %g",
                nrow(chicks), length(diets), length(days), sum(chicks$dropped_out), max(days)))

## ---- 5b. Layout (all in mm, computed from the canvas and the labels) ---------
W <- 89; M <- 1; R <- 0.75; GAP <- 2                 # margin, marker radius, label gap
row_lab <- paste("Diet", diets)
w_left  <- max(text_width_mm(row_lab, NATURE$text_pt),
               text_width_mm(paste("n =", n_start), NATURE$small_pt))
w_right <- max(text_width_mm(paste("n =", n_end), NATURE$small_pt))
x_l <- M + w_left + GAP + R; x_r <- W - M - w_right - GAP - R
xd <- function(t) x_l + (t - min(days)) / diff(range(days)) * (x_r - x_l)
ROW <- 6.2; y_axis <- 7.7
y_row <- setNames(y_axis + 4.6 + ROW * (rev(seq_along(diets)) - 1), diets)   # diet 1 on top
y_top <- max(y_row) + 3.8; y_head <- y_top + 1.9
H <- ceiling(y_head + 1.6)

marks <- do.call(rbind, lapply(seq_len(nrow(visits)), function(i) {
  if (visits$n_weighed[i] == 0) return(NULL)
  data.frame(circle_df(xd(visits$day[i]), y_row[[visits$diet[i]]], R, n = 40), id = i)
}))
rows <- data.frame(x = xd(min(days)), y = y_row,
                   xend = xd(tapply(visits$day[visits$n_weighed > 0], visits$diet[visits$n_weighed > 0], max)[diets]))
cross <- function(x, y, s = 0.6) data.frame(x = x + c(-s, -s), y = y + c(-s, s),
                                            xend = x + c(s, s), yend = y + c(s, -s))
xs <- do.call(rbind, lapply(seq_len(nrow(drops)), function(i)
  cross(xd(drops$x_day[i]), y_row[[drops$diet[i]]] + 1.9)))
head_lab <- c("Start: birth", "End: last weighing")
head_w <- text_width_mm(head_lab, NATURE$small_pt)
head_x <- c(max(M + head_w[1] / 2, xd(min(days))), min(W - M - head_w[2] / 2, xd(max(days))))
key_lab <- "Chick not weighed again"              # key for the crosses, centred between the headers
key_w <- 1.2 + 1 + text_width_mm(key_lab, NATURE$small_pt)
key_x <- (head_x[1] + head_w[1] / 2 + head_x[2] - head_w[2] / 2) / 2 - key_w / 2
xs <- rbind(xs, cross(key_x + 0.6, y_head))
hd <- arrow_head(x_r + 3.2, y_axis, 0, len = 1.3, width = 1)

fig_timeline <- nature_canvas(W, H) +
  annotate("segment", x = xd(range(days)), xend = xd(range(days)), y = y_axis, yend = y_top,
           linetype = "22", linewidth = pt_line(0.5), colour = nature_pal[["grey_mid"]]) +
  geom_segment(data = rows, aes(x = x, y = y, xend = xend, yend = y),
               linewidth = pt_line(0.5), colour = nature_pal[["grey_mid"]]) +
  geom_polygon(data = marks, aes(x = x, y = y, group = id), fill = nature_pal[["blue"]],
               colour = ink, linewidth = pt_line(0.5)) +
  geom_segment(data = xs, aes(x = x, y = y, xend = xend, yend = yend),
               linewidth = pt_line(0.75), colour = nature_pal[["vermillion"]]) +
  # time axis with a tick at every weighing day
  annotate("segment", x = xd(min(days)), xend = x_r + 3.2 - 1.3, y = y_axis, yend = y_axis,
           linewidth = pt_line(0.5), colour = ink) +
  annotate("polygon", x = hd$x, y = hd$y, fill = ink, colour = NA) +
  annotate("segment", x = xd(days), xend = xd(days), y = y_axis, yend = y_axis - 1,
           linewidth = pt_line(0.5), colour = ink) +
  mm_text(xd(days), y_axis - 1.5, as.character(days), pt = NATURE$small_pt, vjust = 1) +
  mm_text((x_l + x_r) / 2, 0.8, "Age (days)", vjust = 0) +
  # rows: diet and chicks at the start (left), chicks weighed on the last day (right)
  mm_text(M, y_row + 1.3, row_lab, hjust = 0) +
  mm_rich(M, y_row - 1.5, paste0("*n* = ", n_start), pt = NATURE$small_pt, hjust = 0) +
  mm_rich(x_r + R + GAP, y_row, paste0("*n* = ", n_end), pt = NATURE$small_pt, hjust = 0) +
  mm_text(head_x, y_head, head_lab, pt = NATURE$small_pt) +
  mm_text(key_x + 2.2, y_head, key_lab, pt = NATURE$small_pt, hjust = 0) +
  (if (any(drops$n > 1)) with(drops[drops$n > 1, ],          # several chicks in one interval
     mm_text(xd(x_day) + 0.9, y_row[diet] + 1.9, n, pt = 5, hjust = 0)))

## ---- 5c. Check, save, source data, legend -----------------------------------
name <- "fig_timeline"
nature_check(fig_timeline, W, H)
save_nature(fig_timeline, name, W, H)
write_csv_utf8(visits, file.path("nature_figures", paste0(name, "_source_data.csv")), row.names = FALSE)
write_csv_utf8(chicks, file.path("nature_figures", paste0(name, "_source_data_chicks.csv")), row.names = FALSE)
and_list <- function(x) if (length(x) < 2) x else paste(paste(x[-length(x)], collapse = ", "), "and", x[length(x)])
gaps <- rle(diff(days)); ends <- c(1, cumsum(gaps$lengths) + 1)
sched <- vapply(seq_along(gaps$lengths), function(i)
  if (gaps$lengths[i] == 1) sprintf("on day %g", days[ends[i + 1]])
  else sprintf("every %g days from day %g to day %g", gaps$values[i], days[ends[i]], days[ends[i + 1]]),
  character(1))
dd <- chicks[chicks$dropped_out, ]
drop_txt <- vapply(sort(unique(dd$diet)), function(g) {
  ld <- sort(dd$last_day[dd$diet == g])
  sprintf("%d of %d on diet %s (last weighed on day%s %s)", length(ld), n_start[[g]], g,
          if (length(ld) > 1) "s" else "", and_list(as.character(ld)))
}, character(1))
kept <- diets[!diets %in% dd$diet]
legend_txt <- paste0("Fig. | Design of the chick-weight experiment. ", nrow(chicks),
  " chicks on ", length(diets), " diets (rows; left, chicks per diet; right, chicks weighed on day ",
  max(days), ") were weighed ", and_list(sched), " (", length(days),
  " weighing days; circles and axis ticks); day 0 is the day of birth. ",
  if (nrow(dd)) paste0("Crosses (drawn between two weighing days), chicks weighed on the earlier day ",
                       "but never again: ", and_list(drop_txt), "; ") else "Every chick was weighed to the end; ",
  if (length(kept)) paste0("diet", if (length(kept) > 1) "s " else " ", and_list(kept),
                           if (length(kept) > 1) " kept all their chicks" else " kept all its chicks") else "",
  ". ", if (sum(chicks$missed) == 0) "No chick missed a weighing before its last one. "
  else sprintf("%d weighings were missed before a chick's last one. ", sum(chicks$missed)),
  nrow(d), " weighings in total. How chicks were allocated to diets is not stated in the data source. ",
  "Data: R dataset ChickWeight (Crowder and Hand, Analysis of Repeated Measures; 1990).")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig_timeline)
