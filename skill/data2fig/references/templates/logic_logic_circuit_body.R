## =========================================================================
##  5. The figure: a full adder built from logic gates      (183 x 44 mm canvas)
##     a, the gate-level circuit (two XOR, two AND, one OR), wires coloured by
##     their value for one input; b, the truth table found by evaluating the
##     circuit gate by gate for all eight inputs.
##     Edit `gates` (and INPUT_ROW / row for the layout) to redraw another two-input-gate
##     realisation of a full adder (the truth-table check below is specific to a full adder).
## =========================================================================
INPUTS  <- c("A", "B", "Cin")
OUTPUTS <- c("S", "Cout")
INPUT_ROW <- c(A = 3, B = 1, Cin = -1)            # wire heights; a gate's pins are 2 apart
GATE_H <- 3                                        # gate height, same unit
gates <- data.frame(id   = c("XOR1", "AND1", "XOR2", "AND2", "OR1"),
                    type = c("XOR",  "AND",  "XOR",  "AND",  "OR"),
                    in1  = c("A",    "A",    "P",    "P",    "T"),
                    in2  = c("B",    "B",    "Cin",  "Cin",  "G"),
                    out  = c("P",    "G",    "S",    "T",    "Cout"),
                    row  = c(2, 7, 1, 5, 6))         # gate centre height (same unit)
HIGHLIGHT <- c(A = 1, B = 0, Cin = 1)               # the input whose wire values are shown
NAME <- c(A = "*A*", B = "*B*", Cin = paste0("*C*", md_sub("in")),
          S = "*S*", Cout = paste0("*C*", md_sub("out")))
ink <- nature_pal[["ink"]]; sig <- nature_pal[["blue"]]

## ---- logic depth (column) of every gate, then evaluate the circuit ---------------
level <- setNames(rep(0, length(INPUTS)), INPUTS); gates$depth <- NA
while (anyNA(gates$depth)) {
  ok <- is.na(gates$depth) & gates$in1 %in% names(level) & gates$in2 %in% names(level)
  if (!any(ok)) stop("D2F-E2005: ", "The circuit has a loop or an undriven wire.")
  for (k in which(ok)) {
    gates$depth[k] <- 1 + max(level[c(gates$in1[k], gates$in2[k])])
    level[gates$out[k]] <- gates$depth[k]
  }
}
tt <- expand.grid(Cin = 0:1, B = 0:1, A = 0:1)[, INPUTS]          # rows 000 ... 111
op <- list(AND = bitwAnd, OR = bitwOr, XOR = bitwXor)
for (k in order(gates$depth))
  tt[[gates$out[k]]] <- op[[gates$type[k]]](tt[[gates$in1[k]]], tt[[gates$in2[k]]])
# a full adder writes the number of 1s among its inputs in binary: Cout is the 2s bit
stopifnot(all(tt$A + tt$B + tt$Cin == 2 * tt$Cout + tt$S),
          all(tt$Cout == as.integer(tt$A + tt$B + tt$Cin >= 2)))   # majority function
hi <- which(tt$A == HIGHLIGHT[["A"]] & tt$B == HIGHLIGHT[["B"]] & tt$Cin == HIGHLIGHT[["Cin"]])
val <- unlist(tt[hi, ])                                            # value on every wire

## ---- sizes from the canvas: panel b (table) first, panel a gets the rest -----------
W <- 183; H <- 44; TOP <- 4.5; BOT <- 2         # TOP: band for the panel letters
MARGIN <- 5                                     # outer ink margin, the same for both panels
n_rows <- nrow(tt) + 1
rh <- min(4.2, (H - TOP - BOT) / n_rows)
tcol <- data.frame(key  = c("A", "B", "Cin", "Cout", "S", "n"),
                   head = c(NAME[c("A", "B", "Cin", "Cout", "S")],
                            "Number of 1s"),             # arithmetic sum A + B + Cin
                   w    = c(rep(6, 5), text_width_mm("Number of 1s", 7) + 3),
                   gap  = c(0, 0, 0, 2, 0, 2))      # extra space before a column group
tcol$x1 <- cumsum(tcol$gap + c(0, head(tcol$w, -1)))
tcol$xc <- tcol$x1 + tcol$w / 2
TW <- max(tcol$x1 + tcol$w); Wb <- TW + 2 * MARGIN; Wa <- W - Wb

