## =========================================================================
##  5. The figure: product-rule counting with slots: each position of a code,
##     the set it draws from, the choices left once the earlier positions are
##     filled, the product, and a decision tree for the first two positions
##     (89 mm wide; 43 mm tall for the example)
##     Message: a 4-character code that starts with a letter, continues with
##     digits and never repeats a symbol can be made in 26 x 10 x 9 x 8 = 18,720
##     ways, because every position has a fixed number of choices.
##     The script computes the choices from the sets and the no-repeat rule,
##     picks a filling order for which the product rule holds (or stops and says
##     why none exists), and checks the product by listing every code.
##     Edit SYMBOLS, SLOTS and NO_REPEATS to redraw.
## =========================================================================
SYMBOLS <- list(                           # the sets the positions draw from: name = its symbols
  Letter = LETTERS,
  Digit  = as.character(0:9))
SLOTS <- c("Letter", "Digit", "Digit", "Digit")   # the set of each position, left to right
NO_REPEATS <- TRUE                         # TRUE: no symbol appears twice in one code
ITEM <- "code"                             # what is counted (singular), for the labels
ITEM_PLURAL <- NULL                        # its plural; NULL: English rule (box -> boxes, key -> keys)
SHOW_TREE <- TRUE                          # decision tree for the first two positions filled
WIDTH_MM <- 89                             # Nature: 89 (single column) or 183 (double column) for many
                                           # slots; document mode: any width up to 110 (prints x 1.5)
# Homework or report size: TARGET <- "document" above the kit (or here) prints the figure
# with 8-11 pt text and every length x 1.5; without it the figure is drawn for Nature.

if (!is.list(SYMBOLS) || is.null(names(SYMBOLS)) || any(!nzchar(names(SYMBOLS))) || anyDuplicated(names(SYMBOLS)))
  stop("D2F-E1001: ", "SYMBOLS must be a list with one name per set, e.g. list(Letter = LETTERS, Digit = as.character(0:9)).")
for (set_nm in names(SYMBOLS)) {             # a symbol listed twice is counted once: say so
  set_s <- as.character(SYMBOLS[[set_nm]]); set_dup <- unique(set_s[duplicated(set_s)])
  if (length(set_dup)) message(sprintf("Set %s lists %s more than once; each symbol is counted once (%d symbols).",
                                       set_nm, paste(set_dup, collapse = ", "), length(unique(set_s))))
}
SYMBOLS <- lapply(SYMBOLS, function(s) unique(as.character(s)))
if (!is.character(ITEM) || length(ITEM) != 1 || is.na(ITEM) || !nzchar(ITEM))
  stop("D2F-E1001: ", 'ITEM must be one word or phrase for what is counted, e.g. ITEM <- "code".')
if (is.null(ITEM_PLURAL))
  ITEM_PLURAL <- if (grepl("(s|x|z|ch|sh)$", ITEM)) paste0(ITEM, "es") else
    if (grepl("[^aeiou]y$", ITEM)) sub("y$", "ies", ITEM) else paste0(ITEM, "s")
if (!is.character(ITEM_PLURAL) || length(ITEM_PLURAL) != 1 || is.na(ITEM_PLURAL) || !nzchar(ITEM_PLURAL))
  stop("D2F-E1001: ", 'ITEM_PLURAL must be the plural of ITEM, e.g. ITEM_PLURAL <- "codes", or NULL.')
if (any(lengths(SYMBOLS) == 0)) stop("D2F-E3001: ", "Every set in SYMBOLS needs at least one symbol.")
if (!is.character(SLOTS) || length(SLOTS) < 1 || anyNA(SLOTS))
  stop("D2F-E1001: ", 'SLOTS must give the set of each position, e.g. c("Letter", "Digit", "Digit").')
