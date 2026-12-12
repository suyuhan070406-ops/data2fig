## =========================================================================
##  Nature-standard figure from your data, in R mode or SQL mode
##  Paste the WHOLE script into RStudio and press Source.
##  MODE "sql": DuckDB SQL prepares the data inside the script; MODE "r": base R does.
## =========================================================================
MODE      <- "r"     # "r" or "sql"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (survival::colon, a colon-cancer trial)
## Your CSV: one row per patient (time to an event, censored or not), with these columns.
## The values below describe the demo data; change them to match your CSV.
TIME_COL    <- "time"     # follow-up time: numbers >= 0, any unit (hazard ratios do not depend on it)
EVENT_COL   <- "status"   # event indicator
EVENT_VALUE <- 1          # value of EVENT_COL that marks the event (demo: 1 = died); any other value = censored
ARM_COL     <- "rx"       # treatment arm of each patient
ARM_TREAT   <- "Lev+5FU"  # value of ARM_COL for the treated arm ...
ARM_CONTROL <- "Obs"      # ... and for the comparison arm; rows in any other arm are left out and counted
KEEP_COL    <- "etype"    # use only rows where KEEP_COL equals KEEP_VALUE; NULL = every row
KEEP_VALUE  <- 2          #   (the demo has two rows per patient: etype 1 = recurrence, 2 = death)
## Subgroups, in the order drawn. Each is a column with codes (codes = c("value" = "label", ...);
## other values are left out of that subgroup and counted) or a numeric column split at `cut`
## (below cut = first label, cut or above = second label). title = the heading in the figure.
SUBGROUPS <- list(
  list(col = "sex",      title = "Sex",                  codes = c("0" = "Female", "1" = "Male")),
  list(col = "age",      title = "Age (years)",          cut = 65, labels = c("Under 65", "65 or over")),
  list(col = "nodes",    title = "Positive lymph nodes", cut = 5,  labels = c("4 or fewer", "5 or more")),
  list(col = "obstruct", title = "Bowel obstruction",    codes = c("0" = "No", "1" = "Yes")))
## Wording in the figure and legend (NULL = the demo wording, or the values above for your CSV)
TREAT_LABEL   <- NULL     # name of the treated arm, e.g. "D-penicillamine"
CONTROL_LABEL <- NULL     # name of the comparison arm, e.g. "placebo"
EVENT_LABEL   <- NULL     # the event, singular, e.g. "death" (NULL for your CSV = "the event")
EVENTS_LABEL  <- NULL     # column title for the event counts, e.g. "Deaths"
ROW_NOUN      <- NULL     # what one row is, plural, e.g. "patients"

## =========================================================================
##  5. The figure: forest plot of hazard ratios, treated versus comparison arm,
##     overall and within subgroups, beside a table of n, events and HR (95% CI).
##     Demo message: Lev+5FU lowers the hazard of death overall; the subgroup
##     estimates and interaction tests show how consistent that is.
##     (89 mm wide, or 183 mm if the table needs it; height from the number of rows)
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("survival", "patchwork"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)
if (demo) {
  input <- as.data.frame(survival::colon)[, c("time", "status", "rx", "sex", "age", "nodes", "obstruct", "etype")]
  input$rx <- as.character(input$rx)
  message("Using the built-in demo data: survival::colon")
} else message("Reading data from ", normalizePath(DATA_FILE))
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
lc1 <- function(s) ifelse(grepl("^[A-Z][a-z]", s), paste0(tolower(substring(s, 1, 1)), substring(s, 2)), s)
and_list <- function(s) if (length(s) < 3) paste(s, collapse = " and ") else
  paste0(paste(s[-length(s)], collapse = ", "), " and ", s[length(s)])
if (is.null(TREAT_LABEL))   TREAT_LABEL   <- if (demo) "Lev+5FU" else as.character(ARM_TREAT)
if (is.null(CONTROL_LABEL)) CONTROL_LABEL <- if (demo) "observation" else as.character(ARM_CONTROL)
named_event <- demo || !is.null(EVENT_LABEL)
if (is.null(EVENT_LABEL))   EVENT_LABEL   <- if (demo) "death" else "the event"
if (is.null(EVENTS_LABEL))  EVENTS_LABEL  <- if (demo) "Deaths" else "Events"
if (is.null(ROW_NOUN))      ROW_NOUN      <- "patients"

