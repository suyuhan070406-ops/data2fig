## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Bayesian regression by Markov chain Monte Carlo (random-walk Metropolis, written out
##  in the script): for each predictor, a, the trace of every chain (has it mixed?) and
##  b, the posterior distribution with its 95% credible interval. Convergence (split
##  R-hat, effective sample size) and the maximum-likelihood estimates are in the legend.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo: 189 births (MASS::birthwt; Hosmer and
                     # Lemeshow): low birth weight against smoking and hypertension in pregnancy
## Your CSV: one row per subject
MODEL       <- "logistic"           # "logistic": outcome 0/1 (odds ratios); "linear": numeric outcome
OUTCOME_COL <- "low"                # the outcome column
PREDICTORS  <- c("smoke", "ht")     # 1 to 3 numeric predictor columns (0/1 for yes/no)
LABELS      <- NULL                 # names for the predictors, e.g. c("Smoking", "Hypertension"); NULL = column names
OUTCOME_NAME <- NULL                # the outcome, for the legend, e.g. "low birth weight (< 2.5 kg)"
PRIOR_SD    <- 2.5                  # normal(0, PRIOR_SD) prior on each standardised coefficient (weakly informative)
CHAINS      <- 4                    # number of chains (2 to 6)
ITER        <- 5000                 # iterations per chain, including warm-up
WARMUP      <- 1000                 # warm-up iterations discarded at the start of each chain (shaded)
SEED        <- 20261207             # random seed: the same seed gives the same draws
