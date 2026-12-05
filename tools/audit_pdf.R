# Arm-neutral audit of a figure PDF against Nature's figure guide.
# Independent of data2fig's kit, so it can score a PDF made by any arm or any tool.
# Returns one row: page size, fonts, text sizes, overlaps, and pass/fail per item
# (S2-S7 of docs/evaluation-plan.md).

audit_pdf <- function(pdf, tol_mm = 0.5, tol_pt = 0.05, overlap_pt = 0.5) {
  pg <- pdftools::pdf_pagesize(pdf)[1, ]
  w_mm <- pg$width * 25.4 / 72
  h_mm <- pg$height * 25.4 / 72
  f <- pdftools::pdf_fonts(pdf)
  nm <- sub("^[A-Z]{6}\\+", "", f$name)
  words <- as.data.frame(pdftools::pdf_data(pdf, font_info = TRUE)[[1]])

  is_tag <- grepl("^[a-z]$", words$text) & grepl("Bold", words$font_name) &
    abs(words$font_size - 8) < tol_pt
  sizes <- words$font_size[!is_tag]
  overl <- 0L
  if (nrow(words) > 1) for (i in seq_len(nrow(words) - 1)) for (j in (i + 1):nrow(words)) {
    ox <- min(words$x[i] + words$width[i], words$x[j] + words$width[j]) - max(words$x[i], words$x[j])
    oy <- min(words$y[i] + words$height[i], words$y[j] + words$height[j]) - max(words$y[i], words$y[j])
    if (ox > overlap_pt && oy > overlap_pt) overl <- overl + 1L
  }
  data.frame(
    width_mm   = round(w_mm, 1),
    height_mm  = round(h_mm, 1),
    fonts      = paste(unique(paste0(nm, " [", f$type, if (length(f$embedded)) ifelse(f$embedded, "", ", NOT embedded"), "]")), collapse = "; "),
    sizes_pt   = paste(sort(unique(round(words$font_size, 2))), collapse = "/"),
    S2_size    = (abs(w_mm - 89) <= tol_mm || abs(w_mm - 183) <= tol_mm) && h_mm <= 170 + tol_mm,
    S3_family  = nrow(f) > 0 && all(grepl("^(Arial|Helvetica)", nm)),
    S4_embedded_truetype = nrow(f) > 0 && all(f$embedded) && all(grepl("truetype", f$type, ignore.case = TRUE)),
    S5_text_5_7pt = length(sizes) > 0 && all(sizes >= 5 - tol_pt & sizes <= 7 + tol_pt),
    S6_no_overlap = overl == 0L,
    S7_editable_text = nrow(words) > 0,
    n_words = nrow(words),
    n_overlaps = overl,
    stringsAsFactors = FALSE)
}
