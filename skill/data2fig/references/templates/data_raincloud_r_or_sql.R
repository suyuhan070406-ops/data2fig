## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Distributions by group as a raincloud plot (half violin, box, every point) or a violin
##  plot with points: the shape of each distribution, its median and quartiles, and the raw data.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = built-in demo: weight of 71 chicks on six feeds (R's chickwts)
## Your CSV: one row per observation
VALUE_COL   <- "weight"   # the measured value
GROUP_COL   <- "feed"     # the group, 2 to 10 groups
GROUP_ORDER <- NULL       # order of the groups, e.g. c("Low", "High"); NULL = by median, lowest first
STYLE       <- "raincloud"   # "raincloud" (half violin, box, points) or "violin" (full violin with box and points)
VALUE_LABEL <- NULL       # axis title with unit, e.g. "Weight at 6 weeks (g)"
GROUP_LABEL <- NULL       # axis title for the groups, e.g. "Feed"
ROW_NOUN    <- NULL       # what one row is, plural, e.g. "chicks"
UNIT_COL    <- NULL      # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent

## =========================================================================
##  5. The figure: raincloud (or violin) plot. Reading and cleaning is the only part
##     that differs by MODE. Densities by Gaussian kernel (Silverman's bandwidth) on the
##     data range; box = median and quartiles, whiskers to the most extreme point within
##     1.5 IQR; points spread by a fixed jitter. Kruskal-Wallis test across groups.
##     Demo message: casein and sunflower feeds give the heaviest chicks.  (89 x 80 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
if (demo) { input <- datasets::chickwts; input$feed <- as.character(input$feed)
  message("Using the built-in demo data: datasets::chickwts") } else message("Reading data from ", normalizePath(DATA_FILE))
