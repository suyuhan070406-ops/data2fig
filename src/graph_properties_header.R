## =========================================================================
##  Nature-standard graph-theory figure: one graph, with the structure behind one
##  property highlighted, and the property decided by the script (TASK):
##    "matching"   a maximum matching; in a bipartite graph without a matching that
##                 covers the left side, the set of vertices that breaks Hall's condition
##    "euler"      an Euler circuit or trail with its edges numbered in order, or the
##                 odd-degree vertices that rule one out
##    "hamilton"   a Hamiltonian cycle (or else path), or an exhaustive search showing
##                 there is none
##    "bipartite"  the two sides, or a shortest odd cycle showing the graph is not bipartite
##    "cut"        cut vertices and bridges
##  Paste the WHOLE script into RStudio and press Source. No data file is needed: the
##  input is the edge list below. Demo: five students and the projects each can take;
##  no assignment gives every student a project.
## =========================================================================
EDGES <- "Ana-P1, Ana-P2, Ben-P1, Ben-P2, Cai-P1, Cai-P2, Dev-P2, Dev-P3, Dev-P4, Eli-P4, Eli-P5"
                       # edges as u-v pairs separated by commas (names without "-" or ","), or a
                       # data frame with columns from and to; repeat a pair for parallel edges
VERTICES <- NULL       # every vertex name, in drawing order (list isolated vertices here too);
                       # NULL = in the order they first appear in EDGES
TASK     <- "matching" # "matching", "euler", "hamilton", "bipartite" or "cut"
LAYOUT   <- "auto"     # "auto", "circle", "two columns" (a bipartite graph's sides left and right),
                       # "spring", or a data frame with columns vertex, x, y (any units)
SIDES    <- NULL       # bipartite graphs: the vertices of the left column, e.g. c("Ana", "Ben");
                       # NULL = found by the script (the side holding the first vertex)
START    <- NULL       # "euler" and "hamilton": the vertex to start from; NULL = chosen by the script
GRAPH_OF <- NULL       # what the graph shows, for the legend, e.g. "the seven bridges of Konigsberg"
