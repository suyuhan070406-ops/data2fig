# The line each kit rule prints when it fails, as a regular expression. Used by tools/run_tests.R
# (each case in tests/broken/expected_rules.csv must print the lines of the rules listed for it:
# a figure broken on purpose is blocked BY those rules, and a soft rule's WARN must show) and by tools/mutation_test.R.
CHECK_RULES <- c("Width", "Height", "Font", "Text floor", "Text ceiling", "Panel letters", "Line weights",
                 "Axis labels", "One typeface", "Axes and grid", "Text colour", "Palette", "Red-green pair",
                 "No rainbow scale", "Light marks", "No data dropped", "Labels inside figure")
RULE_SIGNATURES <- c(
  setNames(paste0("^\\s*", CHECK_RULES, "\\s+(FAIL|WARN)\\b"), CHECK_RULES),   # rows of the nature_check table
                                                                         # (soft rules WARN and do not block)
  "PDF fonts"          = "PDF audit: fonts FAIL",
  "PDF text sizes"     = "; text sizes FAIL",
  "PDF overlaps"       = "text overlaps: FAIL",
  "PDF cut off"        = "text inside page: FAIL",
  "PDF minus"          = "^Minus signs: FAIL",
  "PDF text over marks" = "^Text over lines or marks: FAIL",
  "Document size"      = "D2F-E4003",
  "Font gate"          = "^Font check \\(before drawing\\):",
  "Data fidelity"      = "D2F-E4006",
  "Assumption check"   = "^Assumption check: normality")   # kit section 12 reports (never blocks)   # the source data do not match the file (kit section 11)   # the kit refuses to draw without Arial
# rows of the check table count only after its header ("Nature check:" or "Document check:"),
# so the kit's own font gate, printed earlier in the same format, is not mistaken for the Font row
rules_fired <- function(log) {
  start <- grep("^(Nature|Document) check:", log)[1]
  table <- if (is.na(start)) character() else log[start:length(log)]
  names(RULE_SIGNATURES)[vapply(names(RULE_SIGNATURES), function(r)
    any(grepl(RULE_SIGNATURES[[r]], if (r %in% CHECK_RULES) table else log)), TRUE)]
}
