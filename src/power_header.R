## =========================================================================
##  Nature-standard power curve: statistical power against sample size, one curve per
##  effect size, with the sample size each needs to reach the target power.
##  Paste the WHOLE script into RStudio and press Source. No data file is needed.
##  Demo: a two-group comparison with a two-sample t-test at a two-sided 5% level, for
##  small, medium and large standardised effects (Cohen's d = 0.2, 0.5, 0.8).
## =========================================================================
TEST    <- "t_two"           # "t_two": two independent groups, t-test; "t_paired": paired or one-sample
                             # t-test; "prop_two": two proportions (normal approximation)
EFFECTS <- c(0.2, 0.5, 0.8)  # t tests: standardised difference d = difference / SD;
                             # "prop_two": the proportion in group 2 (group 1 is P1)
P1      <- 0.3               # "prop_two" only: the proportion in group 1
ALPHA   <- 0.05              # significance level
SIDED   <- 2                 # 2: two-sided test; 1: one-sided
N_RANGE <- c(2, 150)         # sample size axis: from, to (per group for two groups, pairs if paired)
TARGET_POWER <- 0.8          # the power to reach (dashed line)
CONTEXT <- NULL              # what is compared, for the legend, e.g. "systolic blood pressure on two diets"