rows_all <- c(INPUT_ROW, gates$row - GATE_H / 2, gates$row + GATE_H / 2)
h  <- min(4.2, (H - TOP - BOT) / diff(range(rows_all)))             # mm per row unit
Y  <- function(r) (BOT + H - TOP) / 2 + (r - mean(range(rows_all))) * h
gh <- GATE_H * h; bw <- 1.25 * gh; xg <- 0.13 * gh; dep <- 0.2 * gh

## ---- gate pins: the input whose wire is higher takes the upper pin --------------------
src_row <- c(INPUT_ROW, setNames(gates$row, gates$out))
sinks <- do.call(rbind, lapply(seq_len(nrow(gates)), function(k) {
  nets <- c(gates$in1[k], gates$in2[k])
  nets <- nets[order(-src_row[nets], nets)]
  data.frame(net = nets, gate = k, col = gates$depth[k], pin_row = gates$row[k] + c(1, -1))
}))
sinks$src <- src_row[sinks$net]
sinks$branch <- abs(sinks$pin_row - sinks$src) > 1e-9

## ---- columns left to right (relative x; shifted to centre later) ----------------------
ncol <- max(gates$depth)
lab_width <- function(nets) max(sapply(nets, function(n)          # name, subscript, " = 1"
  text_width_mm(substr(n, 1, 1), 7) + text_width_mm(substring(n, 2), 5.5) + text_width_mm(" = 1", 7)))
lab_l <- lab_width(INPUTS); lab_r <- lab_width(OUTPUTS)
place <- function(ch) {                # x of every column and branch for channel spacing ch
  x0 <- tip <- numeric(ncol); start <- 0; cx <- rep(NA, nrow(sinks))
  for (k in seq_len(ncol)) {
    b <- which(sinks$branch & sinks$col == k)
    if (length(b)) {                   # nested L-shapes, ordered by pin height alone, so that
      up <- sinks$pin_row[b] > sinks$src[b]   # a branch crosses another only where nets must cross
      b <- b[order(ifelse(up, -sinks$pin_row[b], sinks$pin_row[b]))]
      cx[b] <- start + seq_along(b) * ch
    }
    x0[k] <- start + max(length(b) + 1, 2) * ch +
      if (any(gates$type[gates$depth == k] == "XOR")) xg else 0
    tip[k] <- x0[k] + bw; start <- tip[k]
  }
  list(x0 = x0, tip = tip, cx = cx, x_out = tip[ncol] + 2 * ch,
       width = tip[ncol] + 2 * ch + lab_l + lab_r + 1.8)
}
w0 <- place(0)$width; w1 <- place(1)$width       # the width grows linearly with ch
ch <- min(1.1 * h, (Wa - 2 * MARGIN - w0) / (w1 - w0))   # fill panel a inside the margins
pl <- place(ch); off <- MARGIN + lab_l + 0.9     # left ink edge at MARGIN, as on the right
x_in <- off; x0 <- pl$x0 + off; tip <- pl$tip + off; x_out <- pl$x_out + off
sinks$cx <- pl$cx + off
gx <- x0[gates$depth]; gy <- Y(gates$row)

pin_x <- function(k, y) {              # where a wire meets the back of gate k
  t <- (y - (gy[k] - gh / 2)) / gh
  switch(gates$type[k], AND = gx[k], OR = gx[k] + 4 * dep * t * (1 - t),
         XOR = gx[k] - xg + 4 * dep * t * (1 - t))
}
bez <- function(px, py, n = 40) {      # Bezier curve through control points
  t <- seq(0, 1, length.out = n); m <- length(px) - 1
  B <- sapply(0:m, function(i) choose(m, i) * t^i * (1 - t)^(m - i))
  data.frame(x = as.vector(B %*% px), y = as.vector(B %*% py))
}
gate_shape <- function(k) {            # distinctive-shape symbols (IEEE Std 91-1984)
  x <- gx[k]; yc <- gy[k]; yt <- yc + gh / 2; yb <- yc - gh / 2
  if (gates$type[k] == "AND") {
    a <- seq(pi / 2, -pi / 2, length.out = 50); r <- gh / 2
    return(list(body = data.frame(x = c(x, x, x + bw - r + r * cos(a)), y = c(yb, yt, yc + r * sin(a)))))
  }
  back <- bez(c(x, x + 2 * dep, x), c(yb, yc, yt))
  body <- rbind(back, bez(c(x, x + 0.5 * bw, x + bw), c(yt, yt, yc))[-1, ],
                bez(c(x + bw, x + 0.5 * bw, x), c(yc, yb, yb))[-1, ])
  list(body = body, extra = if (gates$type[k] == "XOR") transform(back, x = x - xg))
}