bad <- setdiff(SLOTS, names(SYMBOLS))
if (length(bad)) stop("D2F-E1001: ", "SLOTS uses sets that SYMBOLS does not define: ", paste(bad, collapse = ", "))
# widths: Nature 89 or 183 mm; document mode any design width that prints within the text
# width (DOC_WIDTH_MM, default 165 mm: designs up to 110 mm). W_MAX is the widest allowed.
spec_now <- fig_spec(); doc_mode <- spec_now$target == "document"
W_MAX <- if (doc_mode) floor(spec_now$max_width_mm / spec_now$zoom) else max(NATURE$width_mm)
if (doc_mode) {
  if (!is.numeric(WIDTH_MM) || length(WIDTH_MM) != 1 || is.na(WIDTH_MM) || WIDTH_MM <= 0)
    stop("D2F-E1001: ", sprintf("WIDTH_MM must be one number, the design width in mm (in document mode up to %g).", W_MAX))
  if (WIDTH_MM > W_MAX)
    stop("D2F-E4003: ", sprintf(paste0("In document mode a %g mm design prints %g mm wide (x %g), more than the %g mm text ",
                        "width (DOC_WIDTH_MM): use WIDTH_MM <- %g (any width up to %g mm works)."),
                 WIDTH_MM, WIDTH_MM * spec_now$zoom, spec_now$zoom, spec_now$max_width_mm, W_MAX, W_MAX))
} else if (!is.numeric(WIDTH_MM) || length(WIDTH_MM) != 1 || !WIDTH_MM %in% NATURE$width_mm)
  stop("D2F-E1001: ", "WIDTH_MM must be 89 or 183 (with TARGET <- \"document\": any width up to ",
       floor(DOC$width_mm / DOC$scale), ").")
k <- length(SLOTS); A <- SYMBOLS[SLOTS]; size <- lengths(A)

## ---- a filling order in which every position has a fixed number of choices --------
# With no repeats, the symbols already used that fall in set B depend only on the order
# when every set filled earlier is inside B or disjoint from it. Any order works if that
# holds for every pair; otherwise smaller sets go first (enough when sets are nested or
# disjoint); if two sets overlap partly, no order works and the count needs cases.
inside <- function(a, b) all(a %in% b)
partly <- function(a, b) any(a %in% b) && !inside(a, b)
clash_in <- function(ord) {
  for (x in seq_along(ord)[-1]) for (y in seq_len(x - 1))
    if (partly(A[[ord[y]]], A[[ord[x]]])) return(c(ord[y], ord[x]))
  NULL
}
fill <- seq_len(k)
if (NO_REPEATS && !is.null(clash_in(fill))) {
  fill <- order(size, seq_len(k))
  cl <- sort(clash_in(fill))
  if (length(cl))
    stop("D2F-E1001: ", sprintf(paste0("The product rule does not apply directly: position %d (%s) and position %d (%s) share some ",
                        "symbols but neither set contains the other, so with no repeats the choices for one depend on ",
                        "the symbol chosen for the other, whatever the order. Split the count into cases (for example ",
                        "by whether position %d uses one of the shared symbols) and draw each case."),
                 cl[1], SLOTS[cl[1]], cl[2], SLOTS[cl[2]], cl[1]))
}
reordered <- !identical(fill, seq_len(k))
used <- integer(k); choices <- integer(k)
for (x in seq_len(k)) {
  i <- fill[x]
  used[i] <- if (NO_REPEATS) sum(vapply(fill[seq_len(x - 1)], function(j) inside(A[[j]], A[[i]]), TRUE)) else 0L
  choices[i] <- max(0L, size[i] - used[i])
}
total <- prod(as.numeric(choices[fill]))                # for comparisons; printed exactly below
exact_prod <- function(v) {                             # exact product as a decimal string
  d <- 1                                                # digits, least significant first
  for (m in v) {
    d <- d * m; carry <- 0
    for (i in seq_along(d)) { x <- d[i] + carry; d[i] <- x %% 10; carry <- x %/% 10 }
    while (carry > 0) { d <- c(d, carry %% 10); carry <- carry %/% 10 }
  }
  d <- rev(d); if (all(d == 0)) "0" else paste(d[cumsum(d != 0) > 0], collapse = "")
}
total_str <- exact_prod(choices[fill])
commas <- function(s) gsub("(\\d)(?=(\\d{3})+$)", "\\1,", s, perl = TRUE)
big <- function(v) commas(format(v, scientific = FALSE, trim = TRUE))
total_txt <- commas(total_str)

