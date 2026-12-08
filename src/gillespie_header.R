## =========================================================================
##  Nature-standard figure of gene-expression noise by stochastic simulation
##  (Gillespie's algorithm). Paste the WHOLE script into RStudio and press Source.
##  No data file is needed. a, the reaction scheme with its rates; b, protein copy
##  number in single cells over time (grey) against the deterministic average (black);
##  c, the spread of copy numbers once the cells have settled, with the theoretical
##  distribution. Demo: illustrative rates for one bacterial gene (not data): mRNA is
##  made in rare bursts and each copy is translated many times, so proteins vary far
##  more from cell to cell than a Poisson process would give.
## =========================================================================
MODEL  <- "two_stage"  # "two_stage": gene -> mRNA -> protein; "birth_death": protein made and lost directly
K_M    <- 0.2          # two_stage: mRNA made per TIME_UNIT
G_M    <- 0.1          # two_stage: mRNA decay rate per TIME_UNIT (mean mRNA lifetime 1/G_M)
K_P    <- 2            # proteins made per mRNA per TIME_UNIT (birth_death: per cell per TIME_UNIT)
G_P    <- 0.01         # protein loss rate per TIME_UNIT (decay plus dilution)
N_RUNS <- 30           # simulated cells (1 to 100)
T_END  <- 1000         # simulated time
TIME_UNIT <- "min"
SEED   <- 20261207     # random seed: the same seed gives the same figure
GENE   <- NULL         # the gene or protein, for the legend; NULL = "a protein"