## ---- route every wire: a horizontal trunk, orthogonal branches, dots at T-junctions ----
seg <- data.frame(net = character(), x1 = numeric(), y1 = numeric(), x2 = numeric(), y2 = numeric())
paths <- list(); dots <- data.frame(net = character(), x = numeric(), y = numeric())
add_seg <- function(net, x1, y1, x2, y2) seg[nrow(seg) + 1, ] <<- list(net, x1, y1, x2, y2)
for (net in c(INPUTS, gates$out)) {
  g <- match(net, gates$out)
  xs <- if (is.na(g)) x_in else tip[gates$depth[g]]; ys <- Y(src_row[[net]])
  s <- sinks[sinks$net == net, ]
  px <- vapply(seq_len(nrow(s)), function(i) pin_x(s$gate[i], Y(s$pin_row[i])), numeric(1))
  xe <- max(c(px[!s$branch], s$cx[s$branch], if (net %in% OUTPUTS) x_out))
  paths[[length(paths) + 1]] <- data.frame(net = net, x = c(xs, xe), y = ys, id = length(paths) + 1)
  add_seg(net, xs, ys, xe, ys)
  for (i in which(s$branch)) {
    py <- Y(s$pin_row[i])
    paths[[length(paths) + 1]] <- data.frame(net = net, x = c(s$cx[i], s$cx[i], px[i]),
                                             y = c(ys, py, py), id = length(paths) + 1)
    add_seg(net, s$cx[i], ys, s$cx[i], py); add_seg(net, s$cx[i], py, px[i], py)
    if (s$cx[i] < xe - 1e-6) dots[nrow(dots) + 1, ] <- list(net, s$cx[i], ys)
  }
}
wires <- do.call(rbind, paths); wires$on <- val[wires$net] == 1

## ---- checks on the drawing: crossings, overlaps, wires through gates ----------------
hz <- seg[abs(seg$y1 - seg$y2) < 1e-9, ]; vt <- seg[abs(seg$x1 - seg$x2) < 1e-9, ]
cross <- data.frame(x = numeric(), y = numeric())
for (i in seq_len(nrow(hz))) for (j in seq_len(nrow(vt))) {
  if (vt$x1[j] > min(hz$x1[i], hz$x2[i]) && vt$x1[j] < max(hz$x1[i], hz$x2[i]) &&
      hz$y1[i] > min(vt$y1[j], vt$y2[j]) && hz$y1[i] < max(vt$y1[j], vt$y2[j])) {
    if (hz$net[i] == vt$net[j]) {      # two parts of one net cross: they are connected, so mark it
      dots[nrow(dots) + 1, ] <- list(hz$net[i], vt$x1[j], hz$y1[i])
      message("Wire ", hz$net[i], " crosses itself; the crossing is drawn with a junction dot.")
    } else cross[nrow(cross) + 1, ] <- list(vt$x1[j], hz$y1[i])
  }
}
near <- function(a, b, d) any(outer(a$x, b$x, "-")^2 + outer(a$y, b$y, "-")^2 < d^2)
if (nrow(cross) && nrow(dots) && near(cross, dots, 1)) stop("D2F-E4003: ", "A wire crossing lands on a junction dot.")
same_line <- function(d, a, b) any(sapply(seq_len(nrow(d)), function(i) sapply(seq_len(nrow(d)), function(j)
  i < j && d$net[i] != d$net[j] && abs(d[[a]][i] - d[[a]][j]) < 0.8 &&
    min(pmax(d[[b]][i], d[[sub(1, 2, b)]][i]), pmax(d[[b]][j], d[[sub(1, 2, b)]][j])) >
    max(pmin(d[[b]][i], d[[sub(1, 2, b)]][i]), pmin(d[[b]][j], d[[sub(1, 2, b)]][j])))))