## ---- check: list every code, position by position from the left -------------------
codes <- matrix(character(0), nrow = 1, ncol = 0); listed <- NA
for (i in seq_len(k)) {
  if (as.numeric(nrow(codes)) * size[i] > 2e6) { codes <- NULL; break }   # in doubles: no integer overflow
  rr <- codes[rep(seq_len(nrow(codes)), each = size[i]), , drop = FALSE]
  nw <- rep(A[[i]], times = nrow(codes))
  keep <- if (NO_REPEATS && ncol(rr) > 0) rowSums(rr == nw) == 0 else rep(TRUE, length(nw))
  codes <- cbind(rr, nw)[keep, , drop = FALSE]
}
if (!is.null(codes)) {
  listed <- nrow(codes)
  if (listed != total) stop("D2F-E9002: ", "Listing the codes gives ", listed, ", not the product ", total, ".")
}
cat(sprintf("Product rule: %s%s %s%s.\n", if (k > 1) paste0(paste(choices[fill], collapse = " x "), " = ") else "",
            total_txt, if (total == 1) ITEM else ITEM_PLURAL,
            if (is.na(listed)) " (too many to list; not checked by listing)" else " (checked by listing)"))

## ---- table layout (columns = positions, left to right) ------------------------------
ink <- nature_pal[["ink"]]; signal <- nature_pal[["blue"]]
W <- WIDTH_MM; EDGE <- 1.5; GAP <- 2.5; PT <- NATURE$text_pt; PT_S <- NATURE$small_pt
ordinal <- function(n) paste0(n, ifelse(n %% 100 %in% 11:13, "th",
                                        c("th", "st", "nd", "rd", rep("th", 6))[n %% 10 + 1]))
ITEMS <- paste0(toupper(substr(ITEM_PLURAL, 1, 1)), substring(ITEM_PLURAL, 2))
tab_rows <- c("Position", "Set", "Set size", if (NO_REPEATS) "Used before", if (reordered) "Filled", "Choices")
lab_tree <- if (SHOW_TREE) paste("Position", fill[seq_len(min(2, k))]) else character()
lab_w <- max(text_width_mm(c(tab_rows, ITEMS, lab_tree), PT_S))
box_w <- max(5.5, text_width_mm(big(max(choices)), PT) + 2.4)
col_w <- max(box_w, text_width_mm(SLOTS, PT_S) + 0.8, text_width_mm(big(size), PT_S))
avail <- W - 2 * EDGE - lab_w - GAP
XG <- if (k > 1) min(4.2, max(3.2, (avail - k * col_w) / (k - 1))) else 0   # column gap, holds the x sign
tab_w <- k * col_w + (k - 1) * XG
if (tab_w > avail)
  stop("D2F-E1001: ", sprintf("%d positions do not fit in a %g mm wide figure: use %sfewer positions or shorter set names.",
               k, W, if (W < W_MAX) sprintf("WIDTH_MM <- %g, ", W_MAX) else ""))
times <- " \u00d7 "
prod_txt <- if (k == 1) total_txt else paste0(paste(big(choices[fill]), collapse = times), " = ", total_txt)
prod_pt <- if (text_width_mm(prod_txt, PT) <= avail) PT else PT_S
if (text_width_mm(prod_txt, prod_pt) > avail) {          # long products: equal factors as powers
  rl <- rle(choices[fill])
  prod_txt <- paste0(paste0(big(rl$values), ifelse(rl$lengths > 1, md_sup(rl$lengths), ""), collapse = times),
                     " = ", total_txt)
  if (text_width_mm(gsub("<[^>]+>", "", prod_txt), prod_pt) > avail)
    stop("D2F-E4003: ", "The product does not fit: ", if (W < W_MAX) sprintf("use WIDTH_MM <- %g.", W_MAX) else "use fewer positions.")
}

