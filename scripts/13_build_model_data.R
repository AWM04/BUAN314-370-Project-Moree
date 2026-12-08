# 13_build_model_data.R
# Part 8: save the slimmer analysis file the two models read (approved by Austin 2026-12-07,
# column list in documentation/model_plan.md, "Slimmer analysis file").
#
# It reads data/processed/hmda_clean.rds and does not change it. It keeps all 92,854 rows and
# only the 17 columns the models need, with values exactly as they are in hmda_clean.rds.
# No row is removed, nothing is filled in and nothing is recoded.
# It writes:  data/processed/hmda_model.rds
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then
#   source("scripts/13_build_model_data.R")
# Packages used: data.table. Nothing here is random.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open buan314-370-project-moree.Rproj, then run this again.",
       call. = FALSE)
}
library(data.table)

d <- readRDS("data/processed/hmda_clean.rds")

keep <- c(
  # rows and targets
  "action_taken", "originated", "approved", "complete_case", "interest_rate",
  # predictors (both models: lien, purpose, open-end, LTV; rate: loan type, term; approval: DTI, co-applicant)
  "lien_status", "loan_purpose", "open_end_line_of_credit", "loan_to_value_ratio",
  "loan_type", "loan_term", "dti_num", "has_coapplicant",
  # race: optional approval predictor, instructor-approved exception (scores 0.055, below the 0.1 rule)
  "derived_race",
  # publisher's DTI categories, for the cleaning step 15 check (refit with 10 and 70 for the open ranges)
  "debt_to_income_ratio",
  # flags from cleaning steps 2 and 11, for checking results with and without those rows
  "duplicate_row", "loan_over_10m")

stopifnot(all(keep %in% names(d)))
m <- d[, ..keep]

# Checks: same rows, the intended columns, and every value identical to hmda_clean.rds
stopifnot(nrow(m) == nrow(d), nrow(m) == 92854, ncol(m) == 17)
for (v in keep) stopifnot(identical(m[[v]], d[[v]]))

saveRDS(m, "data/processed/hmda_model.rds")
cat("Saved data/processed/hmda_model.rds:", format(nrow(m), big.mark = ","), "rows,", ncol(m), "columns\n")
cat("Rows for the rate model (complete_case = 1, originated = 1, rate present):",
    format(m[complete_case == 1 & originated == 1 & !is.na(interest_rate), .N], big.mark = ","), "\n")
cat("Rows for the approval model (complete_case = 1):", format(m[complete_case == 1, .N], big.mark = ","), "\n")
