## =========================================================================
##  Nature-standard figure: are two graphs isomorphic?
##  a, graph G; b, graph H as given; c, H redrawn on G's layout through the isomorphism
##  found (it then looks exactly like a). If they are not isomorphic, the legend names the
##  first invariant that differs (vertex or edge count, degree sequence, triangles ...).
##  Paste the WHOLE script into RStudio and press Source. No data file is needed.
##  Demo: the Petersen graph (a pentagon around a pentagram) and the Kneser graph K(5,2)
##  (the 2-element subsets of {1, ..., 5}, joined when disjoint): the same graph.
## =========================================================================
EDGES_G <- "0-1, 1-2, 2-3, 3-4, 4-0, 0-5, 1-6, 2-7, 3-8, 4-9, 5-7, 7-9, 9-6, 6-8, 8-5"
EDGES_H <- "12-34, 12-35, 12-45, 13-24, 13-25, 13-45, 14-23, 14-25, 14-35, 15-23, 15-24, 15-34, 23-45, 24-35, 25-34"
                       # edges as u-v pairs separated by commas; names of up to 3 characters, without "-" or ",";
                       # every vertex must be in an edge (isolated vertices are not supported); up to 20 vertices
LAYOUT_G <- NULL       # data frame (vertex, x, y) for G; NULL = a circle (demo: pentagon and pentagram)
LAYOUT_H <- NULL       # data frame (vertex, x, y) for H; NULL = a circle
GRAPH_G  <- NULL       # names for the legend, e.g. "the Petersen graph"
GRAPH_H  <- NULL