if (same_line(hz, "y1", "x1") || same_line(vt, "x1", "y1")) stop("D2F-E4003: ", "Two wires run on top of each other.")
for (k in seq_len(nrow(gates))) {      # gate core, with 0.5 mm clearance above and below
  cx1 <- gx[k] + 0.3 * bw; cx2 <- gx[k] + 0.9 * bw; cy1 <- gy[k] - gh / 2 - 0.5; cy2 <- gy[k] + gh / 2 + 0.5
  hit <- (pmax(seg$x1, seg$x2) > cx1 & pmin(seg$x1, seg$x2) < cx2 &
          pmax(seg$y1, seg$y2) > cy1 & pmin(seg$y1, seg$y2) < cy2)
  if (any(hit)) stop("D2F-E4003: ", "A wire runs through gate ", gates$id[k], ".")
}

## ---- names of the internal wires, just above their trunk where no wire or gate is -----
internal <- gates[!gates$out %in% OUTPUTS, ]
th_l <- 0.75 * NATURE$small_pt * 25.4 / 72                     # cap height of a 6 pt label (mm)
gate_box <- data.frame(x1 = gx - xg - 0.2, x2 = gx + bw + 0.2, y1 = gy - gh / 2 - 0.2, y2 = gy + gh / 2 + 0.2)
free <- function(b) {                  # b = x1, x2, y1, y2 (mm): no wire, gate, dot or label inside
  hit_h <- abs(seg$y1 - seg$y2) < 1e-9 & seg$y1 > b[3] & seg$y1 < b[4] &
    pmax(seg$x1, seg$x2) > b[1] & pmin(seg$x1, seg$x2) < b[2]
  hit_v <- abs(seg$x1 - seg$x2) < 1e-9 & seg$x1 > b[1] & seg$x1 < b[2] &
    pmax(seg$y1, seg$y2) > b[3] & pmin(seg$y1, seg$y2) < b[4]
  !any(hit_h | hit_v) && !any(gate_box$x1 < b[2] & gate_box$x2 > b[1] & gate_box$y1 < b[4] & gate_box$y2 > b[3]) &&
    !any(dots$x + 0.6 > b[1] & dots$x - 0.6 < b[2] & dots$y + 0.6 > b[3] & dots$y - 0.6 < b[4]) &&
    !any(wire_lab$x1 < b[2] & wire_lab$x2 > b[1] & wire_lab$y1 < b[4] & wire_lab$y2 > b[3]) &&
    b[3] > BOT && b[4] < H - TOP
}
wire_lab <- data.frame(net = character(), label = character(), x = numeric(), y = numeric(),
                       x1 = numeric(), x2 = numeric(), y1 = numeric(), y2 = numeric())
for (net in internal$out) {
  t <- seg[seg$net == net & abs(seg$y1 - seg$y2) < 1e-9 & abs(seg$y1 - Y(src_row[[net]])) < 1e-9, ][1, ]
  lab <- if (nchar(net) == 1) paste0("*", net, "*") else paste0("*", substr(net, 1, 1), "*", md_sub(substring(net, 2)))
  tw <- text_width_mm(net, NATURE$small_pt) + 0.3
  done <- FALSE
  for (side in c(1, -1)) for (cx_l in seq(min(t$x1, t$x2) + 0.6 + tw / 2, max(t$x1, t$x2) - 0.6 - tw / 2, by = 0.25)) {
    cy_l <- t$y1 + side * (0.45 + th_l / 2)
    b <- c(cx_l - tw / 2 - 0.25, cx_l + tw / 2 + 0.25, cy_l - th_l / 2 - 0.25, cy_l + th_l / 2 + 0.25)
    if (!done && free(b)) {
      wire_lab[nrow(wire_lab) + 1, ] <- list(net, lab, cx_l, cy_l, b[1], b[2], b[3], b[4]); done <- TRUE
    }
  }
  if (!done) message("No free space to label wire ", net, "; the legend names it by its gate.")
}

