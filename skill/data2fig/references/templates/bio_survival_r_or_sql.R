## =========================================================================
##  Nature-standard survival figure from your data, in R mode or SQL mode
##  1. Choose MODE and DATA_FILE just below (for your own CSV, also the
##     settings under them).
##  2. Paste the WHOLE script into RStudio and press Source.
##  SQL mode: DuckDB SQL reads the CSV, counts missing values and keeps the
##            complete rows; R fits and draws.
##  R mode:   base R does the same; R fits and draws.
##  Both modes produce the same survival table and the same figure.
## =========================================================================
MODE      <- "sql"   # "sql" or "r"
DATA_FILE <- NULL    # path to your CSV or Excel file (.xlsx; SHEET <- "name" picks a sheet); NULL = built-in demo data (NCCTG lung cancer
                     # cohort from the survival package)
## Your CSV: one row per individual, with these three columns
TIME_COL   <- "time"    # follow-up time from the start to the event or to censoring
                        # (numbers >= 0, in TIME_UNIT_IN)
STATUS_COL <- "status"  # what happened at that time: EVENT_VALUE or CENSOR_VALUE
GROUP_COL  <- "sex"     # group (text or whole numbers): 1 to 4 groups, one curve each
EVENT_VALUE  <- 1       # value of STATUS_COL for an event (e.g. died); the demo uses 2
CENSOR_VALUE <- 0       # value of STATUS_COL for censored (event-free when last seen);
                        # the demo uses 1. Any other value stops the script.
GROUP_NAMES <- NULL     # names for the groups, in key order, e.g. c("1" = "Male", "2" = "Female");
                        # NULL = the values of GROUP_COL, sorted
TIME_UNIT_IN  <- "days"    # unit of TIME_COL: "days", "weeks", "months" or "years"
TIME_UNIT_OUT <- "months"  # unit on the x axis: "days", "weeks", "months" or "years"
## Wording on the axes and in the legend (NULL = the demo wording, or neutral wording)
TIME_LABEL   <- NULL  # x-axis title without its unit, e.g. "Time since diagnosis"
SURV_LABEL   <- NULL  # y-axis title, e.g. "Overall survival probability"
SUBJECT_NOUN <- NULL  # what one row is, plural, e.g. "patients"
EVENT_NOUN   <- NULL  # what an event is, plural, e.g. "deaths"

## =========================================================================
##  5. The figure: Kaplan-Meier curves, one per group, with censoring ticks
##     and the numbers at risk (89 mm wide; 62 mm + 3.5 mm per group tall).
##     Demo message: women with advanced lung cancer survived longer than men
##     (two-sided log-rank test, reported in the legend).
## =========================================================================
stopifnot(MODE %in% c("sql", "r"))
for (p in c("survival", "patchwork"))
  if (!requireNamespace(p, quietly = TRUE))
    install.packages(p, repos = cran_repos())
library(patchwork)
demo <- is.null(DATA_FILE)              # NULL = built-in demo data, no file written
if (demo) {
  input <- as.data.frame(survival::lung)[, c("time", "status", "sex")]
  TIME_COL <- "time"; STATUS_COL <- "status"; GROUP_COL <- "sex"
  EVENT_VALUE <- 2; CENSOR_VALUE <- 1                  # lung: 2 = died, 1 = censored
  GROUP_NAMES <- c("2" = "Female", "1" = "Male")       # lung: 1 = male, 2 = female
  TIME_UNIT_IN <- "days"; TIME_UNIT_OUT <- "months"
  message("Using the built-in demo data: survival::lung (NCCTG lung cancer cohort)")
} else {
  message("Reading data from ", normalizePath(DATA_FILE))
}
if (is.null(TIME_LABEL))   TIME_LABEL   <- if (demo) "Time since enrolment" else "Time"
if (is.null(SURV_LABEL))   SURV_LABEL   <- if (demo) "Overall survival probability" else "Survival probability"
if (is.null(SUBJECT_NOUN)) SUBJECT_NOUN <- if (demo) "patients" else "individuals"
if (is.null(EVENT_NOUN))   EVENT_NOUN   <- if (demo) "deaths" else "events"
DAYS <- c(days = 1, weeks = 7, months = 365.25 / 12, years = 365.25)
for (u in c(TIME_UNIT_IN, TIME_UNIT_OUT)) if (!u %in% names(DAYS))
  stop("D2F-E1001: ", 'TIME_UNIT_IN and TIME_UNIT_OUT must be "days", "weeks", "months" or "years"; got "', u, '".')