# Check the settings at the top before reading anything.
if (!length(SUBGROUPS)) stop("D2F-E1001: ", "SUBGROUPS is empty: list at least one subgroup column at the top of the script.")
for (i in seq_along(SUBGROUPS)) {
  s <- SUBGROUPS[[i]]
  if (is.null(s$col) || is.null(s$title) || is.null(s$codes) == is.null(s$cut))
    stop("D2F-E1001: ", "SUBGROUPS entry ", i, " needs col, title and either codes or cut (see the top of the script).")
  if (!is.null(s$codes) && (is.null(names(s$codes)) || any(names(s$codes) == "")))
    stop("D2F-E1001: ", "SUBGROUPS entry ", i, " (", s$col, "): codes must be named, e.g. codes = c(\"0\" = \"No\", \"1\" = \"Yes\").")
  if (!is.null(s$cut) && is.null(s$labels)) SUBGROUPS[[i]]$labels <- c(paste("Under", s$cut), paste(s$cut, "or over"))
  if (!is.null(s$cut) && length(SUBGROUPS[[i]]$labels) != 2)
    stop("D2F-E1001: ", "SUBGROUPS entry ", i, " (", s$col, "): a cut needs two labels (below the cut, at or above it).")
}
sg_cols <- vapply(SUBGROUPS, function(s) s$col, "")
G <- paste0("g", seq_along(SUBGROUPS))                    # internal names of the subgroup columns
need <- unique(c(TIME_COL, EVENT_COL, ARM_COL, KEEP_COL, sg_cols))
check_cols <- function(have) {
  miss <- setdiff(need, have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "), ". The data have: ",
                         paste(have, collapse = ", "), ". Set the column names at the top of the script.")
}
check_types <- function(is_num) {
  if (!is_num[[TIME_COL]]) stop("D2F-E2002: ", "Column '", TIME_COL, "' (TIME_COL) must hold numbers.")
  for (s in SUBGROUPS) if (!is.null(s$cut) && !is_num[[s$col]])
    stop("D2F-E2002: ", "Subgroup column '", s$col, "' is split at cut = ", s$cut, ", so it must hold numbers; give codes instead.")
}
num_like <- function(v) !is.na(suppressWarnings(as.numeric(as.character(v))))
sql_num <- function(v) sprintf("CAST('%.17g' AS DOUBLE)", v)   # the exact same double in SQL
eq_r <- function(v, val, num) {                                 # R twin of eq() in the SQL branch
  out <- if (num && num_like(val)) v == as.numeric(val) else as.character(v) == as.character(val)
  !is.na(out) & out
}