DATA_FILE <- unit_guard(GROUP_COL, VALUE_COL)   # several rows per mouse, person or culture: n = units
if (!STYLE %in% c("raincloud", "violin")) stop("D2F-E1001: ", "STYLE must be \"raincloud\" or \"violin\"; nothing was saved.")
if (is.null(VALUE_LABEL)) VALUE_LABEL <- if (demo) "Weight at 6 weeks (g)" else VALUE_COL
if (is.null(GROUP_LABEL)) GROUP_LABEL <- if (demo) "Feed" else GROUP_COL
if (is.null(ROW_NOUN)) ROW_NOUN <- if (demo) "chicks" else "observations"
need_cols <- function(have) { miss <- setdiff(c(VALUE_COL, GROUP_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ", paste(have, collapse = ", "), "; set VALUE_COL and GROUP_COL at the top; nothing was saved.") }

## ---- 5a. Read and clean (the only part that differs by MODE) -------------------------------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT CAST(%s AS VARCHAR) AS grp, TRY_CAST(%s AS DOUBLE) AS v FROM raw_data", qi(GROUP_COL), qi(VALUE_COL)))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  pts <- DBI::dbGetQuery(con, "SELECT grp, v FROM obs WHERE grp IS NOT NULL AND isfinite(v) ORDER BY grp, v")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE, colClasses = setNames("character", GROUP_COL))
  need_cols(names(raw)); n_in <- nrow(raw)
  pts <- data.frame(grp = as.character(raw[[GROUP_COL]]), v = suppressWarnings(as.numeric(raw[[VALUE_COL]])))
  pts <- pts[!is.na(pts$grp) & is.finite(pts$v), ]; pts <- pts[order(pts$grp, pts$v, method = "radix"), ]
}
rownames(pts) <- NULL; n <- nrow(pts)
message(sprintf("[%s mode] rows read: %d; %d complete rows", toupper(MODE), n_in, n))
grp_n <- table(pts$grp); k <- length(grp_n)
if (k < 2 || k > 10) stop("D2F-E3001: ", "There are ", k, " groups; this figure shows 2 to 10; nothing was saved.")
if (any(grp_n < 5)) stop("D2F-E3001: ", "Group(s) with fewer than 5 values (", paste(names(grp_n)[grp_n < 5], collapse = ", "), "): show the points alone (box-plot template); nothing was saved.")

## ---- 5b. Densities, boxes, test (same in both modes) -------------------------------------------------
med <- tapply(pts$v, pts$grp, stats::median)
lev <- if (!is.null(GROUP_ORDER)) { if (!setequal(GROUP_ORDER, names(grp_n))) stop("D2F-E1001: ", "GROUP_ORDER must list exactly the groups: ", paste(names(grp_n), collapse = ", "), "; nothing was saved."); GROUP_ORDER } else names(sort(med))
pts$x <- match(pts$grp, lev)
dens <- do.call(rbind, lapply(lev, function(g) { v <- pts$v[pts$grp == g]; d <- stats::density(v, bw = "nrd0", from = min(v), to = max(v), n = 256)
  data.frame(grp = g, y = d$x, w = d$y) }))
dens$w <- 0.38 * dens$w / max(dens$w); dens$x <- match(dens$grp, lev)
box <- do.call(rbind, lapply(lev, function(g) { v <- pts$v[pts$grp == g]; q <- stats::quantile(v, c(0.25, 0.5, 0.75), names = FALSE); iqr <- q[3] - q[1]
  data.frame(grp = g, x = match(g, lev), q1 = q[1], med = q[2], q3 = q[3], lo = min(v[v >= q[1] - 1.5 * iqr]), hi = max(v[v <= q[3] + 1.5 * iqr]), n = length(v)) }))
if (stats::sd(pts$v) == 0) stop("D2F-E2005: ", "Every value is the same; there is no distribution to show; nothing was saved.")
flat <- names(grp_n)[tapply(pts$v, pts$grp, function(v) stats::sd(v) == 0)[names(grp_n)]]
kw <- stats::kruskal.test(v ~ factor(grp), data = pts)
set.seed(1); pts$jit <- stats::runif(n, -1, 1)

## ---- 5c. Draw --------------------------------------------------------------------------------------
W <- 89; H <- 80; num <- function(v, d = 3) sub("^-", "\u2212", as.character(signif(v, d)))
rain <- STYLE == "raincloud"
poly <- do.call(rbind, lapply(lev, function(g) { d <- dens[dens$grp == g, ]; x0 <- unique(d$x)
  if (rain) data.frame(grp = g, px = c(x0 + 0.08 + d$w, rep(x0 + 0.08, nrow(d))), py = c(d$y, rev(d$y)))
  else data.frame(grp = g, px = c(x0 + d$w, rev(x0 - d$w)), py = c(d$y, rev(d$y))) }))
px_pt <- if (rain) pts$x - 0.22 + 0.1 * pts$jit else pts$x + 0.12 * pts$jit
bx <- if (rain) box$x else box$x; bw <- if (rain) 0.05 else 0.06
ax <- nice_axis(pts$v)
rot <- max(text_width_mm(lev, NATURE$small_pt)) > 0.9 * (W - 16) / k   # tilt group names only when they do not fit
if (max(text_width_mm(lev, NATURE$small_pt)) > 22) stop("D2F-E4003: ", "Group names up to about 20 characters fit under the axis; the longest is ", lev[which.max(nchar(lev))], ". Shorten them (and explain in the legend); nothing was saved.")
fig <- ggplot() +
  geom_polygon(data = poly, aes(px, py, group = grp), fill = tint(nature_pal[["blue"]], 0.65), colour = nature_pal[["blue"]], linewidth = pt_line(0.4)) +
  geom_point(data = transform(pts, px = px_pt), aes(px, v), shape = 16, size = 0.7, colour = nature_pal[["grey_dark"]], alpha = 0.8) +
  geom_segment(data = box, aes(x = bx, xend = bx, y = lo, yend = hi), colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
  geom_rect(data = box, aes(xmin = bx - bw, xmax = bx + bw, ymin = q1, ymax = q3), fill = "white", colour = nature_pal[["ink"]], linewidth = pt_line(0.5)) +
  geom_segment(data = box, aes(x = bx - bw, xend = bx + bw, y = med, yend = med), colour = nature_pal[["ink"]], linewidth = pt_line(0.75)) +
  scale_x_continuous(breaks = seq_along(lev), labels = lev, limits = c(0.5, k + 0.5), expand = c(0, 0)) +
  scale_y_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0), labels = label_minus()) +
  labs(x = GROUP_LABEL, y = VALUE_LABEL) + theme_nature() +
  (if (rot) theme(axis.text.x = element_text(angle = 30, hjust = 1, vjust = 1)) else NULL) +
  theme(plot.margin = margin(2, 3, 1, if (rot) 6 else 1, "mm"))

fmt_p <- function(p) if (p >= 0.001) as.character(signif(p, 2)) else { e <- floor(log10(p)); paste0(signif(p / 10^e, 2), " \u00d7 10^\u2212", -e) }
## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_", STYLE, "_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_source(pts[, c("grp", "v")], file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(box[, c("grp", "n", "q1", "med", "q3", "lo", "hi")], file.path("nature_figures", paste0(name, "_source_data_boxes.csv")))
legend_txt <- paste0("Fig. | ", VALUE_LABEL, " by ", tolower(GROUP_LABEL), " in ", n, " ", ROW_NOUN, " (",
  paste0(box$grp, ", n = ", box$n, collapse = "; "), "). ",
  if (rain) "Each group shows a half violin (kernel density, Gaussian kernel, Silverman's bandwidth, drawn over the data range), a box and every value (dots, spread sideways at random so they do not overlap). "
  else "Each group shows a violin (kernel density, Gaussian kernel, Silverman's bandwidth, over the data range) with a box and every value (dots, spread sideways at random). ",
  "Boxes: median (line) and interquartile range; whiskers to the most extreme value within 1.5 times the interquartile range. ",
  "Medians: ", paste0(box$grp, " ", num(box$med), collapse = ", "), ". Kruskal\u2013Wallis test across groups: H = ", num(kw$statistic), ", df = ", kw$parameter,
  ", P = ", fmt_p(kw$p.value), ". Densities from small groups are rough; the dots are the data. ",
  if (length(flat)) paste0("All values are equal in: ", paste(flat, collapse = ", "), " (check the data). ") else "",
  if (n_in > n) paste0(n_in - n, " of ", n_in, if (n_in - n == 1) " rows was" else " rows were", " excluded for a missing value. ") else "",
  if (demo) "Data: chickwts (R datasets; Anonymous, 1948)." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
