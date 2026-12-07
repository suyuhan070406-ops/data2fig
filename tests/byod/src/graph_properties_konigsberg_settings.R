## ---- test settings: the seven bridges of Konigsberg (parallel edges); no Euler trail ----
EDGES <- "N-I, N-I, S-I, S-I, N-E, S-E, I-E"
TASK <- "euler"
LAYOUT <- data.frame(vertex = c("N", "I", "E", "S"), x = c(0, 0, 1, 0), y = c(1, 0.5, 0.5, 0))
GRAPH_OF <- "the seven bridges of Konigsberg (N, S: river banks; I, E: islands)"