check_cols <- function(have) {
  miss <- setdiff(c(TIME_COL, STATUS_COL, GROUP_COL), have)
  if (length(miss)) stop("D2F-E2001: ", "Column(s) not in the data: ", paste(miss, collapse = ", "),
                         ". The data have: ", paste(have, collapse = ", "),
                         ". Set TIME_COL, STATUS_COL and GROUP_COL at the top of the script.")
}

## ---- 5a. Read, count missing values per field, keep complete rows ----------
##      (the only part that differs by MODE)
if (MODE == "sql") {
  con <- duck_raw(if (demo) input, DATA_FILE)
  check_cols(names(DBI::dbGetQuery(con, "SELECT * FROM raw_data LIMIT 0")))
  qi <- function(s) as.character(DBI::dbQuoteIdentifier(con, s))
  DBI::dbExecute(con, sprintf("CREATE VIEW obs AS SELECT %s AS t, %s AS st, %s AS grp FROM raw_data",
                              qi(TIME_COL), qi(STATUS_COL), qi(GROUP_COL)))
  na <- DBI::dbGetQuery(con, "
    SELECT COUNT(*) AS n_in, COUNT(*) - COUNT(t) AS t, COUNT(*) - COUNT(st) AS st,
           COUNT(*) - COUNT(grp) AS grp
    FROM obs")
  obs <- DBI::dbGetQuery(con, "
    SELECT t, st, grp FROM obs
    WHERE t IS NOT NULL AND st IS NOT NULL AND grp IS NOT NULL")
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  raw <- read_input(if (demo) input, DATA_FILE)
  check_cols(names(raw))
  na <- data.frame(n_in = nrow(raw), t = sum(is.na(raw[[TIME_COL]])),
                   st = sum(is.na(raw[[STATUS_COL]])), grp = sum(is.na(raw[[GROUP_COL]])))
  keep <- !is.na(raw[[TIME_COL]]) & !is.na(raw[[STATUS_COL]]) & !is.na(raw[[GROUP_COL]])
  obs <- data.frame(t = raw[[TIME_COL]][keep], st = raw[[STATUS_COL]][keep], grp = raw[[GROUP_COL]][keep])
}

## ---- 5b. Check the coding, recode, fit and test (identical in both modes) ---
message(sprintf(paste("[%s mode] rows read: %d; missing %s in %d, %s in %d, %s in %d;",
                      "%d rows excluded (some may miss more than one); %d used"),
                toupper(MODE), na$n_in, TIME_COL, na$t, STATUS_COL, na$st, GROUP_COL, na$grp,
                na$n_in - nrow(obs), nrow(obs)))
if (!nrow(obs)) stop("D2F-E2004: ", "No complete rows: every row misses a time, status or group.")
if (!is.numeric(obs$t)) stop("D2F-E2002: ", "Column '", TIME_COL, "' (TIME_COL) must hold numbers (follow-up time in ",
                             TIME_UNIT_IN, "); it holds text.")
if (any(obs$t < 0)) stop("D2F-E3001: ", "Column '", TIME_COL, "' has negative times; follow-up time must be 0 or more.")
st <- as.character(obs$st); codes <- as.character(c(EVENT_VALUE, CENSOR_VALUE))
bad <- setdiff(unique(st), codes)
if (length(bad)) stop("D2F-E2001: ", sprintf(paste("Column '%s' (STATUS_COL) holds %s, but EVENT_VALUE = %s and",
                                    "CENSOR_VALUE = %s. Set them at the top of the script to the values",
                                    "your data use for an event and for censored."),
                              STATUS_COL, paste(head(sort(bad), 5), collapse = ", "), codes[1], codes[2]))
grp <- as.character(obs$grp)
present <- unique(grp)
present <- if (!anyNA(suppressWarnings(as.numeric(present)))) present[order(as.numeric(present))] else sort(present, method = "radix")   # byte order, as DuckDB sorts, in any locale
if (is.null(GROUP_NAMES)) GROUP_NAMES <- setNames(present, present)
if (is.null(names(GROUP_NAMES))) stop("D2F-E1001: ", 'GROUP_NAMES needs names: c(value = "name in the key", ...).')
if (length(setdiff(present, names(GROUP_NAMES))))
  stop("D2F-E1001: ", "GROUP_NAMES has no name for these values of ", GROUP_COL, ": ",
       paste(setdiff(present, names(GROUP_NAMES)), collapse = ", "))
groups <- names(GROUP_NAMES)[names(GROUP_NAMES) %in% present]; K <- length(groups)
key_lab <- unname(GROUP_NAMES[groups])
if (anyDuplicated(key_lab)) stop("D2F-E1001: ", "GROUP_NAMES gives two groups the same name.")
if (K > 4) stop("D2F-E4003: ", K, " groups in '", GROUP_COL, "' are too many curves for one panel (at most 4).")
surv_df <- data.frame(time = obs$t * DAYS[[TIME_UNIT_IN]] / DAYS[[TIME_UNIT_OUT]],
                      event = as.integer(st == codes[1]),
                      group = factor(unname(GROUP_NAMES[grp]), levels = key_lab))
surv_df <- surv_df[order(surv_df$group, surv_df$time, surv_df$event), ]; rownames(surv_df) <- NULL

fit <- if (K > 1) survival::survfit(survival::Surv(time, event) ~ group, data = surv_df) else
  survival::survfit(survival::Surv(time, event) ~ 1, data = surv_df)
strata_id <- if (K > 1) rep(seq_len(K), fit$strata) else rep(1L, length(fit$time))
curve <- do.call(rbind, lapply(seq_len(K), function(k) {
  i <- strata_id == k
  data.frame(group = key_lab[k], time = c(0, fit$time[i]), surv = c(1, fit$surv[i]),
             n_risk = c(sum(surv_df$group == key_lab[k]), fit$n.risk[i]),
             n_event = c(0, fit$n.event[i]), n_censor = c(0, fit$n.censor[i]))
}))
tab <- summary(fit)$table
if (K == 1) tab <- matrix(tab, nrow = 1, dimnames = list(NULL, names(tab)))
summ <- data.frame(group = key_lab, n = as.integer(tab[, "records"]), events = as.integer(tab[, "events"]),
                   median = tab[, "median"], median_ci95_low = tab[, "0.95LCL"],
                   median_ci95_high = tab[, "0.95UCL"], row.names = NULL)
lr <- if (K > 1) survival::survdiff(survival::Surv(time, event) ~ group, data = surv_df) else NULL
p_lr <- if (K > 1) pchisq(lr$chisq, df = K - 1, lower.tail = FALSE) else NA
oe <- if (K > 1) lr$obs / lr$exp else NA                # observed / expected events per group

## ---- 5c. Axes, colours and direct labels (from the data) ------------------
t_max <- max(curve$time)
time_axis <- function(tmax, unit) {                        # calendar steps for months and weeks
  steps <- switch(unit, months = c(1, 2, 3, 6, 12, 24, 36, 48, 60, 120, 240),
                  weeks = c(1, 2, 4, 8, 13, 26, 52, 104, 260), NULL)
  for (s in steps) {
    top <- s * ceiling(tmax / s)
    if (top / s >= 4 && top / s <= 8 && top - tmax <= 0.1 * tmax)
      return(list(breaks = seq(0, top, s), limits = c(0, top + if (tmax >= top) 0.02 * top else 0)))
  }
  nice_axis(c(0, tmax), include_zero = TRUE)
}
ax <- time_axis(t_max, TIME_UNIT_OUT)
ink <- nature_pal[["ink"]]
col_key <- if (demo) c("orange", "blue") else c("blue", "orange", "green", "purple")[seq_len(K)]
cols <- setNames(unname(nature_pal[col_key]), key_lab)
TICK <- 0.017                                               # censoring tick half-height (probability)
cens <- curve[curve$n_censor > 0, ]
ticks <- nrow(cens) > 0 && max(table(cens$group)) <= 100    # more would merge into a smear
risk_t <- ax$breaks
sm <- summary(fit, times = risk_t, extend = TRUE)
risk <- data.frame(group = if (K > 1) key_lab[as.integer(sm$strata)] else key_lab,
                   time = sm$time, n_risk = sm$n.risk)
FIG_W <- 89; FIG_H <- 62 + 3.5 * K
RISK_ROW <- 3                                               # mm per row of the at-risk table
lab_pt <- NATURE$small_pt

km_plot <- function(labs_df = NULL, key = FALSE) {
  p <- ggplot(curve, aes(time, surv, colour = group)) +
    geom_step(linewidth = pt_line(0.5)) +
    (if (ticks) geom_segment(data = cens, aes(x = time, xend = time, y = surv - TICK, yend = surv + TICK),
                             linewidth = pt_line(0.4))) +
    (if (!is.null(labs_df)) annotate("text", x = labs_df$x, y = labs_df$y, label = labs_df$label,
                                     hjust = 0, vjust = 0.5, size = pt_text(lab_pt), family = FONT,
                                     colour = ink)) +
    scale_colour_manual(values = cols, breaks = key_lab, name = NULL, guide = if (key) "legend" else "none") +
    scale_x_continuous(limits = ax$limits, breaks = ax$breaks, expand = c(0, 0)) +
    scale_y_continuous(limits = c(0, 1.02), breaks = seq(0, 1, 0.25),
                       labels = c("0", "0.25", "0.50", "0.75", "1.00"), expand = c(0, 0)) +
    labs(x = paste0(TIME_LABEL, " (", TIME_UNIT_OUT, ")"), y = SURV_LABEL) +
    theme_nature() +
    theme(plot.margin = margin(1.5, 2.5, 1, 1, "mm"))
  if (key) p + theme(legend.position = "top", legend.justification = "left",
                     legend.key.width = unit(4, "mm"), legend.key.height = unit(2.5, "mm"),
                     legend.box.spacing = unit(0.5, "mm"), legend.margin = margin(0, 0, 0, 0),
                     legend.text = element_text(size = lab_pt, margin = margin(l = 0.8, r = 2, unit = "mm")))
  else p
}
first_w <- max(text_width_mm(as.character(risk$n_risk[risk$time == 0]), lab_pt))
p_risk <- ggplot(risk, aes(time, group, label = n_risk)) +
  geom_text(size = pt_text(lab_pt), family = FONT, colour = ink) +
  scale_x_continuous(limits = ax$limits, breaks = ax$breaks, expand = c(0, 0)) +
  scale_y_discrete(limits = rev(key_lab), expand = expansion(add = 0.5)) +
  coord_cartesian(clip = "off") +
  labs(x = NULL, y = NULL, title = paste("Number of", SUBJECT_NOUN, "at risk")) +
  theme_nature() +
  theme(axis.line = element_blank(), axis.ticks = element_blank(), axis.text.x = element_blank(),
        axis.text.y = element_text(margin = margin(r = first_w / 2 + 1.2, unit = "mm")),
        plot.margin = margin(0.5, 2.5, 1, 1, "mm"),
        plot.title = element_text(size = lab_pt, face = "plain", margin = margin(0, 0, 0.8, 0, "mm")))
combine <- function(p) p / p_risk + plot_layout(heights = unit(c(1, RISK_ROW * K), c("null", "mm"))) +
  plot_annotation(theme = theme(plot.margin = margin(0, 0, 0, 0)))   # no extra outer margin

# Direct labels: each group's name sits just above or below its own curve, where no
# other curve, tick or label comes within 2 gaps; positions are searched in mm of the
# final panel. If any label finds no such place, a key above the panel is used instead.
place_labels <- function() {
  if (K < 2) return(NULL)
  pan <- panel_size_mm(combine(km_plot()), FIG_W, FIG_H)
  pw <- pan$width_mm[1]; ph <- pan$height_mm[1]
  mx <- pw / diff(ax$limits); my <- ph / 1.02                  # mm per data unit
  GAP <- 0.8; tick_mm <- if (ticks) TICK * my + 0.2 else 0.3; h <- 2.4
  sf <- lapply(key_lab, function(g) { cc <- curve[curve$group == g, ]
    list(f = stepfun(cc$time[-1], cc$surv), end = max(cc$time)) })
  band <- function(j, a, b) {                                  # y range (mm) of curve j over [a, b]
    if (a > sf[[j]]$end) return(NULL)
    c(sf[[j]]$f(min(b, sf[[j]]$end)) * my - tick_mm, sf[[j]]$f(a) * my + tick_mm)
  }
  placed <- NULL
  for (k in seq_len(K)) {
    w <- text_width_mm(key_lab[k], lab_pt) + 0.4
    best <- NULL; best_score <- -Inf
    for (x0 in seq(0.03, 0.8, by = 0.01) * diff(ax$limits)) {
      x1 <- x0 + w / mx
      if (x0 + 0.5 * w / mx > sf[[k]]$end || x1 > ax$limits[2]) next
      own <- band(k, x0, x1)
      for (side in c("above", "below")) {
        yb <- if (side == "above") own[2] + GAP else own[1] - GAP - h
        yt <- yb + h
        if (yb < 0.8 || yt > ph - 0.3) next
        clear <- Inf
        for (j in setdiff(seq_len(K), k)) {
          bj <- band(j, x0, x1); if (is.null(bj)) next
          clear <- min(clear, if (yt < bj[1]) bj[1] - yt else if (yb > bj[2]) yb - bj[2] else 0)
        }
        for (q in seq_len(NROW(placed))) {
          pq <- placed[q, ]
          if (x0 * mx < pq$x1 * mx + 0.8 && x1 * mx + 0.8 > pq$x0 * mx)
            clear <- min(clear, if (yt < pq$yb) pq$yb - yt else if (yb > pq$yt) yb - pq$yt else 0)
        }
        if (clear < 2 * GAP) next
        score <- min(clear, 6) - 0.02 * abs(x0 * mx - 0.3 * pw)
        if (score > best_score) { best_score <- score
          best <- data.frame(label = key_lab[k], x = x0, y = (yb + h / 2) / my, x0 = x0, x1 = x1, yb = yb, yt = yt) }
      }
    }
    if (is.null(best)) return(NULL)
    placed <- rbind(placed, best)
  }
  placed
}
labs_df <- place_labels()
use_key <- K > 1 && is.null(labs_df)
if (use_key) message("No clear place for direct labels beside the curves: a key is drawn above the panel.")
p_km <- km_plot(labs_df, key = use_key)
fig_km <- combine(p_km)

## ---- 5d. Check, save, write source data and legend ------------------------
name <- paste0("fig_survival_", MODE)
nature_check(list(p_km, p_risk), FIG_W, FIG_H)
save_nature(fig_km, name, FIG_W, FIG_H)
tcol <- paste0("time_", TIME_UNIT_OUT)
write_source(setNames(curve, c("group", tcol, "survival", "n_risk", "n_event", "n_censor")),
             file.path("nature_figures", paste0(name, "_source_data.csv")))
write_source(setNames(risk, c("group", tcol, "n_at_risk")),
             file.path("nature_figures", paste0(name, "_source_data_at_risk.csv")))
write_source(summ, file.path("nature_figures", paste0(name, "_source_data_summary.csv")))
if (K > 1)
  write_source(data.frame(test = "log-rank, two-sided", chisq = lr$chisq, df = K - 1, p = p_lr),
               file.path("nature_figures", paste0(name, "_source_data_test.csv")))

# Legend built from the computed results (no hard-coded conclusion)
en <- "\u2013"
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
surv_noun <- sub(" probability$", "", sub(" *\\([^)]*\\)$", "", SURV_LABEL))
grp_word <- if (demo) c(Female = "women", Male = "men")[key_lab] else paste("the", key_lab, "group")
num <- function(x) formatC(x, digits = 1, format = "f")
med_txt <- vapply(seq_len(K), function(k) {
  m <- summ$median[k]; lo <- summ$median_ci95_low[k]; hi <- summ$median_ci95_high[k]
  ci <- if (is.na(lo)) "" else if (is.na(hi)) sprintf(" (95%% CI %s to not reached)", num(lo)) else
    sprintf(" (95%% CI %s%s%s)", num(lo), en, num(hi))
  paste0(if (demo) grp_word[k] else key_lab[k], " ",
         if (is.na(m)) "not reached" else paste(num(m), TIME_UNIT_OUT), if (is.na(m)) "" else ci)
}, "")
title <- if (K == 1) sprintf("%s of %d %s.", surv_noun, summ$n, SUBJECT_NOUN) else
  if (p_lr >= 0.05) sprintf("%s did not differ clearly between %s.", surv_noun,
                            if (demo) "women and men" else "the groups") else
  if (K > 2) sprintf("%s differed between the %d groups.", surv_noun, K) else {
    b <- which.min(oe); o <- 3 - b                         # fewer events than expected = better
    if (demo) sprintf("%s survived longer than %s.", cap1(grp_word[b]), grp_word[o]) else
      sprintf("%s was higher in %s than in %s.", surv_noun, grp_word[b], grp_word[o])
  }
n_txt <- if (K == 1) "" else paste0(" (", paste(if (demo) sprintf("%d %s", summ$n, grp_word) else
  sprintf("%s n = %d", key_lab, summ$n), collapse = ", "), ")")
legend_txt <- paste(
  "Fig. 2 |", title,
  sprintf("Kaplan%sMeier estimates of %s for %d %s%s%s;", en, tolower(surv_noun), sum(summ$n), SUBJECT_NOUN,
          n_txt, if (demo) " with advanced lung cancer in the North Central Cancer Treatment Group cohort" else ""),
  if (ticks) "ticks mark censored observations;" else
    sprintf("the %d censored observations are not marked (too many to show apart);", sum(curve$n_censor)),
  sprintf("the table gives the number of %s at risk at each labelled time.", SUBJECT_NOUN),
  sprintf("%s: %s.", cap1(EVENT_NOUN), paste(sprintf("%d of %d%s", summ$events, summ$n,
          if (K == 1) "" else paste0(if (demo) " " else " in ", grp_word)), collapse = ", ")),
  sprintf("Median %s: %s%s.", if (demo) "survival" else "time to event", paste(med_txt, collapse = ", "),
          if (any(grepl("95% CI", med_txt, fixed = TRUE))) "; 95% CIs from the log-transformed survival estimate" else ""),
  if (K > 1) sprintf("Two-sided log-rank test, \u03c7\u00b2 = %.2f with %d d.f., P = %s.", lr$chisq, K - 1, fmt_p(p_lr))
  else "",
  if (na$n_in > nrow(obs)) sprintf("%d rows with a missing value were excluded.", na$n_in - nrow(obs)) else "",
  if (demo) paste0("Data: R package survival, dataset lung (Loprinzi et al., J. Clin. Oncol. 12, 601", en,
                   "607; 1994).") else paste0("Data: ", basename(DATA_FILE), "."))
legend_txt <- gsub(" +", " ", legend_txt)
write_text(legend_txt, file.path("nature_figures", paste0(name, "_legend.txt")))
message("Figure legend: ", legend_txt)
if (interactive()) print(fig_km)   # preview in the RStudio Plots pane
