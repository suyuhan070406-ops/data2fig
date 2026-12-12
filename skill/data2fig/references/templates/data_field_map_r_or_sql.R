## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's volcano elevation grid)
## Your CSV: one row per grid cell (long format) on a REGULAR grid: the x positions are
## equally spaced, the y positions are equally spaced (cells may be missing); the three
## columns below are numeric. Rows with a missing value are counted and left out.
X_COL     <- "x"          # column: horizontal position of the cell centre (e.g. metres east, longitude)
Y_COL     <- "y"          # column: vertical position of the cell centre (e.g. metres north, latitude)
Z_COL     <- "elevation"  # column: the mapped value (any numeric quantity)
ASPECT    <- 1            # drawn length of 1 y unit / drawn length of 1 x unit (1 = same scale, as on a map)
## Wording. NULL = the demo's wording for the demo data; for your CSV, the column name
## with the unit below in parentheses (set the units, or the check warns "no unit").
X_TITLE   <- NULL    # x-axis title with unit, e.g. "Longitude (degrees east)"
Y_TITLE   <- NULL    # y-axis title with unit, e.g. "Latitude (degrees north)"
Z_TITLE   <- NULL    # colour-key title with unit, e.g. "Height (m)"
XY_UNIT   <- NULL    # unit of x and y (axis titles and legend text), e.g. "m" or "degrees"
Z_UNIT    <- NULL    # unit of the mapped value (key title and legend text), e.g. "m"
MAP_OF    <- NULL    # first sentence of the legend: what the map shows, e.g. "700 hPa geopotential height, 1 January 1990"

## =========================================================================
##  5. The figure: a value on a regular x-y grid, as colour with contours
##     Demo message: Maunga Whau (Mt Eden) is a single cone with a crater
##     beside its summit; colour = elevation, a contour at every key tick.
##     89 mm wide; the height follows the grid's aspect ratio (max 170 mm).
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
if (demo) {
  ## volcano: the row index runs south to north and the column index east to west,
  ## 10 m apart (?volcano; the persp() example uses rows "S to N", columns "E to W")
  v <- datasets::volcano
  input <- data.frame(x = rep(10 * (ncol(v) - seq_len(ncol(v))), each = nrow(v)),
                      y = rep(10 * (seq_len(nrow(v)) - 1), times = ncol(v)),
                      z = as.vector(v))
  names(input) <- c(X_COL, Y_COL, Z_COL)
  message("Using the built-in demo data: datasets::volcano")
} else message("Reading data from ", normalizePath(DATA_FILE))
word <- function(setting, demo_text, csv_text) if (!is.null(setting)) setting else if (demo) demo_text else csv_text
xy_unit <- word(XY_UNIT, "m", "")
z_unit  <- word(Z_UNIT, "m", "")
col_title <- function(col, unit) {      # your CSV without a title setting: "Column name (unit)"
  t <- gsub("[._]+", " ", col); t <- paste0(toupper(substr(t, 1, 1)), substring(t, 2))
  if (nzchar(unit)) paste0(t, " (", unit, ")") else t
}
x_title <- word(X_TITLE, "Distance east (m)", col_title(X_COL, xy_unit))
y_title <- word(Y_TITLE, "Distance north (m)", col_title(Y_COL, xy_unit))
z_title <- word(Z_TITLE, "Elevation (m)", col_title(Z_COL, z_unit))
map_of  <- word(MAP_OF, "Elevation of the Maunga Whau (Mt Eden) volcanic cone, Auckland",
                paste("Map of", Z_COL))
if (!demo && (!nzchar(xy_unit) && (is.null(X_TITLE) || is.null(Y_TITLE)) || !nzchar(z_unit) && is.null(Z_TITLE)))
  message("No unit given: set XY_UNIT and Z_UNIT (or X_TITLE, Y_TITLE, Z_TITLE) in the header; ",
          "until then the check warns \"no unit in parentheses\".")
cols <- c(x = X_COL, y = Y_COL, z = Z_COL)
no_cols <- function(have) stop("D2F-E2001: ", "The data need the columns ", paste(setdiff(cols, have), collapse = ", "),
                               " (set X_COL, Y_COL and Z_COL in the header). Columns found: ",
                               paste(have, collapse = ", "), call. = FALSE)

