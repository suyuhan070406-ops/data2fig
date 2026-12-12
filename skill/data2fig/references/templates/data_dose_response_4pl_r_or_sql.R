## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL reads and checks the data; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's DNase ELISA data)
## Your CSV: one row per well or measurement, with a concentration (or dose) column holding
## numbers greater than 0 (drawn on a log axis; rows at 0, e.g. blanks, are excluded and
## counted), a response column holding numbers, and optionally a run column (text; runs are
## counted and pooled in one fit). Rows missing any of these are excluded and counted per
## field; the script stops with a message if a column is missing or holds text.
CONC_COL <- "conc"      # concentration or dose column (numbers > 0, any unit)
RESP_COL <- "density"   # response column (numbers)
RUN_COL  <- "Run"       # assay run, animal or plate column; NULL if there is none
## Wording (NULL = the demo's wording for the demo, the column names for your CSV)
CONC_LABEL <- NULL   # x-axis quantity without its unit, e.g. "DNase concentration" or "Dose"
CONC_UNIT  <- NULL   # unit of CONC_COL; write ^-1 for a superscript, e.g. "ng ml^-1", "mg kg^-1", "\u00b5g"
RESP_LABEL <- NULL   # y-axis title with its unit, e.g. "Optical density", "Change in blood pressure (mmHg)"
MID_NAME   <- NULL   # name of the mid-point concentration, e.g. "EC50" or "IC50" (NULL = "EC50")
RUN_NOUN   <- NULL   # what one run is, plural, e.g. "assay runs", "rabbits"
OBS_NOUN   <- NULL   # what one row is, plural, e.g. "wells", "measurements"


## =========================================================================
##  5. The figure: a concentration-response curve, four-parameter logistic
##     (4PL) fit on a log concentration axis, with the EC50 and its 95 % CI.
##     Demo message: calibration curve of the DNase ELISA (11 runs pooled).
##     Parameters and their CIs go in the legend, not in the artwork.
##                                                               (89 x 65 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = cran_repos())
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(Run = as.character(datasets::DNase$Run), conc = datasets::DNase$conc,
                      density = datasets::DNase$density)
  CONC_COL <- "conc"; RESP_COL <- "density"; RUN_COL <- "Run"
  message("Using the built-in demo data: datasets::DNase")
} else message("Reading data from ", normalizePath(DATA_FILE))
has_run <- !is.null(RUN_COL)
fields <- c(CONC_COL, RESP_COL, RUN_COL)
if (anyDuplicated(fields)) stop("D2F-E1001: ", "CONC_COL, RESP_COL and RUN_COL must name different columns.")
need_cols <- function(have) {
  miss <- setdiff(fields, have)
  if (length(miss)) stop("D2F-E2001: ", sprintf("Column(s) %s not found in the data (it has: %s). Set CONC_COL, RESP_COL and RUN_COL in the header.",
                                 paste(miss, collapse = ", "), paste(have, collapse = ", ")))
}

