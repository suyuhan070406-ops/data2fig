## ---- test settings: the Petersen graph has no Hamiltonian cycle (exhaustive search), but a path ----
EDGES <- "0-1, 1-2, 2-3, 3-4, 4-0, 0-5, 1-6, 2-7, 3-8, 4-9, 5-7, 7-9, 9-6, 6-8, 8-5"
TASK <- "hamilton"
a <- (90 - 72 * 0:4) * pi / 180
LAYOUT <- data.frame(vertex = as.character(0:9), x = c(cos(a), 0.45 * cos(a)), y = c(sin(a), 0.45 * sin(a)))
GRAPH_OF <- "the Petersen graph"
