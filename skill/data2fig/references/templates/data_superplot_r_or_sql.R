## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (nlme::Machines: 6 workers x 3 machines x 3 scores)
## Your CSV: one row per measurement, with the three columns below. Each subject (worker,
## mouse, donor, field block: the biological replicate) is measured, usually several times,
## under every condition; the test uses one mean per subject and condition. 2 to 6 subjects
## (one colour each) and 2 or more conditions. Rows missing any of the three columns are
## excluded and counted per field; the script stops if a column is missing or VALUE_COL
## holds text.
SUBJECT_COL     <- "Worker"   # column: subject id (text or numbers)
CONDITION_COL   <- "Machine"  # column: condition (text), e.g. machine, treatment, variety
VALUE_COL       <- "score"    # column: the measured value (numbers, in the unit of VALUE_LABEL)
CONDITION_ORDER <- NULL       # conditions left to right, e.g. c("Control", "Drug"); NULL = alphabetical
## Wording (NULL = the demo's wording for the demo data; for your CSV, the column names)
VALUE_LABEL     <- NULL       # y-axis title with its unit, e.g. "Grain yield (lb per plot)"
SUBJECT_NOUN    <- NULL       # one subject, e.g. "mouse" (key title, legend)
SUBJECTS_NOUN   <- NULL       # plural, e.g. "mice" (NULL = SUBJECT_NOUN + "s")
CONDITION_NOUN  <- NULL       # one condition, e.g. "variety" (x-axis title, legend)
CONDITIONS_NOUN <- NULL       # plural, e.g. "varieties" (NULL = CONDITION_NOUN + "s")