## ---- draw panel a (circuit) and panel b (truth table) --------------------------------
draw_circuit <- function() {
  L <- list()
  for (on in c(FALSE, TRUE)) for (i in unique(wires$id[wires$on == on])) {
    w <- wires[wires$id == i, ]
    L[[length(L) + 1]] <- annotate("path", x = w$x, y = w$y, colour = if (on) sig else ink,
                                   linewidth = pt_line(if (on) 1 else 0.5), linejoin = "mitre")
  }
  for (k in seq_len(nrow(gates))) {
    s <- gate_shape(k)
    L[[length(L) + 1]] <- annotate("polygon", x = s$body$x, y = s$body$y, fill = "white",
                                   colour = ink, linewidth = pt_line(0.5))
    if (!is.null(s$extra))
      L[[length(L) + 1]] <- annotate("path", x = s$extra$x, y = s$extra$y, colour = ink,
                                     linewidth = pt_line(0.5))
  }
  for (i in seq_len(nrow(dots))) {
    on <- val[[dots$net[i]]] == 1
    d <- circle_df(dots$x[i], dots$y[i], 0.6, n = 36)
    L[[length(L) + 1]] <- annotate("polygon", x = d$x, y = d$y, fill = if (on) sig else ink, colour = NA)
  }
  if (nrow(wire_lab)) L[[length(L) + 1]] <- mm_rich(wire_lab$x, wire_lab$y, wire_lab$label, pt = NATURE$small_pt)
  c(L, list(
    mm_rich(x_in - 0.9, Y(INPUT_ROW[INPUTS]), paste0(NAME[INPUTS], " = ", val[INPUTS]), hjust = 1),
    mm_rich(x_out + 0.9, Y(src_row[OUTPUTS]), paste0(NAME[OUTPUTS], " = ", val[OUTPUTS]), hjust = 0)))
}
draw_table <- function() {
  tx <- Wa + (Wb - TW) / 2; ttop <- (BOT + H - TOP) / 2 + n_rows * rh / 2
  yr <- ttop - rh * (seq_len(n_rows) - 0.5)                 # header, then rows 1..8
  body <- cbind(as.matrix(tt[, c("A", "B", "Cin", "Cout", "S")]), n = tt$A + tt$B + tt$Cin)
  cells <- expand.grid(r = seq_len(nrow(tt)), c = seq_len(ncol(body)))
  rule <- function(y, pt) annotate("segment", x = tx, xend = tx + TW, y = y, yend = y,
                                   colour = ink, linewidth = pt_line(pt))
  sep <- tx + tcol$x1[tcol$gap > 0] - tcol$gap[tcol$gap > 0] / 2
  list(
    annotate("rect", xmin = tx, xmax = tx + TW, ymin = yr[hi + 1] - rh / 2, ymax = yr[hi + 1] + rh / 2,
             fill = tint(sig, 0.7), colour = NA),
    rule(ttop, 0.5), rule(ttop - rh, 0.25), rule(ttop - n_rows * rh, 0.5),
    annotate("segment", x = sep, xend = sep, y = ttop - rh, yend = ttop - n_rows * rh,
             colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.25)),
    mm_rich(tx + tcol$xc, yr[1], tcol$head),
    mm_text(tx + tcol$xc[cells$c], yr[cells$r + 1], body[cbind(cells$r, cells$c)]))
}
fig_adder <- nature_canvas(W, H) + draw_circuit() + draw_table() +
  mm_text(c(0.5, Wa + 0.5), H - 0.5, c("a", "b"), pt = NATURE$tag_pt, fontface = "bold",
          hjust = 0, vjust = 1)

nature_check(fig_adder, W, H)
save_nature(fig_adder, "fig_logic_circuit", W, H)
src_file <- function(suffix) file.path("nature_figures", paste0("fig_logic_circuit_source_data", suffix, ".csv"))
write_source(data.frame(tt, number_of_1s = tt$A + tt$B + tt$Cin, highlighted = seq_len(nrow(tt)) == hi),
             src_file(""))
# circuit structure: the gates, every connection (netlist) and every drawn wire segment
write_source(data.frame(gates[, c("id", "type", "in1", "in2", "out", "depth")],
                        back_x_mm = round(gx, 2), centre_y_mm = round(gy, 2)), src_file("_gates"))
