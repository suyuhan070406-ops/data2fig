## =========================================================================
##  Nature-standard figure from YOUR data, in R mode or SQL mode
##  Gene-set enrichment dot plot from an enrichment results table you already
##  have (clusterProfiler, GSEA, fgsea, g:Profiler, DAVID, Enrichr or similar).
##  There is NO demo data: an enrichment result cannot be made up. Set
##  DATA_FILE, paste the WHOLE script into RStudio and press Source; with
##  DATA_FILE <- NULL the script stops before drawing and says what it needs.
##  The script never runs an enrichment test itself (that needs your gene list
##  and your gene sets); it only draws the results table you give it.
##  MODE "sql": DuckDB SQL filters and ranks the table; MODE "r": base R does.
##  Both give identical source data.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # REQUIRED: path to your results table, one row per term, saved as UTF-8 text: .csv, or
                     #   tab-separated .tsv/.txt/.xls (as GSEA writes it). A real Excel file must be saved as
                     #   "CSV UTF-8 (Comma delimited)" first. GSEA desktop writes TWO reports, one for gene sets
                     #   with positive NES and one for negative NES: give both, e.g.
                     #   DATA_FILE <- c("gsea_report_for_A_pos_1.tsv", "gsea_report_for_A_neg_1.tsv").
                     #   NULL = the script stops and lists what it needs.
## Columns of your table, by their name in its header row. NULL = found automatically
## from the usual names listed here (first match wins, case ignored); set a name if yours differs.
TERM_COL  <- NULL    # term name (text). Auto: Description, term_name, Term, NAME, pathway
ID_COL    <- NULL    # term ID: labels a term whose name is missing and tells apart terms with the same
                     #   name. Auto: ID, term_id. "none" = do not use an ID column
PADJ_COL  <- NULL    # ADJUSTED P value between 0 and 1 (not -log10, never a raw P value). Auto: p.adjust,
                     #   padj, adjusted_p_value, Adjusted P-value, FDR q-val, FDR, Benjamini.
                     #   gprofiler2::gost(): set "p_value" (gost already reports adjusted P).
X_COL     <- NULL    # x axis. Auto: GeneRatio (text "k/n", e.g. 12/180), NES, the ratio of two columns
                     #   written "A/B": intersection_size/query_size (g:Profiler) or Count/List Total (DAVID),
                     #   or Overlap (Enrichr: k genes of your list in a gene set of n). A column of plain
                     #   numbers is also accepted, e.g. "FoldEnrichment", "Odds Ratio", "Combined Score".
X_KIND    <- NULL    # "ratio" (gene ratio), "nes" (normalised enrichment score) or "other" (then set
                     #   X_TITLE); NULL = "nes" for a column called NES, "ratio" for "k/n" text or "A/B"
X_TITLE   <- NULL    # x-axis title; NULL = "Gene ratio", "Normalised enrichment score (NES)", a title for
                     #   known columns (Fold enrichment, Odds ratio, Combined score) or the column name
COUNT_COL <- NULL    # dot size: a whole number >= 0, or the k of a "k/n" column. Auto: Count,
                     #   intersection_size (genes of your list in the term), setSize, size, SIZE (gene-set
                     #   size, as GSEA and fgsea report it), Overlap (k of k/n, Enrichr); with none of
                     #   these, k of a "k/n" gene ratio (clusterProfiler's Count)
COUNT_TITLE <- NULL  # title of the dot-size key; NULL = "Genes from list" or "Gene-set size"
CATEGORY_COL  <- NULL  # analysis, database or ontology of each term; terms are then drawn in one panel per
                       #   category. Auto: Cluster (clusterProfiler compareCluster), query (g:Profiler with
                       #   several queries), source (g:Profiler), ONTOLOGY (clusterProfiler, ont = "ALL"),
                       #   Category (DAVID). A table that holds more than one analysis NEEDS this column.
                       #   Terms with no category in the table go to a panel "Unassigned".
                       #   Set "none" to ignore such a column.
CATEGORY_KEEP <- NULL  # optional: categories to keep, e.g. c("GO:BP"); NULL = every category
## What the figure shows
TOP_N     <- 20      # number of terms drawn: the TOP_N smallest adjusted P values below PADJ_MAX
PADJ_MAX  <- 0.05    # only terms with adjusted P below this are drawn
ORDER_BY  <- "x"     # rows from top to bottom: "x" (largest gene ratio or NES first) or "padj"
PADJ_FLOOR <- NULL   # only if your tool reports some adjusted P as exactly 0 (below its resolution,
                     #   e.g. GSEA FDR q-val 0.000): the resolution to draw them at, e.g. 0.001. The
                     #   script stops and asks for it rather than guessing.
GSEA_ONE_REPORT <- FALSE  # TRUE only to draw ONE GSEA report on purpose (gene sets of one NES sign);
                          #   the title then says that only that sign is shown
TERM_CASE <- "sentence"  # "sentence" capitalises a lower-case first word (immune response -> Immune
                         #   response; mRNA, tRNA kept); "asis" draws names exactly as in the table
TERM_LABELS <- NULL  # optional renames, e.g. c("HALLMARK_INTERFERON_GAMMA_RESPONSE" = "Interferon-gamma response")
                     #   Otherwise MSigDB names lose their prefix (HALLMARK_, GOBP_, REACTOME_ ...; shown
                     #   in brackets when several collections are drawn) and underscores, DAVID names lose
                     #   their ID (GO:0006955~), and names longer than two lines are shortened in the middle
                     #   with an ellipsis (full names stay in the source data).
## Wording for the figure legend (NULL = a [bracketed] gap in the legend that asks you to fill it in)
GENE_SETS   <- NULL  # what the terms are, e.g. "GO biological process (org.Hs.eg.db 3.19)"
PADJ_METHOD <- NULL  # how your tool adjusted P, e.g. "Benjamini-Hochberg"
ENRICH_TOOL <- NULL  # how the table was made, e.g. "clusterProfiler 4.12 enrichGO (one-sided hypergeometric test)"
BACKGROUND  <- NULL  # over-representation tests: the background (universe) genes, e.g.
                     #   "the 14,210 genes detected by RNA-seq"
RANKING     <- NULL  # GSEA or fgsea: how the genes were ranked, e.g. "log2 fold change, treated versus control"
WIDTH_MM  <- 89      # 89 (single column) or 183 (double column); the height follows the number of terms

## =========================================================================
##  5. The figure: gene-set enrichment dot plot from YOUR results table
##     Message (set by your data): which terms have the smallest adjusted P,
##     with their gene ratio (or NES), gene count and significance.
##     x = gene ratio or NES, dot area = gene count, colour = -log10 adjusted P
##     on a sequential scale. The script only filters and ranks the table: it
##     runs no enrichment test.         (89 or 183 mm wide; height from the rows)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
if (!requireNamespace("ggtext", quietly = TRUE))
  install.packages("ggtext", repos = cran_repos())

## ---- 5a. What the script needs: it stops here, before drawing, without it --
need_txt <- paste(c(
  "",
  "This script draws YOUR gene-set enrichment results. It has no demo data and never makes data up.",
  "Set DATA_FILE at the top of the script to the path of your results table, for example",
  "  DATA_FILE <- \"~/project/go_enrichment.csv\"",
  "One row per term, saved as UTF-8 text (.csv, or tab-separated .tsv/.txt/.xls), with these columns",
  "(usual names found automatically; other names are set at the top):",
  "  term name    TERM_COL   Description, term_name, Term, NAME, pathway",
  "  adjusted P   PADJ_COL   p.adjust, padj, adjusted_p_value, Adjusted P-value, FDR q-val, FDR, Benjamini",
  "  x axis       X_COL      GeneRatio (k/n), NES, intersection_size/query_size, Count/List Total, Overlap",
  "  gene count   COUNT_COL  Count, intersection_size, setSize, size, Overlap",
  "GSEA writes two reports (positive and negative NES): give both as DATA_FILE <- c(\"pos.tsv\", \"neg.tsv\").",
  "The script never runs an enrichment test: that needs your gene list and your gene sets."),
  collapse = "\n")
if (is.null(DATA_FILE)) stop("D2F-E1001: ", "No results table given (DATA_FILE is NULL).", need_txt, call. = FALSE)
fail <- function(...) stop(..., call. = FALSE)
if (!is.character(DATA_FILE) || !length(DATA_FILE) %in% 1:2 || anyNA(DATA_FILE) || any(!nzchar(DATA_FILE)))
  fail("D2F-E1001: ", "DATA_FILE must be one path in quotes, e.g. DATA_FILE <- \"go_enrichment.csv\", or the two reports of ",
       "one GSEA run, c(\"..._pos_....tsv\", \"..._neg_....tsv\").", need_txt)
for (f in DATA_FILE) if (!file.exists(f) || dir.exists(f))
  fail("D2F-E2003: ", "File not found: ", f, " (working directory: ", getwd(), "). ",
       "Set DATA_FILE to the full path of your results table.")
if (anyDuplicated(normalizePath(DATA_FILE))) fail("D2F-E1001: ", "DATA_FILE names the same file twice.")
files_txt <- paste(basename(DATA_FILE), collapse = " and ")
if (!is.numeric(TOP_N) || length(TOP_N) != 1 || TOP_N < 1 || TOP_N != round(TOP_N))
  fail("D2F-E1001: ", "TOP_N must be a whole number of terms, e.g. TOP_N <- 20.")
if (!is.numeric(PADJ_MAX) || length(PADJ_MAX) != 1 || PADJ_MAX <= 0 || PADJ_MAX > 1)
  fail("D2F-E1001: ", "PADJ_MAX must be a number above 0 and at most 1, e.g. PADJ_MAX <- 0.05.")
if (!identical(ORDER_BY, "x") && !identical(ORDER_BY, "padj")) fail("D2F-E1001: ", "ORDER_BY must be \"x\" or \"padj\".")
if (!identical(TERM_CASE, "sentence") && !identical(TERM_CASE, "asis")) fail("D2F-E1001: ", "TERM_CASE must be \"sentence\" or \"asis\".")
if (!is.numeric(WIDTH_MM) || length(WIDTH_MM) != 1 || !WIDTH_MM %in% c(89, 183))
  fail("D2F-E1001: ", "WIDTH_MM must be 89 (single column) or 183 (double column).")