## ---- 5a. Read and check (the only part that differs by MODE) ---------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(x) paste0('"', gsub('"', '""', x), '"')
  need_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  if (!demo && has_run)   # the run column is read as text, as in R mode
    DBI::dbExecute(con, sprintf(
      "CREATE OR REPLACE VIEW raw_data AS SELECT * FROM read_csv_auto('%s', nullstr = ['NA', ''], types = {'%s': 'VARCHAR'})",
      gsub("'", "''", normalizePath(DATA_FILE)), gsub("'", "''", RUN_COL)))
  q1 <- function(sql) unlist(DBI::dbGetQuery(con, sql))
  cx <- sprintf("TRY_CAST(%s AS DOUBLE)", qi(CONC_COL)); ry <- sprintf("TRY_CAST(%s AS DOUBLE)", qi(RESP_COL))
  n_in <- q1("SELECT COUNT(*) FROM raw_data")
  na_n <- q1(paste0("SELECT ", paste(sprintf("COUNT(*) - COUNT(%s)", qi(fields)), collapse = ", "), " FROM raw_data"))
  bad_num <- q1(sprintf("SELECT COUNT(%s) - COUNT(%s), COUNT(%s) - COUNT(%s) FROM raw_data",
                        qi(CONC_COL), cx, qi(RESP_COL), ry))
  n_nonpos <- q1(sprintf("SELECT COUNT(*) FROM raw_data WHERE %s <= 0", cx))
  d <- DBI::dbGetQuery(con, sprintf("
    SELECT %s AS run, %s AS conc, %s AS resp FROM raw_data
    WHERE %s > 0 AND %s IS NOT NULL%s
    ORDER BY run, conc, resp",
    if (has_run) sprintf("CAST(%s AS VARCHAR)", qi(RUN_COL)) else "'all'", cx, ry, cx, ry,
    if (has_run) sprintf(" AND %s IS NOT NULL", qi(RUN_COL)) else ""))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  if (demo) raw <- read_input(input) else {
    need_cols(names(read.csv(DATA_FILE, nrows = 1, check.names = FALSE)))
    raw <- read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE,   # the run column as text
                    colClasses = if (has_run) setNames("character", RUN_COL) else NA)
  }
  need_cols(names(raw))
  n_in <- nrow(raw)
  cv <- suppressWarnings(as.numeric(raw[[CONC_COL]])); rv <- suppressWarnings(as.numeric(raw[[RESP_COL]]))
  na_n <- vapply(fields, function(f) sum(is.na(raw[[f]])), numeric(1))
  bad_num <- c(sum(!is.na(raw[[CONC_COL]]) & is.na(cv)), sum(!is.na(raw[[RESP_COL]]) & is.na(rv)))
  n_nonpos <- sum(!is.na(cv) & cv <= 0)
  rn <- if (has_run) as.character(raw[[RUN_COL]]) else rep("all", n_in)
  k <- !is.na(cv) & cv > 0 & !is.na(rv) & !is.na(rn)
  d <- data.frame(run = rn[k], conc = cv[k], resp = rv[k])
  d <- d[order(d$run, d$conc, d$resp, method = "radix"), ]   # byte order, as DuckDB sorts text
}
rownames(d) <- NULL
names(na_n) <- fields
if (any(bad_num > 0))
  stop("D2F-E2001: ", sprintf("Column(s) holding text where numbers are needed: %s. Check CONC_COL and RESP_COL in the header.",
               paste(sprintf("%s (%d rows)", c(CONC_COL, RESP_COL)[bad_num > 0], as.integer(bad_num[bad_num > 0])),
                     collapse = ", ")))
n_ex <- as.integer(n_in - nrow(d))
message(sprintf("[%s mode] rows read: %d; missing values: %s; concentration 0 or below (no place on a log axis): %d; ",
                toupper(MODE), as.integer(n_in), paste(sprintf("%s %d", fields, as.integer(na_n)), collapse = ", "),
                as.integer(n_nonpos)),
        sprintf("rows excluded: %d (a row can have several of these); used: %d", n_ex, nrow(d)))
n_conc <- length(unique(d$conc)); n_run <- length(unique(d$run))
if (n_conc < 4 || nrow(d) < 6)
  stop("D2F-E3001: ", sprintf("A four-parameter logistic fit needs at least 4 different concentrations and 6 rows; the data have %d and %d.",
               n_conc, nrow(d)))

## Wording: the header settings, or the demo's terms, or the column names
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(CONC_LABEL)) CONC_LABEL <- if (demo) "DNase concentration" else cap1(CONC_COL)
if (is.null(CONC_UNIT))  CONC_UNIT  <- if (demo) "ng ml^-1" else ""
if (is.null(RESP_LABEL)) RESP_LABEL <- if (demo) "Optical density" else cap1(RESP_COL)
if (is.null(MID_NAME))   MID_NAME   <- "EC50"
if (is.null(RUN_NOUN))   RUN_NOUN   <- if (demo) "assay runs" else "runs"
if (is.null(OBS_NOUN))   OBS_NOUN   <- if (demo) "wells" else "measurements"
if (!nzchar(CONC_UNIT)) message("CONC_UNIT is not set, so the x-axis title shows no unit: set it in the header.")
## "^-1" in a unit: a 5 pt superscript in the figure, Unicode superscripts in the legend text
sup <- function(s, rich) {
  while (grepl("\\^-?[0-9]+", s)) {
    e <- sub("^.*?\\^(-?[0-9]+).*$", "\\1", s, perl = TRUE)
    s <- sub("\\^-?[0-9]+", if (rich) md_sup(sub("-", "\u2212", e))
             else chartr("-0123456789", "\u207b\u2070\u00b9\u00b2\u00b3\u2074\u2075\u2076\u2077\u2078\u2079", e), s)
  }
  s
}
mid_rich <- if (grepl("^[A-Za-z]+[0-9]+$", MID_NAME)) paste0(sub("[0-9]+$", "", MID_NAME), md_sub(sub("^[A-Za-z]+", "", MID_NAME))) else MID_NAME
unit_txt <- sup(CONC_UNIT, FALSE)
x_title <- paste0(CONC_LABEL, if (nzchar(CONC_UNIT)) paste0(" (", sup(CONC_UNIT, TRUE), ")"))
y_title <- sup(RESP_LABEL, TRUE)

