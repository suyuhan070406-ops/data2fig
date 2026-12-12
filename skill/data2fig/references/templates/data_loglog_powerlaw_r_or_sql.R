## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (MASS::Animals: body and brain mass of 28 species)
## Your CSV: one row per item (species, sample, machine, ...) with the three columns below.
## X and Y must be numbers above 0 (log axes). Rows with a missing name, a missing value or a
## value of 0 or less are counted per field and left out; text in a number column stops the script.
ID_COL    <- "species"   # column: name of each item (text), used to label and to exclude items
X_COL     <- "body"      # column: the x quantity, > 0 (demo: body mass, kg)
Y_COL     <- "brain"     # column: the y quantity, > 0 (demo: brain mass, g)
## Items shown as open circles but left out of the fit. Decide this BEFORE looking at the fit
## and give the reason. NULL = the demo's three dinosaurs for the demo data, none for your CSV.
EXCLUDE     <- NULL      # e.g. c("Brachiosaurus", "Triceratops"); character(0) = fit every row
EXCLUDE_WHY <- NULL      # reason for the legend, e.g. "not mammals; brain masses estimated from fossils"
LABEL_IDS   <- NULL      # items to name in the plot; NULL = "Human" for the demo, none for your CSV
## Wording. NULL = the demo's wording for the demo data; for your CSV, the column names.
X_TITLE   <- NULL        # x-axis title with unit, e.g. "Body mass (kg)"
Y_TITLE   <- NULL        # y-axis title with unit, e.g. "Brain mass (g)"
ITEMS     <- NULL        # plural noun for the rows in the legend, e.g. "species"; CSV default "items"
FIT_KEY   <- NULL        # group name of the fitted points, e.g. "Mammals" (key: "Mammals (fitted)")
EXCL_KEY  <- NULL        # group name of the EXCLUDE points, e.g. "Dinosaurs" (key: "... (not fitted)")

## =========================================================================
##  5. The figure: a power law y = a * x^b on log-log axes, fitted as a
##     straight least-squares line on log10 scales (exponent b with 95 % CI)
##     Demo message: across 25 mammals, brain mass scales with body mass to
##     the power 0.75; the 3 dinosaurs (not mammals) are shown, not fitted.
##                                                               (89 x 70 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = cran_repos())
demo <- is.null(DATA_FILE)
if (demo) {
  a <- MASS::Animals
  input <- data.frame(species = rownames(a), body = a$body, brain = a$brain)
  names(input) <- c(ID_COL, X_COL, Y_COL)
  message("Using the built-in demo data: MASS::Animals")
} else message("Reading data from ", normalizePath(DATA_FILE))
word <- function(setting, demo_text, csv_text) if (!is.null(setting)) setting else if (demo) demo_text else csv_text
col_title <- function(col) { t <- gsub("[._]+", " ", col); paste0(toupper(substr(t, 1, 1)), substring(t, 2)) }
lower1 <- function(s) if (grepl("^[A-Z][a-z]", s)) paste0(tolower(substr(s, 1, 1)), substring(s, 2)) else s
excl     <- word(EXCLUDE, c("Brachiosaurus", "Dipliodocus", "Triceratops"), character(0))
excl_why <- word(EXCLUDE_WHY, paste("they are not mammals and their brain masses were estimated from",
                                    "fossil braincases"), NULL)
if (length(excl) && is.null(excl_why))
  stop("D2F-E1001: ", "EXCLUDE leaves items out of the fit: give the reason, decided before fitting, in EXCLUDE_WHY.",
       call. = FALSE)
named    <- word(LABEL_IDS, "Human", character(0))
x_title  <- word(X_TITLE, "Body mass (kg)", col_title(X_COL))
y_title  <- word(Y_TITLE, "Brain mass (g)", col_title(Y_COL))
items    <- word(ITEMS, "species", "items")
fit_noun <- lower1(word(FIT_KEY, "Mammals", items))
exc_noun <- lower1(word(EXCL_KEY, "Dinosaurs", "items"))
key_fit  <- if (!is.null(FIT_KEY)) paste0(FIT_KEY, " (fitted)") else if (demo) "Mammals (fitted)" else "Fitted"
key_exc  <- if (!is.null(EXCL_KEY)) paste0(EXCL_KEY, " (not fitted)") else if (demo) "Dinosaurs (not fitted)" else "Not fitted"
if (!demo && (is.null(X_TITLE) || is.null(Y_TITLE)))
  message("Axis titles are the column names: set X_TITLE and Y_TITLE (with units in parentheses) in ",
          "the header; until then the check warns \"no unit in parentheses\".")
