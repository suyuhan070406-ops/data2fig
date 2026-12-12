## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Overlap of several sets (UpSet plot): bars give the size of each exact combination
##  (intersection), the dot matrix below shows which sets make it up, and bars on the left
##  give each set's total. Readable for 3 to 8 sets, where Venn diagrams fail.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = built-in demo: complications in 929 patients of a
                     # colon-cancer trial (survival::colon, Moertel et al. 1990)
## Your CSV: one row per item (patient, gene, sample), one 0/1 column per set (1 = in the set)
SET_COLS  <- c("obstruct", "perfor", "adhere", "node4")   # 2 to 8 set columns
SET_NAMES <- NULL          # names for the sets, same order, e.g. c("Obstruction", "Perforation"); NULL = column names
MAX_BARS  <- 20            # at most this many combinations are drawn (the largest); the rest are summed in the legend
ITEM_NOUN <- NULL          # what one row is, plural, e.g. "genes"; NULL = "items"
SHOW_EMPTY <- FALSE        # TRUE: also show the items in none of the sets

## =========================================================================
##  5. The figure: UpSet plot. Counting the combinations is the part that differs by
##     MODE (SQL GROUP BY over the set columns; base R table); the drawing is the same.
##     Demo message: lymph-node involvement is the most common complication and usually
##     comes alone.                                                (183 x 85 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) { cl <- survival::colon; input <- cl[cl$etype == 1, c("id", "obstruct", "perfor", "adhere", "node4")]
  message("Using the built-in demo data: survival::colon") } else message("Reading data from ", normalizePath(DATA_FILE))
