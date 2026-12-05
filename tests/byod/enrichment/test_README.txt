SYNTHETIC TEST FIXTURES - FOR TESTING THE byod_enrichment TEMPLATE ONLY. NOT DATA.

No real enrichment results table was available offline, so these files were generated
by tools/make_fixtures.R (seeded random numbers). Only the term names are public
vocabulary (GO, MSigDB Hallmark, KEGG, Reactome names); every number (gene ratios,
counts, P values, NES, FDR) is made up. Never use them as results or in a figure
presented as data.

  test_clusterprofiler_go.csv  clusterProfiler enrichGO layout (write.csv with row names):
                               Description, GeneRatio k/n, p.adjust, Count; one row with a
                               missing p.adjust and one with a missing Description.
  test_gsea_report.tsv         GSEA report layout (tab-separated, every line ends with a tab):
                               NAME, SIZE, NES (both signs), FDR q-val with three 0.000
                               values (exercises PADJ_FLOOR) and MSigDB prefixes.
  test_gprofiler.csv           g:Profiler web export layout: source (GO:BP, KEGG, REAC),
                               term_name, adjusted_p_value, intersection_size/query_size;
                               exercises categories (panels) and a duplicated name.
