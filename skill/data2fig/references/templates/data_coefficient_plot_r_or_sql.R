## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (R's swiss: 47 Swiss provinces, 1888)
## Your CSV: one row per unit (province, patient, tract, ...) with a numeric outcome column and
## numeric predictor columns. Rows missing any of them are counted per field and left out;
## text in a number column stops the script. Each predictor is standardised (mean 0, s.d. 1),
## so every coefficient is the change in the outcome per s.d. of that predictor.
OUTCOME     <- "Fertility"                         # column: the outcome
PREDICTORS  <- c("Agriculture", "Examination", "Education", "Catholic", "Infant.Mortality")  # columns
ID_COL      <- NULL         # column naming each row (copied to the source data); NULL = none
                            # (the demo uses its province names)
## Wording. NULL = the demo's wording for the demo data; for your CSV, the column names.
PRED_LABELS  <- NULL   # row labels, same order as PREDICTORS, e.g. c("Men in agriculture (%)", ...)
OUTCOME_NAME <- NULL   # the outcome in words, for the axis title and legend, e.g. "fertility"
OUTCOME_UNIT <- NULL   # unit of the outcome, e.g. "index points" (the check warns if none is given)
UNITS        <- NULL   # plural noun for the rows, e.g. "provinces"; CSV default "rows"

## =========================================================================
##  5. The figure: coefficients of a least-squares regression of one outcome
##     on several standardised predictors, with t-based 95 % CIs
##     Demo message: across 47 Swiss provinces (1888), education beyond
##     primary and men in agriculture go with lower fertility, infant
##     mortality and Catholic share with higher; the army-exam grade shows
##     no clear association.     89 mm wide; height from the number of rows.
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(province = rownames(datasets::swiss), datasets::swiss, row.names = NULL)
  message("Using the built-in demo data: datasets::swiss")
} else message("Reading data from ", normalizePath(DATA_FILE))
word <- function(setting, demo_text, csv_text) if (!is.null(setting)) setting else if (demo) demo_text else csv_text
col_title <- function(col) { t <- gsub("[._]+", " ", col); paste0(toupper(substr(t, 1, 1)), substring(t, 2)) }
lower1 <- function(s) ifelse(grepl("^[A-Z][a-z]", s), paste0(tolower(substr(s, 1, 1)), substring(s, 2)), s)
lower_words <- function(s) vapply(strsplit(s, " ", fixed = TRUE), function(w)   # names made from column
  paste(ifelse(grepl("^[A-Z][a-z]+$", w), tolower(w), w), collapse = " "), character(1))   # names, mid-sentence
no_unit <- function(s) sub(" *\\([^()]*\\)$", "", s)
k <- length(PREDICTORS)
if (!k || anyDuplicated(PREDICTORS) || OUTCOME %in% PREDICTORS)
  stop("D2F-E1001: ", "PREDICTORS must name one or more distinct columns, none of them the OUTCOME.", call. = FALSE)
demo_lab <- c(Agriculture = "Men in agriculture (%)", Examination = "Top army-exam grade (%)",
              Education = "Education beyond primary (%)", Catholic = "Catholic (%)",
              Infant.Mortality = "Infant mortality (%)")
demo_txt <- c(Agriculture = "men in agriculture", Examination = "top army-exam grade",
              Education = "education beyond primary", Catholic = "Catholic share",
              Infant.Mortality = "infant mortality")
use_demo_words <- demo && is.null(PRED_LABELS) && all(PREDICTORS %in% names(demo_lab))
pred_lab <- if (!is.null(PRED_LABELS)) PRED_LABELS else if (use_demo_words) unname(demo_lab[PREDICTORS]) else
  col_title(PREDICTORS)
if (length(pred_lab) != k) stop("D2F-E1001: ", "PRED_LABELS needs one label per predictor (", k, ").", call. = FALSE)
pred_txt <- if (use_demo_words) unname(demo_txt[PREDICTORS]) else if (!is.null(PRED_LABELS))
  lower1(no_unit(pred_lab)) else lower_words(pred_lab)
