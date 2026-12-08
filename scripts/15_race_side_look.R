# 15_race_side_look.R
# Side look at applicant race, for Austin's curiosity (2026-12-07). NOT part of the final models:
# race was excluded from the approval model (documentation/model_plan.md, Austin's decision log).
# Race (derived_race) is used under the instructor-approved exception (it scores 0.055 for approval and
# 0.081 for rate, below the 0.1 rule). Every output carries the disclosure from documentation/proposal.md.
# No wording here or in the outputs may suggest a cause.
#
# It writes (output/tables):
#   race_side_look_groups.csv  for each derived_race group: decided applications, % approved,
#                              originated loans with a rate, mean rate (all model rows: complete_case = 1)
#   race_side_look_slopes.csv  the race slopes when derived_race is added to each final model, holding the
#                              other predictors fixed (comparison category White), and the change in R-squared
#   race_side_look.md          the two tables in readable form, with the disclosure
#
# Reads data/processed/hmda_model.rds. Changes no data. Nothing here is random.
# How to run: open buan314-370-project-moree.Rproj in RStudio, then  source("scripts/15_race_side_look.R")
# Packages used: data.table.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open buan314-370-project-moree.Rproj, then run this again.",
       call. = FALSE)
}
library(data.table)

disclosure <- paste(
  "Disclosure: this side look uses applicant race (derived_race) under an instructor-approved exception (it scores below the 0.1 rule)",
  "to describe patterns in public data for a course project. It is not a lending tool. U.S. fair-lending law prohibits lenders from using",
  "race in credit decisions, and any differences shown are associations that may reflect variables the data do not contain, such as credit score.")

m <- readRDS("data/processed/hmda_model.rds")
base <- c(lien_status = "Secured by a first lien", loan_purpose = "Home purchase",
          loan_type = "Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA)",
          open_end_line_of_credit = "Not an open-end line of credit", derived_race = "White")
for (v in names(base)) m[[v]] <- relevel(droplevels(m[[v]]), ref = base[[v]])
a <- m[complete_case == 1 & !is.na(has_coapplicant)]                 # approval model rows (55,919)
r <- m[complete_case == 1 & originated == 1 & !is.na(interest_rate)]  # rate model rows (40,715)

# ---- 1. Raw group figures (no other predictors held fixed) ----------------------------------------
g <- merge(a[, .(decided_n = .N, approved_n = sum(approved), approved_pct = round(100 * mean(approved), 1)), by = derived_race],
           r[, .(originated_n = .N, mean_rate = round(mean(interest_rate), 3)), by = derived_race], by = "derived_race", all = TRUE)
g <- g[order(-decided_n)]
fwrite(g, "output/tables/race_side_look_groups.csv")

# ---- 2. Race added to each final model (same rows, same other predictors) --------------------------
rate_x <- c("lien_status", "loan_purpose", "open_end_line_of_credit", "loan_type", "loan_term", "loan_to_value_ratio")
appr_x <- c("dti_num", "loan_purpose", "lien_status", "open_end_line_of_credit", "has_coapplicant", "loan_to_value_ratio")
slopes <- function(y, xs, d, unit) {
  f0 <- lm(reformulate(xs, y), data = d); f1 <- lm(reformulate(c(xs, "derived_race"), y), data = d)
  s <- summary(f1)$coefficients; k <- grep("^derived_race", rownames(s))
  data.table(model = y, group = sub("^derived_race", "", rownames(s)[k]), compared_with = "White",
             slope = s[k, 1], slope_in = unit, std_error = s[k, 2], p_value = s[k, 4],
             rows_used = nobs(f1), r_squared_without_race = summary(f0)$r.squared, r_squared_with_race = summary(f1)$r.squared) }
sl <- rbind(slopes("interest_rate", rate_x, r, "percentage points of interest rate"),
            slopes("approved", appr_x, a, "probability (x 100 = percentage points)"))
sl[, group_rows := ifelse(model == "approved", a[, .N, by = derived_race][match(sl$group, derived_race), N],
                                               r[, .N, by = derived_race][match(sl$group, derived_race), N])]
fwrite(sl, "output/tables/race_side_look_slopes.csv")

# ---- Readable copy ----------------------------------------------------------------------------------
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
md <- c("# Side look at applicant race (scripts/15_race_side_look.R)", "", paste0("*", disclosure, "*"), "",
  "Not part of the final models: Austin excluded race from the approval model on 2026-12-07. Rows are the model rows (complete_case = 1).", "",
  "## 1. Each group as it is (nothing held fixed)", "",
  "| Race group | Decided applications | Approved | % approved | Originated loans | Mean interest rate (%) |", "| --- | --- | --- | --- | --- | --- |",
  g[, sprintf("| %s | %s | %s | %.1f | %s | %.3f |", derived_race, fmt(decided_n), fmt(approved_n), approved_pct, fmt(originated_n), mean_rate)], "",
  "## 2. Race added to each final model (other predictors held fixed; compared with White)", "",
  sprintf("Rate model: R-squared %.4f without race, %.4f with race (%s loans). Approval model: R-squared %.4f without race, %.4f with race (%s applications).",
          sl[model == "interest_rate", r_squared_without_race][1], sl[model == "interest_rate", r_squared_with_race][1], fmt(sl[model == "interest_rate", rows_used][1]),
          sl[model == "approved", r_squared_without_race][1], sl[model == "approved", r_squared_with_race][1], fmt(sl[model == "approved", rows_used][1])), "",
  "| Race group | Rows in group (rate / approval) | Rate slope (percentage points) | p-value | Approval slope (percentage points) | p-value |", "| --- | --- | --- | --- | --- | --- |",
  sapply(unique(sl$group), function(gr) { x <- sl[group == gr & model == "interest_rate"]; y <- sl[group == gr & model == "approved"]
    sprintf("| %s | %s / %s | %+.3f | %.3g | %+.2f | %.3g |", gr, fmt(x$group_rows), fmt(y$group_rows), x$slope, x$p_value, 100 * y$slope, y$p_value) }), "",
  "A slope is the difference from the White group in the fitted model, holding the other predictors fixed. It is an association, not a cause.")
writeLines(md, "output/tables/race_side_look.md")
cat(md, sep = "\n")