## =========================================================================
##  5. The figure: SuperPlot. Every measurement as a small point and each
##     subject's mean per condition as a large point, coloured by subject;
##     mean +/- s.d. of the subject means beside each condition; conditions
##     tested on subject means (one per subject), not on the raw repeats.
##     Demo message: productivity differs between machines when each worker
##     counts once (n = 6 workers, not 54 scores).                (89 x 72 mm)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
demo <- is.null(DATA_FILE)
if (demo) {
  input <- data.frame(Worker = as.character(nlme::Machines$Worker),
                      Machine = as.character(nlme::Machines$Machine),
                      score = nlme::Machines$score)
  SUBJECT_COL <- "Worker"; CONDITION_COL <- "Machine"; VALUE_COL <- "score"
  message("Using the built-in demo data: nlme::Machines")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
if (is.null(VALUE_LABEL))    VALUE_LABEL    <- if (demo) "Productivity score" else cap1(VALUE_COL)
if (is.null(SUBJECT_NOUN))   SUBJECT_NOUN   <- if (demo) "worker" else tolower(SUBJECT_COL)
if (is.null(CONDITION_NOUN)) CONDITION_NOUN <- if (demo) "machine" else tolower(CONDITION_COL)
if (is.null(SUBJECTS_NOUN))   SUBJECTS_NOUN   <- paste0(SUBJECT_NOUN, "s")
if (is.null(CONDITIONS_NOUN)) CONDITIONS_NOUN <- paste0(CONDITION_NOUN, "s")
VALUE_NAME <- sub("\\s*\\([^()]*\\)\\s*$", "", VALUE_LABEL)    # the label without its unit
value_name <- paste0(tolower(substring(VALUE_NAME, 1, 1)), substring(VALUE_NAME, 2))
check_cols <- function(have) {
  miss <- setdiff(c(SUBJECT_COL, CONDITION_COL, VALUE_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set SUBJECT_COL, CONDITION_COL and VALUE_COL at the top.")
}
need_numeric <- function(ok) if (!ok)
  stop("D2F-E2002: ", "Column '", VALUE_COL, "' (VALUE_COL) must hold numbers; it holds text.")

## ---- 5a. Read, clean and average per subject (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT CAST(%s AS VARCHAR) AS worker,
    CAST(%s AS VARCHAR) AS machine, %s AS score FROM raw_data", qi(SUBJECT_COL), qi(CONDITION_COL), qi(VALUE_COL)))
  need_numeric(is.numeric(DBI::dbGetQuery(con, "SELECT score FROM obs LIMIT 0")$score))
  DBI::dbExecute(con, "
    CREATE VIEW clean AS
    SELECT worker, machine, CAST(score AS DOUBLE) AS score FROM obs
    WHERE worker IS NOT NULL AND machine IS NOT NULL AND score IS NOT NULL")
  n_in <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM obs")$n
  miss <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) - COUNT(worker) AS worker, COUNT(*) - COUNT(machine) AS machine,
           COUNT(*) - COUNT(score) AS score FROM obs")
  pts <- DBI::dbGetQuery(con, "SELECT worker, machine, score FROM clean ORDER BY machine, worker, score")
  wm <- DBI::dbGetQuery(con, "
    SELECT worker, machine, COUNT(*) AS n, AVG(score) AS mean
    FROM clean GROUP BY worker, machine ORDER BY machine, worker")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  need_numeric(is.numeric(raw[[VALUE_COL]]) || all(is.na(raw[[VALUE_COL]])))
  n_in <- nrow(raw)
  sw <- raw[[SUBJECT_COL]]; sm <- raw[[CONDITION_COL]]; sv <- raw[[VALUE_COL]]
  miss <- data.frame(worker = sum(is.na(sw)), machine = sum(is.na(sm)), score = sum(is.na(sv)))
  k <- !is.na(sw) & !is.na(sm) & !is.na(sv)
  pts <- data.frame(worker = as.character(sw[k]), machine = as.character(sm[k]), score = as.numeric(sv[k]))
  # subject means: a plain running sum in row order divided by n, as DuckDB's AVG()
  # computes it, so that both modes agree to the last bit
  g <- split(pts$score, list(pts$worker, pts$machine), drop = TRUE, sep = "\r")
  wm <- data.frame(worker = sub("\r.*$", "", names(g)), machine = sub("^.*\r", "", names(g)),
                   n = lengths(g), mean = vapply(g, function(v) Reduce(`+`, v) / length(v), numeric(1)))
  pts <- pts[order(pts$machine, pts$worker, pts$score, method = "radix"), ]
  wm <- wm[order(wm$machine, wm$worker, method = "radix"), ]
}
rownames(pts) <- NULL; rownames(wm) <- NULL; wm$n <- as.integer(wm$n)
message(sprintf("[%s mode] rows read: %d, used: %d, excluded: %d (missing %s %d, %s %d, %s %d; a row can miss several)",
                toupper(MODE), n_in, nrow(pts), n_in - nrow(pts), SUBJECT_COL, miss$worker,
                CONDITION_COL, miss$machine, VALUE_COL, miss$score))
if (nrow(pts) == 0) stop("D2F-E1001: ", "No row has all three of ", SUBJECT_COL, ", ", CONDITION_COL, " and ", VALUE_COL, ".")

## ---- 5b. Test on subject means (identical in both modes) -------------------
workers <- sort(unique(pts$worker), method = "radix")
machines <- sort(unique(pts$machine), method = "radix")
if (!is.null(CONDITION_ORDER)) {
  co <- as.character(CONDITION_ORDER)
  if (!setequal(co, machines) || anyDuplicated(co))
    stop("D2F-E1001: ", "CONDITION_ORDER must name each condition once. Column '", CONDITION_COL, "' holds: ",
         paste(machines, collapse = ", "))
  machines <- co
}
if (length(machines) < 2) stop("D2F-E3001: ", "Column '", CONDITION_COL, "' holds only one condition (", machines,
                                "); the figure compares two or more.")
if (length(workers) > 6) stop("D2F-E4003: ", "Column '", SUBJECT_COL, "' holds ", length(workers), " subjects; the six ",
                              "Okabe-Ito colours can tell at most 6 apart. Plot a subset of subjects.")
W <- matrix(NA_real_, length(workers), length(machines), dimnames = list(workers, machines))
W[cbind(match(wm$worker, workers), match(wm$machine, machines))] <- wm$mean
full <- rownames(W)[stats::complete.cases(W)]
if (length(full) < length(workers))
  message(cap1(SUBJECTS_NOUN), " without a value under every condition (left out of the test): ",
          paste(setdiff(workers, full), collapse = ", "))
if (length(full) < 2) stop("D2F-E3001: ", "Fewer than two ", SUBJECTS_NOUN, " have a value under every condition; the test needs at least two.")
Wc <- W[full, , drop = FALSE]
blk <- data.frame(worker = factor(rep(full, ncol(Wc)), levels = full),
                  machine = factor(rep(machines, each = nrow(Wc)), levels = machines), mean = c(Wc))
av <- anova(lm(mean ~ worker + machine, data = blk))          # repeated-measures ANOVA on subject means
check_assumptions(lm(mean ~ worker + machine, data = blk), what = "the ANOVA on subject means")   # kit section 12
F_m <- av["machine", "F value"]; df1 <- av["machine", "Df"]; df2 <- av["Residuals", "Df"]
p_m <- av["machine", "Pr(>F)"]
C <- stats::contr.poly(ncol(Wc)); S <- t(C) %*% stats::cov(Wc) %*% C   # Greenhouse-Geisser epsilon
eps <- sum(diag(S))^2 / ((ncol(Wc) - 1) * sum(S^2))
p_gg <- stats::pf(F_m, df1 * eps, df2 * eps, lower.tail = FALSE)
# bars use the same complete subjects as the test
summ <- data.frame(machine = machines, n_workers = nrow(Wc),
                   mean = colMeans(Wc), sd = apply(Wc, 2, stats::sd))
rownames(summ) <- NULL
test <- data.frame(test = "repeated-measures ANOVA on subject means (subject as block)",
                   n_subjects = length(full), F = F_m, df1 = df1, df2 = df2, p = p_m,
                   gg_epsilon = eps, p_greenhouse_geisser = p_gg)

## ---- 5c. Draw ----------------------------------------------------------------
FIG_W <- 89; FIG_H <- 72
cols <- setNames(unname(nature_pal[c("blue", "orange", "green", "vermillion", "sky", "purple")])[seq_along(workers)], workers)
pts$worker <- factor(pts$worker, levels = workers); wm$worker <- factor(wm$worker, levels = workers)
pts$m <- match(pts$machine, machines); wm$m <- match(wm$machine, machines); summ$m <- seq_along(machines)
## Layout of one condition (1 unit wide): individual values in [-0.35, -0.13], subject means
## from -0.06 rightwards, the mean +/- s.d. bar at 0.34 (its mean tick spans 0.28-0.40).
off_pts <- -0.24; half_jit <- 0.11; off_wm <- -0.02; off_bar <- 0.34; tick <- 0.06
SZ_PT <- 0.9; SZ_WM <- 1.3        # marker sizes (about 0.9 and 1.4 mm across with outline)
pts$x <- pts$m + off_pts
# about 10 % (at most 12 %) beyond the data, so the axis can end at a labelled tick
ay <- nice_axis(c(pts$score, wm$mean, summ$mean - summ$sd, summ$mean + summ$sd), max_over = 0.12)
build <- function(wm) {
  ggplot() +
    geom_point(data = pts, aes(x, score, fill = worker), shape = 21, size = SZ_PT,
               colour = nature_pal[["ink"]], stroke = pt_stroke(0.25), show.legend = FALSE) +
    geom_point(data = wm, aes(x, mean, fill = worker), shape = 21, size = SZ_WM,
               colour = nature_pal[["ink"]], stroke = pt_stroke(0.4)) +
    geom_segment(data = summ, aes(x = m + off_bar, xend = m + off_bar, y = mean - sd, yend = mean + sd),
                 linewidth = pt_line(0.5), colour = nature_pal[["ink"]]) +
    geom_segment(data = summ, aes(x = m + off_bar - tick, xend = m + off_bar + tick, y = mean, yend = mean),
                 linewidth = pt_line(0.75), colour = nature_pal[["ink"]]) +
    scale_fill_manual(values = cols, name = cap1(SUBJECT_NOUN)) +
    # conditions are categories: a discrete axis (category j sits at x = j; the marks use
    # numeric positions beside it), its range fixed by the coordinate system
    scale_x_discrete(limits = machines) +
    scale_y_continuous(breaks = ay$breaks, limits = ay$limits, expand = c(0, 0)) +
    coord_cartesian(xlim = c(0.5, length(machines) + 0.5), expand = FALSE) +
    labs(x = cap1(CONDITION_NOUN), y = VALUE_LABEL) +
    guides(fill = guide_legend(nrow = 1, override.aes = list(size = SZ_WM, stroke = pt_stroke(0.4)))) +
    theme_nature() +
    theme(legend.position = "top", legend.justification = "right",
          legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(1, "mm"),
          legend.key.spacing.x = unit(2, "mm"),
          legend.text = element_text(margin = margin(l = 0.6, unit = "mm")), plot.margin = margin(1, 2, 1, 1, "mm"))
}
## Horizontal positions along the categorical axis only (heights are never moved):
## individual values are jittered at random (fixed seed), redrawing any position whose
## marker would touch one already placed; subject means share one x unless two would
## touch, then sit side by side, never among the individual values or on the bar.
## Distances are measured in drawn millimetres.
wm$x <- wm$m + off_wm
ps <- panel_size_mm(build(wm), FIG_W, FIG_H)
mm_x <- ps$width_mm[1] / length(machines); mm_y <- ps$height_mm[1] / diff(ay$limits)
gap <- function(x, y, xs, ys) if (length(xs)) min(sqrt(((xs - x) * mm_x)^2 + ((ys - y) * mm_y)^2)) else Inf
old_seed <- if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv())
set.seed(2212, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
n_touch <- 0L
for (i in seq_len(nrow(pts))) {
  done <- which(pts$m == pts$m[i] & seq_len(nrow(pts)) < i)
  best <- NA_real_; best_gap <- -Inf
  for (attempt in 1:200) {
    x <- pts$m[i] + off_pts + stats::runif(1, -half_jit, half_jit)
    g <- gap(x, pts$score[i], pts$x[done], pts$score[done])
    if (g > best_gap) { best <- x; best_gap <- g }
    if (g >= 1.25) break
  }
  if (best_gap < 1.25) n_touch <- n_touch + 1L
  pts$x[i] <- best
}
if (!is.null(old_seed)) assign(".Random.seed", old_seed, envir = globalenv())
r_wm <- 0.7; d_mm <- 2 * r_wm + 0.4; step <- d_mm / mm_x     # mean markers: radius and centre spacing (mm)
lo <- off_pts + half_jit + (0.45 + r_wm + 0.3) / mm_x      # clear of the individual values ...
hi <- off_bar - tick - (r_wm + 0.3) / mm_x                  # ... and of the bar's mean tick
slots <- off_wm + c(0, 1, -1, 2, -2, 3, -3, 4, -4) * step
slots <- slots[slots >= lo & slots <= hi]
if (!length(slots)) slots <- (lo + hi) / 2
n_wm_touch <- 0L
for (j in seq_along(machines)) {
  r <- which(wm$m == j); r <- r[order(wm$mean[r])]; placed <- integer()
  for (i in r) {
    g <- vapply(slots, function(o) gap(j + o, wm$mean[i], wm$x[placed], wm$mean[placed]), numeric(1))
    ok <- which(g >= d_mm)
    o <- if (length(ok)) slots[ok[1]] else slots[which.max(g)]
    if (!length(ok)) n_wm_touch <- n_wm_touch + 1L
    wm$x[i] <- j + o; placed <- c(placed, i)
  }
}
if (n_touch + n_wm_touch > 0)
  message(n_touch, " individual value(s) and ", n_wm_touch, " mean(s) found no free position; ",
          "each was placed where it is farthest from the others and may touch a neighbour.")
fig <- build(wm)

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_superplot_", MODE)
nature_check(fig, FIG_W, FIG_H)
save_nature(fig, name, FIG_W, FIG_H)
nm3 <- c(SUBJECT_COL, CONDITION_COL)
src_pts <- setNames(pts[, c("worker", "machine", "score")], c(nm3, VALUE_COL))
src_wm <- setNames(wm[, c("worker", "machine", "n", "mean")], c(nm3, "n", "mean"))
src_summ <- setNames(summ[, c("machine", "n_workers", "mean", "sd")], c(CONDITION_COL, "n_subjects", "mean", "sd"))
write_source(src_pts, file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(src_wm, file.path("nature_figures", paste0(name, "_source_data_subject_means.csv")))
write_source(src_summ, file.path("nature_figures", paste0(name, "_source_data_conditions.csv")))
write_source(test, file.path("nature_figures", paste0(name, "_source_data_test.csv")))
rep_n <- range(wm$n)
title <- if (p_gg < 0.05) sprintf("%s differs between %s when tested on %s means.", cap1(value_name),
                                  CONDITIONS_NOUN, SUBJECT_NOUN) else
  sprintf("%s across %d %s, tested on %s means.", cap1(value_name), length(machines), CONDITIONS_NOUN, SUBJECT_NOUN)
legend_txt <- paste0("Fig. | ", title, " SuperPlot of ", value_name, " for ", length(workers), " ", SUBJECTS_NOUN,
  " on ", length(machines), " ", CONDITIONS_NOUN, " (", nrow(pts), " measurements; ",
  if (rep_n[1] == rep_n[2]) paste0(rep_n[1], " repeats") else paste0(rep_n[1], "\u2013", rep_n[2], " repeats"),
  " per ", SUBJECT_NOUN, " and ", CONDITION_NOUN, "). Small points, individual measurements, spread horizontally ",
  "at random within each ", CONDITION_NOUN, " (fixed seed; ",
  if (n_touch == 0) "no two touch" else paste(n_touch, "too crowded to keep apart may touch"),
  "); their vertical positions are exact. Large points, each ", SUBJECT_NOUN, "'s mean under that ",
  CONDITION_NOUN, " (set side by side where they would touch",
  if (n_wm_touch > 0) paste0("; ", n_wm_touch, " still touch a neighbour"), "). Colours identify ",
  SUBJECTS_NOUN, " and carry no other meaning. Black bars, mean of the ", SUBJECT_NOUN, " means \u00b1 s.d.",
  if (length(full) < length(workers)) paste0(" over the ", length(full), " ", SUBJECTS_NOUN,
                                             " with a value under every ", CONDITION_NOUN),
  " (", paste(sprintf("%s %s \u00b1 %s", summ$machine, signif(summ$mean, 3), signif(summ$sd, 2)), collapse = "; "),
  "). The test uses ", SUBJECT_NOUN, " means (n = ", length(full), " ", SUBJECTS_NOUN, "), not individual ",
  "measurements, so repeats from one ", SUBJECT_NOUN, " are not treated as independent: repeated-measures ",
  "ANOVA (two-way ANOVA with ", SUBJECT_NOUN, " as a blocking factor), ",
  sprintf("F(%d, %d) = %.2f, uncorrected P = %s; with the Greenhouse\u2013Geisser correction (\u03b5 = %.2f), P = %s.",
          as.integer(df1), as.integer(df2), F_m, fmt_p(p_m), eps, fmt_p(p_gg)),
  if (length(full) < length(workers))
    paste0(" ", cap1(SUBJECTS_NOUN), " ", paste(setdiff(workers, full), collapse = ", "), " lacked a value under at least one ",
           CONDITION_NOUN, "; their points are shown but they are left out of the bars and the test.") else "",
  if (n_in > nrow(pts)) sprintf(" %d of %d rows were excluded for missing values.", n_in - nrow(pts), n_in) else "",
  if (demo) " Data: R dataset Machines from package nlme (Milliken and Johnson, Analysis of Messy Data, Vol. 1; 1992)."
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
