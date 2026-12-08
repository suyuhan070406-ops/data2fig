## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
##  Network analysis: a, the network drawn with its modules; b, the degree distribution;
##  c, the most connected nodes (hubs).
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (the yeast protein interaction
                     # network of von Mering et al., 2002, from the R package igraphdata)
## Your CSV: one row per edge (an interaction, a connection), with two columns naming the two
## nodes. Edges are treated as undirected; repeated edges and self-loops are counted and dropped.
FROM_COL   <- "from"     # column: one end of the edge
TO_COL     <- "to"       # column: the other end
DRAW_MAX   <- 300        # panel a draws at most this many nodes: the most connected ones
TOP_HUBS   <- 10         # panel c lists this many hubs
## Wording (NULL = the demo wording, or neutral words)
NODES_NOUN <- NULL       # what a node is, plural, e.g. "proteins", "genes", "brain regions"
EDGES_NOUN <- NULL       # what an edge is, plural, e.g. "interactions"
