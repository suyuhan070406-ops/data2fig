## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's penguins data, needs R 4.5 or later)
## Your CSV: one row per case (a bird, a sample, a car), a group column (read as text; up to 7
## groups) and two or more numeric trait columns in any units (each trait is standardised to
## mean 0 and s.d. 1 before the PCA). Rows missing the group or any trait are excluded and
## counted per field; the script stops with a message if a column is missing, a trait is not
## numeric or a trait has the same value in every row.
GROUP  <- "species"                                               # group column (colours)
TRAITS <- c("bill_len", "bill_dep", "flipper_len", "body_mass")   # numeric trait columns
## Wording (NULL = the demo's wording for the demo, neutral wording built from your columns)
TRAIT_NAMES <- NULL   # one plain name per TRAITS column, e.g. c("bill length", "bill depth", ...)
GROUP_NOUN  <- NULL   # what GROUP is, for the key title and legend, e.g. "species"
CASES       <- NULL   # what one row is, plural, e.g. "birds"

## =========================================================================
##  5. The figure: principal component analysis (PCA) of standardised traits
##     Message: where the groups lie on the first two principal components;
##     variance explained on the axes, loadings and group effects in the legend.
##     Standardised in SQL in SQL mode.   (89 mm wide; height set by the data so
##     that both axes are drawn to the same scale)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
if (demo) {
  if (!exists("penguins", where = asNamespace("datasets")))
    stop("D2F-E6002: ", "datasets::penguins needs R 4.5 or later; set DATA_FILE to a CSV instead.")
  input <- as.data.frame(datasets::penguins)[, c("species", "bill_len", "bill_dep", "flipper_len", "body_mass")]
  input$species <- as.character(input$species)
  message("Using the built-in demo data: datasets::penguins")
} else message("Reading data from ", normalizePath(DATA_FILE))
fields <- c(GROUP, TRAITS)
if (length(TRAITS) < 2 || anyDuplicated(fields)) stop("D2F-E3001: ", "Set GROUP and at least two different TRAITS columns in the header.")
need_cols <- function(have) {
  miss <- setdiff(fields, have)
  if (length(miss)) stop("D2F-E2001: ", sprintf("Column(s) %s not found in the data (it has: %s). Set GROUP and TRAITS in the header.",
                                 paste(miss, collapse = ", "), paste(have, collapse = ", ")))
}
ts <- paste0("t", seq_along(TRAITS))            # internal trait names (any column name works)

## ---- 5a. Read, check and standardise (the only part that differs by MODE) --
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(x) paste0('"', gsub('"', '""', x), '"')
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  if (!demo)   # the group column is read as text, as in R mode
    DBI::dbExecute(con, sprintf(
      "CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], types = {'%s': 'VARCHAR'})",
      gsub("'", "''", normalizePath(DATA_FILE)), gsub("'", "''", GROUP)))
  q1 <- function(sql) unlist(DBI::dbGetQuery(con, sql))
  num <- sprintf("TRY_CAST(%s AS DOUBLE)", qi(TRAITS))
  n_in <- q1("SELECT COUNT(*) FROM raw_data")
  na_n <- q1(sprintf("SELECT COUNT(*) - COUNT(%s), %s FROM raw_data", qi(GROUP),
                     paste(sprintf("COUNT(*) - COUNT(%s)", num), collapse = ", ")))
  bad_num <- q1(paste0("SELECT ", paste(sprintf("COUNT(%s) - COUNT(%s)", qi(TRAITS), num), collapse = ", "), " FROM raw_data"))
  z <- paste(sprintf("(%1$s - AVG(%1$s) OVER ()) / STDDEV_SAMP(%1$s) OVER () AS %2$s", num, ts), collapse = ",\n")
  d <- DBI::dbGetQuery(con, sprintf("SELECT CAST(%s AS VARCHAR) AS grp, %s FROM raw_data WHERE %s IS NOT NULL AND %s",
                                    qi(GROUP), z, qi(GROUP), paste(sprintf("%s IS NOT NULL", num), collapse = " AND ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  if (demo) raw <- read_input(input) else {
    need_cols(names(read.csv(DATA_FILE, nrows = 1, check.names = FALSE)))
    raw <- read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE,   # the group column as text
                    colClasses = setNames("character", GROUP))
  }
  need_cols(names(raw))
  n_in <- nrow(raw)
  g <- as.character(raw[[GROUP]])
  num <- lapply(TRAITS, function(f) suppressWarnings(as.numeric(raw[[f]])))
  na_n <- c(sum(is.na(g)), vapply(num, function(v) sum(is.na(v)), numeric(1)))
  bad_num <- mapply(function(v, f) sum(!is.na(raw[[f]]) & is.na(v)), num, TRAITS)
  k <- !is.na(g) & Reduce(`&`, lapply(num, function(v) !is.na(v)))
  d <- data.frame(grp = g[k])
  for (i in seq_along(TRAITS)) { v <- num[[i]][k]; d[[ts[i]]] <- (v - mean(v)) / sd(v) }
}
## R and DuckDB standardise with rounding differences near 1e-16; 10 decimals make both modes agree exactly
for (t in ts) d[[t]] <- round(d[[t]], 10)
d <- d[do.call(order, unname(as.list(d))), ]; rownames(d) <- NULL
names(na_n) <- fields; names(bad_num) <- TRAITS
if (any(bad_num > 0))
  stop("D2F-E2002: ", sprintf("Trait column(s) with values that are not numbers: %s. TRAITS must be numeric columns.",
               paste(sprintf("%s (%d rows)", TRAITS[bad_num > 0], as.integer(bad_num[bad_num > 0])), collapse = ", ")))