## ---- 5a. Read, keep the two arms, code the subgroups (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  have <- DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")
  check_cols(names(have)); is_num <- vapply(have[need], is.numeric, logical(1)); check_types(is_num)
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  qs <- function(s) as.character(DBI::dbQuoteString(con, as.character(s)))
  eq <- function(col, val) if (is_num[[col]] && num_like(val)) sprintf("%s = %s", qi(col), sql_num(as.numeric(val))) else
    sprintf("CAST(%s AS VARCHAR) = %s", qi(col), qs(val))
  grp <- function(s) if (!is.null(s$codes))
    paste0("CASE", paste0(" WHEN ", vapply(names(s$codes), function(cd) eq(s$col, cd), ""), " THEN ", qs(s$codes),
                          collapse = ""), " END") else
    sprintf("CASE WHEN %1$s IS NULL THEN NULL WHEN CAST(%1$s AS DOUBLE) < %2$s THEN %3$s ELSE %4$s END",
            qi(s$col), sql_num(s$cut), qs(s$labels[1]), qs(s$labels[2]))
  n_read <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM raw_data")$n
  DBI::dbExecute(con, paste0("CREATE TABLE stage AS SELECT ",
    sprintf("CASE WHEN %s THEN 1 WHEN %s THEN 0 END AS treat, %s AS arm, CAST(%s AS DOUBLE) AS time, ",
            eq(ARM_COL, ARM_TREAT), eq(ARM_COL, ARM_CONTROL), qi(ARM_COL), qi(TIME_COL)),
    sprintf("CASE WHEN %s IS NULL THEN NULL WHEN %s THEN 1 ELSE 0 END AS event", qi(EVENT_COL), eq(EVENT_COL, EVENT_VALUE)),
    paste0(", ", vapply(SUBGROUPS, grp, ""), " AS ", G, ", ", vapply(sg_cols, qi, ""), " IS NULL AS ", G, "_na",
           collapse = ""),
    " FROM raw_data", if (!is.null(KEEP_COL)) paste(" WHERE", eq(KEEP_COL, KEEP_VALUE))))
  cnt <- DBI::dbGetQuery(con, paste0("SELECT COUNT(*) AS n_keep, COUNT(*) - COUNT(arm) AS na_arm,
      COUNT(*) FILTER (WHERE arm IS NOT NULL AND treat IS NULL) AS other_arm,
      COUNT(*) FILTER (WHERE treat IS NOT NULL) AS n_arms,
      COUNT(*) FILTER (WHERE treat IS NOT NULL AND time IS NULL) AS na_time,
      COUNT(*) FILTER (WHERE treat IS NOT NULL AND event IS NULL) AS na_event",
    paste0(", COUNT(*) FILTER (WHERE treat IS NOT NULL AND ", G, "_na) AS na_", G,
           ", COUNT(*) FILTER (WHERE treat IS NOT NULL AND NOT ", G, "_na AND ", G, " IS NULL) AS unc_", G,
           collapse = ""), " FROM stage"))
  other_vals <- DBI::dbGetQuery(con, "SELECT DISTINCT arm FROM stage WHERE arm IS NOT NULL AND treat IS NULL")$arm
  found <- lapply(SUBGROUPS, function(s) as.character(DBI::dbGetQuery(con, sprintf(   # for a mismatch message only
    "SELECT DISTINCT %1$s AS v FROM raw_data WHERE %1$s IS NOT NULL ORDER BY v LIMIT 13", qi(s$col)))$v))
  d <- DBI::dbGetQuery(con, paste0("SELECT time, event, treat, ", paste(G, collapse = ", "), ", ",
    paste0(G, "_na", collapse = ", "), " FROM stage WHERE treat IS NOT NULL AND time IS NOT NULL AND event IS NOT NULL ",
    "ORDER BY time, event, treat, ", paste(G, "NULLS LAST", collapse = ", "), ", ", paste0(G, "_na", collapse = ", ")))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw)); is_num <- vapply(raw[need], is.numeric, logical(1)); check_types(is_num)
  n_read <- nrow(raw)
  found <- lapply(SUBGROUPS, function(s) { v <- raw[[s$col]]             # for a mismatch message only
    as.character(utils::head(sort(unique(v[!is.na(v)]), method = "radix"), 13)) })
  if (!is.null(KEEP_COL)) raw <- raw[eq_r(raw[[KEEP_COL]], KEEP_VALUE, is_num[[KEEP_COL]]), , drop = FALSE]
  arm <- raw[[ARM_COL]]; st <- raw[[EVENT_COL]]
  stage <- data.frame(time = as.numeric(raw[[TIME_COL]]),
                      event = ifelse(is.na(st), NA_integer_, as.integer(eq_r(st, EVENT_VALUE, is_num[[EVENT_COL]]))),
                      treat = ifelse(eq_r(arm, ARM_TREAT, is_num[[ARM_COL]]), 1L,
                                     ifelse(eq_r(arm, ARM_CONTROL, is_num[[ARM_COL]]), 0L, NA_integer_)))
  for (i in seq_along(SUBGROUPS)) {
    s <- SUBGROUPS[[i]]; v <- raw[[s$col]]; out <- rep(NA_character_, length(v))
    if (!is.null(s$codes)) {
      for (cd in names(s$codes)) out[eq_r(v, cd, is_num[[s$col]]) & is.na(out)] <- s$codes[[cd]]   # first match, as CASE
    } else out[!is.na(v)] <- ifelse(as.numeric(v[!is.na(v)]) < s$cut, s$labels[1], s$labels[2])
    stage[[G[i]]] <- out; stage[[paste0(G[i], "_na")]] <- is.na(v)
  }
  in2 <- !is.na(stage$treat)
  cnt <- data.frame(n_keep = nrow(raw), na_arm = sum(is.na(arm)), other_arm = sum(!is.na(arm) & !in2),
                    n_arms = sum(in2), na_time = sum(in2 & is.na(stage$time)), na_event = sum(in2 & is.na(stage$event)))
  for (g in G) {
    cnt[[paste0("na_", g)]] <- sum(in2 & stage[[paste0(g, "_na")]])
    cnt[[paste0("unc_", g)]] <- sum(in2 & !stage[[paste0(g, "_na")]] & is.na(stage[[g]]))
  }
  other_vals <- unique(arm[!is.na(arm) & !in2])
  d <- stage[in2 & !is.na(stage$time) & !is.na(stage$event), c("time", "event", "treat", G, paste0(G, "_na"))]
  d <- d[do.call(order, c(unname(as.list(d)), list(method = "radix"))), ]   # NA last, byte order as in DuckDB
}
rownames(d) <- NULL
cnt <- lapply(as.list(cnt), as.integer); n_read <- as.integer(n_read)
other_txt <- paste(sort(unique(as.character(other_vals)), method = "radix"), collapse = ", ")