## ---- 5b. Four-parameter logistic fit on log concentration (both modes) -----
d$lc <- log(d$conc)
m <- tryCatch(nls(resp ~ SSfpl(lc, A, B, xmid, scal), data = d),
              error = function(e) stop("D2F-E3002: ", "The four-parameter logistic fit did not converge (", conditionMessage(e),
                                       "). The response must rise or fall in an S shape across the concentrations."))
## each parameter: profile-t 95 % CI, or the Wald interval when profiling fails for that parameter
ci_of <- function(p) {
  r <- tryCatch(suppressWarnings(suppressMessages(confint(m, p))), error = function(e) NULL)
  if (is.null(r) || anyNA(r)) list(ci = unname(confint.default(m, p)[1, ]), type = "Wald")
  else list(ci = unname(r), type = "profile-t")
}
cf <- coef(m); cis <- lapply(setNames(names(cf), names(cf)), ci_of)
## the same curve written with a positive scale: A = plateau at low, B = plateau at high concentration
if (cf[["scal"]] < 0) {
  cf <- c(A = cf[["B"]], B = cf[["A"]], xmid = cf[["xmid"]], scal = -cf[["scal"]])
  cis <- list(A = cis$B, B = cis$A, xmid = cis$xmid, scal = list(ci = -rev(cis$scal$ci), type = cis$scal$type))
}
ec50 <- exp(cf[["xmid"]]); ec50_ci <- exp(cis$xmid$ci)
hill <- 1 / cf[["scal"]]; hill_ci <- if (all(cis$scal$ci > 0)) 1 / rev(cis$scal$ci) else c(NA, NA)
f4 <- function(lc) cf[["A"]] + (cf[["B"]] - cf[["A"]]) / (1 + exp((cf[["xmid"]] - lc) / cf[["scal"]]))
grid <- data.frame(conc = exp(seq(min(d$lc), max(d$lc), length.out = 200)))
grid$fit <- f4(log(grid$conc))                        # drawn over the tested range only
reach_lo <- (f4(min(d$lc)) - cf[["A"]]) / (cf[["B"]] - cf[["A"]])   # share of the A-to-B change covered
reach_hi <- (f4(max(d$lc)) - cf[["A"]]) / (cf[["B"]] - cf[["A"]])
ec_in <- ec50 >= min(d$conc) && ec50 <= max(d$conc)

## ---- 5c. Axes from the data -------------------------------------------------
## x: log axis with 1-2-5 ticks (decades only beyond 3.2 decades); it ends at a tick when one lies
## within 10 % of the log range beyond the data, otherwise just outside the data
lo <- log10(min(d$conc)); hi <- log10(max(d$conc)); span <- max(hi - lo, 0.3)
mant <- if (span <= 3.2) c(1, 2, 5) else 1
cand <- sort(as.vector(outer(mant, 10^((floor(lo) - 1):(ceiling(hi) + 1)))))
t_lo <- max(cand[log10(cand) <= lo + 1e-9]); t_hi <- min(cand[log10(cand) >= hi - 1e-9])
xl <- c(if (lo - log10(t_lo) <= 0.1 * span) log10(t_lo) else lo - 0.03 * span,
        if (log10(t_hi) - hi <= 0.1 * span) log10(t_hi) else hi + 0.03 * span)
