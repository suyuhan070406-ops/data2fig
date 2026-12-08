# Adapting an existing figure

Three cases, in this order of preference:

1. **The user has ggplot2 code.** Put it, unchanged, inside the `my_plot <- local({ ... })` block of
   `references/templates/adapt_existing_ggplot.R` (header and body; assemble with the kit like any template), set
   `WIDTH_MM`, `HEIGHT_MM` and `FIGURE_NAME`, and deliver. The script moves titles into the legend,
   applies the Nature theme, thins lines, shrinks points and labels, swaps up to 7 discrete colours for the
   colour-blind-safe palette (`NATURE_COLOURS`) and runs every check. If a check still fails (a rainbow
   colour scale, overlapping labels, too many groups), fix that part of their code and say what changed.
2. **The user has Python (matplotlib or seaborn) code.** Translate it to ggplot2 with the table below,
   keeping their data reading, transformations and statistics; then proceed as in case 1. Say plainly that
   the figure was translated, list anything that could not be carried over (for example a second y axis,
   3-D axes, or a custom artist), and ask the user to compare the result with their original.
3. **The user has only an image (PNG, JPG, a screenshot or a PDF page with no source).** Do not edit or
   trace it: pixel edits are not allowed for journal figures and the values cannot be recovered reliably.
   Ask for the data behind it and redraw it with the matching template.

## matplotlib / seaborn to ggplot2

| matplotlib / seaborn | ggplot2 |
|---|---|
| `fig, ax = plt.subplots()` | `ggplot(df, aes(...))` |
| `fig, axs = plt.subplots(1, 3)` | three ggplots combined with patchwork: `p1 + p2 + p3` |
| `ax.plot(x, y)` | `geom_line()` (data in long format: one row per point) |
| `ax.plot(x, y, "o")`, `ax.scatter(x, y)` | `geom_point()` |
| `ax.bar(x, h)`, `sns.barplot` | `geom_col()`; prefer showing the points too (`geom_point` over the bar) |
| `ax.barh` | `geom_col()` with x and y swapped |
| `ax.errorbar(x, y, yerr=e)` | `geom_errorbar(aes(ymin = y - e, ymax = y + e), width = 0)` plus `geom_point()` |
| `ax.fill_between(x, lo, hi)` | `geom_ribbon(aes(ymin = lo, ymax = hi))` |
| `ax.hist(v, bins=k)`, `sns.histplot` | `geom_histogram(bins = k)` |
| `sns.kdeplot` | `geom_density()` |
| `ax.boxplot`, `sns.boxplot` | `geom_boxplot()` plus `geom_jitter()` or `ggbeeswarm` for the points |
| `sns.violinplot` | `geom_violin()` |
| `ax.imshow(M)`, `sns.heatmap` | `geom_raster()` or `geom_tile()` on a long table (row, column, value) |
| `ax.contour`, `ax.contourf` | `geom_contour()`, `geom_contour_filled()` |
| `ax.axhline(y)`, `ax.axvline(x)` | `geom_hline(yintercept = y)`, `geom_vline(xintercept = x)` |
| `ax.text(x, y, s)`, `ax.annotate` | `annotate("text", x, y, label = s)` |
| `ax.set_xlabel`, `ax.set_ylabel` | `labs(x = ..., y = ...)`; include the unit in parentheses |
| `ax.set_title` | leave out: the title goes in the legend |
| `ax.set_xlim(a, b)` | `scale_x_continuous(limits = c(a, b))` |
| `ax.set_xscale("log")` | `scale_x_log10()` |
| `ax.set_xticks(t)`, `ax.set_xticklabels(l)` | `scale_x_continuous(breaks = t, labels = l)` |
| `ax.legend()` | legends come from `aes(colour = group)`; drop manual legend handles |
| `hue=`, `c=` with a category | `aes(colour = group)` or `aes(fill = group)` |
| `cmap="viridis"` | `scale_fill_viridis_c()`; never `jet` or `rainbow` |
| `ax.twinx()` | avoid: two panels side by side; `sec_axis()` only for a unit conversion of the same quantity |
| `plt.tight_layout`, `savefig(dpi=...)` | not needed: the kit sizes and saves the figure |
| pandas wide table (one column per group) | reshape to long with `WIDE_COLS` in a data template, or `stack()`/`tidyr::pivot_longer()` in the code |

## Worked example

```python
import pandas as pd, matplotlib.pyplot as plt
df = pd.read_csv("growth.csv")                    # columns: strain, mean_od, sd_od
fig, ax = plt.subplots(figsize=(4, 3))
ax.bar(df.strain, df.mean_od, yerr=df.sd_od, color="tab:blue", capsize=4)
ax.set_ylabel("OD600"); ax.set_title("Growth after 24 h")
plt.savefig("growth.png", dpi=300)
```

becomes, inside the `my_plot` block:

```r
df <- read.csv("growth.csv")
ggplot(df, aes(strain, mean_od)) +
  geom_col(fill = "grey80", width = 0.6) +
  geom_errorbar(aes(ymin = mean_od - sd_od, ymax = mean_od + sd_od), width = 0) +
  labs(x = "Strain", y = "Optical density at 600 nm", title = "Growth after 24 h")
```

(The title is moved into the legend by the script. Bars with error bars hide the spread: if the user has
the replicate values, suggest the box-plot-with-points or SuperPlot template instead.)