## ---- 5b. Check the data, report exclusions, fit the Cox models (identical) ----
miss_txt <- paste(sprintf("%s %d (other codes %d)", sg_cols, unlist(cnt[paste0("na_", G)]), unlist(cnt[paste0("unc_", G)])),
                  collapse = ", ")
message(sprintf(paste0("[%s mode] rows read: %d%s; arm (%s) missing in %d, another arm in %d%s; of %d rows in the ",
                       "two arms, missing %s in %d and %s in %d; %d rows excluded; %d used"),
                toupper(MODE), n_read, if (is.null(KEEP_COL)) "" else sprintf(", kept with %s = %s: %d", KEEP_COL,
                KEEP_VALUE, cnt$n_keep), ARM_COL, cnt$na_arm, cnt$other_arm,
                if (nzchar(other_txt)) paste0(" (", other_txt, ")") else "", cnt$n_arms, TIME_COL, cnt$na_time,
                EVENT_COL, cnt$na_event, n_read - nrow(d), nrow(d)))
message("Subgroup fields, missing in the two arms (left out of that subgroup only): ", miss_txt)
if (cnt$n_arms == 0) stop("D2F-E2004: ", "No rows have ", ARM_COL, " = ", ARM_TREAT, " or ", ARM_CONTROL,
                          "; set ARM_COL, ARM_TREAT and ARM_CONTROL at the top. Other values found: ", other_txt)
if (sum(d$treat == 1) == 0 || sum(d$treat == 0) == 0)
  stop("D2F-E1001: ", "One arm has no usable rows (", ARM_COL, " = ", ARM_TREAT, ": ", sum(d$treat == 1), "; ", ARM_COL, " = ",
       ARM_CONTROL, ": ", sum(d$treat == 0), "); set ARM_TREAT and ARM_CONTROL at the top.")
if (sum(d$event) == 0) stop("D2F-E3001: ", "No events: no value of '", EVENT_COL, "' equals EVENT_VALUE = ", EVENT_VALUE, ".")
if (any(d$time < 0)) stop("D2F-E3001: ", "Column '", TIME_COL, "' has negative times; follow-up time must be 0 or more.")
for (i in seq_along(SUBGROUPS))
  if (length(unique(stats::na.omit(d[[G[i]]]))) < 2)
    stop("D2F-E3001: ", "Subgroup '", SUBGROUPS[[i]]$title, "' (column ", sg_cols[i], ") has data in fewer than two of its groups; ",
         "check its codes or cut in SUBGROUPS (", cnt[[paste0("unc_", G[i])]], " rows have values not in its codes; ",
         "values found in the column: ", paste(utils::head(found[[i]], 12), collapse = ", "),
         if (length(found[[i]]) > 12) ", ..." else "", ").")