if (abs(xl[1] - lo) < 1e-9) xl[1] <- lo - 0.02 * span   # a point exactly at a limit would be cut in half
if (abs(xl[2] - hi) < 1e-9) xl[2] <- hi + 0.02 * span
bx <- cand[log10(cand) >= xl[1] - 1e-9 & log10(cand) <= xl[2] + 1e-9]
if (length(bx) < 2) bx <- signif(10^seq(xl[1], xl[2], length.out = 3), 2)
plain <- all(bx >= 1e-3 & bx < 1e5)
lab_x <- function(b) vapply(b, function(v) {
  if (plain) return(trimws(formatC(v, format = "fg", digits = 6)))
  e <- floor(log10(v) + 1e-9); mm <- round(v / 10^e, 6)
  paste0(if (mm != 1) paste0(mm, "\u00d7"), "10", md_sup(sub("-", "\u2212", e)))
}, character(1))
## y: from the points and the curve; zero included for amounts that start near it; at most 7 ticks,
## the axis ending at (or within 2 % of the range beyond) the last labelled tick
yv <- c(d$resp, grid$fit)
zero <- min(yv) >= 0 && min(yv) <= 0.3 * max(yv)
ay <- nice_axis(yv, include_zero = zero)
if (length(ay$breaks) > 7) {
  r <- range(c(yv, if (zero) 0)); sp <- diff(r)
  for (n in 4:6) {
    b <- pretty(r, n = n); b <- b[b >= r[1] - 0.1 * sp & b <= r[2] + 0.1 * sp]
    if (length(b) >= 3 && length(b) <= 7 && min(b) <= r[1] + 0.02 * sp && max(b) >= r[2] - 0.02 * sp) {
      ay <- list(breaks = b, limits = c(if (zero && min(b) == 0) 0 else if (min(b) < r[1] - 1e-9) min(b) else r[1] - 0.02 * sp,
                                        if (max(b) > r[2] + 1e-9) max(b) else r[2] + 0.02 * sp))
      break
    }
  }
}
lab_y <- scales::label_number(style_negative = "minus", drop0trailing = TRUE, big.mark = "")

## ---- 5d. Draw ---------------------------------------------------------------
ink <- nature_pal[["ink"]]
fmt3 <- function(x) sub("^-", "\u2212", sub("\\.$", "", trimws(formatC(signif(x, 3), digits = 3, format = "fg", flag = "#"))))
fig <- ggplot() +
  geom_line(data = grid, aes(conc, fit), colour = nature_pal[["blue"]], linewidth = pt_line(0.75)) +
  geom_point(data = d, aes(conc, resp), shape = 21, size = 1.3, fill = NA, colour = nature_pal[["grey_dark"]],
             stroke = pt_stroke(0.4)) +
  scale_x_log10(breaks = bx, labels = lab_x(bx), limits = 10^xl, expand = c(0, 0)) +
  scale_y_continuous(breaks = ay$breaks, limits = ay$limits, expand = c(0, 0), labels = lab_y) +
  labs(x = x_title, y = y_title) +
  theme_nature() + theme(axis.title.x = ggtext::element_markdown(), axis.title.y = ggtext::element_markdown(),
                         plot.margin = margin(2, 4, 1, 1, "mm"))
if (!plain) fig <- fig + theme(axis.text.x = ggtext::element_markdown(size = NATURE$small_pt, colour = ink))
if (ec_in) {   # dashed line at the EC50, labelled beside it where the panel is empty
  lab <- paste0(mid_rich, " = ", fmt3(ec50))
  pw <- panel_size_mm(fig, 89, 65)$width_mm[1]
  w_dec <- (nchar(gsub("<[^>]+>", "", lab)) * 1.2 + 1) * diff(xl) / pw   # label width in decades
  gap <- 0.8 * diff(xl) / pw
  inc <- cf[["B"]] > cf[["A"]]
  opts <- if (inc) c("right_bottom", "left_top") else c("left_bottom", "right_top")
  fits <- function(o) if (startsWith(o, "right")) log10(ec50) + gap + w_dec <= xl[2] else log10(ec50) - gap - w_dec >= xl[1]
  o <- c(Filter(fits, opts), opts)[1]
  right <- startsWith(o, "right"); top <- endsWith(o, "top"); yr <- diff(ay$limits)
  fig <- fig +
    geom_vline(xintercept = ec50, linetype = "22", linewidth = pt_line(0.5), colour = nature_pal[["grey_mid"]]) +
    ggtext::geom_richtext(data = data.frame(x = 10^(log10(ec50) + if (right) gap else -gap),
                                            y = if (top) ay$limits[2] - 0.03 * yr else ay$limits[1] + 0.03 * yr, label = lab),
                          aes(x, y, label = label), hjust = if (right) 0 else 1, vjust = if (top) 1 else 0,
                          size = pt_text(NATURE$small_pt), family = FONT, colour = ink, fill = NA,
                          label.colour = NA, label.padding = unit(0, "pt"))
}