k <- length(SET_COLS)
if (k < 2 || k > 8 || anyDuplicated(SET_COLS)) stop("D2F-E1001: ", "SET_COLS must name 2 to 8 different columns; nothing was saved.")
if (is.null(SET_NAMES)) SET_NAMES <- if (demo) c("Obstruction", "Perforation", "Adherence to nearby organs", "More than 4 positive nodes") else SET_COLS
if (length(SET_NAMES) != k) stop("D2F-E1001: ", "SET_NAMES must give one name per set column; nothing was saved.")
if (is.null(ITEM_NOUN)) ITEM_NOUN <- if (demo) "patients" else "items"
need_cols <- function(have) { miss <- setdiff(SET_COLS, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ", paste(have, collapse = ", "), "; set SET_COLS at the top; nothing was saved.") }
vs <- paste0("s", seq_len(k))

## ---- 5a. Count each combination (the only part that differs by MODE) -------------------------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  sel <- paste(sprintf("CASE WHEN lower(trim(CAST(%1$s AS VARCHAR))) IN ('1', '1.0', 'true', 'yes') THEN 1 WHEN lower(trim(CAST(%1$s AS VARCHAR))) IN ('0', '0.0', 'false', 'no') THEN 0 END AS %2$s",
                       vapply(SET_COLS, qi, ""), vs), collapse = ", ")
  DBI::dbExecute(con, paste("CREATE VIEW obs AS SELECT", sel, "FROM raw_data"))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  combos <- DBI::dbGetQuery(con, sprintf("SELECT %s, COUNT(*) AS n FROM obs WHERE %s GROUP BY ALL ORDER BY %s", paste(vs, collapse = ", "),
                                         paste(vs, "IS NOT NULL", collapse = " AND "), paste(vs, collapse = ", ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE, colClasses = "character")
  need_cols(names(raw)); n_in <- nrow(raw)
  b01 <- function(x) { l <- tolower(trimws(as.character(x))); ifelse(l %in% c("1", "1.0", "true", "yes"), 1L, ifelse(l %in% c("0", "0.0", "false", "no"), 0L, NA_integer_)) }
  m <- as.data.frame(lapply(SET_COLS, function(cc) b01(raw[[cc]]))); names(m) <- vs; m <- m[stats::complete.cases(m), , drop = FALSE]
  key <- do.call(paste, c(m, sep = "")); tb <- table(key)
  combos <- as.data.frame(do.call(rbind, lapply(strsplit(names(tb), ""), as.integer))); names(combos) <- vs; combos$n <- as.vector(tb)
  combos <- combos[do.call(order, c(unname(as.list(combos[vs])), list(method = "radix"))), , drop = FALSE]
}
rownames(combos) <- NULL; combos[vs] <- lapply(combos[vs], as.integer); combos$n <- as.integer(combos$n)
n_items <- sum(combos$n); message(sprintf("[%s mode] rows read: %d; %d complete rows", toupper(MODE), n_in, n_items))
if (n_items < 1) stop("D2F-E2004: ", "No complete rows: every set column must hold 0 or 1 (or yes/no, true/false); nothing was saved.")

## ---- 5b. Order, sizes (same in both modes) -------------------------------------------------------------
combos$degree <- rowSums(combos[vs])
none_n <- sum(combos$n[combos$degree == 0]); if (!SHOW_EMPTY) combos <- combos[combos$degree > 0, , drop = FALSE]
if (!nrow(combos)) stop("D2F-E2005: ", "No item is in any set; nothing was saved.")
combos <- combos[order(-combos$n, combos$degree, method = "radix"), , drop = FALSE]
cut <- if (nrow(combos) > MAX_BARS) combos[-seq_len(MAX_BARS), , drop = FALSE] else combos[0, ]
shown <- utils::head(combos, MAX_BARS); shown$x <- seq_len(nrow(shown))
set_n <- vapply(vs, function(v) sum(c(combos$n[combos[[v]] == 1])), 0)
ord_set <- order(set_n); ylev <- vs[ord_set]

## ---- 5c. Draw --------------------------------------------------------------------------------------
W <- 183; H <- 85; num <- function(v, d = 3) as.character(signif(v, d))
grid_df <- do.call(rbind, lapply(vs, function(v) data.frame(x = shown$x, set = v, on = shown[[v]] == 1)))
grid_df$y <- match(grid_df$set, ylev)
seg <- do.call(rbind, lapply(seq_len(nrow(shown)), function(i) { ys <- grid_df$y[grid_df$x == i & grid_df$on]
  if (length(ys) > 1) data.frame(x = i, y0 = min(ys), y1 = max(ys)) else NULL }))
ax_n <- nice_axis(c(0, shown$n), include_zero = TRUE, n = 4)
p_top <- ggplot(shown, aes(x, n)) + geom_col(width = 0.6, fill = nature_pal[["ink"]]) +
  scale_x_continuous(limits = c(0.4, nrow(shown) + 0.6), expand = c(0, 0), breaks = NULL) +
  scale_y_continuous(breaks = ax_n$breaks, limits = ax_n$limits, expand = c(0, 0)) +
  labs(x = NULL, y = paste0("Intersection size (", ITEM_NOUN, ")")) + theme_nature() + theme(plot.margin = margin(1, 3, 0, 1, "mm"))
p_dots <- ggplot(grid_df, aes(x, y)) +
  geom_point(data = grid_df[!grid_df$on, ], colour = nature_pal[["grey_light"]], size = 1.6) +
  (if (!is.null(seg)) geom_segment(data = seg, aes(x = x, xend = x, y = y0, yend = y1), colour = nature_pal[["ink"]], linewidth = pt_line(0.75), inherit.aes = FALSE)) +
  geom_point(data = grid_df[grid_df$on, ], colour = nature_pal[["ink"]], size = 1.6) +
  scale_x_continuous(limits = c(0.4, nrow(shown) + 0.6), expand = c(0, 0), breaks = NULL) +
  scale_y_continuous(breaks = seq_len(k), labels = SET_NAMES[match(ylev, vs)], limits = c(0.5, k + 0.5), expand = c(0, 0)) +
  labs(x = NULL, y = NULL) + theme_nature() + theme(plot.margin = margin(0, 3, 1, 1, "mm"))
sz <- data.frame(y = seq_len(k), n = set_n[ord_set])
ax_s <- nice_axis(c(0, sz$n), include_zero = TRUE, n = 3)
p_side <- ggplot(sz, aes(y = y, x = n)) + geom_col(orientation = "y", width = 0.6, fill = nature_pal[["grey_mid"]]) +
  scale_x_reverse(breaks = ax_s$breaks, limits = rev(ax_s$limits), expand = c(0, 0)) +
  scale_y_continuous(limits = c(0.5, k + 0.5), expand = c(0, 0), breaks = NULL) +
  labs(x = "Set size", y = NULL) + theme_nature() + theme(plot.margin = margin(0, 0, 1, 1, "mm"))
fig <- (plot_spacer() + p_top + p_side + p_dots) + plot_layout(ncol = 2, widths = c(1, 3.2), heights = c(1.6, 1))

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_upset_", MODE)
nature_check(list(p_top, p_dots, p_side), W, H)
save_nature(fig, name, W, H)
src_df <- combos[, c(vs, "n")]; names(src_df) <- c(SET_COLS, "n")
write_source(src_df, file.path("nature_figures", paste0(name, "_source_data.csv")))
top <- shown[1, ]; top_sets <- SET_NAMES[vs %in% vs[unlist(top[vs]) == 1]]
legend_txt <- paste0("Fig. | Overlap of ", k, " sets among ", n_items, " ", ITEM_NOUN, " (UpSet plot). ",
  "Top, number of ", ITEM_NOUN, " in each exact combination of sets (", nrow(shown), if (nrow(cut)) paste0(" largest of ", nrow(combos)) else "", if (nrow(shown) == 1 && !nrow(cut)) " combination" else " combinations", ", largest first); ",
  "bottom right, the sets that make up each combination (filled dots joined by a line); bottom left, the size of each set (",
  paste0(SET_NAMES[ord_set][k:1], ", ", set_n[ord_set][k:1], collapse = "; "), "). ",
  "The largest combination is ", paste(top_sets, collapse = " with "), if (length(top_sets) == 1) " alone" else "", ", ", top$n, " ", ITEM_NOUN, ". ",
  if (nrow(cut)) paste0("Not drawn: ", nrow(cut), " smaller combinations with ", sum(cut$n), " ", ITEM_NOUN, " in all. ") else "",
  if (!SHOW_EMPTY) paste0(none_n, " ", ITEM_NOUN, " were in none of the sets (not drawn). ") else "",
  if (n_in > n_items) paste0(n_in - n_items, " of ", n_in, if (n_in - n_items == 1) " rows was" else " rows were", " excluded for a missing or non-0/1 value. ") else "",
  if (demo) "Data: colon-cancer adjuvant trial (Moertel et al., 1990), R's survival package (colon, one row per patient)." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
