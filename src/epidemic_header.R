## =========================================================================
##  Nature-standard compartment-model figure of an epidemic (SIR or SEIR)
##  Paste the WHOLE script into RStudio and press Source. No data file is needed: the
##  input is the model and its parameters below. a, the compartment diagram with its rates;
##  b, the course of the epidemic (share of the population in each compartment over time).
##  Demo: an SEIR model with illustrative influenza-like parameters (R0 = 2.5); not fitted
##  to any outbreak.
## =========================================================================
MODEL     <- "SEIR"     # "SIR" or "SEIR" (with a latent, exposed stage)
N_POP     <- 1e6        # population size
BETA      <- 2.5 / 3    # transmission rate per day (contacts x probability of infection)
SIGMA     <- 1 / 2      # SEIR only: 1 / mean latent period, per day
GAMMA     <- 1 / 3      # recovery rate: 1 / mean infectious period, per day
I0        <- 10         # infectious people at the start
E0        <- 0          # exposed people at the start (SEIR)
IMMUNE0   <- 0          # share of the population immune at the start (0 to 1), e.g. 0.3 after vaccination
DAYS      <- 120        # length of the simulation, in days
DISEASE   <- NULL       # what is modelled, for the legend, e.g. "an influenza-like infection"