## ---- 5e. Check, save, source data, legend ---------------------------------
name <- paste0("fig_dose_response_4pl_", MODE)
nature_check(fig, 89, 65)
save_nature(fig, name, 89, 65)
src <- function(part) file.path("nature_figures", paste0(name, "_source_data", part, ".csv"))
pts <- d[c("run", "conc", "resp")]; names(pts) <- c(if (has_run) RUN_COL else "run", CONC_COL, RESP_COL)
write_source(if (has_run) pts else pts[-1], src(""))                       # one row per plotted point
write_source(setNames(grid, c(CONC_COL, paste0("fitted_", RESP_COL))), src("_fit"))   # the drawn curve
write_source(data.frame(
  parameter = c("A", "B", "EC50", "hill_slope", "xmid", "scal", "residual_sd", "n_points", "n_concentrations"),
  meaning = c("plateau at low concentration", "plateau at high concentration", "concentration at half the A-to-B change",
              "1 / scal", "log(EC50), natural log", "scale on natural-log concentration", "residual standard deviation",
              "points used", "distinct concentrations"),
  estimate = c(cf[["A"]], cf[["B"]], ec50, hill, cf[["xmid"]], cf[["scal"]], summary(m)$sigma, nrow(d), n_conc),
  ci_low = c(cis$A$ci[1], cis$B$ci[1], ec50_ci[1], hill_ci[1], cis$xmid$ci[1], cis$scal$ci[1], NA, NA, NA),
  ci_high = c(cis$A$ci[2], cis$B$ci[2], ec50_ci[2], hill_ci[2], cis$xmid$ci[2], cis$scal$ci[2], NA, NA, NA),
  ci_type = c(cis$A$type, cis$B$type, cis$xmid$type, cis$scal$type, cis$xmid$type, cis$scal$type, "", "", "")),
  src("_parameters"))
low1 <- function(s) if (grepl("^[A-Z][a-z]", s)) paste0(tolower(substr(s, 1, 1)), substring(s, 2)) else s
u <- if (nzchar(unit_txt)) paste0(" ", unit_txt) else ""
ci_txt <- function(ci, type) if (anyNA(ci)) "CI not bounded" else   # "to" between bounds when one is negative
  sprintf("95%% %s CI %s%s%s", type, fmt3(ci[1]), if (ci[1] < 0) " to " else "\u2013", fmt3(ci[2]))
resp_q <- low1(sub(" *\\(.*\\)$", "", RESP_LABEL)); conc_q <- low1(CONC_LABEL)
legend_txt <- paste0("Fig. | ", if (demo) "Calibration curve of the DNase ELISA. " else "",
  "Four-parameter logistic fit of ", resp_q, " against ", conc_q, " (log scale). ",
  "Open circles, the ", nrow(d), " ", OBS_NOUN, " at ", n_conc, " concentrations",
  if (has_run) paste0(" from ", n_run, " ", RUN_NOUN), " (overlapping circles stay visible). ",
  "Line, least-squares four-parameter logistic fit to all ", OBS_NOUN,
  if (has_run && n_run > 1) paste0(", ", RUN_NOUN, " pooled") else "", " (", OBS_NOUN, " treated as independent), drawn over the tested range",
  if (ec_in) paste0("; dashed line, ", MID_NAME) else "", ". ",
  sprintf("%s = %s%s (%s). ", MID_NAME, fmt3(ec50), u, ci_txt(ec50_ci, cis$xmid$type)),
  sprintf("Plateau at low concentration %s (%s), at high concentration %s (%s); Hill slope %s (%s). ",
          fmt3(cf[["A"]]), ci_txt(cis$A$ci, cis$A$type), fmt3(cf[["B"]]), ci_txt(cis$B$ci, cis$B$type),
          fmt3(hill), ci_txt(hill_ci, cis$scal$type)),
  if (!ec_in) paste0("The ", MID_NAME, " lies outside the tested concentrations and is an extrapolation. ") else "",
  if (reach_hi < 0.9) sprintf("The high-concentration plateau is not reached in the tested range (the curve covers %.0f%% of the change from low to high plateau at the highest concentration), so it is extrapolated. ", 100 * reach_hi) else "",
  if (reach_lo > 0.1) sprintf("The low-concentration plateau is not reached in the tested range (%.0f%% of the change is already made at the lowest concentration), so it is extrapolated. ", 100 * reach_lo) else "",
  if (any(vapply(cis, `[[`, "", "type") == "Wald")) "Wald intervals are given where profiling failed. " else "",
  if (n_ex > 0) sprintf("%d of %d rows were excluded (missing values: %s; concentration 0 or below: %d; a row can have several). ",
                        n_ex, as.integer(n_in), paste(sprintf("%s %d", fields, as.integer(na_n)), collapse = ", "),
                        as.integer(n_nonpos)) else "",
  if (demo) "Data: R dataset DNase (Davidian and Giltinan, Nonlinear Models for Repeated Measurement Data; 1995)."
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
