## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's InsectSprays data)
## Your CSV: one row per observation (e.g. one field plot), with at least these two columns
VALUE_COL   <- "count"   # the measured value: numbers, in the unit named in VALUE_LABEL
GROUP_COL   <- "spray"   # the group of each row: text or whole numbers, 2 to 10 groups
GROUP_ORDER <- NULL      # order on the x axis, e.g. c("Low", "Medium", "High"); NULL = order of first appearance
## Wording on the axes and in the legend (NULL = the demo wording, or the column name for your CSV)
VALUE_LABEL <- NULL      # y-axis title with its unit, e.g. "Days absent (days)"
GROUP_LABEL <- NULL      # x-axis title, e.g. "Age group"
ROW_NOUN    <- NULL      # what one row is, plural, e.g. "children"
UNIT_COL    <- NULL      # experimental unit, e.g. "mouse_id" when several rows come from one mouse: rows are averaged per unit; "none" = every row is independent


## =========================================================================
##  5. The figure: one value per observation in each group, a box plot beside
##     every point. Demo message: insect counts differ between sprays (C, D
##     and E low; A, B and F high).   (89 x 60 mm; 75 or 90 mm tall if needed)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("beeswarm", quietly = TRUE))
  install.packages("beeswarm", repos = cran_repos())
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(count = datasets::InsectSprays$count,
                      spray = as.character(datasets::InsectSprays$spray))
  VALUE_COL <- "count"; GROUP_COL <- "spray"
  message("Using the built-in demo data: datasets::InsectSprays")
} else message("Reading data from ", normalizePath(DATA_FILE))
DATA_FILE <- unit_guard(GROUP_COL, VALUE_COL)   # several rows per mouse, person or culture: n = units
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(VALUE_LABEL)) VALUE_LABEL <- if (demo) "Insects per plot" else cap1(VALUE_COL)
if (is.null(GROUP_LABEL)) GROUP_LABEL <- if (demo) "Spray" else cap1(GROUP_COL)
if (is.null(ROW_NOUN))    ROW_NOUN    <- if (demo) "plots" else "observations"
check_cols <- function(have) {
  miss <- setdiff(c(VALUE_COL, GROUP_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set VALUE_COL and GROUP_COL at the top of the script.")
}

## ---- 5a. Read and count missing values (the only part that differs by MODE) -
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE TABLE obs AS SELECT %s AS grp, %s AS val FROM raw_data",
                              qi(GROUP_COL), qi(VALUE_COL)))         # a table keeps the CSV row order
  val_numeric <- is.numeric(DBI::dbGetQuery(con, "SELECT val FROM obs LIMIT 0")$val)
  cnt <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(val) AS na_val, COUNT(*) - COUNT(grp) AS na_grp FROM obs")
  pts <- if (!val_numeric) NULL else DBI::dbGetQuery(con, "
    SELECT CAST(grp AS VARCHAR) AS grp, CAST(val AS DOUBLE) AS val FROM obs
    WHERE grp IS NOT NULL AND val IS NOT NULL ORDER BY rowid")
  DBI::dbDisconnect(con, shutdown = TRUE)
  n_in <- cnt$n_in; na_val <- cnt$na_val; na_grp <- cnt$na_grp
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  val_numeric <- is.numeric(raw[[VALUE_COL]]) || all(is.na(raw[[VALUE_COL]]))
  n_in <- nrow(raw); na_val <- sum(is.na(raw[[VALUE_COL]])); na_grp <- sum(is.na(raw[[GROUP_COL]]))
  keep <- !is.na(raw[[VALUE_COL]]) & !is.na(raw[[GROUP_COL]])
  pts <- data.frame(grp = as.character(raw[[GROUP_COL]][keep]), val = as.numeric(raw[[VALUE_COL]][keep]))
}

## ---- 5b. Check the data, order the groups, summarise and test (identical) ---
if (!val_numeric) stop("D2F-E2002: ", "Column '", VALUE_COL, "' must hold numbers (VALUE_COL); it holds text.")
message(sprintf("[%s mode] rows read: %d; missing %s in %d, %s in %d; %d rows excluded (some may miss both); %d used",
                toupper(MODE), n_in, VALUE_COL, na_val, GROUP_COL, na_grp, n_in - nrow(pts), nrow(pts)))
first <- unique(pts$grp)                                   # order of first appearance in the data
groups <- if (is.null(GROUP_ORDER)) first else as.character(GROUP_ORDER)
if (length(setdiff(first, groups)))
  stop("D2F-E1001: ", "GROUP_ORDER does not list these groups: ", paste(setdiff(first, groups), collapse = ", "))
if (length(setdiff(groups, first)))
  message("Groups in GROUP_ORDER with no data, left out: ", paste(setdiff(groups, first), collapse = ", "))
groups <- groups[groups %in% first]; k <- length(groups)
if (k < 2) stop("D2F-E3001: ", "At least two groups with data are needed; found ", k, " in column '", GROUP_COL, "'.")
if (k > 10) stop("D2F-E3001: ", k, " groups do not fit an 89 mm figure (at most 10); combine groups or draw two figures.")
pts$grp <- factor(pts$grp, levels = groups)
pts <- pts[order(pts$grp, pts$val), ]; rownames(pts) <- NULL
box <- do.call(rbind, lapply(groups, function(g) {        # Tukey boxes, quantile type 7 as in ggplot2
  v <- pts$val[pts$grp == g]; q <- stats::quantile(v, c(0.25, 0.5, 0.75), names = FALSE)
  w <- 1.5 * (q[3] - q[1])
  data.frame(group = g, n = length(v), whisker_low = min(v[v >= q[1] - w]), q1 = q[1], median = q[2],
             q3 = q[3], whisker_high = max(v[v <= q[3] + w]))
}))
kw <- kruskal.test(val ~ grp, data = pts)
same_n <- length(unique(box$n)) == 1