## ---- decision tree for the first two positions filled ------------------------------
# Branches shown: all when there are few, else the first two, an ellipsis and the last.
# Nodes are circles (radius R_N); a symbol too long for one gets a pill of the same height.
R_N <- 1.7; SP <- 0.9; GG <- 2.2; DY <- 6.5
node_pt <- PT
node_hw <- function(s) pmax(R_N, text_width_mm(s, node_pt) / 2 + 0.6)   # half-width of a node
ell <- "\u2026"; ell_w <- text_width_mm(ell, PT_S) + 0.8
show_tree <- SHOW_TREE && total > 0
if (SHOW_TREE && total == 0) message("SHOW_TREE: there are no ", ITEM_PLURAL, ", so no tree is drawn.")
has2 <- k >= 2
pick <- function(v, thr, head = 2) if (length(v) <= thr) as.list(v) else c(as.list(v[seq_len(head)]), NA, v[length(v)])
kids_of <- function(s) if (NO_REPEATS) setdiff(A[[fill[2]]], s) else A[[fill[2]]]
build_tree <- function(thr, head2 = 2) {                 # head2: branches drawn before the ellipsis
  l1 <- pick(A[[fill[1]]], thr); g <- list()
  for (j in seq_along(l1)) {
    s <- l1[[j]]
    kids <- if (has2 && !is.na(s)) pick(kids_of(s), thr, head2) else list()
    kw <- vapply(kids, function(z) if (is.na(z)) ell_w else 2 * node_hw(z), 1)
    inner <- if (length(kids)) sum(kw) + SP * (length(kids) - 1) else 0
    g[[j]] <- list(sym = s, kids = kids, kw = kw, inner = inner,
                   w = if (is.na(s)) ell_w else max(2 * node_hw(s), inner))
  }
  gap <- if (has2) GG else SP
  list(groups = g, w = sum(vapply(g, `[[`, 1, "w")) + gap * (length(g) - 1), gap = gap, head2 = head2,
       cut1 = any(is.na(unlist(l1))), cut2 = any(is.na(unlist(lapply(g, `[[`, "kids")))))
}
if (show_tree) {
  n1 <- as.numeric(choices[fill[1]]); n2 <- if (has2) as.numeric(choices[fill[2]]) else NA   # n1 x n2 may pass 2^31
  right_lab <- c(big(n1), if (has2) paste0(big(n1), times, big(n2), " = ", big(n1 * n2)))
  right_w <- max(text_width_mm(right_lab, PT_S))
  tree_avail <- avail - right_w - 2.5
  all_lab <- unlist(lapply(build_tree(4)$groups, function(g) c(g$sym, unlist(g$kids))))
  all_lab <- all_lab[!is.na(all_lab)]
  node_pt <- if (max(text_width_mm(all_lab, PT)) <= 2 * R_N - 1) PT else PT_S   # long symbols: 6 pt
  tr <- build_tree(4)
  if (tr$w > tree_avail) tr <- build_tree(3)
  if (tr$w > tree_avail) tr <- build_tree(3, head2 = 1)
  if (tr$w > tree_avail) stop("D2F-E4003: ", "The decision tree does not fit: set SHOW_TREE <- FALSE",
                              if (W < W_MAX) sprintf(" or WIDTH_MM <- %g", W_MAX), ".")
}

## ---- positions on the canvas ---------------------------------------------------------
CW <- max(tab_w, text_width_mm(gsub("<[^>]+>", "", prod_txt), prod_pt), if (show_tree) tr$w + 2.5 + right_w else 0)
M <- (W - lab_w - GAP - CW) / 2                          # equal side margins
x0 <- M + lab_w + GAP
xc <- function(i) x0 + col_w / 2 + (i - 1) * (col_w + XG)
BOX_H <- 5; PITCH <- 3.0
t_rows <- EDGE + 1.1 + PITCH * (seq_along(tab_rows[-length(tab_rows)]) - 1)
t_box <- max(t_rows) + 1.1 + 1.0 + BOX_H / 2
t_prod <- t_box + BOX_H / 2 + 3.0
if (show_tree) {
  t_root <- t_prod + 4.2; t_l1 <- t_root + DY; t_l2 <- t_l1 + DY
  H <- ceiling((if (has2) t_l2 else t_l1) + R_N + EDGE)
} else H <- ceiling(t_prod + 1.6 + EDGE)
yt <- function(t) H - t

row_vals <- list(as.character(seq_len(k)), SLOTS, big(size))
if (NO_REPEATS) row_vals <- c(row_vals, list(as.character(used)))
if (reordered) row_vals <- c(row_vals, list(ordinal(match(seq_len(k), fill))))
tab_txt <- do.call(rbind, lapply(seq_along(row_vals), function(r)
  data.frame(x = xc(seq_len(k)), t = t_rows[r], label = row_vals[[r]])))
boxes <- round_boxes(xc(seq_len(k)), rep(yt(t_box), k), box_w, BOX_H, r = 0.7)

