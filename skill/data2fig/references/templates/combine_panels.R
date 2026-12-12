## =========================================================================
##  Combine figures made by data2fig scripts into ONE multi-panel figure
##  (for example a, a box plot; b, survival curves; c, a heatmap).
##  1. Run each figure script first, in the same working directory: each one saves
##     nature_figures/<name>.rds next to its PDF.
##  2. List those .rds files below in the order the panels should be lettered, arrange
##     them with LAYOUT, paste the WHOLE script into RStudio and press Source.
##  The panels are re-lettered a, b, c ... (a figure that already had panels a-c keeps
##  them as consecutive letters), the combined figure is checked like any other and
##  nothing is saved if a rule fails, e.g. when a panel has too little room.
## =========================================================================
PANELS <- c("nature_figures/fig_box_points_r.rds",      # A
            "nature_figures/fig_histogram_density_r.rds") # B
LAYOUT <- "AB"          # one letter per panel (A = the first file above); one line per row, e.g. "AB\nCC";
                        # a letter repeated takes more room; "#" leaves a gap
WIDTH_MM    <- 183      # 89 (one column) or 183 (two columns)
HEIGHT_MM   <- NULL     # NULL = worked out from the panels' own shapes; or a number up to 170
FIGURE_NAME <- "fig_combined"

## =========================================================================
##  5. Combine the saved figures, re-letter the panels, check and save.
## =========================================================================
library(patchwork)
if (!length(PANELS) || length(PANELS) > 8) stop("D2F-E1001: ", "PANELS must list 1 to 8 saved figures (.rds); nothing was saved.")
miss <- PANELS[!file.exists(PANELS)]
if (length(miss)) stop("D2F-E2003: ", "Not found: ", paste(miss, collapse = ", "), ". Run that figure's script first (it saves nature_figures/<name>.rds), ",
                       "in this working directory (", getwd(), "); nothing was saved.")
obj <- lapply(PANELS, readRDS)
rebind <- function(p, e) {                                       # each panel looks up its own script's values, not this script's
  q <- function(m) { for (n in names(m)) if (rlang::is_quosure(m[[n]])) m[[n]] <- rlang::quo_set_env(m[[n]], e); m }
  f <- function(x) { if (is.function(x) && identical(environment(x), globalenv())) environment(x) <- e; x }
  if (inherits(p, "patchwork")) p$patches$plots <- lapply(p$patches$plots, rebind, e = e)
  if (!is.null(p$mapping)) p$mapping <- q(p$mapping)
  p$plot_env <- e
  for (L in p$layers) { L$mapping <- q(L$mapping); for (nm in c("stat_params", "geom_params", "aes_params")) if (is.list(L[[nm]])) L[[nm]] <- lapply(L[[nm]], f)
    if (is.function(L$data)) L$data <- f(L$data) }
  for (sc in p$scales$scales) for (nm in c("labels", "breaks", "minor_breaks", "rescaler", "oob")) if (is.function(sc[[nm]])) sc[[nm]] <- f(sc[[nm]])
  p
}
obj <- lapply(obj, function(o) { if (!is.null(o$globals)) o$plot <- rebind(o$plot, list2env(o$globals, parent = globalenv())); o })
if (!all(vapply(obj, function(o) is.list(o) && inherits(o$plot, "ggplot"), TRUE))) stop("D2F-E1001: ", "A file in PANELS is not a figure saved by a data2fig script; nothing was saved.")
k <- length(PANELS)
lay <- strsplit(gsub("\r", "", LAYOUT), "\n", fixed = TRUE)[[1]]; lay <- lay[nzchar(trimws(lay))]
ch <- unique(strsplit(paste(lay, collapse = ""), "")[[1]])
if (length(unique(nchar(lay))) != 1) stop("D2F-E1001: ", "Every row of LAYOUT must have the same number of letters; nothing was saved.")
if (length(setdiff(ch, c(LETTERS[seq_len(k)], "#")))) stop("D2F-E1001: ", "LAYOUT may use only ", paste(LETTERS[seq_len(k)], collapse = ", "), " and #; nothing was saved.")
if (length(setdiff(LETTERS[seq_len(k)], ch))) stop("D2F-E1001: ", "LAYOUT leaves out panel(s) ", paste(setdiff(LETTERS[seq_len(k)], ch), collapse = ", "), "; nothing was saved.")
for (L in LETTERS[seq_len(k)]) { rows <- which(grepl(L, lay, fixed = TRUE)); cols <- lapply(lay[rows], function(r) which(strsplit(r, "")[[1]] == L))
  if (any(diff(rows) != 1) || length(unique(vapply(cols, paste, "", collapse = ","))) != 1 || any(diff(cols[[1]]) != 1))
    stop("D2F-E1001: ", "Panel ", L, " must fill one rectangle in LAYOUT; nothing was saved.") }