fit_row <- function(dd) {                                  # HR of treat vs control, Wald 95% CI, Efron ties
  out <- data.frame(n = nrow(dd), events = sum(dd$event), n_treat = sum(dd$treat == 1),
                    events_treat = sum(dd$event[dd$treat == 1]), n_control = sum(dd$treat == 0),
                    events_control = sum(dd$event[dd$treat == 0]), hr = NA_real_, lwr = NA_real_, upr = NA_real_)
  if (min(out$events_treat, out$events_control) == 0) return(out)   # no events in an arm: not estimable
  m <- tryCatch(survival::coxph(survival::Surv(time, event) ~ treat, data = dd),
                warning = function(w) NULL, error = function(e) NULL)
  if (!is.null(m)) {
    ci <- exp(stats::confint(m))
    out$hr <- exp(unname(stats::coef(m))); out$lwr <- ci[1]; out$upr <- ci[2]
  }
  out
}
rows <- cbind(data.frame(kind = "overall", factor = "", label = paste("All", ROW_NOUN)), fit_row(d))
inter <- data.frame()
for (i in seq_along(SUBGROUPS)) {
  s <- SUBGROUPS[[i]]; di <- d[!is.na(d[[G[i]]]), ]
  lv <- if (!is.null(s$codes)) unique(unname(s$codes)) else s$labels
  lv <- lv[lv %in% di[[G[i]]]]
  head_row <- rows[1, ][NA, ]; head_row$kind <- "heading"; head_row$factor <- s$title; head_row$label <- s$title
  rows <- rbind(rows, head_row)
  for (l in lv) rows <- rbind(rows, cbind(data.frame(kind = "level", factor = s$title, label = l),
                                          fit_row(di[di[[G[i]]] == l, ])))
  di$grp <- factor(di[[G[i]]], levels = lv)              # treatment-by-subgroup interaction, likelihood-ratio test
  lr <- tryCatch(suppressWarnings({
    m0 <- survival::coxph(survival::Surv(time, event) ~ treat + grp, data = di)
    m1 <- survival::coxph(survival::Surv(time, event) ~ treat * grp, data = di)
    c(2 * (m1$loglik[2] - m0$loglik[2]), sum(!is.na(stats::coef(m1))) - sum(!is.na(stats::coef(m0))))
  }), error = function(e) c(NA, 0))
  inter <- rbind(inter, data.frame(factor = s$title, column = s$col, n = nrow(di), events = sum(di$event),
                                   chisq = lr[1], df = lr[2],
                                   p = if (lr[2] > 0) stats::pchisq(lr[1], lr[2], lower.tail = FALSE) else NA_real_))
}
rownames(rows) <- NULL
inter$p_holm <- NA_real_; ok <- !is.na(inter$p)
inter$p_holm[ok] <- stats::p.adjust(inter$p[ok], "holm")

## ---- 5c. Draw: a table (mm columns sized to the text) beside the forest ------
ink <- nature_pal[["ink"]]; pt <- NATURE$small_pt
fmt_hr <- function(v) ifelse(v < 0.095, formatC(v, format = "fg", digits = 2), sprintf("%.2f", v))
rows$pos <- cumsum(c(0, ifelse(rows$kind[-1] == "heading", 1.4, 1)))   # a little space above each heading
rows$y <- max(rows$pos) - rows$pos + 1
y_head <- max(rows$y) + 1.2; yl <- c(0.4, y_head + 0.6)
H <- ceiling(11 + 3.2 * diff(yl))                         # about 3.2 mm per row
if (H > 170) stop("D2F-E4003: ", "Too many rows for one figure (", nrow(rows), "); use fewer subgroups.")
rows$n_txt <- ifelse(rows$kind == "heading", "", as.character(rows$n))
rows$e_txt <- ifelse(rows$kind == "heading", "", as.character(rows$events))
rows$hr_txt <- ifelse(rows$kind == "heading", "", ifelse(is.na(rows$hr), "not estimable",
  paste0(fmt_hr(rows$hr), " (", fmt_hr(rows$lwr), "\u2013", fmt_hr(rows$upr), ")")))