fig_slots <- nature_canvas(W, H) +
  geom_polygon(data = boxes, aes(x, y, group = id), fill = tint(signal, 0.8), colour = ink,
               linewidth = pt_line(0.5)) +
  mm_text(M, yt(c(t_rows, t_box, t_prod)), c(tab_rows, ITEMS), pt = PT_S, hjust = 0) +
  mm_text(tab_txt$x, yt(tab_txt$t), tab_txt$label, pt = PT_S) +
  mm_text(xc(seq_len(k)), yt(t_box), big(choices), pt = PT) +
  mm_rich(x0, yt(t_prod), prod_txt, pt = prod_pt, hjust = 0)
# x signs between the boxes only when the positions are filled left to right; when they are
# reordered the product line below gives the factors in fill order (one order per figure)
if (k > 1 && !reordered)
  fig_slots <- fig_slots + mm_text(xc(seq_len(k - 1)) + (col_w + XG) / 2, yt(t_box), "\u00d7", pt = PT)

tree_nodes <- NULL; tree_edges <- NULL
if (show_tree) {
  xl <- x0 + (CW - 2.5 - right_w - tr$w) / 2            # tree centred left of its count labels
  l1 <- data.frame(); l2 <- data.frame()
  for (g in tr$groups) {
    l1 <- rbind(l1, data.frame(x = xl + g$w / 2, sym = g$sym))
    if (length(g$kids)) {
      kx <- xl + (g$w - g$inner) / 2 + cumsum(g$kw + SP) - SP - g$kw / 2
      l2 <- rbind(l2, data.frame(x = kx, sym = unlist(g$kids), parent = g$sym))
    }
    xl <- xl + g$w + tr$gap
  }
  root <- c(x = mean(range(l1$x)), y = yt(t_root))
  y1 <- yt(t_l1); y2 <- yt(t_l2); R0 <- 0.6
  pill_t <- function(ux, uy, hw, hh) {                 # centre to outline of a pill, along (ux, uy)
    c0 <- pmax(hw - hh, 0); t <- hh / pmax(abs(uy), 1e-9); b <- abs(ux) * c0
    ifelse(abs(t * ux) > c0, b + sqrt(pmax(b^2 - c0^2 + hh^2, 0)), t)
  }
  seg <- function(xa, ya, xb, yb, hwa, hwb, hha = R_N) {  # straight edge trimmed at both outlines
    d <- sqrt((xb - xa)^2 + (yb - ya)^2); ux <- (xb - xa) / d; uy <- (yb - ya) / d
    ta <- pill_t(ux, uy, hwa, hha); tb <- pill_t(ux, uy, hwb, R_N)
    data.frame(x = xa + ta * ux, y = ya + ta * uy, xend = xb - tb * ux, yend = yb - tb * uy)
  }
  n1d <- l1[!is.na(l1$sym), ]
  e1 <- seg(root[["x"]], root[["y"]], n1d$x, y1, R0, node_hw(n1d$sym), hha = R0)
  e2 <- if (nrow(l2)) { n2d <- l2[!is.na(l2$sym), ]
    par <- match(n2d$parent, n1d$sym)
    seg(n1d$x[par], y1, n2d$x, y2, node_hw(n1d$sym[par]), node_hw(n2d$sym)) } else NULL
  edges <- rbind(e1, e2)
  tree_nodes <- rbind(data.frame(level = 1, x = n1d$x, y = y1, sym = n1d$sym, parent = ""),
                      if (nrow(l2)) data.frame(level = 2, x = n2d$x, y = y2, sym = n2d$sym, parent = n2d$parent))
  circ <- round_boxes(tree_nodes$x, tree_nodes$y, 2 * node_hw(tree_nodes$sym), 2 * R_N, r = R_N, n = 18)
  dots <- rbind(if (any(is.na(l1$sym))) data.frame(x = l1$x[is.na(l1$sym)], y = y1),
                if (nrow(l2) && any(is.na(l2$sym))) data.frame(x = l2$x[is.na(l2$sym)], y = y2))
  x_right <- x0 + CW - right_w
  fig_slots <- fig_slots +
    annotate("segment", x = edges$x, y = edges$y, xend = edges$xend, yend = edges$yend,
             colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.5)) +
    annotate("polygon", x = circle_df(root[["x"]], root[["y"]], R0)$x, y = circle_df(root[["x"]], root[["y"]], R0)$y,
             fill = ink, colour = NA) +
    geom_polygon(data = circ, aes(x, y, group = id), fill = "white", colour = ink, linewidth = pt_line(0.5)) +
    mm_text(tree_nodes$x, tree_nodes$y, tree_nodes$sym, pt = node_pt) +
    mm_text(M, c(y1, if (has2) y2), lab_tree, pt = PT_S, hjust = 0) +
    mm_rich(x_right, c(y1, if (has2) y2), right_lab, pt = PT_S, hjust = 0)
  if (!is.null(dots)) fig_slots <- fig_slots + mm_text(dots$x, dots$y, ell, pt = PT_S)
}

