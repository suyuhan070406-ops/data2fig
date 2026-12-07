# Makes a SYNTHETIC test edge list for the network template. Not data: two dense groups of 30
# nodes joined by a few edges, one hub, plus repeated edges, self-loops and missing ends.
set.seed(20261207)
grp <- function(pre, n, p) { e <- t(combn(n, 2)); e <- e[runif(nrow(e)) < p, ]; data.frame(source = paste0(pre, e[, 1]), target = paste0(pre, e[, 2])) }
ed <- rbind(grp("A", 30, 0.25), grp("B", 30, 0.25),
            data.frame(source = c("A1", "A2", "A3"), target = c("B1", "B2", "B3")),
            data.frame(source = "HUB", target = c(paste0("A", 1:20), paste0("B", 1:20))),
            data.frame(source = c("A5", "B7", "A9"), target = c("A5", "B7", "A9")),       # self-loops
            data.frame(source = c("B2", "A2"), target = c("A2", "B2")),                     # repeats (either way)
            data.frame(source = c(NA, "A4"), target = c("B4", NA)))                         # missing ends
write.csv(ed, "test_edges.csv", row.names = FALSE)