rows$x_lab <- ifelse(rows$kind == "level", 2, 0)          # levels indented 2 mm under their heading
heads <- c("Subgroup", cap1(ROW_NOUN), cap1(EVENTS_LABEL), "HR (95% CI)")
tw <- function(s, bold = FALSE) max(0, text_width_mm(s, pt, bold))
gap <- 2.5; body_rows <- rows$kind != "heading"
w_sub <- max(tw(heads[1], TRUE), text_width_mm(rows$label[body_rows], pt) + rows$x_lab[body_rows])
x_n <- w_sub + gap + max(tw(heads[2], TRUE), tw(rows$n_txt))
x_e <- x_n + gap + max(tw(heads[3], TRUE), tw(rows$e_txt))
x_h <- x_e + gap
shift <- tw(rows$label[!body_rows]) + gap - x_h           # headings may run over the empty count columns
if (shift > 0) { x_n <- x_n + shift; x_e <- x_e + shift; x_h <- x_h + shift }
W_tab <- x_h + max(tw(heads[4], TRUE), tw(rows$hr_txt)) + 1.5
txt <- function(data, x, label, hjust, face = "plain")
  geom_text(data = data, aes(x = .data[[x]], y = y, label = .data[[label]]), hjust = hjust, fontface = face,
            size = pt_text(pt), family = FONT, colour = ink)
rows$x_n <- x_n; rows$x_e <- x_e; rows$x_h <- x_h
hd <- data.frame(x = c(0, x_n, x_e, x_h), y = y_head, label = heads, hjust = c(0, 1, 1, 0))
p_tab <- ggplot() +
  geom_text(data = hd, aes(x, y, label = label, hjust = hjust), fontface = "bold", size = pt_text(pt),
            family = FONT, colour = ink) +
  txt(rows, "x_lab", "label", 0) + txt(rows[body_rows, ], "x_n", "n_txt", 1) +
  txt(rows[body_rows, ], "x_e", "e_txt", 1) + txt(rows[body_rows, ], "x_h", "hr_txt", 0) +
  scale_x_continuous(limits = c(0, W_tab), expand = c(0, 0)) +
  scale_y_continuous(limits = yl, expand = c(0, 0)) +
  theme_void(base_family = FONT) + theme(plot.margin = margin(1.5, 0, 1, 1, "mm"))

