## Broken on purpose (issue #17): a computer without Arial, run with
## DATA2FIG_CHECK_WITHOUT_ARIAL=1 (the way to check a script in a sandbox where no font
## can be installed). Every other check must run, the Font row and the PDF font audit must
## fail with the same font, and nothing may be saved.
## TEST ONLY: runs before the kit (see no_arial_prekit.R) and simulates the missing Arial.
local({
  have <- unique(systemfonts::system_fonts()$family)
  pick <- intersect(c("Liberation Sans", "DejaVu Sans", "Verdana", "Tahoma", "Trebuchet MS", "Geneva"), have)
  if (!length(pick)) pick <- have[!grepl("^(Arial|Helvetica)", have) & nzchar(have)]
  Sys.setenv(DATA2FIG_TEST_FONT_SUBSTITUTE = pick[1], DATA2FIG_CHECK_WITHOUT_ARIAL = "1")
  message("Test: Arial simulated missing; the devices are asked for ", pick[1], " instead.")
})