## ---- 5c. Draw: box left of each tick, points swarmed to its right -----------
zero <- min(pts$val) >= 0 && min(pts$val) <= 0.3 * max(pts$val)   # counts and the like start at 0
ax <- nice_axis(pts$val, include_zero = zero)
if (max(ax$breaks) < max(pts$val) || min(ax$breaks) > min(pts$val))   # axis must end at a labelled tick
  ax <- nice_axis(pts$val, include_zero = zero, max_over = 0.2)
box$x <- seq_len(k) - 0.26                                # box centre, left of the group tick
lab <- if (same_n) groups else sprintf("%s\nn = %d", groups, box$n)
outline <- grDevices::rgb(t(grDevices::col2rgb(nature_pal[["blue"]]) * 0.6) / 255)   # darker blue
draw <- function(p, size = 1.2) {
  ggplot() +
    geom_boxplot(data = box, stat = "identity", width = 0.2, fill = NA, colour = nature_pal[["ink"]],
                 aes(x = x, group = group, ymin = whisker_low, lower = q1, middle = median, upper = q3,
                     ymax = whisker_high), linewidth = pt_line(0.5), median.linewidth = pt_line(0.75)) +
    (if (!is.null(p)) geom_point(data = p, aes(x, val), shape = 21, size = size,
                                 fill = nature_pal[["blue"]], colour = outline, stroke = pt_stroke(0.25))) +
    scale_x_discrete(limits = groups, labels = lab) +
    scale_y_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0)) +
    coord_cartesian(xlim = c(0.5, k + 0.5), expand = FALSE, clip = "off") +   # points at a limit drawn whole
    labs(x = GROUP_LABEL, y = VALUE_LABEL) +
    theme_nature() + theme(plot.margin = margin(1.5, 1.5, 1, 1, "mm"))
}
x0 <- -0.1; room <- 0.6 - x0           # points start right of the box (at i - 0.1) and stop 0.1 before the next one
ax0 <- ax; fits <- FALSE
for (H in c(60, 75, 90)) {             # figure height (mm): taller only when the points need it
  ps <- panel_size_mm(draw(NULL), 89, H)
  for (size in c(1.2, 1.0, 0.85)) {    # point size (mm); centres about 0.1 mm more apart than the drawn disc
    g <- (size / 2 + 0.5) / ps$height_mm          # the lowest point stays 0.5 mm clear of the x-axis line
    ax$limits <- c(min(ax0$limits[1], (min(pts$val) - g * ax0$limits[2]) / (1 - g)), ax0$limits[2])
    xs <- (size + 0.1) / ps$width_mm * k; ys <- (size + 0.1) / ps$height_mm * diff(ax$limits)
    pts$x <- NA_real_
    for (i in seq_len(k)) {
      j <- which(pts$grp == groups[i])
      pts$x[j] <- beeswarm::swarmx(rep(i + x0, length(j)), pts$val[j], xsize = xs, ysize = ys,
                                   log = "", cex = 1, side = 1L, compact = TRUE)$x
    }
    if (fits <- max(pts$x - as.integer(pts$grp) - x0) <= room) break
  }
  if (fits) break
}
if (!fits) stop("D2F-E4003: ", "Too many coincident values to show every point side by side at 89 mm; ",
                "use a 183 mm figure or bin the values.")
pt_size <- size
fig <- draw(pts, pt_size)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_box_points_", MODE)
nature_check(fig, 89, H)
save_nature(fig, name, 89, H)
src <- setNames(data.frame(as.character(pts$grp), pts$val), c(GROUP_COL, VALUE_COL))
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(box[, c("group", "n", "whisker_low", "q1", "median", "q3", "whisker_high")],
             file.path("nature_figures", paste0(name, "_source_data_boxes.csv")))
write_source(data.frame(test = "Kruskal-Wallis", H = unname(kw$statistic), df = unname(kw$parameter),
                        p = kw$p.value, n = nrow(pts)),
             file.path("nature_figures", paste0(name, "_source_data_test.csv")))
en <- "\u2013"
and_list <- function(s) if (length(s) < 3) paste(s, collapse = " and ") else
  paste0(paste(s[-length(s)], collapse = ", "), " and ", s[length(s)])
n_txt <- if (same_n) sprintf("%d %s per group", box$n[1], ROW_NOUN) else
  sprintf("n = %s %s for %s, respectively", and_list(box$n), ROW_NOUN, and_list(groups))
test_txt <- sprintf("Kruskal%sWallis test, H = %.1f, d.f. = %d, P = %s", en, kw$statistic, as.integer(kw$parameter),
                    fmt_p(kw$p.value))
legend_txt <- paste0("Fig. | ", sub(" \\([^)]*\\)$", "", VALUE_LABEL), " by ", tolower(GROUP_LABEL), ". ",
  "Points are individual ", ROW_NOUN, " (", nrow(pts), " in ", k, " groups; ", n_txt, "), spread sideways ",
  "within each group so that equal values stay visible; their horizontal position carries no meaning. ",
  "Boxes, left of the points, show the median (thick line) and interquartile range; whiskers extend to the ",
  "most extreme values within 1.5 times the interquartile range. ",
  if (kw$p.value < 0.05) paste0("The distributions differ between groups (", test_txt, ").")
  else paste0(test_txt, "."),
  if (n_in > nrow(pts)) sprintf(" %d rows with a missing value were excluded.", n_in - nrow(pts)) else "",
  if (demo) paste0(" Data: R dataset InsectSprays (Beall, Biometrika 32, 243", en, "262; 1942).")
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
