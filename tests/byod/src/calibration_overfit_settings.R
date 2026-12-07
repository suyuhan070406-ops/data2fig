## ---- test settings: synthetic overfitted model (not data); a missing risk and a text outcome are excluded ----
DATA_FILE <- "test_overfit.csv"
PRED_COL <- "risk"; OUTCOME_COL <- "died"; GROUPS <- 8
EVENT_NAME <- "death (synthetic)"; MODEL_NAME <- "a made-up overfitted score (test data)"
