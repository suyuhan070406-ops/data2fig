## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (metR's global air temperature field for one date, 9 July 2017)
# Your CSV: one row per point of a regular longitude-latitude grid, with columns
#   lon  longitude in degrees (0 to 360 or -180 to 180; a range across 180 deg only if the grid is global)
#   lat  latitude in degrees (-90 to 90); each lon-lat pair at most once at the level used
#   the value column named in VALUE_COL (numbers, in VAR_UNIT)
#   lev  optional: pressure level in hPa (when the file has several levels, LEV picks one)
# The map is cropped to the latitudes and longitudes in the data.
VALUE_COL <- "air"              # column with the gridded field
VAR_LABEL <- "air temperature"  # what the field is (key title and legend)
VAR_UNIT  <- "K"                # its unit
LEV       <- NULL               # level to map (hPa); NULL = the file's only level, or 500 hPa if it has several


## =========================================================================
##  5. The figure: zonal anomaly of a gridded field (demo: air temperature at
##     500 hPa) on an equal-area (Equal Earth) map, cropped to the data
##     Message (computed): which hemisphere departs further from its zonal mean
##     (area-weighted RMS) and the latitude circle where departures are largest
##     (demo data: the Southern Hemisphere, furthest along 60 deg S, where both
##     extremes lie); colour = departure from the zonal mean in bands with 0 as
##     a band edge, grey reference parallels.                  (183 mm wide)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("sf", "rnaturalearth", "rnaturalearthdata", "isoband", "scales"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
demo <- is.null(DATA_FILE)
if (demo) {
  if (!requireNamespace("metR", quietly = TRUE))
    install.packages("metR", repos = cran_repos())
  input <- as.data.frame(metR::temperature)[, c("lon", "lat", "lev", "air")]
  message("Using the built-in demo data: metR::temperature")
} else message("Reading data from ", normalizePath(DATA_FILE))
NEED <- c("lon", "lat", VALUE_COL)
check_cols <- function(have) {
  gone <- setdiff(NEED, have)
  if (length(gone)) stop("D2F-E2001: ", "The data need columns ", paste(NEED, collapse = ", "), " (and optionally lev); missing: ",
                         paste(gone, collapse = ", "), ". Set VALUE_COL in the header to your value column.")
}
need_num <- function(ok) if (!all(ok)) stop("D2F-E2002: ", "Column(s) ", paste(names(ok)[!ok], collapse = ", "), " must hold numbers.")
# Pressure level: LEV if set; otherwise the only level in the data, or 500 hPa if there are several
pick_level <- function(levs, has_lev) {
  if (!has_lev) {
    if (!is.null(LEV)) stop("D2F-E1001: ", "LEV is ", LEV, " but the data have no lev column; set LEV <- NULL.")
    return(NA_real_)
  }
  if (!length(levs)) stop("D2F-E2001: ", "Column lev is empty; fill it in or remove it.")
  lv <- paste(format(levs, trim = TRUE), collapse = ", ")
  if (!is.null(LEV)) {
    if (!any(levs == LEV)) stop("D2F-E2004: ", "No rows at LEV = ", LEV, " hPa; levels in the data: ", lv, " hPa.")
    return(as.numeric(LEV))
  }
  if (length(levs) == 1) return(levs)
  if (any(levs == 500)) return(500)
  stop("D2F-E1001: ", "The data have several levels (", lv, " hPa) and none is 500 hPa; set LEV in the header to one of them.")
}

