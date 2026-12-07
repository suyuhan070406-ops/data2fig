## =========================================================================
##  Nature-standard figure of a simplicial complex: its vertices, edges and filled
##  triangles, with the Euler characteristic and the Betti numbers computed.
##  Paste the WHOLE script into RStudio and press Source. No data file is needed.
##  Demo: a triangulated annulus (a ring): Euler characteristic 0, one piece, one hole.
## =========================================================================
SIMPLICES <- "a-b-g, b-g-h, b-c-h, c-h-i, c-d-i, d-i-j, d-e-j, e-j-k, e-f-k, f-k-l, f-a-l, a-g-l"
                     # the simplices as vertex names joined by "-", separated by commas: a-b-c is a filled
                     # triangle, a-b an edge, a a vertex; every face is added (a-b-c brings a-b, b-c, a-c)
                     # short vertex names (1 to 3 characters, no spaces), up to 60 vertices
LAYOUT  <- NULL      # data frame (vertex, x, y) for the drawing; NULL = demo positions, or a spring layout
COMPLEX_OF <- NULL   # what the complex is, for the legend, e.g. "a triangulated disc"
