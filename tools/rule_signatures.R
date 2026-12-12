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
  "Document size"      = "D2F-E4003")
rules_fired <- function(log) names(RULE_SIGNATURES)[vapply(RULE_SIGNATURES, function(re) any(grepl(re, log)), TRUE)]