# Log axis from the data: ends at labelled ticks just beyond the widest interval (and 1),
# from the steps 1, 1.2, 1.5, 2, 2.5, 3, 4, 5, 6, 7, 8 x 10^k; inner labels 1-2-5 (then 1.5, 3)
# where they fit 1.5 mm apart on the drawn panel.
log_axis <- function(lo, hi, width_mm) {
  cand <- sort(unique(signif(as.vector(outer(c(1, 1.2, 1.5, 2, 2.5, 3, 4, 5, 6, 7, 8), 10^(-4:4))), 6)))
  mant <- round(cand / 10^floor(log10(cand) + 1e-9), 6)
  tier <- ifelse(mant %in% c(1, 2, 5), 1, ifelse(mant %in% c(1.5, 3), 2, 3))
  lab <- function(b) trimws(formatC(b, format = "fg", digits = 3))
  apart <- function(b, lim) {                              # TRUE if neighbouring labels are >= 1.5 mm apart
    b <- sort(unique(b)); if (length(b) < 2) return(TRUE)
    p <- (log(b) - log(lim[1])) / diff(log(lim)) * width_mm; w <- text_width_mm(lab(b), pt)
    all(diff(p) - (w[-1] + w[-length(b)]) / 2 >= 1.5)
  }
  i <- c(max(which(cand <= lo * (1 + 1e-9))), min(which(cand >= hi * (1 - 1e-9))))
  repeat {                                                 # move a limit outward if it crowds the label 1
    lim <- cand[i]
    left <- lim[1] >= 1 || apart(c(lim[1], 1), lim); right <- lim[2] <= 1 || apart(c(1, lim[2]), lim)
    if (left && right) break
    if (!left) i[1] <- i[1] - 1 else i[2] <- i[2] + 1
  }
  br <- unique(c(lim, 1))
  for (t in 1:2) {
    if (t == 2 && length(br) >= 4) break
    for (b in cand[cand > lim[1] & cand < lim[2] & tier == t]) if (apart(c(br, b), lim)) br <- c(br, b)
  }
  br <- sort(br)
  list(breaks = br, labels = lab(br), limits = lim)
}
est <- rows[!is.na(rows$hr), ]
outline <- grDevices::rgb(t(grDevices::col2rgb(nature_pal[["blue"]]) * 0.6) / 255)   # darker blue
x_title <- if (named_event) paste0("Hazard ratio for ", EVENT_LABEL, " (log scale)") else "Hazard ratio (log scale)"
forest <- function(ax, hj) ggplot(est) +
  annotate("segment", x = 1, xend = 1, y = yl[1], yend = max(rows$y) + 0.5, colour = nature_pal[["grey_mid"]],
           linewidth = pt_line(0.5), linetype = "22") +
  geom_segment(aes(x = lwr, xend = upr, y = y, yend = y), colour = ink, linewidth = pt_line(0.5)) +
  geom_point(aes(hr, y, size = n), shape = 22, fill = nature_pal[["blue"]], colour = outline, stroke = pt_stroke(0.25)) +
  scale_size_area(max_size = 2, guide = "none") +
  scale_x_log10(breaks = ax$breaks, labels = ax$labels, limits = ax$limits, expand = c(0, 0)) +
  scale_y_continuous(limits = yl, expand = c(0, 0)) +
  labs(x = x_title, y = NULL) +
  theme_nature() + theme(axis.line.y = element_blank(), axis.ticks.y = element_blank(), axis.text.y = element_blank(),
                         axis.title.x = element_text(hjust = hj), plot.margin = margin(1.5, 3, 1, 0, "mm"))
fixed_mm <- function(p, w, h) {                           # widths in the layout that are not panels
  ragg::agg_png(tempfile(fileext = ".png"), width = w, height = h, units = "mm", res = 72)
  on.exit(grDevices::dev.off())
  u <- patchwork::patchworkGrob(p)$widths; nul <- grid::unitType(u) == "null"
  sum(grid::convertWidth(u[!nul], "mm", valueOnly = TRUE))
}
rng <- range(c(est$lwr, est$upr, 1))
for (W in c(89, 183)) {
  ax0 <- list(breaks = range(rng), labels = format(range(rng)), limits = rng)
  W_for <- W - fixed_mm(p_tab + forest(ax0, 0.5) + plot_layout(widths = c(1, 1)), W, H) - W_tab
  if (W_for >= 25) break
}
if (W_for < 25) stop("D2F-E1001: ", "The table leaves too little room for the forest; shorten the labels in SUBGROUPS.")
ax <- log_axis(rng[1], rng[2], W_for)
if (any(est$lwr < ax$limits[1] | est$upr > ax$limits[2])) stop("D2F-E2005: ", "An interval lies outside the axis.")
hj <- if (text_width_mm(x_title, NATURE$text_pt) > W_for) 1 else 0.5   # a long title is right-aligned
p_forest <- forest(ax, hj)
fig <- p_tab + p_forest + plot_layout(widths = c(W_tab, W_for))