message(sprintf("[%s mode] rows read: %d; missing values: %s; rows excluded: %d (a row can miss several fields); used: %d",
                toupper(MODE), as.integer(n_in), paste(sprintf("%s %d", fields, as.integer(na_n)), collapse = ", "),
                as.integer(n_in - nrow(d)), nrow(d)))
if (nrow(d) < 3) stop("D2F-E3001: ", "Fewer than 3 complete rows: a PCA needs more data.")
flat <- vapply(ts, function(t) !all(is.finite(d[[t]])), logical(1))
if (any(flat)) stop("D2F-E1001: ", sprintf("Trait(s) with the same value in every used row (cannot be standardised): %s. Remove them from TRAITS.",
                            paste(TRAITS[flat], collapse = ", ")))
sp <- sort(unique(d$grp))
if (length(sp) > length(nature_series))
  stop("D2F-E2001: ", sprintf("Column %s has %d groups; the colour key can show at most %d. Merge groups or choose another GROUP column.",
               GROUP, length(sp), length(nature_series)))

## Wording: the header settings, or the demo's terms, or neutral terms from your columns
if (is.null(TRAIT_NAMES)) TRAIT_NAMES <- if (demo) c("bill length", "bill depth", "flipper length", "body mass") else TRAITS
if (is.null(GROUP_NOUN)) GROUP_NOUN <- if (demo) "species" else GROUP
if (is.null(CASES)) CASES <- if (demo) "birds" else "cases"
if (length(TRAIT_NAMES) != length(TRAITS)) stop("D2F-E1001: ", "TRAIT_NAMES needs one name per TRAITS column.")
show <- setNames(sp, sp)                                     # names in the key
if (demo) show[sp == "Adelie"] <- "Ad\u00e9lie"

## ---- 5b. PCA (identical in both modes; data already standardised) ----------
X <- as.matrix(d[ts]); colnames(X) <- TRAITS
pc <- prcomp(X, center = FALSE, scale. = FALSE)
ve <- 100 * pc$sdev^2 / sum(pc$sdev^2)
## sign convention: the largest loading of each component is positive (scores and loadings flip together)
rot <- pc$rotation[, 1:2, drop = FALSE]
sg <- apply(rot, 2, function(r) sign(r[which.max(round(abs(r), 8))]))
rot <- sweep(rot, 2, sg, "*")
s <- data.frame(group = d$grp, PC1 = pc$x[, 1] * sg[1], PC2 = pc$x[, 2] * sg[2])
eta <- if (length(sp) > 1) vapply(c("PC1", "PC2"), function(v) summary(lm(s[[v]] ~ s$group))$r.squared, numeric(1))