out_name <- word(OUTCOME_NAME, "fertility", lower_words(col_title(OUTCOME)))
out_unit <- word(OUTCOME_UNIT, "index points", "")
units_n  <- word(UNITS, "provinces", "rows")
cols <- c(OUTCOME, PREDICTORS)
id_col <- word(ID_COL, "province", NULL)                 # row names: optional
check_cols <- function(have) {
  miss <- setdiff(c(cols, id_col), have)
  if (length(miss)) stop("D2F-E2001: ", "Columns not found: ", paste(miss, collapse = ", "), ". Set OUTCOME, PREDICTORS and ",
                         "ID_COL (NULL if there is none) in the header. Columns found: ",
                         paste(have, collapse = ", "), call. = FALSE)
}
vn <- paste0("v", seq_along(cols))                        # v1 = outcome, v2... = predictors

## ---- 5a. Read (the only part that differs by MODE) -------------------------
## Per field: missing values and text in a number column; then the complete rows, sorted
## on every value (and the row name) so that both modes give the same order.
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qt  <- function(s) sprintf('"%s"', gsub('"', '""', s))
  num <- sprintf("TRY_CAST(%s AS DOUBLE)", qt(cols))
  counts <- DBI::dbGetQuery(con, paste("SELECT COUNT(*) AS n,",
    paste(sprintf("SUM(CASE WHEN %s IS NULL THEN 1 ELSE 0 END) AS na_%d", qt(cols), seq_along(cols)), collapse = ", "), ",",
    paste(sprintf("SUM(CASE WHEN %s IS NOT NULL AND %s IS NULL THEN 1 ELSE 0 END) AS bad_%d", qt(cols), num,
                  seq_along(cols)), collapse = ", "), "FROM raw_data"))
  d <- DBI::dbGetQuery(con, sprintf("SELECT %s%s FROM raw_data WHERE %s ORDER BY %s",
    if (!is.null(id_col)) sprintf("CAST(%s AS VARCHAR) AS id, ", qt(id_col)) else "",
    paste(sprintf("%s AS %s", num, vn), collapse = ", "),
    paste(sprintf("%s IS NOT NULL", num), collapse = " AND "),
    paste(c(vn, if (!is.null(id_col)) "id"), collapse = ", ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
  n_in  <- as.numeric(counts$n)
  n_na  <- setNames(as.numeric(unlist(counts[paste0("na_", seq_along(cols))])), cols)
  n_bad <- setNames(as.numeric(unlist(counts[paste0("bad_", seq_along(cols))])), cols)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  numv <- function(v) if (is.numeric(v)) as.numeric(v) else suppressWarnings(as.numeric(as.character(v)))
  val <- setNames(lapply(cols, function(cl) numv(raw[[cl]])), vn)
  n_in  <- nrow(raw)
  n_na  <- setNames(vapply(cols, function(cl) sum(is.na(raw[[cl]])), numeric(1)), cols)
  n_bad <- setNames(vapply(seq_along(cols), function(i) sum(!is.na(raw[[cols[i]]]) & is.na(val[[i]])),
                           numeric(1)), cols)
  keep <- Reduce(`&`, lapply(val, function(v) !is.na(v)))
  d <- as.data.frame(lapply(val, function(v) v[keep]))
  if (!is.null(id_col)) d <- data.frame(id = as.character(raw[[id_col]][keep]), d)
  d <- d[do.call(order, c(unname(as.list(d[c(vn, if (!is.null(id_col)) "id")])), method = "radix")), ]
}
rownames(d) <- NULL
if (any(n_bad > 0))
  stop("D2F-E2002: ", "Values that are not numbers: ", paste(sprintf("%s in %d rows", cols[n_bad > 0], n_bad[n_bad > 0]),
       collapse = "; "), ". Fix them in the CSV (write missing values as empty cells or NA).", call. = FALSE)
n_out <- n_in - nrow(d)
message(sprintf("[%s mode] rows read: %d, used: %d, excluded for missing values: %d; missing per field: %s (total %d%s)",
                toupper(MODE), n_in, nrow(d), n_out, paste(sprintf("%s %d", cols, n_na), collapse = ", "),
                sum(n_na), if (sum(n_na) > n_out) "; some rows miss more than one" else ""))

## ---- 5b. Standardise and fit (identical in both modes) ---------------------
n <- nrow(d)
if (n < k + 3) stop("D2F-E3001: ", "Only ", n, " complete rows for ", k, " predictors: too few to fit.", call. = FALSE)
X <- d[vn[-1]]
sds <- vapply(X, stats::sd, numeric(1))
if (any(sds == 0)) stop("D2F-E1001: ", "Predictors with one value only: ", paste(PREDICTORS[sds == 0], collapse = ", "), call. = FALSE)
Z <- as.data.frame(lapply(X, function(v) (v - mean(v)) / stats::sd(v)))
names(Z) <- paste0("z", seq_len(k))
m <- lm(y ~ ., data = data.frame(y = d$v1, Z))
if (anyNA(coef(m))) stop("D2F-E1001: ", "Some predictors are exact combinations of others: ",
                         paste(PREDICTORS[is.na(coef(m)[names(Z)])], collapse = ", "), call. = FALSE)
st <- summary(m)$coefficients[names(Z), , drop = FALSE]
ci <- confint(m)[names(Z), , drop = FALSE]
co <- data.frame(predictor = PREDICTORS, label = pred_lab, text = pred_txt, sd = unname(sds),
                 estimate = st[, 1], ci95_lower = ci[, 1], ci95_upper = ci[, 2], t = st[, 3],
                 df = m$df.residual, p = st[, 4], row.names = NULL)
co <- co[order(co$estimate), ]
co$clear <- co$ci95_lower > 0 | co$ci95_upper < 0           # 95 % CI excludes 0

## ---- 5c. Draw (identical in both modes) -------------------------------------
wrap_mm <- function(s, len_mm, pt = NATURE$small_pt) {      # row labels no wider than len_mm
  vapply(s, function(x) {
    out <- character(); cur <- ""
    for (w in regmatches(x, gregexpr("\\([^)]*\\)|[^ ]+", x))[[1]]) {   # a unit in () stays whole
      nxt <- if (nzchar(cur)) paste(cur, w) else w
      if (nzchar(cur) && text_width_mm(nxt, pt) > len_mm) { out <- c(out, cur); cur <- w } else cur <- nxt
    }
    paste(c(out, cur), collapse = "\n")
  }, character(1), USE.NAMES = FALSE)
}
co$row <- factor(wrap_mm(co$label, 34), levels = unique(wrap_mm(co$label, 34)))
ax  <- nice_axis(c(co$ci95_lower, co$ci95_upper, 0))
pad <- 0.02 * diff(range(ax$breaks))                        # no bar ends exactly on the axis end
lim <- c(min(ax$limits[1], min(co$ci95_lower) - pad), max(ax$limits[2], max(co$ci95_upper) + pad))
lines_n <- sum(lengths(regmatches(levels(co$row), gregexpr("\n", levels(co$row)))) + 1)
x_title <- paste0("Change in ", out_name, " per s.d. of predictor", if (nzchar(out_unit)) paste0(" (", out_unit, ")"))
W <- 89; H <- min(NATURE$max_height_mm, ceiling(16 + 3.2 * lines_n + 3 * k))
build <- function(xlab) ggplot(co, aes(estimate, row)) +
  geom_vline(xintercept = 0, linewidth = pt_line(0.5), colour = nature_pal[["grey_mid"]], linetype = "22") +
  geom_errorbar(aes(xmin = ci95_lower, xmax = ci95_upper), width = 0, orientation = "y",
                linewidth = pt_line(0.5), colour = nature_pal[["ink"]]) +
  geom_point(aes(fill = clear), shape = 21, size = 1.5, colour = nature_pal[["ink"]], stroke = pt_stroke(0.4),
             show.legend = FALSE) +
  scale_fill_manual(values = c(`TRUE` = nature_pal[["blue"]], `FALSE` = "white")) +
  scale_x_continuous(breaks = ax$breaks, limits = lim, expand = c(0, 0),
                     labels = scales::label_number(style_negative = "minus", big.mark = "")) +
  labs(x = xlab, y = NULL) +
  theme_nature() + theme(axis.ticks.y = element_blank(), axis.line.y = element_blank(),
                         axis.text.y = element_text(margin = margin(r = 1.5, unit = "mm"), hjust = 1),
                         plot.margin = margin(1, 3, 1, 1, "mm"))
xlab <- wrap_mm(x_title, panel_size_mm(build(x_title), W, H)$width_mm - 1, NATURE$text_pt)   # a long title wraps
H <- min(NATURE$max_height_mm, H + 3 * (lengths(strsplit(xlab, "\n", fixed = TRUE)) - 1))   # room for its lines
fig <- build(xlab)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_coefficient_plot_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
src <- data.frame(d[intersect("id", names(d))], d[vn], Z)
names(src) <- c(if (!is.null(id_col)) id_col, cols, paste0("z_", PREDICTORS))
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(data.frame(co[c("predictor", "label", "sd", "estimate", "ci95_lower", "ci95_upper", "t", "df", "p")],
                        ci_excludes_0 = co$clear, n = n, r_squared = summary(m)$r.squared),
             file.path("nature_figures", paste0(name, "_source_data_coefficients.csv")))
f3 <- function(v) sub("^-", "\u2212", formatC(signif(v, 3), digits = 3, format = "fg"))
and_list <- function(s) if (length(s) < 3) paste(s, collapse = " and ") else
  paste0(paste(head(s, -1), collapse = ", "), " and ", tail(s, 1))
neg <- co$text[co$clear & co$estimate < 0]; pos <- co$text[co$clear & co$estimate > 0]; none <- co$text[!co$clear]
up1 <- function(s) paste0(toupper(substr(s, 1, 1)), substring(s, 2))
head_parts <- c(if (length(neg)) paste0(and_list(neg), if (length(neg) == 1) " is" else " are",
                                        " associated with lower ", out_name),
                if (length(pos)) paste0(and_list(pos), if (length(pos) == 1) " is" else " are",
                                        " associated with higher ", out_name),
                if (length(none) && length(none) < k) paste0(and_list(none), if (length(none) == 1) " shows" else " show",
                                                             " no clear association (95% CI includes 0)"))
headline <- if (length(none) == k) paste0("No predictor shows a clear association with ", out_name,
                                          " (every 95% CI includes 0)") else up1(paste(head_parts, collapse = "; "))
est_txt <- paste0(no_unit(co$label), " ", f3(co$estimate), " (", f3(co$ci95_lower), " to ", f3(co$ci95_upper),
                  "; P = ", fmt_p(co$p), ")")
legend_txt <- paste0("Fig. | ", headline, ". ",
  "Points, coefficients; bars, t-based 95% confidence intervals (", m$df.residual, " d.f.); from a least-squares ",
  "regression of ", out_name, " on ", k, " predictors, each standardised to mean 0 and s.d. 1; n = ", n, " ",
  units_n, ", R\u00b2 = ", sprintf("%.2f", summary(m)$r.squared), ". Each coefficient is the change in ", out_name,
  if (nzchar(out_unit)) paste0(" (", out_unit, ")"), " per s.d. of the predictor, holding the others fixed; ",
  "rows are ordered by coefficient. Filled points, 95% CI excludes 0; open points, it includes 0. ",
  "Dashed line, no association (coefficient 0). Estimates: ", paste(est_txt, collapse = "; "),
  ". P values from two-sided t tests, not adjusted for multiple comparisons. ",
  if (n_out > 0) paste0(n_out, " of ", n_in, " rows were left out for missing values. "),
  if (demo) paste0("Fertility is Ig, a standardised fertility measure; percentages are of men (agriculture), ",
                   "of army draftees (exam grade, education), of the population (Catholic) and of live ",
                   "births (infant mortality). ",
                   "Data: R dataset swiss (Mosteller and Tukey, Data Analysis and Regression; 1977).")
  else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
