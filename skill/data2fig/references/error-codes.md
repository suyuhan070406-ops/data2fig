# data2fig error codes

When a data2fig script or the command-line tool (`scripts/data2fig.R`) stops, its message starts
with a code such as `D2F-E2001:`. The rest of the message names the exact cause and the setting
to change. No file is saved when a script stops with a code.

The first digit after `E` is the kind of problem: 1 a setting, 2 the data, 3 the analysis,
4 the figure, 5 the script itself, 6 this computer, 9 other.

| Code | Meaning | What to do |
|---|---|---|
| D2F-E1001 | A setting in the header has a value the script cannot use (wrong kind, unknown option, inconsistent with another setting). | Change the setting the message names; the header comment beside it lists the allowed values. |
| D2F-E2001 | A column the settings name is not in the data, or the data lack a column the figure needs. | Check the column names (case and spaces count) and the `*_COL` settings. The message lists the columns found. |
| D2F-E2002 | A column that must hold numbers holds text (units, `<1`, `n/a`, a decimal comma). | Clean the cells the message shows, or point the setting at the right column. |
| D2F-E2003 | The data file is missing, unreadable or empty, or not in the expected format (encoding, separator, sheet, image type). | Check `DATA_FILE` (a full path is safest), `SHEET`/`SKIP` for Excel, and save tables as UTF-8 CSV. |
| D2F-E2004 | Too few complete rows remain after rows with missing values or exclusions are removed. | Fill in the missing values or loosen the exclusions; the legend reports every excluded row. |
| D2F-E2005 | The values cannot make this figure: out of range, duplicated, constant, contradictory or structurally invalid (a graph with a cycle, a box outside the image). | Fix the rows the message names; the figure would otherwise be wrong, not just ugly. |
| D2F-E3001 | The data do not support the analysis: too few groups, replicates, points, events or pairs. | Add data, or choose a figure that does not need the test (the message says how many are needed). |
| D2F-E3002 | A model or curve fit did not converge or could not be fitted. | Check that the data follow the model's shape; the message suggests starting values or another model. |
| D2F-E3003 | Rows are not independent: an ID column (mouse, subject, culture, plate) repeats inside a group, or one unit appears in several groups. A test would count rows, not units (pseudo-replication). | Set `UNIT_COL <- "mouse_id"` to test one mean per unit, or `UNIT_COL <- "none"` if each row really is an independent unit; a unit in several groups needs the paired-slopes or time-course template. |
| D2F-E4000 | The command-line tool ran a script that stopped or saved no figure. | Read the script's own message above it (it carries its own code). |
| D2F-E4001 | The figure breaks a Nature (or document-mode) rule: see the FAIL rows of the check table. | Fix each FAIL row; never weaken a rule to pass. |
| D2F-E4002 | The rendered PDF fails the audit (fonts, text size, overlapping or cut-off text, hyphens for minus signs, a line through text). | Fix the text the audit names (move it, shorten it, use `label_minus()`). |
| D2F-E4003 | The figure does not fit, or cannot be laid out legibly at this size (too wide, too tall, labels collide). | Use the 183 mm width, shorten labels, or show fewer items, as the message suggests. |
| D2F-E4004 | A file changed after its checks passed: its hash no longer matches `<name>_provenance.json`. | Re-run the script; do not edit the saved figure files by hand. |
| D2F-E4005 | A rerun did not reproduce the saved figure, or the data file differs from the recorded one. | Compare the R and package versions printed with the recorded ones; use the same data file. |
| D2F-E4006 | The figure's source data do not match your file: a value was changed or invented, or complete rows were left out without a stated reason. The figure's files were removed. | Draw every row of the file; if rows must be left out (outside a calibrated range, a failed sample), say so in the script with `exclude_rows(n, "reason")`, and the legend should say it too. |
| D2F-E5001 | The kit inside the script differs from `references/kit.R`. | Rebuild the script with `scripts/assemble.sh`; change only the settings header or Section 5. |
| D2F-E5002 | A line outside the kit redefines a kit function or rule, so the checks would no longer hold. | Remove that line and fix the figure instead. |
| D2F-E6001 | Arial (or Helvetica) is missing, or no PDF device can embed it. | Install Arial (Linux: `ttf-mscorefonts-installer`); run `Rscript data2fig.R doctor`. |
| D2F-E6002 | A package is missing and could not be installed, or R is too old. | Run `setup.R` (needs the internet once), or update R; `doctor` lists what is missing. |
| D2F-E9001 | Another problem. | Read the rest of the message. |
| D2F-E9002 | An internal consistency check failed (two independent calculations disagree). This is a bug in data2fig, not in your data. | Report it with the script and data. |

Codes were assigned to existing messages by kind; a message's text, not its code, is the full
explanation. Statistics are not judged by a code: data2fig checks how a figure is drawn and reports
n, the test and exclusions in the legend, but whether the test suits the study design is for a
person to decide.