cols <- c(id = ID_COL, x = X_COL, y = Y_COL)
no_cols <- function(have) stop("D2F-E2001: ", "The data need the columns ", paste(setdiff(cols, have), collapse = ", "),
                               " (set ID_COL, X_COL and Y_COL in the header). Columns found: ",
                               paste(have, collapse = ", "), call. = FALSE)

## ---- 5a. Read and transform (the only part that differs by MODE) ----------
## Per field: missing values, text in a number column, values of 0 or less; then the
## complete rows with x > 0 and y > 0, sorted on a full key so both modes agree.
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  have <- names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0"))
  if (length(setdiff(cols, have))) no_cols(have)
  q  <- setNames(sprintf('"%s"', gsub('"', '""', cols)), names(cols))
  nx <- sprintf("TRY_CAST(%s AS DOUBLE)", q[["x"]]); ny <- sprintf("TRY_CAST(%s AS DOUBLE)", q[["y"]])
  cnt <- function(cond, as) sprintf("SUM(CASE WHEN %s THEN 1 ELSE 0 END) AS %s", cond, as)
  counts <- DBI::dbGetQuery(con, paste("SELECT COUNT(*) AS n,",
    cnt(paste(q[["id"]], "IS NULL"), "na_id"), ",", cnt(paste(q[["x"]], "IS NULL"), "na_x"), ",",
    cnt(paste(q[["y"]], "IS NULL"), "na_y"), ",",
    cnt(sprintf("%s IS NOT NULL AND %s IS NULL", q[["x"]], nx), "bad_x"), ",",
    cnt(sprintf("%s IS NOT NULL AND %s IS NULL", q[["y"]], ny), "bad_y"), ",",
    cnt(paste(nx, "<= 0"), "low_x"), ",", cnt(paste(ny, "<= 0"), "low_y"), "FROM raw_data"))
  pts <- DBI::dbGetQuery(con, sprintf(paste(
    "SELECT CAST(%s AS VARCHAR) AS id, %s AS x, %s AS y, LOG10(%s) AS log_x, LOG10(%s) AS log_y",
    "FROM raw_data WHERE %s IS NOT NULL AND %s > 0 AND %s > 0 ORDER BY x, y, id"),
    q[["id"]], nx, ny, nx, ny, q[["id"]], nx, ny))
  DBI::dbDisconnect(con, shutdown = TRUE)
  counts <- lapply(counts, as.numeric)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  if (length(setdiff(cols, names(raw)))) no_cols(names(raw))
  num <- function(v) if (is.numeric(v)) as.numeric(v) else suppressWarnings(as.numeric(as.character(v)))
  id <- raw[[ID_COL]]; x <- num(raw[[X_COL]]); y <- num(raw[[Y_COL]])
  counts <- list(n = nrow(raw), na_id = sum(is.na(id)),
                 na_x = sum(is.na(raw[[X_COL]])), na_y = sum(is.na(raw[[Y_COL]])),
                 bad_x = sum(!is.na(raw[[X_COL]]) & is.na(x)), bad_y = sum(!is.na(raw[[Y_COL]]) & is.na(y)),
                 low_x = sum(x <= 0, na.rm = TRUE), low_y = sum(y <= 0, na.rm = TRUE))
  keep <- !is.na(id) & !is.na(x) & !is.na(y)
  keep[keep] <- x[keep] > 0 & y[keep] > 0
  pts <- data.frame(id = as.character(id[keep]), x = x[keep], y = y[keep])
  pts$log_x <- log10(pts$x); pts$log_y <- log10(pts$y)
  pts <- pts[order(pts$x, pts$y, pts$id, method = "radix"), ]   # radix = byte order, as in DuckDB
}
rownames(pts) <- NULL
if (counts$bad_x + counts$bad_y > 0)
  stop("D2F-E2002: ", "Values that are not numbers: ", X_COL, " in ", counts$bad_x, " rows, ", Y_COL, " in ", counts$bad_y,
       " rows. Fix them in the CSV (write missing values as empty cells or NA).", call. = FALSE)
n_in <- counts$n; n_out <- n_in - nrow(pts)
n_miss <- c(counts$na_id, counts$na_x, counts$na_y); n_low <- c(counts$low_x, counts$low_y)
message(sprintf(paste("[%s mode] rows read: %d, used: %d, left out: %d; missing values: %s %d, %s %d, %s %d",
                      "(total %d); zero or negative: %s %d, %s %d%s"),
                toupper(MODE), n_in, nrow(pts), n_out, ID_COL, n_miss[1], X_COL, n_miss[2], Y_COL, n_miss[3],
                sum(n_miss), X_COL, n_low[1], Y_COL, n_low[2],
                if (sum(n_miss) + sum(n_low) > n_out) " (some rows have more than one problem)" else ""))