## ---- 5c. Draw ---------------------------------------------------------------
shade <- function(col, amount = 0.35) { m <- grDevices::col2rgb(col) / 255; grDevices::rgb(t(m * (1 - amount))) }
cols <- setNames(nature_series[seq_along(sp)], sp)
## axes end at labelled ticks; when no tick lies within 10 % beyond the data, allow up to 15 %
## before falling back to ticks inside the data
end_at_ticks <- function(v) {
  a <- nice_axis(v)
  if (min(a$breaks) > min(v) || max(a$breaks) < max(v)) {
    b <- nice_axis(v, max_over = 0.15)
    if (min(b$breaks) <= min(v) && max(b$breaks) >= max(v)) a <- b
  }
  a
}
ax1 <- end_at_ticks(s$PC1); ax2 <- end_at_ticks(s$PC2)
lab_minus <- scales::label_number(style_negative = "minus")
key_title <- paste0(toupper(substr(GROUP_NOUN, 1, 1)), substring(GROUP_NOUN, 2))
fig <- ggplot(s, aes(PC1, PC2, fill = group, colour = group)) +
  geom_hline(yintercept = 0, linewidth = pt_line(0.25), colour = nature_pal[["grey_light"]]) +
  geom_vline(xintercept = 0, linewidth = pt_line(0.25), colour = nature_pal[["grey_light"]]) +
  geom_point(shape = 21, size = 1.3, stroke = pt_stroke(0.25)) +
  scale_fill_manual(values = scales::alpha(cols, 0.6), labels = show, name = key_title) +
  scale_colour_manual(values = shade(cols), labels = show, name = key_title) +
  scale_x_continuous(breaks = ax1$breaks, limits = ax1$limits, expand = c(0, 0), labels = lab_minus) +
  scale_y_continuous(breaks = ax2$breaks, limits = ax2$limits, expand = c(0, 0), labels = lab_minus) +
  labs(x = sprintf("PC1 (%.1f%% of variance)", ve[1]), y = sprintf("PC2 (%.1f%% of variance)", ve[2])) +
  guides(fill = guide_legend(nrow = if (length(sp) > 4) 2 else 1, override.aes = list(size = 1.6))) +
  theme_nature() + theme(legend.position = "top", legend.justification = "left",
                         legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(1, "mm"),
                         legend.key.spacing.x = unit(1.5, "mm"), legend.title = element_text(size = NATURE$small_pt),
                         plot.margin = margin(1, 3, 1, 1, "mm"))
## height: the panel is as tall as its width times the y/x data ratio (equal scales), 45-140 mm
W <- 89; ps <- panel_size_mm(fig, W, 80)
H <- min(140, max(45, ceiling(80 - ps$height_mm + ps$width_mm * diff(ax2$limits) / diff(ax1$limits))))
fig <- fig + coord_fixed(ratio = 1)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_pca_scores_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
src <- function(part) file.path("nature_figures", paste0(name, "_source_data", part, ".csv"))
write_source(transform(s, group = unname(show[group])), src(""))                 # one row per plotted point
write_source(data.frame(trait = TRAITS, name = TRAIT_NAMES, PC1 = rot[, 1], PC2 = rot[, 2]), src("_loadings"))
write_source(data.frame(component = paste0("PC", seq_along(ve)), sd = pc$sdev, percent_variance = ve), src("_variance"))
words <- c("two", "three", "four", "five", "six", "seven", "eight", "nine")
n_tr <- if (length(TRAITS) <= 9) words[length(TRAITS) - 1] else as.character(length(TRAITS))
and_list <- function(x) if (length(x) > 1) paste(paste(head(x, -1), collapse = ", "), "and", tail(x, 1)) else x
load_txt <- function(v) paste(sprintf("%s %s", TRAIT_NAMES, sub("^-", "\u2212", sprintf("%.2f", ifelse(abs(v) < 0.005, 0, v)))),
                              collapse = ", ")
legend_txt <- paste0("Fig. | Principal component scores of ", n_tr, " standardised traits, by ", GROUP_NOUN, ". ",
  "Each point is one of ", nrow(s), " ", CASES, ", coloured by ", GROUP_NOUN, " (key; fill semi-transparent, so ",
  "overlapping points stay visible); traits: ", and_list(TRAIT_NAMES), ", each standardised to mean 0 and s.d. 1. ",
  sprintf("PC1 and PC2 explain %.1f%% and %.1f%% of the variance; both axes are drawn to the same scale and the ", ve[1], ve[2]),
  "thin grey lines mark zero. Loadings on PC1: ", load_txt(rot[, 1]), "; on PC2: ", load_txt(rot[, 2]), ". ",
  if (length(eta)) sprintf("Differences between %s account for %.0f%% of the variance of PC1 scores and %.0f%% of PC2 scores (R%s of a one-way analysis of variance). ",
                           GROUP_NOUN, 100 * eta[1], 100 * eta[2], "\u00b2"),
  if (n_in > nrow(s)) sprintf("%d of %d rows were excluded for missing values (missing per field: %s; a row can miss several). ",
                              as.integer(n_in - nrow(s)), as.integer(n_in),
                              paste(sprintf("%s %d", c(GROUP_NOUN, TRAIT_NAMES)[na_n > 0], as.integer(na_n[na_n > 0])), collapse = ", ")),
  if (demo) "Data: R dataset penguins (Gorman, Williams and Fraser, PLoS ONE 9, e90081; 2014)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