## ---- 5a. Read, check, select the level (differs by MODE) ---------------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  ty <- DBI::dbGetQuery(con, "DESCRIBE raw_data")
  check_cols(ty$column_name); has_lev <- "lev" %in% ty$column_name
  cols <- c(NEED, if (has_lev) "lev")
  need_num(setNames(grepl("^(U?TINYINT|U?SMALLINT|U?INTEGER|U?BIGINT|U?HUGEINT|FLOAT|REAL|DOUBLE|DECIMAL)",
                          ty$column_type[match(cols, ty$column_name)]), cols))
  levs <- if (has_lev) DBI::dbGetQuery(con,
    "SELECT DISTINCT CAST(lev AS DOUBLE) AS lev FROM raw_data WHERE lev IS NOT NULL ORDER BY lev")$lev else numeric(0)
  lev_use <- pick_level(levs, has_lev)
  at <- if (has_lev) sprintf("CAST(lev AS DOUBLE) = %.17g", lev_use) else "TRUE"
  v <- paste0("\"", gsub("\"", "\"\"", VALUE_COL), "\"")        # quoted column name
  cnt <- DBI::dbGetQuery(con, sprintf("
    SELECT CAST(COUNT(*) AS INTEGER) AS n_in,
           CAST(%s AS INTEGER) AS na_lev,
           CAST(COUNT(*) FILTER (WHERE %s) AS INTEGER) AS n_lev,
           CAST(COUNT(*) FILTER (WHERE %s AND lon IS NULL) AS INTEGER) AS na_lon,
           CAST(COUNT(*) FILTER (WHERE %s AND lat IS NULL) AS INTEGER) AS na_lat,
           CAST(COUNT(*) FILTER (WHERE %s AND %s IS NULL) AS INTEGER) AS na_val
    FROM raw_data", if (has_lev) "COUNT(*) - COUNT(lev)" else "0", at, at, at, at, v))
  grid <- DBI::dbGetQuery(con, sprintf("
    SELECT CAST(lon AS DOUBLE) AS lon, CAST(lat AS DOUBLE) AS lat, CAST(%s AS DOUBLE) AS value
    FROM raw_data
    WHERE %s AND lon IS NOT NULL AND lat IS NOT NULL AND %s IS NOT NULL
    ORDER BY lat, lon", v, at, v))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw)); has_lev <- "lev" %in% names(raw)
  cols <- c(NEED, if (has_lev) "lev")
  need_num(vapply(raw[cols], function(x) is.numeric(x) || all(is.na(x)), TRUE))
  lv <- if (has_lev) as.numeric(raw$lev) else rep(NA_real_, nrow(raw))
  levs <- if (has_lev) sort(unique(lv[!is.na(lv)])) else numeric(0)
  lev_use <- pick_level(levs, has_lev)
  x <- raw[if (has_lev) !is.na(lv) & lv == lev_use else TRUE, , drop = FALSE]
  cnt <- data.frame(n_in = nrow(raw), na_lev = if (has_lev) sum(is.na(lv)) else 0L, n_lev = nrow(x),
                    na_lon = sum(is.na(x$lon)), na_lat = sum(is.na(x$lat)), na_val = sum(is.na(x[[VALUE_COL]])))
  keep <- !is.na(x$lon) & !is.na(x$lat) & !is.na(x[[VALUE_COL]])
  grid <- data.frame(lon = as.numeric(x$lon[keep]), lat = as.numeric(x$lat[keep]),
                     value = as.numeric(x[[VALUE_COL]][keep]))
  rm(raw, x)
}

## ---- 5b. Zonal mean and anomaly (identical in both modes) ---------------------
# Computed in R in both modes, from the rows in lat-lon order, so that the modes agree to
# the last bit (DuckDB's SUM may add the values in another order).
grid <- grid[order(grid$lat, grid$lon), ]; rownames(grid) <- NULL
lev_txt <- if (is.na(lev_use)) "" else paste0(format(lev_use), " hPa ")
if (!nrow(grid)) stop("D2F-E2004: ", "No complete rows", if (!is.na(lev_use)) paste0(" at ", lev_use, " hPa"), ".")
if (any(abs(grid$lat) > 90) || any(grid$lon < -180 | grid$lon > 360))
  stop("D2F-E2005: ", "lat must lie within -90 to 90 and lon within -180 to 360 degrees.")
grid$lon180 <- ifelse(grid$lon >= 180, grid$lon - 360, grid$lon)
dup <- duplicated(grid[, c("lat", "lon180")])
if (any(dup)) stop("D2F-E2005: ", sum(dup), " grid points appear more than once (same lon and lat",
                   if (!is.na(lev_use)) " at the level used", "); keep one row per point.")
grid$zonal_mean <- ave(grid$value, grid$lat, FUN = function(v) sum(v) / length(v))
grid$anomaly <- grid$value - grid$zonal_mean
message(sprintf(paste("[%s mode] rows read: %d (pressure level missing in %d);%s %d;",
                      "missing lon %d, lat %d, %s %d; excluded: %d; used: %d"),
                toupper(MODE), cnt$n_in, cnt$na_lev,
                if (is.na(lev_use)) " no lev column, all rows:" else paste0(" at ", lev_use, " hPa:"), cnt$n_lev,
                cnt$na_lon, cnt$na_lat, VALUE_COL, cnt$na_val, cnt$n_lev - nrow(grid), nrow(grid)))

## ---- 5c. Filled anomaly bands as polygons, map extent from the data -----------
# geom_raster cannot be reprojected, so the bands are traced in lon/lat with
# isoband (linear interpolation between grid points) and projected by coord_sf.
lons <- sort(unique(grid$lon180)); lats <- sort(unique(grid$lat))
if (length(lons) < 2 || length(lats) < 2) stop("D2F-E3001: ", "The grid needs at least two longitudes and two latitudes.")
z <- matrix(NA_real_, length(lats), length(lons))
z[cbind(match(grid$lat, lats), match(grid$lon180, lons))] <- grid$anomaly
step_lon <- min(diff(lons))
global <- abs(max(lons) + step_lon - 360 - min(lons)) < 1e-9
if (global) { lons <- c(lons, min(lons) + 360); z <- cbind(z, z[, 1]) }   # close the seam at 180 deg
amax <- max(abs(grid$anomaly))
if (amax == 0) stop("D2F-E2005: ", "The field equals its zonal mean everywhere; there is nothing to map.")
bw <- diff(pretty(c(-amax, amax), n = 10))[1]                  # band width (data unit)
edges <- seq(floor(min(grid$anomaly) / bw) * bw, ceiling(max(grid$anomaly) / bw) * bw, by = bw)
bands <- isoband::isobands(lons, lats, z, edges[-length(edges)], edges[-1])
geoms <- isoband::iso_to_sfg(bands)
has <- vapply(bands, function(b) length(b$x) > 0, logical(1))
field <- sf::st_sf(mid = (edges[-length(edges)] + bw / 2)[has],
                   geometry = sf::st_sfc(geoms[has], crs = 4326))
lat_lo <- min(lats); lat_hi <- max(lats); lon_lo <- min(lons); lon_hi <- max(lons)
full <- global && lat_lo <= -90 + 1e-9 && lat_hi >= 90 - 1e-9
dens <- function(a, b) seq(a, b, length.out = max(2, ceiling(b - a) + 1))   # a vertex every degree
edge_pts <- dens(lat_lo, lat_hi); rim <- dens(lon_lo, lon_hi)
outline <- sf::st_sfc(sf::st_polygon(list(rbind(cbind(lon_lo, edge_pts), cbind(rim, lat_hi),
  cbind(lon_hi, rev(edge_pts)), cbind(rev(rim), lat_lo)))), crs = 4326)
fmt_lat <- function(lat) paste0(abs(lat), "\u00b0", ifelse(lat > 0, "N", ifelse(lat < 0, "S", "")))
fmt_lon <- function(lo) paste0(abs(lo), "\u00b0", ifelse(lo > 0, "E", ifelse(lo < 0, "W", "")))
PAR <- c(-60, -30, 30, 60); PAR <- PAR[PAR > lat_lo & PAR < lat_hi]   # reference parallels inside the map
# Equal Earth (equal area); +over keeps points at lon 180 on the east edge instead of
# wrapping them to -180, which would draw a line across the map
crs_map <- "+proj=eqearth +lon_0=0 +datum=WGS84 +units=m +no_defs +over"
coast <- sf::st_geometry(rnaturalearth::ne_coastline(110, returnclass = "sf"))
if (!full) {   # crop the coastlines to the mapped area (in the projected plane, where parallels are straight)
  coast <- sf::st_intersection(sf::st_transform(coast, crs_map), sf::st_transform(outline, crs_map))
  coast <- coast[!sf::st_is_empty(coast)]
  coast <- suppressWarnings(sf::st_collection_extract(coast, "LINESTRING"))
}
parallels <- if (length(PAR)) sf::st_sfc(lapply(PAR, function(la) sf::st_linestring(cbind(rim, la))), crs = 4326)

## ---- 5d. Draw ---------------------------------------------------------------
W <- 183
ink <- nature_pal[["ink"]]
# Diverging scale centred on 0, matched in lightness: bands the same distance from 0 get
# the same CIELAB L* on both sides (blue below, vermillion above the zonal mean), from L* 93
# next to 0 down to L* 35 for the band farthest from 0; each colour is the point of the path
# white -> Okabe-Ito colour -> ink with the target L*.
mids <- edges[-length(edges)] + bw / 2; nb <- length(mids)
lab_l <- function(cols) grDevices::convertColor(t(grDevices::col2rgb(cols)) / 255, from = "sRGB", to = "Lab")[, 1]
target <- 93 - (93 - 35) * (abs(mids) - bw / 2) / max(max(abs(mids)) - bw / 2, bw)
bin_col <- character(length(mids))
for (s in c("blue", "vermillion")) {
  k <- if (s == "blue") mids < 0 else mids > 0
  path <- grDevices::colorRampPalette(c("white", nature_pal[[s]], ink))(401); lp <- lab_l(path)
  bin_col[k] <- path[vapply(target[k], function(v) which.min(abs(lp - v)), 1L)]
}
minus_lab <- function(v) sub("-", "\u2212", format(v, trim = TRUE), fixed = TRUE)
unit_txt <- if (nzchar(VAR_UNIT)) paste0(" (", VAR_UNIT, ")") else ""
key_one <- paste0(lev_txt, VAR_LABEL, " minus zonal mean", unit_txt)   # one line below the map,
key_right <- paste(strwrap(key_one, 24), collapse = "\n")                # wrapped beside it
n_title <- length(strsplit(key_right, "\n")[[1]])
make_map <- function(pos, key_len) {
  horiz <- pos == "bottom"
  ggplot() +
    geom_sf(data = field, aes(fill = mid), colour = NA) +
    { if (length(PAR)) geom_sf(data = parallels, colour = nature_pal[["grey_mid"]], linewidth = pt_line(0.25)) } +
    geom_sf(data = coast, colour = ink, linewidth = pt_line(0.25)) +
    geom_sf(data = outline, fill = NA, colour = ink, linewidth = pt_line(0.25)) +
    scale_fill_stepsn(colours = bin_col[c(1, seq_along(bin_col), length(bin_col))],
                      values = c(0, scales::rescale(mids, from = range(edges)), 1),
                      breaks = edges, limits = range(edges), labels = minus_lab,
                      name = if (horiz) key_one else key_right,
                      guide = guide_coloursteps(show.limits = TRUE, title.position = "top",
                        direction = if (horiz) "horizontal" else "vertical",
                        theme = theme(legend.key.width = unit(if (horiz) key_len else 2.5, "mm"),
                                      legend.key.height = unit(if (horiz) 2.5 else key_len, "mm")))) +
    coord_sf(crs = crs_map, expand = FALSE, datum = NA) +
    theme_nature() +
    theme(axis.line = element_blank(), axis.ticks = element_blank(), axis.text = element_blank(),
          axis.title = element_blank(), legend.position = pos,
          legend.title = element_text(size = NATURE$small_pt, lineheight = 1.1, margin = margin(b = 1.5, unit = "mm")),
          legend.margin = if (horiz) margin(1.5, 0, 0, 0, "mm") else margin(0, 0, 0, 2, "mm"),
          plot.margin = margin(1, 1, 1, 1, "mm"))
}
# Map height from its own aspect ratio, so it fills the width with no empty band. The key
# sits on the right (bands 2.6-3.6 mm tall) unless the map is too short for it; then it
# runs along the bottom.
bb <- sf::st_bbox(sf::st_transform(outline, crs_map))
aspect <- unname((bb["xmax"] - bb["xmin"]) / (bb["ymax"] - bb["ymin"]))
map_h <- panel_size_mm(make_map("right", 3 * nb), W, 100)$width_mm[1] / aspect
key_len <- min(3.6 * nb, 36, map_h - 2.4 * n_title - 4)
pos <- if (key_len >= 2.6 * nb) "right" else "bottom"
if (pos == "bottom") key_len <- min(8 * nb, 0.6 * W)
fig <- make_map(pos, key_len)
ps <- panel_size_mm(fig, W, 100)
H <- ceiling(2 * (ps$width_mm[1] / aspect + 100 - ps$height_mm[1])) / 2
if (H > NATURE$max_height_mm) stop("D2F-E4003: ", "The map would be ", H, " mm tall; the limit is ", NATURE$max_height_mm, " mm.")
# Latitude labels just outside the map's left edge, where the Equal Earth outline curves
# inward; a label is drawn only if it fits between the outline and the panel edge.
mpm <- unname(bb["xmax"] - bb["xmin"]) / ps$width_mm[1]          # map metres per mm
to_xy <- function(lon, lat) sf::st_coordinates(sf::st_transform(
  sf::st_sfc(sf::st_multipoint(cbind(lon, lat)), crs = 4326), crs_map))[, 1:2, drop = FALSE]
if (length(PAR)) {
  rim_xy <- to_xy(lon_lo, seq(lat_lo, lat_hi, by = 0.25)); par_xy <- to_xy(lon_lo, PAR)
  x_lab <- vapply(par_xy[, 2], function(y) min(rim_xy[abs(rim_xy[, 2] - y) <= 1.5 * mpm, 1]), 0) - 0.8 * mpm
  lab_par <- fmt_lat(PAR); half_h <- 0.5 * NATURE$small_pt * 25.4 / 72 * mpm
  fits <- x_lab - text_width_mm(lab_par, NATURE$small_pt) * mpm >= bb[["xmin"]] + 0.3 * mpm &
    par_xy[, 2] - half_h >= bb[["ymin"]] & par_xy[, 2] + half_h <= bb[["ymax"]]
  if (any(fits))
    fig <- fig + annotate("text", x = x_lab[fits], y = par_xy[fits, 2], label = lab_par[fits], hjust = 1,
                          size = pt_text(NATURE$small_pt), family = FONT, colour = ink)
}

## ---- 5e. Statistics for the legend (from the plotted grid) ----------------
wt <- cos(grid$lat * pi / 180)                                  # area weight of a grid point
rms_of <- function(k) if (any(k) && sum(wt[k]) > 0) sqrt(sum(wt[k] * grid$anomaly[k]^2) / sum(wt[k])) else NA_real_
rms <- rms_of(rep(TRUE, nrow(grid))); rms_n <- rms_of(grid$lat > 0); rms_s <- rms_of(grid$lat < 0)
both <- !is.na(rms_n) && !is.na(rms_s)
row_rms <- tapply(grid$anomaly, factor(grid$lat, levels = lats),       # RMS on each latitude circle
                  function(v) sqrt(sum(v^2) / length(v)))
lat_pk <- lats[which.max(row_rms)]
i_hi <- which(grid$anomaly == max(grid$anomaly)); i_lo <- which(grid$anomaly == min(grid$anomaly))
on_pk <- all(grid$lat[c(i_lo, i_hi)] == lat_pk)                 # both extremes on the peak circle
fmt_ll <- function(lon, lat) paste0(fmt_lat(lat), ", ", fmt_lon(ifelse(lon > 180, lon - 360, lon)))
at_ll <- function(i) paste(fmt_ll(grid$lon[i], grid$lat[i]), collapse = " and ")   # all tied points
dec <- max(0, 1 - floor(log10(bw)))                             # decimals: one finer than the bands
u <- if (nzchar(VAR_UNIT)) paste0(" ", VAR_UNIT) else ""
fmt_v <- function(v, plus = FALSE, d = dec)
  paste0(if (plus && v > 0) "+", sub("-", "\u2212", sprintf(paste0("%.", d, "f"), v), fixed = TRUE), u)
zonal <- data.frame(lat = lats, zonal_mean = grid$zonal_mean[match(lats, grid$lat)],
                    n = as.vector(table(factor(grid$lat, levels = lats))), rms_departure = as.vector(row_rms))

## ---- 5f. Check, legend, save, source data ---------------------------------
name <- paste0("fig_anomaly_map_", MODE)
nature_check(fig, W, H)
subj <- paste0(lev_txt, VAR_LABEL); subj <- paste0(toupper(substr(subj, 1, 1)), substring(subj, 2))
hem <- if (!both) "" else if (abs(rms_s - rms_n) < 0.5 * 10^-(dec + 1)) "about equally far from its zonal mean in both hemispheres" else
  paste0("further from its zonal mean in the ", if (rms_s > rms_n) "Southern than in the Northern"
         else "Northern than in the Southern", " Hemisphere")
only <- if (both) "" else if (is.na(rms_n)) "Southern" else "Northern"
ext <- paste0("the lowest departure (", fmt_v(min(grid$anomaly)), " at ", at_ll(i_lo), ") and the highest (",
              fmt_v(max(grid$anomaly), TRUE), " at ", at_ll(i_hi), ")")
lat_rng <- paste0(fmt_lat(lat_lo), "\u2013", fmt_lat(lat_hi))
lon_rng <- if (global) "all longitudes" else paste0(fmt_lon(lon_lo), "\u2013", fmt_lon(lon_hi))
not_used <- c(if (cnt$n_lev - nrow(grid) > 0) paste0(cnt$n_lev - nrow(grid), " excluded for missing values"),
              if (cnt$na_lev > 0) paste0(cnt$na_lev, " rows without a pressure level not used"))
legend_txt <- paste0("Fig. | ", subj,
  if (both) paste0(" departs ", hem, ", and furthest along ")
  else paste0(" (", only, " Hemisphere data only) departs furthest from its zonal mean along "),
  fmt_lat(lat_pk), if (on_pk) ", where both extremes lie", ". ",
  "Colour shows ", VAR_LABEL, " minus its mean over ", if (global) "all longitudes" else "the mapped longitudes",
  " at the same latitude (zonal mean), in bands ", format(bw), u, " wide with 0 as a band edge (blue below, ",
  "vermillion above the zonal mean; bands the same distance from 0 have the same lightness; bands ",
  "interpolated linearly between grid points); black lines are coastlines (Natural Earth, 1:110 million)",
  if (length(PAR)) paste0(" and grey lines mark latitudes ", paste(fmt_lat(PAR), collapse = ", ")), ". ",
  "Equal Earth equal-area projection", if (!full) ", cropped to the data", ". Grid: ",
  length(unique(grid$lon180)), " \u00d7 ", length(lats), " points (", step_lon, "\u00b0 spacing; ", lat_rng, ", ",
  lon_rng, if (!is.na(lev_use)) paste0("; ", format(lev_use), " hPa"), "; ", format(nrow(grid), big.mark = ","), " values",
  if (length(not_used)) paste0("; ", paste(not_used, collapse = "; ")), "). ",
  "Area-weighted (cosine of latitude) root-mean-square departure: ",
  if (both) paste0(fmt_v(rms_s, d = dec + 1), " in the Southern and ", fmt_v(rms_n, d = dec + 1),
                   " in the Northern Hemisphere (", fmt_v(rms, d = dec + 1), if (full) " globally" else " over the map",
                   if (any(grid$lat == 0)) "; the equator row counts in neither hemisphere", ")")
  else paste0(fmt_v(rms, d = dec + 1), " over the map"),
  "; on the ", fmt_lat(lat_pk), " circle it is ", fmt_v(max(row_rms), d = dec + 1), ", the largest of any latitude. ",
  if (on_pk) paste0("Both ", ext, " lie on that circle. ") else paste0("Extremes: ", ext, ". "),
  if (demo) paste0("Data: NCEP/NCAR Reanalysis 1 air temperature as distributed in the R ",
                   "package metR (dataset temperature, which its documentation describes as a ",
                   "global air temperature field for one date, 9 July 2017, so the map shows one ",
                   "day rather than a long-term mean).")
  else paste0("Data: ", basename(DATA_FILE), "."))
save_nature(fig, name, W, H)
src <- grid[, c("lon", "lat", "value", "zonal_mean", "anomaly")]; names(src)[3] <- VALUE_COL
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(zonal, file.path("nature_figures", paste0(name, "_source_data_zonal_mean.csv")))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