if (is.null(HEIGHT_MM)) {                                       # a narrower slot shrinks a panel in proportion
  rowh <- vapply(lay, function(r) { cc <- strsplit(r, "")[[1]]
    hs <- vapply(setdiff(unique(cc), "#"), function(L) { i <- match(L, LETTERS); nr <- sum(grepl(L, lay, fixed = TRUE))
      obj[[i]]$height_mm * min(1, sum(cc == L) / length(cc) * WIDTH_MM / obj[[i]]$width_mm) / nr }, 0)   # wider slot: same height
    if (length(hs)) max(hs) else 10 }, 0)
  HEIGHT_MM <- ceiling(sum(rowh))
}
if (HEIGHT_MM > 170 && fig_spec()$target == "nature") stop("D2F-E4003: ", "The combined figure would be ", HEIGHT_MM, " mm high (at most 170 at ", WIDTH_MM,
  " mm wide). Put more panels side by side in LAYOUT, or set HEIGHT_MM and let the panels shrink; nothing was saved.")
design <- paste(lay, collapse = "\n")
leaves <- function(p) {                                          # every ggplot inside, in drawing order
  if (!inherits(p, "patchwork")) return(list(p))
  main <- p; main$patches <- NULL; class(main) <- setdiff(class(main), "patchwork")
  c(unlist(lapply(p$patches$plots, leaves), recursive = FALSE), if (length(main$layers)) list(main))
}
counter <- 0
relabel <- function(p, all) {                                   # new letters: one per lettered panel, or one per figure
  take <- function(q) { if (!length(q$layers) || (!all && counter >= first_tag)) return(NULL); counter <<- counter + 1; letters[counter] }
  if (inherits(p, "patchwork")) {
    p$patches$plots <- lapply(p$patches$plots, relabel, all = all)
    main <- p; main$patches <- NULL; class(main) <- setdiff(class(main), "patchwork")
    return(p + labs(tag = take(main)))
  }
  p + labs(tag = take(p))
}
n_tag <- integer(k)
for (i in seq_len(k)) { p <- obj[[i]]$plot
  lettered <- (inherits(p, "patchwork") && length(p$patches$annotation$tag_levels) > 0) ||
              any(vapply(leaves(p), function(l) !is.null(l$labels$tag), TRUE))
  before <- counter; first_tag <- counter + 1
  obj[[i]]$plot <- relabel(p, all = lettered); n_tag[i] <- counter - before }
if (counter > 26) stop("D2F-E4003: ", "More than 26 panels in total; nothing was saved.")
tag_end <- cumsum(n_tag); tag_start <- tag_end - n_tag + 1; n_leaf <- n_tag
fig <- wrap_plots(lapply(obj, `[[`, "plot"), design = design) &
  theme(plot.tag = element_text(size = NATURE$tag_pt, face = "bold", family = FONT))

## ---- check, save, legend ------------------------------------------------------------------------
nature_check(unlist(lapply(obj, function(o) leaves(o$plot)), recursive = FALSE), WIDTH_MM, HEIGHT_MM)
save_nature(fig, FIGURE_NAME, WIDTH_MM, HEIGHT_MM)
part <- vapply(seq_len(k), function(i) {
  lf <- sub("\\.rds$", "_legend.txt", PANELS[i]); txt <- if (file.exists(lf)) paste(readLines(lf, warn = FALSE, encoding = "UTF-8"), collapse = " ") else "(no legend file found)"
  txt <- sub("^Fig\\. \\| ", "", txt)
  tags <- if (n_leaf[i] == 1) letters[tag_start[i]] else paste0(letters[tag_start[i]], "\u2013", letters[tag_end[i]])
  paste0(tags, ", ", txt, if (n_leaf[i] > 1) paste0(" [Its panels a\u2013", letters[n_leaf[i]], " are ", tags, " here: rename them in this text.]") else "")
}, "")
legend_txt <- paste0("Fig. | Write the title of the combined figure here. ", paste(part, collapse = " "))
write_text(legend_txt, file.path("nature_figures", paste0(FIGURE_NAME, "_legend.txt")))
message("Figure legend (draft, from the panels' own legends): ", legend_txt)
if (interactive()) print(fig)
