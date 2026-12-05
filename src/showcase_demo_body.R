
## ===================== 5. SHOWCASE DEMO (data2fig) ==========================
## Paste into RStudio and press Source. About one minute of running time.
## Step 1 draws a correct Nature figure and saves it. Step 2 makes the edits a
## hurried author might make (red-green colours, 4 pt text, gridlines) and the
## kit refuses to save, naming each problem. Step 3 runs the same data step in
## SQL (DuckDB) and in R and shows they agree exactly.

say <- function(...) cat("\n", strrep("=", 70), "\n", ..., "\n", strrep("=", 70), "\n", sep = "")
peng <- stats::na.omit(datasets::penguins[, c("species", "flipper_len", "body_mass")])
message(sprintf("Data: datasets::penguins, %d rows with complete flipper length and body mass", nrow(peng)))

## ---- Step 1: a correct figure ------------------------------------------------
say("Step 1  A Nature-standard figure: body mass against flipper length")
ax_x <- nice_axis(peng$flipper_len); ax_y <- nice_axis(peng$body_mass / 1000)
good <- ggplot(peng, aes(flipper_len, body_mass / 1000, colour = species)) +
  geom_point(size = 0.7, shape = 16, alpha = 0.8) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = pt_line(0.75)) +
  scale_colour_manual(values = unname(nature_pal[c("blue", "orange", "green")]), name = NULL) +
  scale_x_continuous(limits = ax_x$limits, breaks = ax_x$breaks) +
  scale_y_continuous(limits = ax_y$limits, breaks = ax_y$breaks) +
  labs(x = "Flipper length (mm)", y = "Body mass (kg)") +
  theme_nature() + theme(legend.position = c(0.02, 0.98), legend.justification = c(0, 1))
nature_check(good, 89, 60)
save_nature(good, "demo_good", 89, 60)

## ---- Step 2: the same figure after careless edits --------------------------
say("Step 2  The same figure after edits: red-green colours, 4 pt text, gridlines")
bad <- good +
  scale_colour_manual(values = c("#E41A1C", "#2CA02C", "#377EB8"), name = NULL) +
  theme(axis.text = element_text(size = 4),
        panel.grid.major = element_line(colour = "grey85", linewidth = 0.3))
blocked <- tryCatch({ nature_check(bad, 89, 60); save_nature(bad, "demo_bad", 89, 60); FALSE },
                    error = function(e) { message("BLOCKED: ", conditionMessage(e)); TRUE })
message(if (blocked && !file.exists(file.path("nature_figures", "demo_bad.pdf")))
  "Nothing was saved for the edited figure: every FAIL row above names a rule it broke."
  else "Unexpected: the edited figure was saved.")

## ---- Step 3: R and SQL give the same numbers --------------------------------
say("Step 3  The data step in SQL (DuckDB) and in R give identical results")
for (pk in c("DBI", "duckdb")) if (!requireNamespace(pk, quietly = TRUE))
  install.packages(pk, repos = "https://cloud.r-project.org")
con <- DBI::dbConnect(duckdb::duckdb())
duckdb::duckdb_register(con, "penguins", peng)
by_sql <- DBI::dbGetQuery(con, "SELECT species, COUNT(*) AS n,
  SUM(body_mass) / COUNT(*) AS mean_mass_g FROM penguins GROUP BY species ORDER BY species")
DBI::dbDisconnect(con, shutdown = TRUE)
by_r <- do.call(rbind, lapply(split(peng, peng$species), function(d)
  data.frame(species = as.character(d$species[1]), n = nrow(d), mean_mass_g = sum(d$body_mass) / nrow(d))))
by_sql$species <- as.character(by_sql$species); by_sql$n <- as.integer(by_sql$n); rownames(by_r) <- NULL
print(by_sql)
message("Identical in SQL and R: ", isTRUE(all.equal(by_sql, by_r, check.attributes = FALSE)))
say("Done. The saved figure is in nature_figures/demo_good.{pdf,svg,png,tiff}")
if (interactive()) print(good)