if (!is.null(X_KIND) && !(length(X_KIND) == 1 && X_KIND %in% c("ratio", "nes", "other")))
  fail("D2F-E1001: ", "X_KIND must be NULL, \"ratio\", \"nes\" or \"other\".")
if (!is.null(PADJ_FLOOR) && (!is.numeric(PADJ_FLOOR) || length(PADJ_FLOOR) != 1 || PADJ_FLOOR <= 0 ||
                             PADJ_FLOOR >= PADJ_MAX))
  fail("D2F-E1001: ", "PADJ_FLOOR must be NULL or one number above 0 and below PADJ_MAX, e.g. 0.001.")
if (!is.logical(GSEA_ONE_REPORT) || length(GSEA_ONE_REPORT) != 1 || is.na(GSEA_ONE_REPORT))
  fail("D2F-E1001: ", "GSEA_ONE_REPORT must be TRUE or FALSE.")
if (!is.null(TERM_LABELS) && (!is.character(TERM_LABELS) || is.null(names(TERM_LABELS)) ||
                              any(!nzchar(names(TERM_LABELS)))))
  fail("D2F-E1001: ", "TERM_LABELS must be a named vector: c(\"name in your table\" = \"name to draw\").")
for (s in c("TERM_COL", "ID_COL", "PADJ_COL", "X_COL", "COUNT_COL", "CATEGORY_COL", "X_TITLE", "COUNT_TITLE",
            "GENE_SETS", "PADJ_METHOD", "ENRICH_TOOL", "BACKGROUND", "RANKING")) {
  v <- get(s)
  if (!is.null(v) && !(is.character(v) && length(v) == 1 && !is.na(v) && nzchar(v)))
    fail("D2F-E1001: ", s, " must be NULL or one text in quotes.")
}
NUMRE <- "^ *[-+]?([0-9]+[.]?[0-9]*|[.][0-9]+)([eE][-+]?[0-9]+)? *$"   # a plain decimal number
num <- function(v) {               # text -> finite number, else NA (Inf, NaN, "1,5" and "0x1A" give NA, as in SQL)
  v <- as.character(v); out <- rep(NA_real_, length(v)); ok <- !is.na(v) & grepl(NUMRE, v)
  out[ok] <- suppressWarnings(as.numeric(v[ok])); out[!is.finite(out)] <- NA_real_
  out
}
KN <- "^ *[0-9]+ */ *[0-9]+ *$"                             # a gene ratio written k/n, e.g. 12/180

## ---- 5a2. Check each file before reading it (both modes) --------------------
## Encoding, separator and the number of fields on every line are checked here, so that both
## modes read exactly the same table or stop with the same message.
check_file <- function(f) {
  nm <- basename(f)
  b <- readBin(f, "raw", file.size(f))
  if (length(b) >= 4 && (identical(b[1:4], as.raw(c(0x50, 0x4b, 0x03, 0x04))) ||
                         identical(b[1:4], as.raw(c(0xd0, 0xcf, 0x11, 0xe0)))))
    fail("D2F-E2003: ", nm, " is an Excel workbook. Open it, save the results sheet with File > Save As > ",
         "CSV UTF-8 (Comma delimited) and set DATA_FILE to the .csv file.")
  if (length(b) >= 2 && (identical(b[1:2], as.raw(c(0xff, 0xfe))) || identical(b[1:2], as.raw(c(0xfe, 0xff)))))
    fail("D2F-E1001: ", nm, " is UTF-16 text (what Excel calls 'Unicode Text'). Save the table with File > Save As > ",
         "CSV UTF-8 (Comma delimited) and set DATA_FILE to that file.")
  if (any(b == as.raw(0)))
    fail("D2F-E2003: ", nm, " contains zero bytes, so it is not a plain text table (UTF-16 text or a binary file?). ",
         "Save the table as CSV UTF-8 (Comma delimited).")
  if (length(b) >= 3 && identical(b[1:3], as.raw(c(0xef, 0xbb, 0xbf)))) b <- b[-(1:3)]   # UTF-8 byte-order mark
  txt <- rawToChar(b)
  lines <- strsplit(txt, "\n", fixed = TRUE, useBytes = TRUE)[[1]]
  if (!validUTF8(txt))
    fail("D2F-E2003: ", nm, " is not UTF-8 text: line ", which(!validUTF8(lines))[1], " has a character in another encoding ",
         "(Latin-1 or Windows-1252, as Excel's plain 'CSV (Comma delimited)' writes accented letters and ",
         "symbols). Save the table as CSV UTF-8 (Excel: File > Save As > CSV UTF-8 (Comma delimited); ",
         "R: write.csv(..., fileEncoding = \"UTF-8\")) and run again.")
  lines <- sub("\r$", "", lines)
  if (!length(lines) || !nzchar(trimws(lines[1]))) fail("D2F-E2003: ", nm, " is empty or starts with a blank line.")
  h <- lines[1]
  n_tab <- lengths(regmatches(h, gregexpr("\t", h))); n_com <- lengths(regmatches(h, gregexpr(",", h)))
  if (n_tab == 0 && n_com == 0 && grepl(";", h))
    fail("D2F-E2003: ", nm, " is separated by semicolons (a CSV saved with European settings, often with decimal commas). ",
         "Save it separated by commas: Excel: File > Save As > CSV UTF-8 (Comma delimited), with '.' as the ",
         "decimal separator; R: write.csv().")
  ext <- tolower(tools::file_ext(f))
  sep <- if (n_tab > 0 && n_com == 0) "\t" else if (n_com > 0 && n_tab == 0) "," else
    if (ext == "csv") "," else if (ext %in% c("tsv", "xls", "tab")) "\t" else if (n_tab > n_com) "\t" else ","
  cnt <- count.fields(f, sep = sep, quote = "\"", comment.char = "", blank.lines.skip = FALSE)
  rec <- which(!is.na(cnt) & cnt > 0)                     # last line of each record (blank lines skipped)
  if (!length(rec) || rec[1] != 1) fail("D2F-E2003: ", nm, ": the header row could not be read (a line break inside quotes?).")
  m <- cnt[1]; dl <- rec[-1]; d <- cnt[dl]
  if (!length(d)) fail("D2F-E2003: ", nm, " has a header row but no data rows: there are no terms to draw.")
  rh <- which(lines[dl] == h)
  if (length(rh))
    fail("D2F-E2003: ", "Line ", dl[rh[1]], " of ", nm, " repeats the header row: two tables were probably pasted together. ",
         "Give one table (the two reports of one GSEA run go in as DATA_FILE <- c(\"pos.tsv\", \"neg.tsv\")).")
  hdr <- scan(f, what = "", sep = sep, quote = "\"", nlines = 1, quiet = TRUE, na.strings = character(0),
              strip.white = FALSE, comment.char = "", blank.lines.skip = FALSE, encoding = "UTF-8")
  hdr[1] <- sub("^\ufeff", "", hdr[1])
  if (length(hdr) != m) fail("D2F-E2003: ", nm, ": the header row could not be read.")
  lay <- "plain"; cols <- hdr
  if (all(d == m)) {
  } else if (all(d == m + 1)) {                             # one field more on every data line
    if (isTRUE(all(endsWith(lines[dl], sep)))) { lay <- "trailing"; cols <- c(hdr, "") }
    else { lay <- "rownames"; cols <- c("", hdr) }          # write.table() layout: row names first
  } else if (m > 1 && all(d == m - 1) && hdr[m] == "") {
    lay <- "header_trailing"; cols <- hdr[-m]               # only the header ends with a separator
  } else {
    e <- if (sum(d == m + 1) > sum(d == m)) m + 1 else m
    i <- which(d != e)[1]; k <- d[i]
    fail("D2F-E2003: ", "Line ", dl[i], " of ", nm, " has ", k, " fields but ",
         if (e == m) paste0("the header has ", m) else paste0("the other lines have ", e), ". ",
         if (k > e) paste0("A value with a ", if (sep == "\t") "tab" else "comma", " in it (a term name such as ",
                           "'mRNA splicing, via spliceosome') is probably not in double quotes. ")
         else "The line is cut short, or a value in it holds a line break. ",
         "Save the table with write.csv() in R, or as CSV UTF-8 from Excel (both quote such values), and run again.")
  }
  list(file = f, sep = sep, cols = cols, n = length(d), lay = lay)
}
fi <- lapply(DATA_FILE, check_file)
sep <- fi[[1]]$sep; have <- fi[[1]]$cols
if (length(fi) == 2 && (!identical(fi[[2]]$sep, sep) || !identical(fi[[2]]$cols, have)))
  fail("D2F-E2001: ", "The two files in DATA_FILE must have the same columns in the same order (as the two reports of one ",
       "GSEA run do).")
n_file <- vapply(fi, function(z) as.numeric(z$n), 0)
for (z in fi) message("Reading data from ", normalizePath(z$file), if (z$sep == "\t") " (tab-separated" else " (comma-separated",
                      switch(z$lay, rownames = "; the first column holds row names", trailing = "; lines end with a separator",
                             header_trailing = "; the header ends with a separator", ""), ")")
cid <- function(col) paste0("c", match(col, have))          # columns are read by position (names may repeat)

