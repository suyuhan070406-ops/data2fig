## ---- test settings: the "house" graph has an Euler trail between its two odd vertices; document mode ----
EDGES <- "A-B, B-C, C-D, D-A, A-C, B-D, C-E, D-E"
TASK <- "euler"
LAYOUT <- data.frame(vertex = c("A", "B", "C", "D", "E"), x = c(0, 1, 1, 0, 0.5), y = c(0, 0, 1, 1, 1.6))
GRAPH_OF <- "the house with a cross"
TARGET <- "document"