## ---- 5d. Check, save, source data, legend ---------------------------------
name <- paste0("fig_forest_plot_", MODE)
nature_check(list(p_tab, p_forest), W, H)
save_nature(fig, name, W, H)
src <- rows[rows$kind != "heading", ]
write_source(data.frame(row = src$kind, subgroup = src$factor, group = src$label,
                        src[, c("n", "events", "n_treat", "events_treat", "n_control", "events_control", "hr", "lwr", "upr")]),
             file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(inter, file.path("nature_figures", paste0(name, "_source_data_interaction.csv")))
d_miss <- vapply(G, function(g) sum(d[[paste0(g, "_na")]]), 0L)            # in the rows used
d_unc <- vapply(G, function(g) sum(!d[[paste0(g, "_na")]] & is.na(d[[g]])), 0L)
write_source(data.frame(field = c(ARM_COL, ARM_COL, TIME_COL, EVENT_COL, sg_cols, sg_cols),
                        problem = c("missing", "another arm", "missing", "missing", rep("missing", length(G)),
                                    rep("value not in codes", length(G))),
                        rows = c(cnt$na_arm, cnt$other_arm, cnt$na_time, cnt$na_event, d_miss, d_unc),
                        left_out_of = c(rep("all rows", 4), rep(paste(vapply(SUBGROUPS, function(s) s$title, ""), "rows and test"), 2))),
             file.path("nature_figures", paste0(name, "_source_data_exclusions.csv")))
en <- "\u2013"; all <- rows[1, ]
ci_txt <- function(r) paste0(fmt_hr(r$hr), " (95% CI ", fmt_hr(r$lwr), en, fmt_hr(r$upr), ")")
fac <- lc1(sub(" \\([^)]*\\)$", "", inter$factor))
int_txt <- if (!any(ok)) "" else if (sum(ok) == 1)
  paste0(" Treatment-by-", fac[ok], " interaction: likelihood-ratio test in a Cox model, P = ", fmt_p(inter$p[ok]), ".") else
  paste0(" Treatment-by-subgroup interaction (likelihood-ratio tests in Cox models, Holm-adjusted over ", sum(ok),
         " factors): ", and_list(paste0(fac[ok], " P = ", fmt_p(inter$p_holm[ok]))), " (unadjusted P = ",
         and_list(fmt_p(inter$p[ok])), ").")
excl <- c(if (cnt$other_arm > 0) sprintf("%d in another arm (%s %s) were excluded", cnt$other_arm, ARM_COL, other_txt),
          if (cnt$na_arm > 0) sprintf("%d with no arm recorded were excluded", cnt$na_arm),
          if (cnt$n_arms > nrow(d)) sprintf("%d with a missing time or event status were excluded", cnt$n_arms - nrow(d)),
          unlist(lapply(seq_along(G), function(i) if (d_miss[i] + d_unc[i] > 0)
            sprintf("%d with %s %s are left out of the %s rows and their test only", d_miss[i] + d_unc[i], sg_cols[i],
                    if (d_unc[i] == 0) "missing" else if (d_miss[i] == 0) "not in its codes" else "missing or not in its codes",
                    fac[i]))))
excl_txt <- if (length(excl)) paste0(" Of ", cnt$n_keep, " ", ROW_NOUN, ", ", and_list(excl), ".") else ""
legend_txt <- paste0("Fig. | Hazard of ", EVENT_LABEL, " with ", TREAT_LABEL, " versus ", CONTROL_LABEL,
  ", overall and by subgroup. Squares show hazard ratios (HR) of ", TREAT_LABEL, " versus ", CONTROL_LABEL,
  " from Cox proportional-hazards models of time to ", EVENT_LABEL, " (Efron method for ties), fitted in all ",
  ROW_NOUN, " and separately within each subgroup; square area is proportional to the number of ", ROW_NOUN,
  " in the row. Horizontal lines are Wald 95% confidence intervals (CI); the dashed line marks HR = 1, and HR below 1 ",
  "favours ", TREAT_LABEL, ". Overall HR ", ci_txt(all), " with ", all$n, " ", ROW_NOUN, " and ", all$events, " ",
  tolower(EVENTS_LABEL), ".", int_txt,
  if (any(rows$kind != "heading" & is.na(rows$hr))) " Rows marked not estimable have no events in one arm." else "",
  excl_txt,
  if (!demo && !is.null(KEEP_COL)) sprintf(" Rows with %s = %s were used (%d of %d).", KEEP_COL, KEEP_VALUE,
                                           cnt$n_keep, n_read) else "",
  if (demo) paste0(" Lev+5FU, levamisole plus fluorouracil; Lev, levamisole alone. One record per patient for death ",
                   "(etype 2) was used. Data: survival::colon, adjuvant chemotherapy trial in resected colon cancer ",
                   "(Moertel et al., Ann. Intern. Med. 122, 321", en, "326; 1995).")
  else paste0(" Data: ", basename(DATA_FILE), "."))
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig)