## ---- 5b. Read and count (the only part that differs by MODE) ----------------
## Every column is read as text and converted here, so both modes see the same values.
## Each mode defines the same four steps: col_stats(), build(), counts(), top_rows().
tab_terms <- NULL; tab_complete <- NULL                     # R mode: filled by build()
if (MODE == "sql") {
  for (p in c("DBI", "duckdb"))
    if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  ql <- function(s) as.character(DBI::dbQuoteString(con, s))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  qc <- function(col) qi(cid(col))
  dnum <- function(e) sprintf(paste0("(CASE WHEN regexp_full_match(%1$s, %2$s) AND isfinite(TRY_CAST(trim(%1$s) AS DOUBLE)) ",
                                     "THEN TRY_CAST(trim(%1$s) AS DOUBLE) END)"), e, ql(NUMRE))
  coldef <- paste0("{", paste(sprintf("'c%d': 'VARCHAR'", seq_along(have)), collapse = ", "), "}")
  rd <- function(k) sprintf(paste0("SELECT *, %d AS file_no FROM read_csv(%s, delim = %s, quote = '\"', escape = '\"', ",
                                   "header = false, skip = 1, columns = %s, nullstr = ['NA', ''], auto_detect = false)"),
                            k, ql(normalizePath(DATA_FILE[k])), ql(sep), coldef)
  tryCatch(DBI::dbExecute(con, paste("CREATE TABLE raw_data AS",
                                     paste(vapply(seq_along(DATA_FILE), rd, ""), collapse = " UNION ALL "))),
           error = function(e) fail("D2F-E2003: ", "DuckDB could not read ", files_txt, ": ", sub("\n.*", "", conditionMessage(e)),
                                    ". Save the table as CSV UTF-8 (values with commas in double quotes) and run again."))
  nr <- DBI::dbGetQuery(con, "SELECT file_no, COUNT(*) AS n FROM raw_data GROUP BY 1 ORDER BY 1")
  n_read <- as.numeric(nr$n[match(seq_along(DATA_FILE), nr$file_no)])
  col_stats <- function(col) DBI::dbGetQuery(con, sprintf(
    "SELECT COUNT(%s) AS n_x, COUNT(*) FILTER (WHERE regexp_full_match(%s, ' *[0-9]+ */ *[0-9]+ *')) AS n_kn FROM raw_data",
    qc(col), qc(col)))
  kpart <- function(e, i) sprintf("trim(split_part(%s, '/', %d))", e, i)
  build <- function() {
    if (x_form == "pair") {
      a <- qc(x_pair[1]); b <- qc(x_pair[2])
      x_text <- sprintf("CASE WHEN %s IS NULL OR %s IS NULL THEN NULL ELSE %s || '/' || %s END", a, b, a, b)
      x_num <- sprintf("%s / NULLIF(%s, 0)", dnum(a), dnum(b))
    } else {
      x_text <- qc(x_col)
      x_num <- if (x_form == "kn") sprintf("%s / NULLIF(%s, 0)", dnum(kpart(x_text, 1)), dnum(kpart(x_text, 2))) else dnum(x_text)
    }
    cnt_raw <- if (!is.null(count_k_col)) kpart(qc(count_k_col), 1) else qc(count_col)
    term <- if (is.null(id_col)) qc(term_col) else sprintf("COALESCE(%s, %s)", qc(term_col), qc(id_col))
    DBI::dbExecute(con, sprintf(paste(
      "CREATE VIEW terms AS SELECT *, (term IS NOT NULL AND padj_raw IS NOT NULL AND x_text IS NOT NULL",
      "AND cnt_raw IS NOT NULL) AS ok FROM (SELECT %s AS term, %s AS no_name, %s AS id, %s AS category, %s AS no_cat,",
      "%s AS padj_raw, %s AS padj, %s AS x_text, %s AS x, %s AS cnt_raw, %s AS n_genes, %s AS bg, file_no FROM raw_data)"),
      term, if (is.null(id_col)) "FALSE" else sprintf("(%s IS NULL AND %s IS NOT NULL)", qc(term_col), qc(id_col)),
      if (is.null(id_col)) "CAST(NULL AS VARCHAR)" else qc(id_col),
      if (is.null(cat_col)) "CAST(NULL AS VARCHAR)" else sprintf("COALESCE(%s, 'Unassigned')", qc(cat_col)),
      if (is.null(cat_col)) "FALSE" else sprintf("(%s IS NULL)", qc(cat_col)),
      qc(padj_col), dnum(qc(padj_col)), x_text, x_num, cnt_raw, dnum(cnt_raw),
      if (is.null(bg_col)) "CAST(NULL AS DOUBLE)" else if (bg_kn) dnum(kpart(qc(bg_col), 2)) else dnum(qc(bg_col))))
    DBI::dbExecute(con, "CREATE VIEW complete AS SELECT * FROM terms WHERE ok")
  }
  keep_sql <- function() if (is.null(CATEGORY_KEEP)) "TRUE" else
    sprintf("category IN (%s)", paste(ql(as.character(CATEGORY_KEEP)), collapse = ", "))
  pmax_sql <- sprintf("%.17g", PADJ_MAX)
  counts <- function() {
    cnt <- DBI::dbGetQuery(con, sprintf("
      SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(term) AS na_term, COUNT(*) - COUNT(padj_raw) AS na_padj,
             COUNT(*) - COUNT(x_text) AS na_x, COUNT(*) - COUNT(cnt_raw) AS na_count,
             COUNT(*) FILTER (WHERE no_cat) AS na_cat, COUNT(*) FILTER (WHERE no_name) AS by_id,
             COUNT(*) FILTER (WHERE padj_raw IS NOT NULL AND padj IS NULL) AS bad_padj,
             COUNT(*) FILTER (WHERE padj < 0 OR padj > 1) AS out_padj, MAX(padj) AS max_padj,
             COUNT(*) FILTER (WHERE x_text IS NOT NULL AND x IS NULL) AS bad_x,
             COUNT(*) FILTER (WHERE cnt_raw IS NOT NULL AND (n_genes IS NULL OR n_genes < 0
                                                             OR n_genes <> FLOOR(n_genes))) AS bad_count,
             COUNT(*) FILTER (WHERE NOT ok AND padj < %1$s AND %2$s) AS sx,
             COUNT(*) FILTER (WHERE NOT ok AND padj < %1$s AND %2$s AND term IS NULL) AS sx_term,
             COUNT(*) FILTER (WHERE NOT ok AND padj < %1$s AND %2$s AND x_text IS NULL) AS sx_x,
             COUNT(*) FILTER (WHERE NOT ok AND padj < %1$s AND %2$s AND cnt_raw IS NULL) AS sx_count
      FROM terms", pmax_sql, keep_sql()))
    ex <- function(raw_col, cond) DBI::dbGetQuery(con, sprintf(
      "SELECT DISTINCT %s AS v FROM terms WHERE %s ORDER BY 1 LIMIT 3", raw_col, cond))$v
    cnt$ex_padj <- list(ex("padj_raw", "padj_raw IS NOT NULL AND padj IS NULL"))
    cnt$ex_x <- list(ex("x_text", "x_text IS NOT NULL AND x IS NULL"))
    cnt$ex_count <- list(ex("cnt_raw", "cnt_raw IS NOT NULL AND (n_genes IS NULL OR n_genes < 0 OR n_genes <> FLOOR(n_genes))"))
    cats <- DBI::dbGetQuery(con, "SELECT category, COUNT(*) AS n FROM complete GROUP BY 1 ORDER BY 1")
    sel <- DBI::dbGetQuery(con, sprintf(paste(
      "SELECT COUNT(*) AS n_complete, COUNT(*) FILTER (WHERE %2$s) AS n_kept,",
      "COUNT(*) FILTER (WHERE %2$s AND padj < %1$s) AS n_sig, MIN(padj) FILTER (WHERE %2$s) AS min_padj,",
      "MIN(padj) FILTER (WHERE %2$s AND padj > 0) AS min_pos, MIN(x) FILTER (WHERE %2$s) AS min_x,",
      "MAX(x) FILTER (WHERE %2$s) AS max_x FROM complete"), pmax_sql, keep_sql()))
    dups <- DBI::dbGetQuery(con, sprintf(paste(
      "SELECT term, category, COUNT(*) AS n, COUNT(DISTINCT id) AS n_id FROM complete WHERE %s",
      "GROUP BY term, category HAVING COUNT(*) > 1 ORDER BY term, category"), keep_sql()))
    fsign <- DBI::dbGetQuery(con, "SELECT file_no, MIN(x) AS lo, MAX(x) AS hi FROM complete GROUP BY 1 ORDER BY 1")
    list(cnt = cnt, cats = if (is.null(cat_col)) c() else setNames(as.numeric(cats$n), cats$category), sel = sel,
         dups = dups, fsign = fsign)
  }
  top_rows <- function() {
    out <- DBI::dbGetQuery(con, sprintf(paste(
      "SELECT term, no_name, id, category, padj, x, x_text, n_genes, bg FROM complete WHERE %s AND padj < %s",
      "ORDER BY padj, ABS(x) DESC, term, category, id, n_genes LIMIT %d"),
      keep_sql(), pmax_sql, as.integer(TOP_N) + 1L))
    DBI::dbDisconnect(con, shutdown = TRUE)
    out
  }
} else {
  rd <- function(k) {
    r <- tryCatch(utils::read.table(DATA_FILE[k], header = FALSE, skip = 1, sep = sep, quote = "\"",
                                    na.strings = c("NA", ""), colClasses = "character",
                                    col.names = paste0("c", seq_along(have)), check.names = FALSE,
                                    comment.char = "", fill = FALSE, strip.white = FALSE, encoding = "UTF-8"),
                  warning = function(w) fail("D2F-E2003: ", "R could not read ", basename(DATA_FILE[k]), ": ", conditionMessage(w),
                                             ". Save the table as CSV UTF-8 and run again."),
                  error = function(e) fail("D2F-E2003: ", "R could not read ", basename(DATA_FILE[k]), ": ", conditionMessage(e),
                                           ". Save the table as CSV UTF-8 and run again."))
    r$file_no <- rep(k, nrow(r))
    r
  }
  raw <- do.call(rbind, lapply(seq_along(DATA_FILE), rd))
  n_read <- vapply(seq_along(DATA_FILE), function(k) as.numeric(sum(raw$file_no == k)), 0)
  col_stats <- function(col) { v <- raw[[cid(col)]]; data.frame(n_x = sum(!is.na(v)), n_kn = sum(grepl(KN, v))) }
  kpart <- function(v, i) trimws(if (i == 1) sub("/.*$", "", v) else sub("^[^/]*/", "", v))
  build <- function() {
    if (x_form == "pair") {
      a <- raw[[cid(x_pair[1])]]; b <- raw[[cid(x_pair[2])]]
      x_text <- ifelse(is.na(a) | is.na(b), NA_character_, paste0(a, "/", b))
      den <- num(b); den[!is.na(den) & den == 0] <- NA
      x <- num(a) / den
    } else {
      x_text <- raw[[cid(x_col)]]
      if (x_form == "kn") {
        den <- num(kpart(x_text, 2)); den[!is.na(den) & den == 0] <- NA
        x <- num(kpart(x_text, 1)) / den
      } else x <- num(x_text)
    }
    cnt_raw <- if (!is.null(count_k_col)) kpart(raw[[cid(count_k_col)]], 1) else raw[[cid(count_col)]]
    nm <- raw[[cid(term_col)]]; id <- if (is.null(id_col)) rep(NA_character_, nrow(raw)) else raw[[cid(id_col)]]
    cat_v <- if (is.null(cat_col)) rep(NA_character_, nrow(raw)) else raw[[cid(cat_col)]]
    bg_v <- if (is.null(bg_col)) NA_real_ else if (bg_kn) num(kpart(raw[[cid(bg_col)]], 2)) else num(raw[[cid(bg_col)]])
    tt <- data.frame(term = ifelse(is.na(nm), id, nm), no_name = is.na(nm) & !is.na(id), id = id,
                     category = if (is.null(cat_col)) cat_v else ifelse(is.na(cat_v), "Unassigned", cat_v),
                     no_cat = !is.null(cat_col) & is.na(cat_v), padj_raw = raw[[cid(padj_col)]],
                     padj = num(raw[[cid(padj_col)]]), x_text = x_text, x = x, cnt_raw = cnt_raw,
                     n_genes = num(cnt_raw), bg = bg_v, file_no = raw$file_no, stringsAsFactors = FALSE)
    tt$ok <- !is.na(tt$term) & !is.na(tt$padj_raw) & !is.na(tt$x_text) & !is.na(tt$cnt_raw)
    tab_terms <<- tt
    tab_complete <<- tt[tt$ok, ]
  }
  keep_r <- function(d) if (is.null(CATEGORY_KEEP)) rep(TRUE, nrow(d)) else d$category %in% CATEGORY_KEEP
  counts <- function() {
    t <- tab_terms
    bad_c <- !is.na(t$cnt_raw) & (is.na(t$n_genes) | (!is.na(t$n_genes) & (t$n_genes < 0 | t$n_genes != floor(t$n_genes))))
    bad_p <- !is.na(t$padj_raw) & is.na(t$padj); bad_x <- !is.na(t$x_text) & is.na(t$x)
    sx <- !t$ok & !is.na(t$padj) & t$padj < PADJ_MAX & keep_r(t)
    ex <- function(v) head(sort(unique(v), method = "radix"), 3)
    cnt <- data.frame(n_in = nrow(t), na_term = sum(is.na(t$term)), na_padj = sum(is.na(t$padj_raw)),
                      na_x = sum(is.na(t$x_text)), na_count = sum(is.na(t$cnt_raw)), na_cat = sum(t$no_cat),
                      by_id = sum(t$no_name), bad_padj = sum(bad_p),
                      out_padj = sum(!is.na(t$padj) & (t$padj < 0 | t$padj > 1)),
                      max_padj = if (any(!is.na(t$padj))) max(t$padj, na.rm = TRUE) else NA_real_,
                      bad_x = sum(bad_x), bad_count = sum(bad_c), sx = sum(sx), sx_term = sum(sx & is.na(t$term)),
                      sx_x = sum(sx & is.na(t$x_text)), sx_count = sum(sx & is.na(t$cnt_raw)))
    cnt$ex_padj <- list(ex(t$padj_raw[bad_p])); cnt$ex_x <- list(ex(t$x_text[bad_x]))
    cnt$ex_count <- list(ex(t$cnt_raw[bad_c]))
    cc <- tab_complete; k <- keep_r(cc)
    cats <- if (is.null(cat_col)) c() else { tb <- table(cc$category); tb <- tb[order(names(tb), method = "radix")]
                                             setNames(as.numeric(tb), names(tb)) }
    mn <- function(v) if (length(v)) min(v) else NA_real_
    mx <- function(v) if (length(v)) max(v) else NA_real_
    sel <- data.frame(n_complete = nrow(cc), n_kept = sum(k), n_sig = sum(k & cc$padj < PADJ_MAX),
                      min_padj = mn(cc$padj[k]), min_pos = mn(cc$padj[k & cc$padj > 0]), min_x = mn(cc$x[k]),
                      max_x = mx(cc$x[k]))
    ck <- cc[k, ]; key <- paste(ck$category, ck$term, sep = "\r"); dk <- unique(key[duplicated(key)])
    dups <- do.call(rbind, c(list(data.frame(term = character(), category = character(), n = numeric(), n_id = numeric())),
                             lapply(dk, function(g) { s <- ck[key == g, ]
                               data.frame(term = s$term[1], category = s$category[1], n = nrow(s),
                                          n_id = length(unique(s$id[!is.na(s$id)]))) })))
    dups <- dups[order(dups$term, dups$category, method = "radix"), ]
    fs <- sort(unique(cc$file_no))
    fsign <- data.frame(file_no = fs, lo = vapply(fs, function(i) min(cc$x[cc$file_no == i]), 0),
                        hi = vapply(fs, function(i) max(cc$x[cc$file_no == i]), 0))
    list(cnt = cnt, cats = cats, sel = sel, dups = dups, fsign = fsign)
  }
  top_rows <- function() {
    d <- tab_complete[keep_r(tab_complete) & tab_complete$padj < PADJ_MAX,
                      c("term", "no_name", "id", "category", "padj", "x", "x_text", "n_genes", "bg")]
    head(d[order(d$padj, -abs(d$x), d$term, d$category, d$id, d$n_genes, method = "radix"), ], TOP_N + 1)
  }
}
if (anyNA(n_read) || any(n_read != n_file))
  fail("D2F-E3001: ", "Only ", sum(n_read, na.rm = TRUE), " of the ", sum(n_file), " data rows of ", files_txt, " could be read in ",
       MODE, " mode. Save the table as CSV UTF-8 (values with commas in double quotes) and run again.")

## ---- 5c. Find the columns, check the values, pick the terms (both modes) ---
have_txt <- function() paste(ifelse(nzchar(have), have, "(unnamed)"), collapse = ", ")
pick <- function(set, auto, setting) {
  if (!is.null(set)) {
    hit <- have[have == set]
    if (!length(hit)) hit <- have[tolower(have) == tolower(set)]
    if (!length(hit)) fail("D2F-E2001: ", setting, " = \"", set, "\" is not a column of ", files_txt,
                           ". Its columns are: ", have_txt(), ".")
    return(hit[1])
  }
  for (a in auto) { hit <- have[tolower(have) == tolower(a)]; if (length(hit)) return(hit[1]) }
  NULL
}
none_found <- function(what, setting, auto, extra = "")
  fail("D2F-E2001: ", "No ", what, " column found in ", files_txt, " (looked for ", paste(auto, collapse = ", "),
       "). Set ", setting, " at the top of the script to its name.", extra, " The columns are: ",
       have_txt(), ".")
AUTO_TERM <- c("Description", "term_name", "Term", "NAME", "pathway")
AUTO_PADJ <- c("p.adjust", "padj", "adjusted_p_value", "Adjusted P-value", "FDR q-val", "FDR", "Benjamini")
AUTO_COUNT <- c("Count", "intersection_size", "setSize", "size", "Overlap")
AUTO_CAT <- c("Cluster", "query", "source", "ONTOLOGY", "Category")
term_col <- pick(TERM_COL, AUTO_TERM, "TERM_COL")
if (is.null(term_col)) none_found("term-name", "TERM_COL", AUTO_TERM)
id_col <- if (identical(ID_COL, "none")) NULL else pick(ID_COL, c("ID", "term_id"), "ID_COL")
if (identical(id_col, term_col)) id_col <- NULL
padj_col <- pick(PADJ_COL, AUTO_PADJ, "PADJ_COL")
if (is.null(padj_col)) none_found("adjusted-P", "PADJ_COL", AUTO_PADJ,
  " For gprofiler2::gost() results set PADJ_COL <- \"p_value\" (gost reports adjusted P there).")
x_col <- NULL; x_pair <- NULL
if (!is.null(X_COL)) {
  if (any(tolower(have) == tolower(X_COL)) || !grepl("/", X_COL)) x_col <- pick(X_COL, NULL, "X_COL")
  else {
    ab <- trimws(strsplit(X_COL, "/", fixed = TRUE)[[1]])
    if (length(ab) != 2) fail("D2F-E1001: ", "X_COL = \"", X_COL, "\": write one column, or two columns as \"A/B\".")
    x_pair <- c(pick(ab[1], NULL, "X_COL"), pick(ab[2], NULL, "X_COL"))
  }
} else {
  x_col <- pick(NULL, c("GeneRatio", "NES"), "X_COL")
  if (is.null(x_col)) for (pr in list(c("intersection_size", "query_size"), c("Count", "List Total"))) {
    a <- pick(NULL, pr[1], ""); b <- pick(NULL, pr[2], "")
    if (is.null(x_pair) && !is.null(a) && !is.null(b)) x_pair <- c(a, b)
  }
  if (is.null(x_col) && is.null(x_pair)) x_col <- pick(NULL, "Overlap", "X_COL")
  if (is.null(x_col) && is.null(x_pair))
    none_found("x-axis", "X_COL", c("GeneRatio", "NES", "intersection_size/query_size", "Count/List Total", "Overlap"))
}
x_name <- if (is.null(x_pair)) x_col else paste(x_pair, collapse = "/")
count_col <- pick(COUNT_COL, AUTO_COUNT, "COUNT_COL")
cat_col <- if (identical(CATEGORY_COL, "none")) NULL else pick(CATEGORY_COL, AUTO_CAT, "CATEGORY_COL")
bg_col <- pick(NULL, c("BgRatio", "effective_domain_size", "Pop Total"), "")
bg_kn <- !is.null(bg_col) && tolower(bg_col) == "bgratio"
x_form <- "pair"
if (is.null(x_pair)) {
  xs <- col_stats(x_col)
  if (xs$n_x == 0) fail("D2F-E2001: ", "Column '", x_col, "' (x axis) is empty.")
  x_form <- if (xs$n_kn == xs$n_x) "kn" else if (xs$n_kn == 0) "num" else
    fail("D2F-E2001: ", "Column '", x_col, "' mixes gene ratios written k/n (", xs$n_kn, " rows) with other values (",
         xs$n_x - xs$n_kn, " rows). X_COL must be one kind of value.")
}
count_k_col <- NULL                                       # a column whose k of "k/n" gives the gene count
if (!is.null(count_col)) {
  cs <- col_stats(count_col)
  if (cs$n_x > 0 && cs$n_kn == cs$n_x) count_k_col <- count_col
} else if (x_form == "kn") count_k_col <- x_col
if (is.null(count_col) && is.null(count_k_col))
  none_found("gene-count", "COUNT_COL", AUTO_COUNT, " (A gene ratio written k/n would also give the count.)")
count_name <- if (!is.null(count_k_col)) paste0("k of ", count_k_col) else count_col
invisible(build())
cc <- counts(); cnt <- cc$cnt; sel <- cc$sel
showv <- function(v) paste0("\"", unlist(v), "\"", collapse = ", ")
if (cnt$bad_padj > 0)
  fail("D2F-E2002: ", "Column '", padj_col, "' (adjusted P) holds values that are not numbers in ", cnt$bad_padj, " rows, e.g. ",
       showv(cnt$ex_padj), ". PADJ_COL must be the adjusted P value written as a number.")
if (cnt$out_padj > 0)
  fail("D2F-E2001: ", "Column '", padj_col, "' has ", cnt$out_padj, " values outside 0 to 1 (largest ", signif(cnt$max_padj, 3),
       "). PADJ_COL must be an adjusted P value between 0 and 1, not -log10(P), a score or a count.")
if (cnt$bad_x > 0)
  fail("D2F-E2001: ", "Column ", x_name, " (x axis) has ", cnt$bad_x, " values that give no number, e.g. ", showv(cnt$ex_x),
       if (x_form == "pair") " (a zero or text in the denominator?)" else "", ". Set X_COL to the gene ratio or NES.")
if (cnt$bad_count > 0)
  fail("D2F-E3001: ", if (!is.null(count_k_col)) paste0("The k of '", count_k_col, "'") else paste0("Column '", count_col, "'"),
       " (gene count) has ", cnt$bad_count, " values that are not whole numbers of 0 or more, e.g. ",
       showv(cnt$ex_count), ". Set COUNT_COL to the number of genes per term.")
if (sel$n_complete == 0) fail("D2F-E9001: ", "No row of ", files_txt, " has all of term, adjusted P, x and gene count.")
if (!is.null(CATEGORY_KEEP)) {
  if (is.null(cat_col)) fail("D2F-E1001: ", "CATEGORY_KEEP is set but there is no category column: set CATEGORY_COL too.")
  gone <- setdiff(CATEGORY_KEEP, names(cc$cats))
  if (length(gone)) fail("D2F-E2001: ", "CATEGORY_KEEP: ", paste(gone, collapse = ", "), " not found in column '", cat_col,
                         "'. Its categories: ", paste(names(cc$cats), collapse = ", "), ".")
}
x_kind <- if (!is.null(X_KIND)) X_KIND else if (x_form != "num") "ratio" else
  if (tolower(x_col) == "nes") "nes" else "other"
if (x_kind == "ratio" && !is.na(sel$min_x) && sel$min_x < 0)
  fail("D2F-E1001: ", "X_KIND is \"ratio\" but column ", x_name, " has negative values. Set X_KIND <- \"nes\" or \"other\".")
n_ex <- cnt$n_in - sel$n_complete
na_v <- c("term" = cnt$na_term, "adjusted P" = cnt$na_padj, "x" = cnt$na_x, "gene count" = cnt$na_count)
na_txt <- paste(names(na_v), na_v, collapse = ", ")
message(sprintf("[%s mode] rows read: %d; missing values per field: %s; %d rows excluded (some may miss more than one); %d complete%s; %d with adjusted P < %s",
                toupper(MODE), as.integer(cnt$n_in), na_txt, as.integer(n_ex), as.integer(sel$n_complete),
                if (is.null(CATEGORY_KEEP)) "" else sprintf(", %d in %s", as.integer(sel$n_kept),
                                                             paste(CATEGORY_KEEP, collapse = ", ")),
                as.integer(sel$n_sig), format(PADJ_MAX)))
rows_n <- function(n) paste0(n, if (n == 1) " row" else " rows")
if (cnt$by_id > 0) message(rows_n(cnt$by_id), " without a term name: the ", id_col, " is used as the name.")
if (cnt$na_cat > 0) message(rows_n(cnt$na_cat), " without a ", cat_col, ": drawn in a panel 'Unassigned'.")
if (cnt$sx > 0) message("Not drawn although adjusted P < ", format(PADJ_MAX), ": ", cnt$sx, if (cnt$sx == 1) " incomplete row" else " incomplete rows", " (missing term ",
                        cnt$sx_term, ", x ", cnt$sx_x, ", gene count ", cnt$sx_count, "); the legend says so.")
cat_other <- setdiff(have[tolower(have) %in% tolower(AUTO_CAT)], cat_col)
message("Columns used: term '", term_col, "'", if (!is.null(id_col)) paste0(", ID '", id_col, "'") else "",
        ", adjusted P '", padj_col, "', x '", x_name, "' (", x_kind, "), gene count ",
        if (!is.null(count_k_col)) paste0("k of '", count_k_col, "'") else paste0("'", count_col, "'"),
        if (!is.null(cat_col)) paste0(", category '", cat_col, "'") else "",
        if (length(cat_other)) paste0(" (also present: ", paste(cat_other, collapse = ", "),
                                      "; set CATEGORY_COL to use it for the panels instead)") else "")
is_gsea <- (any(tolower(have) == "fdr q-val") && any(tolower(have) == "nes")) ||
  any(grepl("gsea_report_for_.*_(pos|neg)[_.]", basename(DATA_FILE)))
one_sign <- NULL
if (length(DATA_FILE) == 2) {
  fs <- cc$fsign
  if (x_kind != "nes" || nrow(fs) != 2 || !((fs$hi[1] <= 0 && fs$lo[2] >= 0) || (fs$lo[1] >= 0 && fs$hi[2] <= 0)))
    fail("D2F-E1001: ", "DATA_FILE has two files. That is only for the two reports of one GSEA run: one with only positive NES, ",
         "the other with only negative NES (x = NES). To draw one table, give one file.")
} else if (x_kind == "nes" && is_gsea && (sel$min_x >= 0 || sel$max_x <= 0)) {
  one_sign <- if (sel$min_x >= 0) "positive" else "negative"
  if (!GSEA_ONE_REPORT) {
    b0 <- basename(DATA_FILE)
    b1 <- if (grepl("_pos[_.]", b0)) sub("_pos([_.])", "_neg\\1", b0) else
      if (grepl("_neg[_.]", b0)) sub("_neg([_.])", "_pos\\1", b0) else ""
    fail("D2F-E2005: ", b0, " looks like one GSEA report: every NES in it is ", one_sign, ". GSEA writes the gene sets with ",
         if (one_sign == "positive") "negative" else "positive", " NES to a second report",
         if (nzchar(b1) && file.exists(file.path(dirname(DATA_FILE), b1))) paste0(" (", b1, ", in the same folder)") else
           paste0(" (gsea_report_for_<phenotype>_", if (one_sign == "positive") "neg" else "pos", "_<number>.tsv)"),
         ". Give both: DATA_FILE <- c(\"", b0, "\", \"", if (nzchar(b1)) b1 else "<the other report>", "\"). ",
         "To draw only gene sets with ", one_sign, " NES on purpose, set GSEA_ONE_REPORT <- TRUE; the title then says so.")
  }
}
dd <- cc$dups
same <- dd[is.null(id_col) | dd$n_id < dd$n, ]
if (nrow(same))
  fail("D2F-E2001: ", "The term '", substr(same$term[1], 1, 80), "' appears ", same$n[1], " times",
       if (!is.null(cat_col)) paste0(" in ", cat_col, " '", substr(same$category[1], 1, 40), "'") else "",
       if (!is.null(id_col)) paste0(" with the same ", id_col) else "",
       if (nrow(same) > 1) paste0(", and ", nrow(same) - 1, " more terms appear more than once") else "",
       ". The table probably holds more than one analysis (for example clusterProfiler compareCluster clusters, ",
       "several g:Profiler queries or several contrasts); drawn as one, results from different gene lists ",
       "would be mixed. Set CATEGORY_COL to the column that tells the analyses apart (one panel each), or keep ",
       "one analysis with CATEGORY_KEEP; if the rows are copies, remove them.")
id_tag_keys <- paste(dd$category, dd$term)                  # same name, different IDs: the label shows the ID
if (sel$n_sig == 0)
  fail("D2F-E2005: ", "No term has adjusted P below PADJ_MAX = ", format(PADJ_MAX), " (smallest: ", signif(sel$min_padj, 3),
       "), so there is nothing to draw. If a less strict threshold is justified for your analysis, set PADJ_MAX ",
       "and state it in the legend.")
top <- as.data.frame(top_rows())
for (v in c("term", "id", "category", "x_text")) top[[v]] <- as.character(top[[v]])
top$no_name <- as.logical(top$no_name)
for (v in c("padj", "x", "n_genes", "bg")) top[[v]] <- as.numeric(top[[v]])
tie_at_cut <- nrow(top) > TOP_N && top$padj[TOP_N + 1] == top$padj[TOP_N]
top <- top[seq_len(min(nrow(top), TOP_N)), ]
rownames(top) <- NULL
n_draw <- nrow(top)
if (n_draw < TOP_N) message("Only ", n_draw, " terms have adjusted P < ", format(PADJ_MAX), ": all are drawn.")
n_zero <- sum(top$padj == 0)
if (n_zero > 0 && is.null(PADJ_FLOOR))
  fail("D2F-E2005: ", n_zero, " of the terms to draw have adjusted P reported as exactly 0 (your tool writes 0 below its ",
       "resolution, e.g. GSEA with 1,000 permutations). -log10(0) cannot be drawn. Set PADJ_FLOOR to the ",
       "resolution of your test (e.g. PADJ_FLOOR <- 0.001); those terms are then drawn at that value and the ",
       "legend says they are below it.")
if (n_zero > 0 && !is.na(sel$min_pos) && PADJ_FLOOR > sel$min_pos)
  fail("D2F-E1001: ", "PADJ_FLOOR = ", PADJ_FLOOR, " is larger than the smallest non-zero adjusted P in the table (",
       signif(sel$min_pos, 3), "); set it to the resolution of your test, at most ", signif(sel$min_pos, 3), ".")
if (all(top$n_genes == 0)) fail("D2F-E1001: ", "Every term to draw has a gene count of 0: check COUNT_COL.")
top$padj_drawn <- ifelse(top$padj == 0, if (is.null(PADJ_FLOOR)) NA else PADJ_FLOOR, top$padj)
top$neg_log10_padj <- -log10(top$padj_drawn)

## ---- 5d. Order rows and name them (both modes) -----------------------------
ink <- nature_pal[["ink"]]
W <- WIDTH_MM
lab_max <- if (W == 89) 40 else 80                         # widest term name, mm (6 pt)
cats_kept <- names(cc$cats); if (!is.null(CATEGORY_KEEP)) cats_kept <- intersect(cats_kept, CATEGORY_KEEP)
use_cat <- !is.null(cat_col) && length(cats_kept) > 1      # a panel per category, named even if it is the only one drawn
o <- if (ORDER_BY == "x") order(-top$x, top$padj, top$term, method = "radix") else seq_len(n_draw)
cat_lv <- if (use_cat) {                                   # panels: the category with the smallest P first
  best <- tapply(top$padj, top$category, min)
  names(best)[order(best, names(best), method = "radix")]
} else NULL
if (use_cat) o <- o[order(match(top$category[o], cat_lv))]
top <- top[o, ]; rownames(top) <- NULL
ell <- if (has_glyph("\u2026")) "\u2026" else "..."
MSIGDB <- "^(HALLMARK|GOBP|GOCC|GOMF|GO|HP|KEGG_MEDICUS|KEGG|REACTOME|WP|BIOCARTA|PID|NABA)_"
MSIGDB_NAME <- c(HALLMARK = "Hallmark", GOBP = "GO BP", GOCC = "GO CC", GOMF = "GO MF", GO = "GO", HP = "HPO",
                 KEGG_MEDICUS = "KEGG Medicus", KEGG = "KEGG", REACTOME = "Reactome", WP = "WikiPathways",
                 BIOCARTA = "BioCarta", PID = "PID", NABA = "NABA")
DBID <- "^([^ ~]+~|([a-z]{2,4}[0-9]{5}|IPR[0-9]+|R-[A-Z]{3}-[0-9]+|SM[0-9]+|PF[0-9]+):)"   # DAVID-style ID before a name
clean_term <- function(s) {                                # name to draw, MSigDB prefix removed, ID removed
  t <- s; pre <- ""; idc <- ""
  if (!grepl(" ", t) && grepl("_", t)) {
    if (grepl(MSIGDB, t)) { pre <- sub("_$", "", regmatches(t, regexpr(MSIGDB, t))); t <- sub(MSIGDB, "", t) }
    t <- gsub("_+", " ", sub("^[0-9]+_", "", t))
  } else if (grepl(DBID, t) && nzchar(trimws(sub(DBID, "", t)))) {
    idc <- regmatches(t, regexpr(DBID, t)); t <- sub(DBID, "", t)
  }
  t <- gsub("[[:space:]]+", " ", trimws(t))
  if (!nzchar(t)) { t <- s; pre <- ""; idc <- "" }
  if (TERM_CASE == "sentence" && grepl("^[a-z][a-z-]*( |$)", t)) t <- paste0(toupper(substr(t, 1, 1)), substring(t, 2))
  c(t, pre, idc)
}
wd <- function(t) text_width_mm(t, NATURE$small_pt)
fit_line <- function(t) {                                  # cut one line to lab_max with an ellipsis at the end
  if (wd(t) <= lab_max) return(t)
  while (nchar(t) > 1 && wd(paste0(t, ell)) > lab_max) t <- substr(t, 1, nchar(t) - 1)
  paste0(sub("[ ,;:(-]+$", "", t), ell)
}
wrap_term <- function(s) {                                 # at most two lines; longer names lose their middle
  ws <- strsplit(s, " ", fixed = TRUE)[[1]]; lines <- character(); cur <- ""; n1 <- 0
  for (w in ws) {
    t <- if (nzchar(cur)) paste(cur, w) else w
    if (nzchar(cur) && wd(t) > lab_max) { lines <- c(lines, cur); cur <- w } else cur <- t
  }
  lines <- c(lines, cur)
  if (length(lines) <= 2) return(paste(vapply(lines, fit_line, ""), collapse = "\n"))
  rest <- ws[-seq_along(strsplit(lines[1], " ", fixed = TRUE)[[1]])]
  k <- length(rest)                                        # keep as many last words as fit after the ellipsis
  while (k > 1 && wd(paste0(ell, paste(rest[(k - 1):length(rest)], collapse = " "))) <= lab_max) k <- k - 1
  l2 <- paste(rest[k:length(rest)], collapse = " ")
  while (nchar(l2) > 1 && wd(paste0(ell, l2)) > lab_max) l2 <- substring(l2, 2)
  paste0(fit_line(lines[1]), "\n", ell, l2)
}
renamed <- if (is.null(TERM_LABELS)) rep(FALSE, n_draw) else top$term %in% names(TERM_LABELS)
if (!is.null(TERM_LABELS) && any(!names(TERM_LABELS) %in% top$term))
  message("TERM_LABELS entries not among the drawn terms (ignored): ",
          paste(setdiff(names(TERM_LABELS), top$term), collapse = "; "))
cl <- vapply(top$term, clean_term, character(3), USE.NAMES = FALSE)
shown <- ifelse(renamed, unname(TERM_LABELS[top$term]), cl[1, ])
pre <- ifelse(renamed, "", cl[2, ]); id_cut <- !renamed & nzchar(cl[3, ])
underscores <- !renamed & !nzchar(pre) & grepl("_", top$term) & !grepl(" ", top$term)
pres <- unique(pre[nzchar(pre)])
tag <- ifelse(nzchar(pre) & length(pres) > 1, paste0(" (", MSIGDB_NAME[pre], ")"), "")
id_tag <- !is.na(top$id) & paste(top$category, top$term) %in% id_tag_keys
tag[id_tag] <- paste0(" (", top$id[id_tag], ")")
shown <- paste0(shown, tag)
top$label <- vapply(shown, wrap_term, "", USE.NAMES = FALSE)
shortened <- grepl(ell, top$label, fixed = TRUE) & !grepl(ell, shown, fixed = TRUE)
grp <- if (use_cat) top$category else rep("", n_draw)
same_lab <- function(k) { i <- which(k %in% k[duplicated(k)]); i[k[i] == k[i[1]]] }
k1 <- paste(grp, shown, sep = "\r"); k2 <- paste(grp, top$label, sep = "\r")
if (anyDuplicated(k1)) {
  i <- same_lab(k1)
  fail("D2F-E1001: ", "Terms ", paste0("'", top$term[i], "'", collapse = " and "), " would both be drawn as '", shown[i[1]],
       "'. Give them names that tell them apart with TERM_LABELS, e.g. TERM_LABELS <- c(\"", top$term[i[1]], "\" = \"...\").")
}
if (anyDuplicated(k2)) {
  i <- same_lab(k2)
  fail("D2F-E1001: ", "Terms ", paste0("'", shown[i], "'", collapse = " and "), " are shortened to the same label '",
       gsub("\n", " ", top$label[i[1]]), "'. ", if (W == 89) "Set WIDTH_MM <- 183 for wider names, or g" else "G",
       "ive them shorter names with TERM_LABELS, e.g. TERM_LABELS <- c(\"", top$term[i[1]], "\" = \"...\").")
}
chars <- setdiff(unique(strsplit(paste(top$label, collapse = ""), "")[[1]]), "\n")
no_glyph <- chars[!has_glyph(chars)]
if (length(no_glyph))
  fail("D2F-E6001: ", "The font ", FONT, " cannot draw these characters in term names: ", paste(no_glyph, collapse = " "),
       ". Rename those terms with TERM_LABELS.")

## ---- 5e. Draw ---------------------------------------------------------------
pq_kind <- tolower(padj_col)                               # what the colour shows, named as the table names it
pq <- if (pq_kind == "fdr q-val") "FDR q" else if (pq_kind == "fdr") "FDR" else
  if (pq_kind %in% c("qvalue", "q.value", "q-value", "q_value")) "q value" else "adjusted P"
pq_md <- switch(pq, "FDR q" = "FDR *q*", "FDR" = "FDR", "q value" = "*q* value", "adjusted *P*")
top$row_id <- sprintf("r%03d", seq_len(n_draw))
pd <- top
pd$row_id <- factor(pd$row_id, levels = rev(pd$row_id))     # first row at the top
if (use_cat) pd$category <- factor(pd$category, levels = cat_lv)
n_lines <- max(lengths(strsplit(pd$label, "\n", fixed = TRUE)))
row_mm <- if (n_lines > 1) 5.2 else 3.4                    # one row per term
max_size <- min(3.5, row_mm - 0.8) / 0.75                  # largest dot about row_mm - 0.8 mm across
max_count <- max(pd$n_genes)
whole <- function(b) b[b > 0 & b <= max_count & b == round(b)]
size_br <- if (max_count <= 4) seq_len(max_count) else whole(pretty(c(0, max_count), n = 3))
if (length(size_br) < 2 && max_count > 4) size_br <- whole(pretty(c(0, max_count), n = 4))
if (!length(size_br) || length(unique(pd$n_genes)) == 1) size_br <- max_count   # one key entry when all are equal
c_rng <- range(pd$neg_log10_padj); if (diff(c_rng) == 0) c_rng <- range(c(0, c_rng))
ac <- NULL
for (mo in c(0.1, 0.15, 0.2, 0.3, 0.5)) {                   # colour key: at most five ticks, labelled at both ends
  a <- nice_axis(c_rng, n = 4, max_over = mo)
  if (length(a$breaks) <= 5 && min(a$breaks) <= c_rng[1] && max(a$breaks) >= c_rng[2]) { ac <- a; break }
}
if (is.null(ac)) {                                          # else ticks that cover the range (pretty() does), at most five
  b <- NULL
  for (k in c(3, 2, 1)) { b <- pretty(c_rng, n = k); if (length(b) <= 5) break }
  s <- diff(b[1:2])
  while (length(b) > 5) { s <- 2 * s; b <- seq(floor(c_rng[1] / s) * s, ceiling(c_rng[2] / s) * s, by = s) }
  ac <- list(breaks = b, limits = range(b))
}
zero_line <- x_kind == "nes" && min(pd$x) < 0 && max(pd$x) > 0
x_overlap <- x_form == "kn" && tolower(x_col) == "overlap"
KNOWN_X <- c("foldenrichment" = "Fold enrichment", "fold enrichment" = "Fold enrichment", "richfactor" = "Rich factor",
             "odds ratio" = "Odds ratio", "oddsratio" = "Odds ratio", "combined score" = "Combined score",
             "es" = "Enrichment score (ES)", "enrichmentscore" = "Enrichment score (ES)")
x_title <- if (!is.null(X_TITLE)) X_TITLE else switch(x_kind,
  ratio = if (x_overlap) "Overlap (genes from list / gene-set size)" else "Gene ratio",
  nes = "Normalised enrichment score (NES)",
  other = if (!is.na(KNOWN_X[tolower(x_name)])) unname(KNOWN_X[tolower(x_name)]) else x_name)
if (x_kind == "other" && is.null(X_TITLE) && is.na(KNOWN_X[tolower(x_name)]))
  message("X_TITLE is not set: the x axis is titled '", x_name, "' as in the table. Set X_TITLE to a ",
          "sentence-case title (with units in brackets if it has any).")
count_kind <- if (!is.null(count_k_col) || tolower(count_col) %in% c("count", "intersection_size")) "overlap" else
  if (tolower(count_col) %in% c("setsize", "size")) "setsize" else "other"
count_title <- if (!is.null(COUNT_TITLE)) COUNT_TITLE else switch(count_kind, overlap = "Genes from list",
  setsize = "Gene-set size", other = count_col)
col_title <- paste0("\u2212log", md_sub(10), " ", pq_md)
make_fig <- function(ax) {
  p <- ggplot(pd, aes(x = x, y = row_id))
  if (zero_line) p <- p + geom_vline(xintercept = 0, linewidth = pt_line(0.25), colour = nature_pal[["grey_mid"]])
  p <- p +
    geom_point(aes(size = n_genes, fill = neg_log10_padj), shape = 21, colour = ink, stroke = pt_stroke(0.25)) +
    scale_size_area(max_size = max_size, limits = c(0, max_count), breaks = size_br, name = count_title,
                    labels = function(b) formatC(b, format = "d", big.mark = ""),
                    guide = guide_legend(order = 1, nrow = 1,
                                         override.aes = list(fill = nature_pal[["grey_light"]]))) +
    scale_fill_viridis_c(direction = -1, end = 0.85, limits = ac$limits, breaks = ac$breaks, name = col_title,
                         guide = guide_colourbar(order = 2, theme = theme(
                           legend.key.width = unit(18, "mm"), legend.key.height = unit(2, "mm"),
                           legend.ticks = element_blank()))) +
    scale_x_continuous(breaks = ax$breaks, limits = ax$limits, expand = c(0, 0), labels = x_lab) +
    scale_y_discrete(labels = setNames(pd$label, as.character(pd$row_id)), expand = expansion(add = 0.6)) +
    labs(x = x_title, y = NULL) +
    theme_nature() +
    theme(axis.text.y = element_text(size = NATURE$small_pt, colour = ink, lineheight = 1, hjust = 1),
          legend.position = "bottom", legend.box = "horizontal", legend.location = "plot",
          legend.justification = "right",                 # keys end at the right margin, never beyond it
          legend.title = ggtext::element_markdown(size = NATURE$small_pt, colour = ink),
          legend.title.position = "top", legend.key.spacing.x = unit(1, "mm"),
          legend.spacing.x = unit(4, "mm"), legend.box.spacing = unit(1.5, "mm"),
          legend.margin = margin(0, 2, 0, 2, "mm"),
          strip.text = element_text(size = NATURE$small_pt, face = "plain", colour = ink, hjust = 0,
                                    margin = margin(0.8, 0, 0.6, 0.5, "mm")),
          strip.clip = "off", panel.spacing.y = unit(1, "mm"),
          plot.margin = margin(1, 3, 1, 1, "mm"))
  if (use_cat) p <- p + facet_wrap(~category, ncol = 1, scales = "free_y", space = "free_y")
  p
}
rows_per <- if (use_cat) as.numeric(table(pd$category)) else n_draw
target_ph <- sum(rows_per + 0.2) * row_mm                    # panel height: row_mm per term
# x axis: ends at labelled ticks (minus signs as \u2212); fewer ticks when their labels would crowd
x_lab <- scales::label_number(style_negative = "minus", big.mark = "")
choose_ax <- function(lo, hi, n) {
  for (mo in c(0.1, 0.2, 0.3, 0.5)) {
    a <- nice_axis(c(lo, hi, if (zero_line) 0), n = n, max_over = mo)
    if (min(a$breaks) <= lo && max(a$breaks) >= hi) return(list(breaks = a$breaks, limits = range(a$breaks)))
  }
  b <- pretty(c(lo, hi, if (zero_line) 0), n = n)           # pretty() always covers the range
  list(breaks = b, limits = range(b))
}
same_x <- diff(range(pd$x)) == 0                           # every term at one x: the axis runs from 0 to it
x_rng <- range(c(pd$x, if (same_x) 0)); if (diff(x_rng) == 0) x_rng <- x_rng + c(-1, 1)
if (same_x && n_draw > 1)
  message("Every drawn term has the same x (", format(pd$x[1]), "): the x axis runs from 0 to that value.")
n_x <- if (W == 89) 4 else 6
ax <- choose_ax(x_rng[1], x_rng[2], n_x)
H0 <- target_ph + 30
fixed_mm <- H0 - sum(panel_size_mm(make_fig(ax), W, H0)$height_mm)
H <- ceiling(fixed_mm + target_ph)
if (H > NATURE$max_height_mm) {
  k_fit <- floor((NATURE$max_height_mm - fixed_mm) / row_mm - 0.2 * length(rows_per))
  fail("D2F-E1001: ", n_draw, " terms need a figure ", H, " mm tall, more than Nature's ", NATURE$max_height_mm, " mm. Set TOP_N to at most ",
       k_fit, if (W == 89) " or WIDTH_MM <- 183 (wider names need fewer lines)" else "", ".")
}
# x axis wide enough that every dot, drawn at its true x, stays 0.5 mm clear of the axis lines
r_mm <- 0.375 * max_size * sqrt(pd$n_genes / max_count) + 0.15
for (it in 1:8) {
  pw <- panel_size_mm(make_fig(ax), W, H)$width_mm[1]
  ux <- diff(ax$limits) / pw
  lo <- min(c(pd$x - (r_mm + 0.5) * ux, x_rng[1])); hi <- max(c(pd$x + (r_mm + 0.5) * ux, x_rng[2]))
  crowded <- n_x > 2 && max(text_width_mm(x_lab(ax$breaks), NATURE$small_pt)) + 2 > pw / (length(ax$breaks) - 1)
  if (lo >= ax$limits[1] && hi <= ax$limits[2] && !crowded) break
  if (crowded) n_x <- n_x - 1
  ax <- choose_ax(lo, hi, n_x)
}
if (lo < ax$limits[1] || hi > ax$limits[2]) ax$limits <- c(min(ax$limits[1], lo), max(ax$limits[2], hi))
fig <- make_fig(ax)

## ---- 5f. Check, save, source data, legend ---------------------------------
name <- paste0("fig_enrichment_", MODE)
nature_check(fig, W, H)
message(sprintf(paste0("Dot area shows the gene count: the largest dot is %.1f mm across (the Light marks row above ",
                       "measures only points of one fixed size)."), 2 * max(r_mm)))
save_nature(fig, name, W, H)
x_out <- switch(x_kind, ratio = "gene_ratio", nes = "nes", other = "x_value")
src <- data.frame(row_top_to_bottom = seq_len(n_draw), category = top$category,
                  term = ifelse(top$no_name, NA_character_, top$term), id = top$id,
                  label_drawn = gsub("\n", " ", top$label, fixed = TRUE), adjusted_p = top$padj,
                  adjusted_p_drawn = top$padj_drawn, neg_log10_adjusted_p = top$neg_log10_padj,
                  x = top$x, x_as_given = top$x_text, gene_count = top$n_genes, stringsAsFactors = FALSE)
names(src)[names(src) == "x"] <- x_out; names(src)[names(src) == "x_as_given"] <- paste0(x_out, "_as_given")
if (is.null(cat_col)) src$category <- NULL
if (is.null(id_col)) src$id <- NULL
write_source(src, file.path("nature_figures", paste0(name, "_source_data.csv")))
low1 <- function(s) if (grepl("^[A-Z][a-z]*([ (-]|$)", s)) paste0(tolower(substr(s, 1, 1)), substring(s, 2)) else s
cap1 <- function(s) paste0(toupper(substr(s, 1, 1)), substring(s, 2))
big <- function(v) formatC(v, format = "d", big.mark = ",")
per_panel <- function(v) {                                 # one value, or one per panel when they differ
  v <- round(v); g <- if (use_cat) as.character(top$category) else rep("", n_draw)
  ok <- !is.na(v); if (!any(ok)) return("")
  if (length(unique(v[ok])) == 1) return(big(v[ok][1]))
  if (!use_cat) return(paste0(big(min(v[ok])), "\u2013", big(max(v[ok]))))
  pv <- tapply(v[ok], g[ok], function(z) if (length(unique(z)) == 1) big(z[1]) else paste0(big(min(z)), "\u2013", big(max(z))))
  pv <- pv[intersect(cat_lv, names(pv))]
  paste(paste0(pv, " in ", names(pv)), collapse = ", ")
}
cnt_rng <- if (min(top$n_genes) == max(top$n_genes)) format(max(top$n_genes)) else
  paste0(min(top$n_genes), "\u2013", max(top$n_genes))
p_lo <- if (n_zero) paste0("< ", format(PADJ_FLOOR)) else fmt_p(min(top$padj_drawn))   # floored: below the resolution
p_rng <- if (n_zero == n_draw || n_draw == 1) p_lo else paste0(p_lo, " to ", fmt_p(max(top$padj_drawn)))
n_list <- per_panel(if (x_kind == "ratio" && !x_overlap && x_form != "num") num(sub("^[^/]*/", "", top$x_text)) else
  rep(NA_real_, n_draw))                                   # list size n: the denominator of k/n
x_desc <- switch(x_kind,
  ratio = if (x_overlap) paste0("overlap (", x_col, ": genes of the list in the term divided by the genes in its gene set)")
          else if (x_form == "pair") paste0("gene ratio (", x_pair[1], " divided by ", x_pair[2],
                                            if (nzchar(n_list)) paste0(", n = ", n_list) else "", ")")
          else if (x_form == "kn" && tolower(x_col) == "generatio")
            paste0("gene ratio (", x_col, ": genes of the list in the term divided by genes of the list with any ",
                   "annotation, n = ", n_list, ")")
          else paste0("gene ratio (", x_col, if (x_form == "kn") ", k/n" else "", " as given in the table)"),
  nes = paste0("normalised enrichment score (", x_col, "; positive, gene set enriched at the top of the list of genes ",
               "ranked by ", if (!is.null(RANKING)) RANKING else "[state the ranking metric and contrast here]",
               "; negative, at the bottom)"),
  other = paste0(low1(x_title), " (", x_name, ", as given in the table)"))
if (zero_line) x_desc <- paste0(x_desc, ", with a grey line at 0")
if (same_x && n_draw > 1) x_desc <- paste0(x_desc, "; every term drawn has the value ", format(pd$x[1]))
cnt_desc <- switch(count_kind,
  overlap = paste0("genes of the list in the term (", count_name, ")"),
  setsize = paste0("genes in the gene set (", count_name, ", as reported)"),
  other = paste0(low1(count_title), " (", count_name, ")"))
adj_desc <- paste0(padj_col, "; ", if (!is.null(PADJ_METHOD)) PADJ_METHOD else "[name the adjustment method here]")
bg_n <- per_panel(top$bg)
bg_txt <- if (x_kind == "ratio" || nzchar(bg_n))
  paste0("Background: ", if (!is.null(BACKGROUND)) BACKGROUND else "[describe the background (universe) genes here]",
         if (nzchar(bg_n)) paste0("; ", bg_n, " annotated genes (", bg_col, ")") else "", ". ") else ""
cat_in <- if (!is.null(CATEGORY_KEEP)) paste0(" in ", paste(CATEGORY_KEEP, collapse = ", ")) else
  if (!is.null(cat_col) && !use_cat) paste0(" in ", cats_kept) else ""
sign_txt <- if (!is.null(one_sign) && length(DATA_FILE) == 1) paste0(", ", one_sign, " NES only (one GSEA report)") else ""
title_txt <- paste0("Gene-set enrichment: ",
                    if (n_draw < TOP_N) paste0(if (cnt$sx > 0) "the " else "all ", n_draw, if (cnt$sx > 0) " complete" else "",
                                               " terms with ", pq, " < ", format(PADJ_MAX))
                    else paste0("the ", n_draw, " terms with the smallest ", pq),
                    cat_in, sign_txt, if (!is.null(GENE_SETS)) paste0(" (", GENE_SETS, ")") else "")
CODES <- c("BP" = "GO biological process", "CC" = "GO cellular component", "MF" = "GO molecular function",
           "GO:BP" = "GO biological process", "GO:CC" = "GO cellular component", "GO:MF" = "GO molecular function",
           "REAC" = "Reactome", "WP" = "WikiPathways", "TF" = "TRANSFAC", "MIRNA" = "miRTarBase",
           "HPA" = "Human Protein Atlas", "HP" = "Human Phenotype Ontology", "KEGG_PATHWAY" = "KEGG pathways",
           "REACTOME_PATHWAY" = "Reactome pathways", "INTERPRO" = "InterPro", "SMART" = "SMART domains",
           "PIR_SUPERFAMILY" = "PIR superfamilies", "UP_SEQ_FEATURE" = "UniProt sequence features")
code_desc <- function(v) {
  d <- unname(CODES[v])
  go <- grepl("^GOTERM_(BP|CC|MF)_", v)
  d[go] <- paste0(CODES[sub("^GOTERM_(BP|CC|MF)_.*$", "\\1", v[go])], ", ", tolower(sub("^GOTERM_(BP|CC|MF)_", "", v[go])))
  kw <- grepl("^UP_KW_", v)
  d[kw] <- paste0("UniProt keywords, ", tolower(gsub("_", " ", sub("^UP_KW_", "", v[kw]))))
  d[v == "Unassigned"] <- paste0("no ", cat_col, " in the table")
  d
}
panel_txt <- if (use_cat) {
  cd <- code_desc(cat_lv); cd_txt <- paste(paste0(cat_lv, ", ", cd)[!is.na(cd)], collapse = "; ")
  miss <- setdiff(cats_kept, cat_lv)
  paste0(", in panels by ", cat_col, " (", if (nzchar(cd_txt)) paste0(cd_txt, "; ") else "",
         "the panel with the smallest ", pq, " first",
         if (length(miss)) paste0("; ", if (length(miss) <= 3) paste(miss, collapse = ", ") else paste(length(miss), "categories"),
                                  " had no term among those drawn") else "", ")")
} else ""
x_short <- switch(x_kind, ratio = if (x_overlap) "overlap" else "gene ratio", nes = "NES", other = low1(x_title))
tbl_txt <- paste0("Of ", cnt$n_in, " rows in the table, ", sel$n_complete, " are complete",
                  if (!is.null(CATEGORY_KEEP)) paste0(" (", sel$n_kept, cat_in, ")") else "",
                  " and ", sel$n_sig, " have ", pq, " < ", format(PADJ_MAX),
                  if (n_draw < sel$n_sig) paste0("; the ", n_draw, " with the smallest ", pq, " are drawn",
                                                 if (tie_at_cut) paste0(" (ties at the cut broken by the larger absolute ",
                                                                        x_short, ", then by name)") else "") else "",
                  ". ")
na_nz <- na_v[na_v > 0]
excl_txt <- if (n_ex > 0)
  paste0("Missing values: ", paste0(names(na_nz), " in ", na_nz, ifelse(na_nz == 1, " row", " rows"), collapse = ", "),
         if (cnt$sx > 0)
    paste0("; ", cnt$sx, if (cnt$sx == 1) " incomplete row has " else " incomplete rows have ", pq, " < ", format(PADJ_MAX),
           " and ", if (cnt$sx == 1) "is" else "are", " not drawn") else "", ". ") else ""
fl <- gsub("\n", " ", top$label[top$padj == 0], fixed = TRUE)
floor_txt <- if (n_zero) paste0(cap1(pq), " reported as 0 for ", n_zero, if (n_zero == 1) " term" else " terms", " (",
                                if (n_zero <= 3) paste(fl, collapse = "; ") else paste0(paste(fl[1:3], collapse = "; "), "; and ",
                                                                                         n_zero - 3, " more"),
                                ") is drawn at ", format(PADJ_FLOOR), " and means ", pq, " < ", format(PADJ_FLOOR), ". ") else ""
notes <- c(if (length(pres) == 1) paste0("the MSigDB prefix ", pres, "_ and underscores are removed from names"),
           if (length(pres) > 1) "MSigDB prefixes are removed from names and shown in brackets, and underscores removed",
           if (!length(pres) && any(underscores)) "underscores in names are shown as spaces",
           if (any(id_cut)) paste0("IDs before names (e.g. ", cl[3, which(id_cut)[1]], ") are removed"),
           if (any(shortened)) paste0(sum(shortened), if (sum(shortened) == 1) " name longer than two lines is" else
             " names longer than two lines are", " shortened in the middle (", ell, ")"),
           if (any(id_tag)) "terms with the same name are followed by their ID",
           if (any(top$no_name)) paste0(sum(top$no_name), if (sum(top$no_name) == 1) " term without a name in the table is" else
             " terms without a name in the table are", " labelled with its ", id_col))
if (length(pres) || any(id_cut) || any(shortened)) notes <- c(notes, "full names are in the source data")
legend_txt <- paste0("Fig. | ", title_txt, ". ",
  "Each row is one term", panel_txt, "; rows are ordered by ",
  if (ORDER_BY == "x") paste0(low1(x_title), ", largest at the top") else paste0(pq, ", smallest at the top"), ". ",
  "x, ", x_desc, "; dot area, ", cnt_desc, ", ", cnt_rng, "; colour, \u2212log10 ", pq, " (", adj_desc, "), ", p_rng, ". ",
  bg_txt, tbl_txt, excl_txt, floor_txt,
  if (length(notes)) paste0(cap1(paste(notes, collapse = "; ")), ". ") else "",
  "Statistics as reported by ",
  if (!is.null(ENRICH_TOOL)) ENRICH_TOOL else "[name the tool, test, gene-set database and version here]",
  "; this figure filters and ranks them and computes no enrichment. Data: ", files_txt, ".")
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend (", length(strsplit(legend_txt, "\\s+")[[1]]), " words): ", legend_txt)
if (interactive()) print(fig)
