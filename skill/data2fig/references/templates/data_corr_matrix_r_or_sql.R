## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Correlation matrix: every pair of numeric variables, coloured by the correlation
##  (blue negative, white none, vermillion positive) with its value; pairs that stay
##  significant after Holm's correction are outlined.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = built-in demo: 7 measurements of 332 Pima women (MASS::Pima.te)
## Your CSV: one row per subject, one column per variable
COLUMNS <- NULL            # the numeric columns to use (2 to 15); NULL = every numeric column
LABELS  <- NULL            # names to show for them, same order, e.g. c("Glucose", "BMI"); NULL = column names
METHOD  <- "spearman"      # "spearman" (ranks; robust) or "pearson" (linear)
ORDER   <- "cluster"       # "cluster": similar variables next to each other (hierarchical clustering); "as_is": as listed
ROW_NOUN <- NULL           # what one row is, plural, e.g. "women"

## =========================================================================
##  5. The figure: lower-triangle correlation matrix. Reading and cleaning (complete
##     rows of the chosen columns) is the only part that differs by MODE. Correlations
##     by cor(); P values by cor.test(); Holm's correction over all pairs.
##     Demo message: glucose, BMI and age go together; most pairs are weakly related.
##                                                              (89 x 82 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
if (demo) { if (!requireNamespace("MASS", quietly = TRUE)) install.packages("MASS", repos = cran_repos())
  input <- MASS::Pima.te[, c("npreg", "glu", "bp", "skin", "bmi", "ped", "age")]; demo_cols <- is.null(COLUMNS); if (demo_cols) COLUMNS <- names(input)
  message("Using the built-in demo data: MASS::Pima.te") } else message("Reading data from ", normalizePath(DATA_FILE))
if (!METHOD %in% c("spearman", "pearson")) stop("D2F-E1001: ", "METHOD must be \"spearman\" or \"pearson\"; nothing was saved.")
if (!ORDER %in% c("cluster", "as_is")) stop("D2F-E1001: ", "ORDER must be \"cluster\" or \"as_is\"; nothing was saved.")
if (is.null(ROW_NOUN)) ROW_NOUN <- if (demo) "women" else "rows"

auto_num <- function(v) { x <- suppressWarnings(as.numeric(as.character(v))); ok <- mean(!is.na(x)) > 0.9   # numeric, not an id or a 0/1 code
  x <- x[!is.na(x)]; ok && length(unique(x)) > 2 && !(all(x == round(x)) && length(unique(x)) == length(x) && all(diff(sort(x)) == 1)) }
