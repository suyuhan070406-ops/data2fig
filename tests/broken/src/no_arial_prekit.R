## Broken on purpose (issue #17): a computer without Arial. On Linux without Arial the
## devices set the text in Liberation Sans; the kit must find this before anything is
## drawn and stop, name the font it found and say how to install Arial, and save nothing.
## TEST ONLY: this part runs before the kit (build.sh puts tests/broken/src/<name>_prekit.R
## first) and simulates the missing Arial on a computer that has it: the kit reads
## DATA2FIG_TEST_FONT_SUBSTITUTE and asks the devices for this installed non-Arial font
## in place of Arial, as Linux substitutes Liberation Sans.
local({
  have <- unique(systemfonts::system_fonts()$family)
  pick <- intersect(c("Liberation Sans", "DejaVu Sans", "Verdana", "Tahoma", "Trebuchet MS", "Geneva"), have)
  if (!length(pick)) pick <- have[!grepl("^(Arial|Helvetica)", have) & nzchar(have)]
  Sys.setenv(DATA2FIG_TEST_FONT_SUBSTITUTE = pick[1])
  message("Test: Arial simulated missing; the devices are asked for ", pick[1], " instead.")
})