driver <- function(net) ifelse(net %in% INPUTS, paste("input", net), gates$id[match(net, gates$out)])
netlist <- rbind(
  data.frame(net = sinks$net, from = driver(sinks$net), to = gates$id[sinks$gate],
             to_pin = ifelse(sinks$pin_row > gates$row[sinks$gate], "upper", "lower")),
  data.frame(net = OUTPUTS, from = driver(OUTPUTS), to = paste("output", OUTPUTS), to_pin = NA))
netlist$value_highlighted <- val[netlist$net]
write_source(netlist, src_file("_netlist"))
seg_out <- seg; seg_out[, -1] <- round(seg_out[, -1], 2)
names(seg_out)[-1] <- paste0(names(seg_out)[-1], "_mm")
seg_out$junction_dot_at_start <- paste(seg$net, seg$x1, seg$y1) %in% paste(dots$net, dots$x, dots$y) &
  abs(seg$x1 - seg$x2) < 1e-9
seg_out$value_highlighted <- val[seg$net]
write_source(seg_out, src_file("_wire_segments"))
if (nrow(wire_lab)) write_source(data.frame(net = wire_lab$net, x_mm = round(wire_lab$x, 2), y_mm = round(wire_lab$y, 2)),
                                 src_file("_wire_labels"))
if (nrow(cross)) write_source(data.frame(x_mm = round(cross$x, 2), y_mm = round(cross$y, 2)), src_file("_crossings"))

sub_t <- function(s) sub("Cin", "C_in", sub("Cout", "C_out", s))
num_word <- function(n) if (n <= 10) c("one", "two", "three", "four", "five", "six", "seven",
                                       "eight", "nine", "ten")[n] else as.character(n)
and_list <- function(x) if (length(x) < 2) x else paste(paste(head(x, -1), collapse = ", "), "and", tail(x, 1))
shape_txt <- function(type, n) {       # how each gate type looks, from the types present
  one <- c(AND = "D-shaped symbol is an AND gate", OR = "pointed shield is an OR gate",
           XOR = "shield with a second curved back is an exclusive-OR (XOR) gate")
  many <- c(AND = "D-shaped symbols are AND gates", OR = "pointed shields are OR gates",
            XOR = "shields with a second curved back are exclusive-OR (XOR) gates")
  if (n == 1) paste("the", one[[type]]) else paste("the", num_word(n), many[[type]])
}
n_type <- table(gates$type)
wire_txt <- ifelse(internal$out %in% wire_lab$net, sprintf("%s = %s %s %s", internal$out, sub_t(internal$in1),
                   internal$type, sub_t(internal$in2)),
                   sprintf("the output of %s (%s %s %s)", internal$id, sub_t(internal$in1), internal$type, sub_t(internal$in2)))
write_text(paste0("Fig. | A full adder built from ", num_word(nrow(gates)), " logic gates. a, Gate-level ",
  "circuit with inputs A, B and carry-in C_in and outputs sum S and carry-out C_out, drawn with ",
  "distinctive-shape symbols: ", and_list(mapply(shape_txt, names(n_type), as.integer(n_type))), ". ",
  "The internal wires", if (nrow(wire_lab)) " (named beside their wire)", " carry ", and_list(wire_txt),
  ". Dots mark points where a wire branches; ",
  if (nrow(cross) == 0) "no wires cross. " else if (nrow(cross) == 1) "the one place where wires cross without a dot is not a connection. "
  else paste0("the ", num_word(nrow(cross)), " places where wires cross without a dot are not connections. "),
  "Thick blue wires carry 1 and thin black ",
  "wires carry 0 for the input ", paste(sprintf("%s = %d", sub_t(INPUTS), val[INPUTS]), collapse = ", "),
  " (shaded row in b), which gives ", paste(sprintf("%s = %d", sub_t(OUTPUTS), val[OUTPUTS]), collapse = " and "),
  ". b, Truth table found by evaluating the circuit gate by gate for all ", nrow(tt), " inputs. The last ",
  "column is the number of inputs equal to 1 (the arithmetic sum A + B + C_in, not a Boolean OR); in every ",
  "row it equals 2C_out + S, so C_out and S are its two binary digits."),
  file.path("nature_figures", "fig_logic_circuit_legend.txt"))
if (interactive()) print(fig_adder)
