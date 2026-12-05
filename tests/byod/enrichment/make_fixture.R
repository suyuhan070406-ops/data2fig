# Makes SYNTHETIC test fixtures for the byod_enrichment template. Not data: the numbers
# are drawn from a seeded random generator; only the term names are public vocabulary.
args <- commandArgs(TRUE); out <- args[1]
set.seed(20261121)
go <- c("immune response", "positive regulation of T cell activation",
  "regulation of leukocyte cell-cell adhesion",
  "antigen processing and presentation of exogenous peptide antigen via MHC class II",
  "response to interferon-gamma", "cellular response to type II interferon", "neutrophil degranulation",
  "leukocyte migration", "T cell receptor signaling pathway", "regulation of innate immune response",
  "cytokine-mediated signaling pathway", "inflammatory response", "positive regulation of cytokine production",
  "lymphocyte differentiation", "myeloid leukocyte activation", "regulation of lymphocyte proliferation",
  "B cell receptor signaling pathway", "negative regulation of immune system process", "response to virus",
  "defense response to bacterium", "mRNA processing", "tRNA aminoacylation for protein translation",
  "ribosome biogenesis", "regulation of transcription by RNA polymerase II", "cell cycle G2/M phase transition",
  "DNA replication", "chromosome segregation", "nuclear division", "extracellular matrix organization",
  "angiogenesis", "positive regulation of cell migration", "regulation of cell-substrate adhesion",
  "ossification", "response to hypoxia", "generation of precursor metabolites and energy",
  "oxidative phosphorylation", "fatty acid metabolic process",
  "regulation of small GTPase mediated signal transduction",
  "establishment of protein localization to endoplasmic reticulum",
  "nuclear-transcribed mRNA catabolic process, nonsense-mediated decay")
N <- 18000; n <- 180
M <- sample(60:600, length(go), replace = TRUE)
k <- pmax(3, round(n * M / N * exp(rnorm(length(go), 1.2, 0.9))))
k <- pmin(k, M, 60)
p <- phyper(k - 1, M, N - M, n, lower.tail = FALSE)
padj <- p.adjust(p, "BH")
cp <- data.frame(ID = sprintf("GO:%07d", sample(1e3:9e6, length(go))), Description = go,
                 GeneRatio = paste0(k, "/", n), BgRatio = paste0(M, "/", N), pvalue = signif(p, 6),
                 p.adjust = signif(padj, 6), qvalue = signif(padj * 0.9, 6),
                 geneID = vapply(k, function(i) paste(sprintf("GENE%04d", sample(9999, i)), collapse = "/"), ""),
                 Count = k, check.names = FALSE)
cp <- cp[order(cp$pvalue), ]
cp$p.adjust[5] <- NA                      # one missing adjusted P (exclusion counting)
cp$Description[12] <- NA                  # one missing term name
rownames(cp) <- cp$ID
write.csv(cp, file.path(out, "test_clusterprofiler_go.csv"))   # with row names, as write.csv(as.data.frame(ego)) does

hm <- c("HALLMARK_INTERFERON_GAMMA_RESPONSE", "HALLMARK_INTERFERON_ALPHA_RESPONSE", "HALLMARK_E2F_TARGETS",
  "HALLMARK_G2M_CHECKPOINT", "HALLMARK_OXIDATIVE_PHOSPHORYLATION", "HALLMARK_TNFA_SIGNALING_VIA_NFKB",
  "HALLMARK_INFLAMMATORY_RESPONSE", "HALLMARK_MYC_TARGETS_V1", "HALLMARK_EPITHELIAL_MESENCHYMAL_TRANSITION",
  "HALLMARK_ALLOGRAFT_REJECTION", "HALLMARK_IL6_JAK_STAT3_SIGNALING", "HALLMARK_HYPOXIA",
  "HALLMARK_FATTY_ACID_METABOLISM", "HALLMARK_UNFOLDED_PROTEIN_RESPONSE", "HALLMARK_MTORC1_SIGNALING",
  "HALLMARK_KRAS_SIGNALING_UP", "HALLMARK_ADIPOGENESIS", "HALLMARK_MYOGENESIS",
  "GOBP_REGULATION_OF_RESPONSE_TO_BIOTIC_STIMULUS_AND_DEFENSE_RESPONSE_TO_SYMBIONT_OF_ANOTHER_ORGANISM")
nes <- round(c(2.61, 2.40, -2.31, -2.12, -1.95, 1.88, 1.80, -1.71, 1.62, 1.55, 1.49, 1.41, -1.37, -1.30,
               -1.22, 1.10, -0.95, 0.80, 1.99), 2)
fdr <- c(0, 0, 0, 0.001, 0.004, 0.006, 0.009, 0.013, 0.021, 0.028, 0.035, 0.044, 0.061, 0.083, 0.12, 0.25,
         0.48, 0.71, 0.002)
gs <- data.frame(NAME = hm, "GS<br> follow link to MSigDB" = hm, "GS DETAILS" = "Details ...",
                 SIZE = sample(30:200, length(hm), replace = TRUE), ES = round(nes * 0.31, 4), NES = nes,
                 "NOM p-val" = pmax(0, round(fdr / 3, 4)), "FDR q-val" = fdr, "FWER p-val" = pmin(1, round(fdr * 4, 3)),
                 "RANK AT MAX" = sample(200:4000, length(hm)), "LEADING EDGE" = "tags=40%, list=12%, signal=35%",
                 check.names = FALSE)
lines <- c(paste0(paste(names(gs), collapse = "\t"), "\t"),
           apply(gs, 1, function(r) paste0(paste(trimws(r), collapse = "\t"), "\t")))
writeLines(lines, file.path(out, "test_gsea_report.tsv"))     # GSEA ends every line with a tab

src <- rep(c("GO:BP", "KEGG", "REAC"), c(14, 6, 6))
nm <- c(go[c(1:6, 9, 11, 13, 21, 25:28)], "Cytokine-cytokine receptor interaction", "Cell cycle",
        "Antigen processing and presentation", "Oxidative phosphorylation", "Ribosome", "Th1 and Th2 cell differentiation",
        "Interferon gamma signaling", "Cell Cycle", "Immunoregulatory interactions between a Lymphoid and a non-Lymphoid cell",
        "Translation", "Neutrophil degranulation", "Cell Cycle, Mitotic")
ts <- sample(40:900, length(nm), replace = TRUE); qs <- 230
is <- pmin(ts, pmax(4, round(qs * ts / 20000 * exp(rnorm(length(nm), 1.4, 0.8)))))
pp <- phyper(is - 1, ts, 20000 - ts, qs, lower.tail = FALSE)
adj <- p.adjust(pp, "BH")
gp <- data.frame(source = src, term_name = nm, term_id = sprintf("%s:%05d", src, sample(99999, length(nm))),
                 adjusted_p_value = signif(adj, 6), negative_log10_of_adjusted_p_value = signif(-log10(adj), 6),
                 term_size = ts, query_size = qs, intersection_size = is, effective_domain_size = 20000,
                 intersections = "GENE1,GENE2", check.names = FALSE)
write.csv(gp, file.path(out, "test_gprofiler.csv"), row.names = FALSE)
