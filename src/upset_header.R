## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Overlap of several sets (UpSet plot): bars give the size of each exact combination
##  (intersection), the dot matrix below shows which sets make it up, and bars on the left
##  give each set's total. Readable for 3 to 8 sets, where Venn diagrams fail.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file; NULL = built-in demo: complications in 929 patients of a
                     # colon-cancer trial (survival::colon, Moertel et al. 1990)
## Your CSV: one row per item (patient, gene, sample), one 0/1 column per set (1 = in the set)
SET_COLS  <- c("obstruct", "perfor", "adhere", "node4")   # 2 to 8 set columns
SET_NAMES <- NULL          # names for the sets, same order, e.g. c("Obstruction", "Perforation"); NULL = column names
MAX_BARS  <- 20            # at most this many combinations are drawn (the largest); the rest are summed in the legend
ITEM_NOUN <- NULL          # what one row is, plural, e.g. "genes"; NULL = "items"
SHOW_EMPTY <- FALSE        # TRUE: also show the items in none of the sets