## ---- 5a. Read and clean (the only part that differs by MODE) -------------------------------------
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  have <- names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0"))
  if (is.null(COLUMNS)) { ty <- DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 1000")
    COLUMNS <- names(ty)[vapply(ty, auto_num, TRUE)] }
} else {
  raw <- if (demo) input else read.csv(DATA_FILE, na.strings = c("NA", ""), check.names = FALSE)
  have <- names(raw)
  if (is.null(COLUMNS)) COLUMNS <- names(raw)[vapply(raw, auto_num, TRUE)]
}
miss <- setdiff(COLUMNS, have)
if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ", paste(have, collapse = ", "), "; set COLUMNS at the top; nothing was saved.")
k <- length(COLUMNS); if (k < 2 || k > 15) stop("D2F-E2001: ", "Use 2 to 15 numeric columns (found ", k, "); set COLUMNS; nothing was saved.")
if (!is.null(LABELS) && length(LABELS) != k) stop("D2F-E1001: ", "LABELS must give one name per column; nothing was saved.")
labs_ <- if (!is.null(LABELS)) LABELS else if (demo && demo_cols) c("Pregnancies", "Glucose", "Blood pressure", "Skin fold", "BMI", "Pedigree", "Age") else COLUMNS
vs <- paste0("v", seq_len(k))
if (MODE == "sql") {
  sel <- paste(sprintf("TRY_CAST(%s AS DOUBLE) AS %s", vapply(COLUMNS, qi, ""), vs), collapse = ", ")
  DBI::dbExecute(con, paste("CREATE VIEW obs AS SELECT", sel, "FROM raw_data"))
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  dat <- DBI::dbGetQuery(con, sprintf("SELECT %s FROM obs WHERE %s ORDER BY %s", paste(vs, collapse = ", "), paste0("isfinite(", vs, ")", collapse = " AND "), paste(vs, collapse = ", ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  n_in <- nrow(raw); dat <- as.data.frame(lapply(COLUMNS, function(cc) suppressWarnings(as.numeric(as.character(raw[[cc]]))))); names(dat) <- vs
  dat <- dat[stats::complete.cases(dat) & apply(is.finite(as.matrix(dat)), 1, all), , drop = FALSE]
  dat <- dat[do.call(order, c(unname(as.list(dat)), list(method = "radix"))), , drop = FALSE]
}
rownames(dat) <- NULL; n <- nrow(dat)
message(sprintf("[%s mode] rows read: %d; %d complete rows", toupper(MODE), n_in, n))
if (n < 10) stop("D2F-E3001: ", "Fewer than 10 complete rows; nothing was saved.")
if (any(vapply(dat, stats::sd, 0) == 0)) stop("D2F-E2001: ", "A column has the same value on every row; nothing was saved.")

## ---- 5b. Correlations and tests (same in both modes) ----------------------------------------------
R <- stats::cor(dat, method = METHOD)
pairs <- which(upper.tri(R), arr.ind = TRUE)
pv <- apply(pairs, 1, function(ij) suppressWarnings(stats::cor.test(dat[[ij[1]]], dat[[ij[2]]], method = METHOD, exact = FALSE))$p.value)
padj <- stats::p.adjust(pv, "holm")
ord <- if (ORDER == "cluster") stats::hclust(stats::as.dist(1 - abs(R)), method = "average")$order else seq_len(k)
cells <- do.call(rbind, lapply(seq_len(nrow(pairs)), function(m) { i <- pairs[m, 1]; j <- pairs[m, 2]
  a <- match(i, ord); b <- match(j, ord)
  data.frame(row = max(a, b), col = min(a, b), var1 = labs_[i], var2 = labs_[j], r = R[i, j], p = pv[m], p_holm = padj[m]) }))
## ---- 5c. Draw --------------------------------------------------------------------------------------
W <- 89; H <- 82; num <- function(v, d = 3) sub("^-", "\u2212", as.character(signif(v, d)))
lab_o <- labs_[ord]
cells$txt <- sub("^(-?)0\\.", "\\1.", formatC(cells$r, format = "f", digits = 2)); cells$txt[cells$txt == "-.00"] <- ".00"; cells$txt <- sub("^-", "\u2212", cells$txt)
cells$ink <- ifelse(abs(cells$r) > 0.6, "white", nature_pal[["ink"]])
fig <- ggplot(cells, aes(col, row)) +
  geom_tile(aes(fill = r), colour = "white", linewidth = pt_line(0.5)) +
  geom_tile(data = cells[cells$p_holm < 0.05, ], fill = NA, colour = nature_pal[["ink"]], linewidth = pt_line(0.5), width = 0.86, height = 0.86) +
  geom_text(aes(label = txt, colour = ink), size = NATURE$small_pt / .pt, family = FONT) + scale_colour_identity() +
  scale_fill_gradient2(low = nature_pal[["blue"]], mid = "white", high = nature_pal[["vermillion"]], midpoint = 0, limits = c(-1, 1), breaks = c(-1, -0.5, 0, 0.5, 1),
                       labels = label_minus(), name = paste0(if (METHOD == "spearman") "Spearman" else "Pearson", " r"),
                       guide = guide_colourbar(theme = theme(legend.key.width = grid::unit(2, "mm"), legend.key.height = grid::unit(18, "mm")))) +
  scale_x_continuous(breaks = seq_len(k - 1), labels = lab_o[seq_len(k - 1)], limits = c(0.5, k - 0.5), expand = c(0, 0)) +
  scale_y_continuous(breaks = 2:k, labels = lab_o[2:k], limits = c(1.5, k + 0.5), expand = c(0, 0)) +
  coord_equal() + labs(x = NULL, y = NULL) + theme_nature() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1, vjust = 1), legend.position = "right", legend.title.position = "top", legend.title = element_text(margin = margin(b = 2, unit = "mm")), plot.margin = margin(1, 1, 1, 1, "mm"))

## ---- 5d. Check, save, source data, legend --------------------------------------------------
name <- paste0("fig_corr_matrix_", MODE)
nature_check(fig, W, H)
save_nature(fig, name, W, H)
write_source(transform(cells[, c("var1", "var2", "r", "p", "p_holm")], r = signif(r, 10), p = signif(p, 6), p_holm = signif(p_holm, 6)), file.path("nature_figures", paste0(name, "_source_data.csv")))
top <- cells[order(-abs(cells$r)), ][1, ]
legend_txt <- paste0("Fig. | ", if (METHOD == "spearman") "Spearman rank" else "Pearson", " correlations between ", k, " variables in ", n, " ", ROW_NOUN, ". ",
  "Each cell gives the correlation of a pair (colour and value; blue negative, vermillion positive); outlined cells remain significant at 0.05 after Holm's correction for all ",
  nrow(cells), " pairs (", sum(cells$p_holm < 0.05), " of ", nrow(cells), "). ",
  if (ORDER == "cluster") "Variables are ordered by hierarchical clustering (average linkage on 1 \u2212 |r|), so related variables sit together. " else "",
  "Variables: ", paste(labs_, collapse = ", "), ". Strongest: ", top$var1, " and ", top$var2, ", r = ", num(top$r, 2), ". Correlation is not causation, and ",
  if (METHOD == "spearman") "a rank correlation measures any steady increase or decrease, not only a straight line. " else "Pearson's r measures straight-line association only. ",
  if (n_in > n) paste0(n_in - n, " of ", n_in, if (n_in - n == 1) " rows was" else " rows were", " excluded for a missing value. ") else "",
  if (demo) "Data: Pima Indian women (Smith et al., 1988), MASS::Pima.te." else paste0("Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
