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