## ---- 5b. Power-law fit on log10 scales (identical in both modes) -----------
lost <- setdiff(c(excl, named), pts$id)
if (length(lost)) stop("D2F-E1001: ", "EXCLUDE or LABEL_IDS name items that are not among the rows used: ",
                       paste(lost, collapse = ", "), call. = FALSE)
pts$in_fit <- !(pts$id %in% excl)
fp <- pts[pts$in_fit, ]
if (nrow(fp) < 3 || length(unique(fp$log_x)) < 2)
  stop("D2F-E3001: ", "The fit needs at least 3 items with at least 2 different x values.", call. = FALSE)
m  <- lm(log_y ~ log_x, data = fp)
b  <- coef(m)[["log_x"]]; b_ci <- confint(m)["log_x", ]; r2 <- summary(m)$r.squared
pts$line_log_y <- unname(predict(m, pts)); pts$residual <- pts$log_y - pts$line_log_y
line <- data.frame(log_x = range(fp$log_x)); line$fit <- predict(m, line)   # the fit, over the fitted range
m_all <- if (length(excl)) lm(log_y ~ log_x, data = pts) else NULL          # sensitivity: every row fitted

## ---- 5c. Log axes from the data and the panel size ------------------------
## Ticks from the 1-2-5 sequence (or every 1, 2, 3 or 5 decades); each axis ends at a
## labelled tick no more than about 10 % of the data range beyond the data.
pow_lab <- function(t) {    # tick label at log10 value t: plain numbers, or all in powers of 10
  k <- floor(t + 1e-9); mt <- round(10^(t - k))
  plain <- all(t >= -3 - 1e-9 & t <= log10(9999))
  vapply(seq_along(t), function(i) {
    if (plain) return(format(mt[i] * 10^k[i], scientific = FALSE, drop0trailing = TRUE, trim = TRUE))
    ex <- md_sup(sub("-", "\u2212", as.character(k[i])))
    if (mt[i] == 1) paste0("10", ex) else paste0(mt[i], " \u00d7 10", ex)
  }, character(1))
}
lab_mm <- function(t) {                        # printed width of each label (exponent at 5 pt)
  lab <- pow_lab(t)
  vapply(seq_along(t), function(i) {
    e <- regmatches(lab[i], regexpr(">[^<]*</sup>", lab[i]))
    if (!length(e)) return(text_width_mm(lab[i], NATURE$small_pt))
    e <- gsub("^>|</sup>$", "", e)
    text_width_mm(sub("<sup.*$", "", lab[i]), NATURE$small_pt) + text_width_mm(e, 5)
  }, numeric(1))
}
log_axis <- function(lv, len_mm, horizontal) {   # tick positions; attr "show": which are labelled
  lo <- min(lv); hi <- max(lv); span <- max(hi - lo, 0.3)
  dec <- seq(floor(lo) - 6, ceiling(hi) + 6)
  g125 <- sort(c(outer(log10(c(1, 2, 5)), dec, "+")))
  fits_gap <- function(t, show = rep(TRUE, length(t))) {
    u <- t[show]
    if (length(u) < 2) return(FALSE)
    gap <- diff(u) / diff(range(t)) * len_mm
    need <- if (horizontal) (head(lab_mm(u), -1) + tail(lab_mm(u), -1)) / 2 + 2 else rep(3.2, length(gap))
    all(gap >= need)
  }
  sets <- lapply(list("125", 1, 2, 3, 5), function(s) {
    tk <- if (identical(s, "125")) g125 else dec[dec %% s == 0]
    lower <- max(tk[tk <= lo + 1e-9]); upper <- min(tk[tk >= hi - 1e-9])
    inner <- tk[tk > lower + 1e-9 & tk < upper - 1e-9]
    t <- c(lower, inner, upper); show <- rep(TRUE, length(t))
    ## an end more than 10 % beyond the data moves to a 1-2-5 tick nearer the data; if its
    ## label then crowds the next one, that next tick stays but loses its label
    for (end in c("lower", "upper")) {
      far <- if (end == "lower") (lo - min(t)) / span > 0.1 else (max(t) - hi) / span > 0.1
      if (!far) next
      t2 <- t; show2 <- show; i <- if (end == "lower") 1 else length(t)
      t2[i] <- if (end == "lower") max(g125[g125 <= lo + 1e-9]) else min(g125[g125 >= hi - 1e-9])
      if (!fits_gap(t2, show2) && length(t2) > 2) show2[if (end == "lower") 2 else length(t2) - 1] <- FALSE
      if (fits_gap(t2, show2)) { t <- t2; show <- show2 }
    }
    list(t = structure(t, show = show), ok = fits_gap(t, show),
         n = sum(show), bare = max(lo - min(t), max(t) - hi) / span)
  })
  ok <- vapply(sets, `[[`, logical(1), "ok")
  if (!any(ok)) return(sets[[length(sets)]]$t)
  sets <- sets[ok]; target <- min(7, max(3, round(len_mm / 12) + 1))
  score <- vapply(sets, function(s) abs(s$n - target) + 10 * max(0, s$bare - 0.1), numeric(1))
  sets[[which.min(score)]]$t
}
axis_lab <- function(t) { l <- pow_lab(as.numeric(t)); l[!attr(t, "show")] <- ""; l }

