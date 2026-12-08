# 12_model_candidates.R
# Part 8, Prompt 8.1 (2026-12-07): evidence for candidate predictors of the two targets. Fits no model.
#   Regression target: interest_rate (percent), originated loans with a rate (originated == 1).
#   Classification target: approved (1 = action taken 1 or 2, 0 = action taken 3), decided applications.
# For a numeric candidate the evidence is the Pearson correlation with the target and the rows behind it.
# For a categorical candidate it is the average of the target in each category (mean rate, or % approved)
# with the rows in each, plus the correlation ratio (eta, 0 to 1, no sign) so it can be compared with the 0.1 rule.
# It also checks every pair of proposed candidates for an association above 0.8
# (Pearson r for two numbers, Cramer's V for two categories, eta for a category with a number).
#
# Outputs (output/tables): model_candidates_evidence.csv, model_candidates_groups.csv, model_candidates_pairs.csv
# Reads the processed data only; changes nothing. Nothing here is random.
# How to run: open buan314-370-project-moree.Rproj in RStudio, then  source("scripts/12_model_candidates.R")

suppressMessages(library(data.table))
d <- readRDS("data/processed/hmda_clean.rds")
targets <- list(
  interest_rate = d[originated == 1 & !is.na(interest_rate)],   # 46,668 originated loans
  approved      = d[!is.na(approved)])                          # 66,815 decided applications
d[, has_coapplicant_f := factor(has_coapplicant, levels = 0:1, labels = c("No co-applicant", "Has co-applicant"))]
for (t in names(targets)) targets[[t]][, has_coapplicant_f := factor(has_coapplicant, levels = 0:1, labels = c("No co-applicant", "Has co-applicant"))]

cats <- c("lien_status", "loan_purpose", "loan_type", "open_end_line_of_credit", "occupancy_type",
          "business_or_commercial_purpose", "preapproval", "has_coapplicant_f", "applicant_age", "derived_sex", "derived_race")
nums <- c("loan_amount", "loan_to_value_ratio", "dti_num", "loan_term", "intro_rate_period", "prepayment_penalty_term",
          "income", "property_value")

eta <- function(y, g) { ok <- !is.na(y) & !is.na(g); y <- y[ok]; g <- droplevels(as.factor(g[ok]))
  m <- ave(y, g); sqrt(sum((m - mean(y))^2) / sum((y - mean(y))^2)) }
cramer <- function(a, b) { ok <- !is.na(a) & !is.na(b); tb <- table(droplevels(as.factor(a[ok])), droplevels(as.factor(b[ok])))
  chi <- suppressWarnings(chisq.test(tb, correct = FALSE)$statistic); as.numeric(sqrt(chi / (sum(tb) * (min(dim(tb)) - 1)))) }

ev <- list(); grp <- list()
for (t in names(targets)) { x <- targets[[t]]; y <- x[[t]]
  for (v in nums) { ok <- !is.na(x[[v]]) & !is.na(y)
    ev[[length(ev) + 1]] <- data.table(target = t, variable = v, type = "numeric", measure = "Pearson r",
      value = round(cor(x[[v]][ok], y[ok]), 3), rows_n = sum(ok), rows_of_target = nrow(x)) }
  for (v in cats) { ok <- !is.na(x[[v]]) & !is.na(y)
    ev[[length(ev) + 1]] <- data.table(target = t, variable = v, type = "categorical", measure = "correlation ratio (eta)",
      value = round(eta(y[ok], x[[v]][ok]), 3), rows_n = sum(ok), rows_of_target = nrow(x))
    g <- x[ok, .(n = .N, avg = mean(get(t))), by = .(category = as.character(get(v)))]
    g[, avg := if (t == "approved") round(100 * avg, 1) else round(avg, 3)]
    grp[[length(grp) + 1]] <- cbind(data.table(target = t, variable = v,
      measure = if (t == "approved") "approved (%)" else "mean interest rate (%)"), g[order(-n)]) } }
ev <- rbindlist(ev)[order(target, -abs(value))]; grp <- rbindlist(grp)
ev[, above_0.1 := abs(value) > 0.1]
fwrite(ev, "output/tables/model_candidates_evidence.csv"); fwrite(grp, "output/tables/model_candidates_groups.csv")
cat("\n--- Evidence for each candidate ---\n"); print(ev, nrows = 100)
cat("\n--- Target average in each category ---\n"); print(grp, nrows = 200)

# Pairs among the proposed candidates (documentation/model_plan.md), on the rows of each target
prop <- list(interest_rate = c("lien_status", "loan_purpose", "loan_type", "open_end_line_of_credit", "loan_term", "loan_to_value_ratio", "intro_rate_period"),
             approved      = c("dti_num", "loan_purpose", "lien_status", "open_end_line_of_credit", "has_coapplicant_f", "loan_to_value_ratio", "derived_race"))
pr <- list()
for (t in names(prop)) { x <- targets[[t]]; vs <- prop[[t]]
  for (i in 1:(length(vs) - 1)) for (j in (i + 1):length(vs)) { a <- vs[i]; b <- vs[j]
    na <- a %in% nums; nb <- b %in% nums; ok <- !is.na(x[[a]]) & !is.na(x[[b]])
    val <- if (na && nb) cor(x[[a]][ok], x[[b]][ok]) else if (!na && !nb) cramer(x[[a]], x[[b]]) else
      if (na) eta(x[[a]][ok], x[[b]][ok]) else eta(x[[b]][ok], x[[a]][ok])
    pr[[length(pr) + 1]] <- data.table(target = t, var1 = a, var2 = b,
      measure = if (na && nb) "Pearson r" else if (!na && !nb) "Cramer's V" else "eta", value = round(val, 3), rows_n = sum(ok)) } }
pr <- rbindlist(pr)[, above_0.8 := abs(value) > 0.8]
fwrite(pr, "output/tables/model_candidates_pairs.csv")
cat("\n--- Pairs of proposed candidates ---\n"); print(pr[order(target, -abs(value))], nrows = 100)