## ---- 5a. Read (the only part that differs by MODE) -------------------------
## Per field: values missing and values that are not numbers; then the complete cells.
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  have <- names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0"))
  if (length(setdiff(cols, have))) no_cols(have)
  qc  <- sprintf('"%s"', gsub('"', '""', cols))
  num <- sprintf("TRY_CAST(%s AS DOUBLE)", qc)
  counts <- DBI::dbGetQuery(con, paste0("SELECT COUNT(*) AS n, ",
    paste(sprintf("SUM(CASE WHEN %s IS NULL THEN 1 ELSE 0 END) AS na_%s", qc, names(cols)), collapse = ", "), ", ",
    paste(sprintf("SUM(CASE WHEN %s IS NOT NULL AND %s IS NULL THEN 1 ELSE 0 END) AS bad_%s",
                  qc, num, names(cols)), collapse = ", "),
    " FROM raw_data"))
  grid <- DBI::dbGetQuery(con, sprintf(
    "SELECT %s AS x, %s AS y, %s AS z FROM raw_data WHERE %s ORDER BY y, x",
    num[1], num[2], num[3], paste(sprintf("%s IS NOT NULL", num), collapse = " AND ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
  n_in  <- counts$n
  n_na  <- setNames(as.numeric(unlist(counts[paste0("na_", names(cols))])), cols)
  n_bad <- setNames(as.numeric(unlist(counts[paste0("bad_", names(cols))])), cols)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  if (length(setdiff(cols, names(raw)))) no_cols(names(raw))
  n_in <- nrow(raw)
  val <- lapply(cols, function(cl) { v <- raw[[cl]]
    if (is.numeric(v)) as.numeric(v) else suppressWarnings(as.numeric(as.character(v))) })
  n_na  <- setNames(vapply(cols, function(cl) sum(is.na(raw[[cl]])), numeric(1)), cols)
  n_bad <- setNames(vapply(names(cols), function(k) sum(!is.na(raw[[cols[[k]]]]) & is.na(val[[k]])),
                           numeric(1)), cols)
  keep <- !is.na(val$x) & !is.na(val$y) & !is.na(val$z)
  grid <- data.frame(x = val$x[keep], y = val$y[keep], z = val$z[keep])
  grid <- grid[order(grid$y, grid$x), ]
}
rownames(grid) <- NULL
if (any(n_bad > 0))
  stop("D2F-E2002: ", "Values that are not numbers: ", paste(sprintf("%s in %d rows", names(n_bad)[n_bad > 0], n_bad[n_bad > 0]),
       collapse = "; "), ". Fix them in the CSV (write missing values as empty cells or NA).", call. = FALSE)
n_out <- n_in - nrow(grid)
message(sprintf("[%s mode] cells read: %d, used: %d, excluded: %d; missing values: %s, total %d%s",
                toupper(MODE), n_in, nrow(grid), n_out,
                paste(sprintf("%s %d", names(n_na), n_na), collapse = ", "), sum(n_na),
                if (sum(n_na) > n_out) " (some rows miss more than one)" else ""))

## ---- 5b. Grid, contour levels and colour key (identical in both modes) ------
if (nrow(grid) < 4) stop("D2F-E3001: ", "Fewer than 4 complete cells: there is nothing to map.", call. = FALSE)
if (anyDuplicated(grid[c("x", "y")]))
  stop("D2F-E2005: ", sum(duplicated(grid[c("x", "y")])), " rows repeat an (x, y) position already used: ",
       "the CSV must have one row per grid cell.", call. = FALSE)
spacing <- function(u, what) {
  u <- sort(unique(u))
  if (length(u) < 2) stop("D2F-E3001: ", "Only one distinct ", what, " position: a map needs at least two.", call. = FALSE)
  d <- min(diff(u)); k <- (u - u[1]) / d
  if (any(abs(k - round(k)) > 1e-6))
    stop("D2F-E1001: ", "The ", what, " positions are not equally spaced (smallest step ", signif(d, 4), "): this ",
         "figure needs a regular grid, so interpolate the data onto one first.", call. = FALSE)
  list(step = d, n = round(max(k)) + 1)
}
gx <- spacing(grid$x, X_COL); gy <- spacing(grid$y, Y_COL)
n_holes <- gx$n * gy$n - nrow(grid)
xlim <- range(grid$x) + c(-0.5, 0.5) * gx$step     # the frame is the edge of the outer cells,
ylim <- range(grid$y) + c(-0.5, 0.5) * gy$step     # so the colour fills the panel
zr <- range(grid$z)
if (diff(zr) == 0) stop("D2F-E2005: ", "The mapped value is constant (", zr[1], "): nothing to colour or contour.", call. = FALSE)
zstep <- diff(pretty(zr, n = 6))[1]                       # contour interval from the data
key_b <- signif(seq(floor(zr[1] / zstep + 1e-9), ceiling(zr[2] / zstep - 1e-9)) * zstep, 12)
zlim  <- range(key_b)                                     # colour key ends at labelled ticks
lev   <- key_b[key_b > zr[1] & key_b < zr[2]]             # one contour at every inner key tick
VIR_END <- 0.9                                            # no pure yellow at the top
lum <- function(col) {                                    # relative luminance (WCAG)
  m <- grDevices::col2rgb(col) / 255
  m <- ifelse(m <= 0.03928, m / 12.92, ((m + 0.055) / 1.055)^2.4)
  colSums(m * c(0.2126, 0.7152, 0.0722))
}
fill_at <- scales::gradient_n_pal(scales::viridis_pal(end = VIR_END)(6))(scales::rescale(lev, from = zlim))
white_line <- 1.05 / (lum(fill_at) + 0.05) >= (lum(fill_at) + 0.05) / 0.05   # the line colour with more contrast

## ---- 5c. Draw (identical in both modes) -------------------------------------
fmt_axis <- scales::label_number(style_negative = "minus", big.mark = "")
horizontal_key <- ASPECT * diff(ylim) / diff(xlim) < 0.6   # wide maps: colour key below
axis_breaks <- function(lim, len_mm, horizontal) {          # breaks from the panel's size in mm
  sets <- unique(lapply(1:10, function(n) { b <- pretty(lim, n = n); b[b >= lim[1] & b <= lim[2]] }))
  sets <- sets[lengths(sets) >= 1]
  fits <- vapply(sets, function(b) {
    if (length(b) < 2) return(FALSE)
    need <- if (horizontal) max(text_width_mm(fmt_axis(b), NATURE$small_pt)) + 2 else 4
    (b[2] - b[1]) / diff(lim) * len_mm >= need
  }, logical(1))
  if (!any(fits)) return(sets[[which.min(lengths(sets))]])
  sets <- sets[fits]; target <- min(6, max(2, round(len_mm / 14) + 1))
  bare <- vapply(sets, function(b) max(b[1] - lim[1], lim[2] - b[length(b)]) / diff(lim), numeric(1))
  sets[[which.min(abs(lengths(sets) - target) + 10 * bare)]]   # few ticks, short unlabelled ends
}
key_labels <- function(key_mm) {                            # thin the key labels if crowded
  lab <- fmt_axis(key_b)
  need <- if (horizontal_key) max(text_width_mm(lab, NATURE$small_pt)) + 1.5 else 3
  k <- max(1, ceiling(need / (key_mm / (length(key_b) - 1))))
  ifelse((seq_along(key_b) - 1) %% k == 0, lab, "")
}
wrap_mm <- function(s, len_mm, pt = NATURE$text_pt) {    # an axis title no longer than its axis
  out <- character(); cur <- ""
  for (w in strsplit(s, " ", fixed = TRUE)[[1]]) {
    nxt <- if (nzchar(cur)) paste(cur, w) else w
    if (nzchar(cur) && text_width_mm(nxt, pt) > len_mm) { out <- c(out, cur); cur <- w } else cur <- nxt
  }
  paste(c(out, cur), collapse = "\n")
}
build <- function(xb, yb, key_mm, xlab = x_title, ylab = y_title) {
  p <- ggplot(grid, aes(x, y)) + geom_raster(aes(fill = z))
  if (any(white_line))
    p <- p + geom_contour(aes(z = z), breaks = lev[white_line], colour = "white", linewidth = pt_line(0.25))
  if (any(!white_line))
    p <- p + geom_contour(aes(z = z), breaks = lev[!white_line], colour = nature_pal[["ink"]],
                          linewidth = pt_line(0.25))
  p + scale_fill_viridis_c(option = "viridis", end = VIR_END, limits = zlim, breaks = key_b,
                           labels = key_labels(key_mm), name = z_title,
                           guide = guide_colourbar(theme = theme(
                             legend.key.width  = unit(if (horizontal_key) key_mm else 2, "mm"),
                             legend.key.height = unit(if (horizontal_key) 2 else key_mm, "mm"),
                             legend.ticks = element_line(colour = "white", linewidth = pt_line(0.25))))) +
    scale_x_continuous(breaks = xb, labels = fmt_axis, limits = xlim, expand = c(0, 0)) +
    scale_y_continuous(breaks = yb, labels = fmt_axis, limits = ylim, expand = c(0, 0)) +
    coord_fixed(ratio = ASPECT) +
    labs(x = xlab, y = ylab) +
    theme_nature() +
    theme(legend.position = if (horizontal_key) "bottom" else "right",
          legend.title.position = if (horizontal_key) "left" else "top",
          legend.title = element_text(size = NATURE$small_pt, vjust = if (horizontal_key) 0.9 else 1),
          legend.margin = margin(0, 0, 0, 0), plot.margin = margin(1, 1, 1, 1, "mm"))
}
## size: 89 mm wide; the height makes the panel follow the grid's aspect ratio
W <- 89; key_mm <- 24; xlab <- x_title; ylab <- y_title
xb <- axis_breaks(xlim, 60, TRUE); yb <- axis_breaks(ylim, 60, FALSE)
for (pass in 1:3) {
  ps <- panel_size_mm(build(xb, yb, key_mm, xlab, ylab), W, 100)
  h_fixed <- 100 - ps$height_mm
  asp <- ASPECT * diff(ylim) / diff(xlim)
  pw <- ps$width_mm; ph <- pw * asp
  H <- ph + h_fixed
  if (H > NATURE$max_height_mm) { H <- NATURE$max_height_mm; ph <- H - h_fixed; pw <- ph / asp }
  xb <- axis_breaks(xlim, pw, TRUE); yb <- axis_breaks(ylim, ph, FALSE)
  key_mm <- if (horizontal_key) min(45, 0.6 * pw) else min(30, max(10, 0.8 * ph))
  xlab <- wrap_mm(x_title, pw - 1); ylab <- wrap_mm(y_title, ph - 1)
}
H <- min(NATURE$max_height_mm, ceiling(H))
fig <- build(xb, yb, key_mm, xlab, ylab)

## ---- 5d. Check, save, source data, legend ----------------------------------
name <- paste0("fig_field_map_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
src <- grid; names(src) <- cols
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(data.frame(contour_level = lev, line_colour = ifelse(white_line, "white", "black")),
             file.path("nature_figures", paste0(name, "_source_data_contours.csv")))
fnum <- function(v) sub("^-", "\u2212", trimws(formatC(signif(v, 4), format = "fg", digits = 4, big.mark = "")))
sfx <- function(u) if (nzchar(u)) paste0(" ", u) else ""
z_name <- sub(" *\\([^()]*\\)$", "", z_title)
if (grepl("^[A-Z][a-z]", z_name)) z_name <- paste0(tolower(substr(z_name, 1, 1)), substring(z_name, 2))
spacing_txt <- if (isTRUE(all.equal(gx$step, gy$step))) paste0(fnum(gx$step), sfx(xy_unit)) else
  paste0(fnum(gx$step), " (x) by ", fnum(gy$step), " (y)", sfx(xy_unit))
line_cols <- if (all(white_line)) "white" else if (!any(white_line)) "black" else
  "white over dark colours, black over light ones"
contour_txt <- if (length(lev) == 0) "no contour level falls inside the data range" else
  if (length(lev) == 1) paste0("the contour line (", line_cols, ") is at ", fnum(lev), sfx(z_unit),
                               ", a tick of the colour key") else
  paste0("contour lines (", line_cols, ") at ", fnum(min(lev)), "\u2013", fnum(max(lev)), sfx(z_unit),
              " every ", fnum(zstep), sfx(z_unit), ", one at each inner tick of the colour key")
legend_txt <- paste0("Fig. | ", map_of, ". Colour shows ", z_name, " (", fnum(zr[1]), "\u2013", fnum(zr[2]),
  sfx(z_unit), ") on a regular grid of ", gx$n, " \u00d7 ", gy$n, " cells spaced ", spacing_txt,
  if (n_holes > 0) paste0("; ", n_holes, " grid cells without a value are left white"), "; ", contour_txt, ". ",
  if (n_out > 0) paste0(n_out, " of ", n_in, " rows were left out for missing values. "),
  if (demo) paste0("The closed 160 m contour beside the summit (", fnum(zr[2]), " m) encloses the crater. ",
                   "Data: R dataset volcano (digitised from a topographic map by Ross Ihaka).") else
    paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