## ---- 5d. Draw ---------------------------------------------------------------
lev <- c(key_fit, key_exc)
pts$grp <- factor(ifelse(pts$in_fit, key_fit, key_exc), levels = lev)
two_groups <- any(!pts$in_fit)
build <- function(bx, by, labs = NULL) {
  p <- ggplot(pts, aes(log_x, log_y)) +
    geom_line(data = line, aes(log_x, fit), colour = nature_pal[["blue"]], linewidth = pt_line(0.6)) +
    geom_point(aes(colour = grp, fill = grp), shape = 21, size = 1.4, stroke = pt_stroke(0.4)) +
    scale_colour_manual(values = setNames(c(nature_pal[["blue"]], nature_pal[["ink"]]), lev), drop = TRUE) +
    scale_fill_manual(values = setNames(c(scales::alpha(nature_pal[["blue"]], 0.45), NA), lev), drop = TRUE) +
    scale_x_continuous(breaks = as.numeric(bx), labels = axis_lab(bx), limits = range(bx), expand = c(0, 0)) +
    scale_y_continuous(breaks = as.numeric(by), labels = axis_lab(by), limits = range(by), expand = c(0, 0)) +
    labs(x = x_title, y = y_title, colour = NULL, fill = NULL) +
    theme_nature() +
    theme(axis.text.x = ggtext::element_markdown(size = NATURE$small_pt, colour = nature_pal[["ink"]]),
          axis.text.y = ggtext::element_markdown(size = NATURE$small_pt, colour = nature_pal[["ink"]]),
          legend.position = if (two_groups) "top" else "none", legend.justification = "left",
          legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(1, "mm"),
          legend.key.size = unit(3, "mm"),
          plot.margin = margin(if (two_groups) 1 else 2, max(1, lab_mm(max(bx)) / 2 + 0.5), 1, 1, "mm"))
  if (!is.null(labs) && nrow(labs))
    for (i in seq_len(nrow(labs)))
      p <- p + annotate("text", x = labs$x[i], y = labs$y[i], label = labs$id[i], hjust = labs$hjust[i],
                        vjust = labs$vjust[i], size = pt_text(NATURE$small_pt), family = FONT,
                        colour = nature_pal[["ink"]])
  p
}
W <- 89; H <- 70
y_all <- c(pts$log_y, line$fit)                    # the y axis holds the points and the drawn line
bx <- log_axis(pts$log_x, 60, TRUE); by <- log_axis(y_all, 45, FALSE)
for (pass in 1:2) {
  ps <- panel_size_mm(build(bx, by), W, H)
  bx <- log_axis(pts$log_x, ps$width_mm, TRUE); by <- log_axis(y_all, ps$height_mm, FALSE)
}
ps <- panel_size_mm(build(bx, by), W, H)
## Named items: the label goes on the side (left, right, above, below) that is clear of
## other points and of the line, and inside the panel.
to_mm <- function(lx, ly) cbind((lx - min(bx)) / diff(range(bx)) * ps$width_mm,
                                (ly - min(by)) / diff(range(by)) * ps$height_mm)
P <- to_mm(pts$log_x, pts$log_y)
L <- to_mm(seq(line$log_x[1], line$log_x[2], length.out = 200),
           seq(line$fit[1], line$fit[2], length.out = 200))