nature_check(fig_slots, W, H)
save_nature(fig_slots, "fig_slot_counting", W, H)
write_source(data.frame(position = seq_len(k), set = SLOTS, set_size = size,
                        symbols = vapply(A, paste, "", collapse = " "), fill_order = match(seq_len(k), fill),
                        used_before = used, choices = choices),
             file.path("nature_figures", "fig_slot_counting_source_data.csv"))
write_source(data.frame(factors_in_fill_order = paste(choices[fill], collapse = " x "), total = total_str,
                        total_by_listing = if (is.na(listed)) NA else format(listed, scientific = FALSE), no_repeats = NO_REPEATS),
             file.path("nature_figures", "fig_slot_counting_source_data_count.csv"))
if (!is.null(tree_nodes))
  write_source(tree_nodes[, c("level", "sym", "parent")],
               file.path("nature_figures", "fig_slot_counting_source_data_tree.csv"))

## ---- legend --------------------------------------------------------------------------
ndash <- "\u2013"
runs <- rle(SLOTS); ends <- cumsum(runs$lengths); starts <- ends - runs$lengths + 1
pos_txt <- paste0(ifelse(runs$lengths == 1, paste("position", starts), paste0("positions ", starts, ndash, ends)),
                  " from ", ifelse(seq_along(starts) == 1, "the set ", ""), runs$values, " (", size[starts], ifelse(size[starts] == 1, " symbol)", " symbols)"))
pos_txt <- if (length(pos_txt) == 1) pos_txt else
  paste0(paste(pos_txt[-length(pos_txt)], collapse = ", "), " and ", pos_txt[length(pos_txt)])
item_pl <- ITEM_PLURAL
legend <- paste0("Fig. | Product rule: ", total_txt, " ", if (total == 1) ITEM else item_pl, " of length ", k,
  " with ", pos_txt, if (NO_REPEATS) ", no symbol used twice" else ", symbols may repeat", ". ",
  "Columns are the positions, left to right; boxes give the number of choices for each position ",
  if (NO_REPEATS) "once the positions filled before it are fixed: the size of its set minus the symbols of that set already used (row Used before). " else
    "(the size of its set). ",
  if (reordered) paste0("The positions are filled in the order ", paste(fill, collapse = ", "),
                        " (row Filled, smaller sets first), the order in which every position has the same number of choices whatever was chosen before. ") else "",
  if (k == 1) paste0("With one position, the count is its number of choices, ", total_txt) else paste0(
    "As each count is the same whatever was chosen earlier, the counts multiply: ",
    paste(big(choices[fill]), collapse = " \u00d7 "), " = ", total_txt),
  if (total == 0) paste0("; position ", fill[which(choices[fill] == 0)[1]], " has no symbol left. ") else
    if (is.na(listed)) " (too many to list one by one). " else paste0(" (checked by listing every ", ITEM, "). "),
  if (show_tree) paste0("Bottom, the decision tree for position", if (has2) paste0("s ", fill[1], " and ", fill[2]) else paste0(" ", fill[1]),
    ": each path down from the black dot is one choice of ", if (has2) "these symbols" else "this symbol", "; ",
    if (tr$cut1 && tr$cut2 && tr$head2 == 1) paste0("where there are many branches only the first two and the last are ",
                       "drawn on the upper level, and the first and the last on the lower (", ell, " marks the rest). ") else
    if (tr$cut1 || tr$cut2) paste0("where there are many branches only the first ",
                       if (!tr$cut1 && tr$head2 == 1) "and the" else "two and the", " last are drawn (", ell,
                       " marks the rest). ") else "every branch is drawn. ",
    "Right, the number of nodes on each level: ", big(n1), if (has2) paste0(", then ", big(n2), " below each of them, ",
    big(n1 * n2), " in all"), ".") else "")
write_text(legend, file.path("nature_figures", "fig_slot_counting_legend.txt"))
if (interactive()) print(fig_slots)