labs <- do.call(rbind, lapply(named, function(nm) {
  i <- match(nm, pts$id); w <- text_width_mm(nm, NATURE$small_pt); h <- 2.3; gp <- 1.2
  px <- P[i, 1]; py <- P[i, 2]
  box <- list(left = c(px - gp - w, px - gp, py - h / 2, py + h / 2),
              right = c(px + gp, px + gp + w, py - h / 2, py + h / 2),
              above = c(px - w / 2, px + w / 2, py + gp, py + gp + h),
              below = c(px - w / 2, px + w / 2, py - gp - h, py - gp))
  score <- vapply(box, function(bb) {
    inside <- function(M, pad) M[, 1] > bb[1] - pad & M[, 1] < bb[2] + pad & M[, 2] > bb[3] - pad & M[, 2] < bb[4] + pad
    sum(inside(P[-i, , drop = FALSE], 0.9)) + sum(inside(L, 0.3)) +
      100 * (bb[1] < 0.5 || bb[2] > ps$width_mm - 0.5 || bb[3] < 0.5 || bb[4] > ps$height_mm - 0.5)
  }, numeric(1))
  s <- names(box)[which.min(score)]
  off <- gp * c(diff(range(bx)) / ps$width_mm, diff(range(by)) / ps$height_mm)
  data.frame(id = nm, x = pts$log_x[i] + switch(s, left = -off[1], right = off[1], 0),
             y = pts$log_y[i] + switch(s, above = off[2], below = -off[2], 0),
             hjust = switch(s, left = 1, right = 0, 0.5), vjust = switch(s, above = 0, below = 1, 0.5))
}))
fig <- build(bx, by, labs)

## ---- 5e. Check, save, source data, legend ---------------------------------
name <- paste0("fig_loglog_powerlaw_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
src <- data.frame(pts$id, pts$x, pts$y, pts$log_x, pts$log_y, pts$in_fit, pts$line_log_y, pts$residual)
names(src) <- c(ID_COL, X_COL, Y_COL, paste0("log10_", X_COL), paste0("log10_", Y_COL), "in_fit",
                paste0("line_log10_", Y_COL), "residual_log10")
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
fit_row <- function(mod, what) {
  ci <- confint(mod)
  data.frame(model = what, term = c("intercept_log10", "exponent"), estimate = unname(coef(mod)),
             ci95_lower = unname(ci[, 1]), ci95_upper = unname(ci[, 2]), n = nobs(mod),
             r_squared = summary(mod)$r.squared)
}
write_source(rbind(fit_row(m, "fitted items (drawn)"), if (!is.null(m_all)) fit_row(m_all, "all items")),
             file.path("nature_figures", paste0(name, "_source_data_fit.csv")))
f2 <- function(v) sub("^-", "\u2212", sprintf("%.2f", v))
x_name <- lower1(sub(" *\\([^()]*\\)$", "", x_title)); y_name <- sub(" *\\([^()]*\\)$", "", y_title)
n_fit <- sum(pts$in_fit); n_exc <- sum(!pts$in_fit)
headline <- if (b_ci[1] > 0 || b_ci[2] < 0) paste0(y_name, " scales with ", x_name, " to the power ", f2(b)) else
  paste0(y_name, " shows no clear power-law relation with ", x_name)
fit_txt <- paste0("the line is a least-squares fit of the base-10 logarithm of ", lower1(y_name),
  " on that of ", x_name, ", drawn over the range of the fitted points: exponent ", f2(b),
  " (95% CI ", f2(b_ci[1]), "\u2013", f2(b_ci[2]), ", t-based), R\u00b2 = ", f2(r2))
named_txt <- if (length(named)) paste0(paste(vapply(named, function(nm) {
  r <- pts$residual[match(nm, pts$id)]; top <- r > 0 && r == max(pts$residual[pts$in_fit])
  paste0(nm, " (named) lies ", sprintf("%.1f", 10^abs(r)), "-fold ", if (r > 0) "above" else "below",
         " the line", if (top) ", the largest positive residual" else "")
}, character(1)), collapse = "; "), ". ") else ""
legend_txt <- paste0("Fig. | ", headline, ". ", y_name, " against ", x_name, " for ", nrow(pts), " ", items,
  " on logarithmic axes. ",
  if (n_exc) paste0("Filled circles, the ", n_fit, " ", fit_noun, "; ") else
    paste0("Circles, the ", n_fit, " ", items, "; "), fit_txt,
  ". Circles are semi-transparent, so coincident points look darker. ",
  if (n_exc) paste0("Open circles, the ", n_exc, " ", exc_noun, ", shown but not fitted because ", excl_why,
                    "; with them the exponent would be ", f2(coef(m_all)[2]), " (95% CI ",
                    f2(confint(m_all)[2, 1]), "\u2013", f2(confint(m_all)[2, 2]), "). "),
  named_txt,
  if (n_out > 0) paste0(n_out, " of ", n_in, " rows were left out (missing values or values of 0 or less). "),
  if (demo) "Data: MASS::Animals (Rousseeuw and Leroy, Robust Regression and Outlier Detection; 1987)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
