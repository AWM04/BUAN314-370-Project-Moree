# 14_models.R
# Part 8, Prompts 8.2 and 8.3: fit the two models Austin approved (documentation/model_plan.md).
#   Model 1 (regression): interest_rate (percent) on lien_status, loan_purpose, open_end_line_of_credit,
#     loan_type, loan_term, loan_to_value_ratio. Rows: originated loans with a rate and complete_case = 1.
#   Model 2 (linear probability model): approved (1 = action taken 1 or 2, 0 = action taken 3) on dti_num,
#     loan_purpose, lien_status, open_end_line_of_credit, has_coapplicant, loan_to_value_ratio
#     (+ derived_race only if use_race is TRUE). Rows: complete_case = 1.
# Both are ordinary linear regressions (lm), fitted on all those rows and judged on the same rows.
# No splitting, no automatic choice of predictors, no transformations, predictions not trimmed or capped.
# Rows used follow cleaning step 21 (complete_case); rows with any predictor missing are left out by lm
# and counted below.
#
# Reads:  data/processed/hmda_model.rds  (built by scripts/13_build_model_data.R)
# Writes (output/tables): model_rate_estimates.csv, model_approval_estimates.csv, model_fit.csv, model_approval_above_one.csv,
#   model_equations.md, model_approval_confusion.csv, model_check_rows.csv, model_scenarios.csv,
#   model_scenario_case_A_arithmetic.csv (Prompt 8.4)
# Writes (output/figures): fig_model_rate_pred_vs_actual, fig_model_rate_residuals, fig_model_rate_sample_errors,
#   fig_model_approval_pred_prob (png and pdf)
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then  source("scripts/14_models.R")
# Packages used: data.table, ggplot2 (through scripts/09_figure_style.R).
# Random steps (seed 314): the three example rows for the hand check, the drawing order of the dots,
# and the 200-loan sample in fig_model_rate_sample_errors.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open buan314-370-project-moree.Rproj, then run this again.",
       call. = FALSE)
}
source("scripts/09_figure_style.R")      # data.table, ggplot2, theme_project(), save_figure()

use_race <- FALSE   # Austin first chose race (2026-12-07), then decided to exclude it ("maybe we exclude race"); see model_plan.md

m <- readRDS("data/processed/hmda_model.rds")

# Race disclosure (documentation/proposal.md); carried on every output of the approval model when race is used
disclosure <- if (use_race) paste(
  "Disclosure: this model includes applicant race (derived_race) under an instructor-approved exception (it scores 0.055 here, below the 0.1 rule)",
  "to describe patterns in public data for a course project. It is not a lending tool. U.S. fair-lending law prohibits lenders from using",
  "race in credit decisions, and any differences shown are associations that may reflect variables the data do not contain, such as credit score.") else ""

# ---- Comparison categories (approved in model_plan.md). Sets the baseline only; no value changes ----
base <- c(lien_status = "Secured by a first lien", loan_purpose = "Home purchase",
          loan_type = "Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA)",
          open_end_line_of_credit = "Not an open-end line of credit", derived_race = "White")
for (v in names(base)) m[[v]] <- relevel(droplevels(m[[v]]), ref = base[[v]])

rate_x <- c("lien_status", "loan_purpose", "open_end_line_of_credit", "loan_type", "loan_term", "loan_to_value_ratio")
appr_x <- c("dti_num", "loan_purpose", "lien_status", "open_end_line_of_credit", "has_coapplicant", "loan_to_value_ratio",
            if (use_race) "derived_race")

rate_rows <- m[complete_case == 1 & originated == 1 & !is.na(interest_rate)]
appr_rows <- m[complete_case == 1]

# Rows left out for missing values, and which variable caused it
left_out <- function(x, vars) { miss <- sapply(vars, function(v) sum(is.na(x[[v]]))); miss[miss > 0] }

fit_rate <- lm(reformulate(rate_x, "interest_rate"), data = rate_rows)
fit_appr <- lm(reformulate(appr_x, "approved"), data = appr_rows)

# ---- Estimate tables -----------------------------------------------------------------------------
est <- function(fit) { s <- summary(fit)$coefficients
  data.table(term = rownames(s), estimate = s[, 1], std_error = s[, 2], t_value = s[, 3], p_value = s[, 4]) }
er <- est(fit_rate); ea <- est(fit_appr)
fwrite(er, "output/tables/model_rate_estimates.csv"); fwrite(if (use_race) ea[, note := c(disclosure, rep("", .N - 1))] else ea, "output/tables/model_approval_estimates.csv")

# ---- Fitted equations, written out ---------------------------------------------------------------
eq <- function(e, y, digits) { b <- format(round(e$estimate, digits), scientific = FALSE, drop0trailing = TRUE, trim = TRUE); s <- sign(e$estimate)
  paste0(y, " = ", b[1], paste0(ifelse(s[-1] < 0, " - ", " + "), sub("^-", "", b[-1]), " x [", e$term[-1], "]", collapse = "")) }

# ---- Fit measures ---------------------------------------------------------------------------------
pr <- fitted(fit_rate); yr <- rate_rows[as.integer(names(pr)), interest_rate]
pa <- fitted(fit_appr); ya <- appr_rows[as.integer(names(pa)), approved]
rmse <- sqrt(mean(residuals(fit_rate)^2))
pred_yes <- as.integer(pa >= 0.5)
conf <- table(predicted = factor(pred_yes, 0:1, c("Denied (< 0.5)", "Approved (>= 0.5)")),
              actual = factor(ya, 0:1, c("Denied", "Approved")))
acc <- mean(pred_yes == ya); majority <- max(mean(ya), 1 - mean(ya))
outside <- sum(pa < 0 | pa > 1)

fit_tbl <- data.table(
  model = c(rep("interest_rate", 4), rep("approved", 9)),
  measure = c("rows used", "rows left out for missing values", "R-squared", "RMSE (percentage points)",
              "rows used", "rows left out for missing values", "R-squared", "smallest predicted probability",
              "largest predicted probability", "predictions below 0 or above 1 (count)",
              "share classified correctly (cutoff 0.5)", "share correct by always guessing the more common category",
              "share of yes rows vs average predicted probability"),
  value = c(nobs(fit_rate), nrow(rate_rows) - nobs(fit_rate), summary(fit_rate)$r.squared, rmse,
            nobs(fit_appr), nrow(appr_rows) - nobs(fit_appr), summary(fit_appr)$r.squared, min(pa), max(pa), outside,
            acc, majority, mean(ya) - mean(pa)),
  note = c("", paste(names(left_out(rate_rows, rate_x)), left_out(rate_rows, rate_x), collapse = "; "), "", "",
           "", paste(names(left_out(appr_rows, appr_x)), left_out(appr_rows, appr_x), collapse = "; "), "", "", "",
           sprintf("%.2f%% of %s", 100 * outside / length(pa), format(length(pa), big.mark = ",")),
           sprintf("%s of %s", format(sum(pred_yes == ya), big.mark = ","), format(length(ya), big.mark = ",")),
           sprintf("%s of %s are %s", format(round(majority * length(ya)), big.mark = ","), format(length(ya), big.mark = ","),
                   if (mean(ya) >= 0.5) "approved" else "denied"),
           sprintf("share yes %.6f, average prediction %.6f (should be equal)", mean(ya), mean(pa))))
fwrite(fit_tbl, "output/tables/model_fit.csv")
fwrite(as.data.table(conf), "output/tables/model_approval_confusion.csv")

writeLines(c("# Fitted equations (written by scripts/14_models.R)", "",
  paste0("Comparison categories: ", paste(names(base), base, sep = " = ", collapse = "; "), "."), "",
  "## Interest-rate model (percent)", "", eq(er, "interest_rate", 4), "",
  paste0("Rows used: ", nobs(fit_rate), ". R-squared ", round(summary(fit_rate)$r.squared, 4),
         ". RMSE ", round(rmse, 4), " percentage points."), "",
  "## Approval model (linear probability model; 1 = approved)", "", eq(ea, "approved", 5), "",
  paste0("Rows used: ", nobs(fit_appr), ". R-squared ", round(summary(fit_appr)$r.squared, 4), "."),
  if (use_race) c("", disclosure)),
  "output/tables/model_equations.md")

# ---- Hand check: three rows, prediction worked out from the equation --------------------------------
set.seed(314)
check <- function(fit, rows, y) { X <- model.matrix(fit); i <- sample(nrow(X), 3); b <- coef(fit)
  rbindlist(lapply(i, function(k) { used <- X[k, ] != 0
    data.table(model = y, row_in_model = k, term = names(b)[used], x_value = X[k, used], estimate = b[used],
               product = X[k, used] * b[used], prediction_by_hand = sum(X[k, ] * b), prediction_by_lm = fitted(fit)[k],
               actual = model.response(model.frame(fit))[k]) })) }
ck <- rbind(check(fit_rate, rate_rows, "interest_rate"), check(fit_appr, appr_rows, "approved"))
fwrite(ck, "output/tables/model_check_rows.csv")
stopifnot(all(abs(ck$prediction_by_hand - ck$prediction_by_lm) < 1e-8))

# ---- Figures --------------------------------------------------------------------------------------
# Rate figures: each loan colored by lien position (project palette), because first and subordinate liens
# sit in different rate ranges. Approval figure: approved and denied colored with fixed_colors$outcome.
lien_short <- function(x) short_name("lien_status", x)
fr <- data.table(predicted = pr, actual = yr, residual = residuals(fit_rate),
                 lien = lien_short(model.frame(fit_rate)$lien_status))
fr_in_order <- copy(fr)                               # kept in model order for the 200-loan sample below
fr <- fr[sample(.N)]                                   # random drawing order so neither lien hides the other (seed 314 above)
n_lien <- fr[, .N, by = lien][order(lien)]
lien_lab <- setNames(sprintf("%s (n = %s)", n_lien$lien, format(n_lien$N, big.mark = ",")), n_lien$lien)
lien_scale <- scale_colour_manual(values = pal("lien_status"), labels = lien_lab, name = NULL,
                                  guide = guide_legend(override.aes = list(alpha = 1, size = 2.5)))

p1 <- ggplot(fr, aes(predicted, actual, colour = lien)) +
  geom_point(alpha = 0.2, size = 0.7, stroke = 0) +
  geom_abline(slope = 1, intercept = 0, colour = fixed_colors$text, linewidth = 0.6, linetype = "dashed") +
  lien_scale + coord_cartesian(xlim = c(2, 11), ylim = c(0, 16)) +
  labs(title = "Interest-rate model: predicted against actual rate",
       subtitle = sprintf("%s originated loans; dashed line = perfect prediction", format(nrow(fr), big.mark = ",")),
       x = "Predicted interest rate (%)", y = "Actual interest rate (%)")
save_figure(p1, "fig_model_rate_pred_vs_actual", height = 5)

p2 <- ggplot(fr, aes(predicted, residual, colour = lien)) +
  geom_point(alpha = 0.2, size = 0.7, stroke = 0) +
  geom_hline(yintercept = 0, colour = fixed_colors$text, linewidth = 0.6, linetype = "dashed") +
  lien_scale +
  labs(title = "Interest-rate model: prediction errors against predicted rate",
       subtitle = sprintf("%s originated loans; error = actual minus predicted; dashed line = no error", format(nrow(fr), big.mark = ",")),
       x = "Predicted interest rate (%)", y = "Prediction error (percentage points)")
save_figure(p2, "fig_model_rate_residuals", height = 5)

# Companion view (Austin, 2026-12-07): a random sample of 200 loans, each error drawn as a line from the
# perfect-prediction line to the loan's dot, so single errors are easy to see. The full figure above stays.
set.seed(314)
fs <- fr_in_order[sample(.N, 200)]
p2b <- ggplot(fs, aes(predicted, actual, colour = lien)) +
  geom_abline(slope = 1, intercept = 0, colour = fixed_colors$text, linewidth = 0.6, linetype = "dashed") +
  geom_segment(aes(xend = predicted, yend = predicted), linewidth = 0.4, alpha = 0.6) +
  geom_point(size = 1.8) +
  scale_colour_manual(values = pal("lien_status"), name = NULL) +
  labs(title = "Interest-rate model: how far each loan lands from its prediction",
       subtitle = sprintf("Random sample of 200 of the %s loans (seed 314); vertical line = prediction error", format(nrow(fr), big.mark = ",")),
       x = "Predicted interest rate (%)", y = "Actual interest rate (%)",
       caption = sprintf("Average size of error: %.2f percentage points in this sample, %.2f across all %s loans.",
                         mean(abs(fs$actual - fs$predicted)), mean(abs(fr$actual - fr$predicted)), format(nrow(fr), big.mark = ",")))
save_figure(p2b, "fig_model_rate_sample_errors", height = 5)

fa <- data.table(prob = pa, actual = factor(ya, 0:1, c("Denied", "Approved")))
n_out <- fa[, .(n = .N, above1 = sum(prob > 1)), by = actual]
# The counts printed on the figure are saved too, so the report text that quotes them has a source table.
fwrite(n_out[, .(actual, applications = n, predicted_above_1 = above1)], "output/tables/model_approval_above_one.csv")
strip_lab <- setNames(sprintf("Actually %s (n = %s; %s predicted above 1)", tolower(n_out$actual),
                              format(n_out$n, big.mark = ",", trim = TRUE), format(n_out$above1, big.mark = ",", trim = TRUE)), n_out$actual)
p3 <- ggplot(fa, aes(prob, fill = actual)) +
  annotate("rect", xmin = 1, xmax = Inf, ymin = -Inf, ymax = Inf, fill = fixed_colors$diverging$missing, alpha = 0.5) +
  geom_histogram(binwidth = 0.02, boundary = 0, colour = "white", linewidth = 0.1) +
  geom_vline(xintercept = 0.5, linetype = "dashed", colour = fixed_colors$text) +
  annotate("text", x = 0.5, y = Inf, label = "  0.5 cutoff", hjust = 0, vjust = 1.5, size = 3, colour = fixed_colors$text) +
  annotate("text", x = 1, y = Inf, label = "  above 1:\n  not a\n  possible probability", hjust = 0, vjust = 1.3, size = 2.7, colour = "#555555") +
  facet_wrap(~actual, ncol = 1, scales = "free_y", labeller = as_labeller(strip_lab)) +
  scale_fill_manual(values = c(Denied = fixed_colors$outcome$denied, Approved = fixed_colors$outcome$approved), guide = "none") +
  scale_y_continuous(labels = function(x) format(x, big.mark = ",")) +
  labs(title = "Approval model: predicted probability of approval",
       subtitle = sprintf("%s decided applications, split by what actually happened", format(nrow(fa), big.mark = ",")),
       x = "Predicted probability of approval", y = "Applications",
       caption = if (use_race) "Model includes applicant race (instructor-approved exception). Course project, not a lending tool;\nassociations only, which may reflect variables the data lack, such as credit score." else NULL)
save_figure(p3, "fig_model_approval_pred_prob", height = 5.2)

# ---- Prompt 8.4: predictions for three cases Austin chose (2026-12-07: A, C, E) ---------------------
lv <- function(v, x) factor(x, levels = levels(m[[v]]))
conv <- "Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA)"
cases <- data.table(
  case = c("A: first-time buyer", "C: home-equity line for a renovation", "E: stretched FHA buyer"),
  lien_status = lv("lien_status", c("Secured by a first lien", "Secured by a subordinate lien", "Secured by a first lien")),
  loan_purpose = lv("loan_purpose", c("Home purchase", "Home improvement", "Home purchase")),
  open_end_line_of_credit = lv("open_end_line_of_credit", c("Not an open-end line of credit", "Open-end line of credit", "Not an open-end line of credit")),
  loan_type = lv("loan_type", c(conv, conv, "Federal Housing Administration insured (FHA)")),
  loan_term = c(360, 360, 360), loan_to_value_ratio = c(90, 60, 96.5), dti_num = c(43, 44, 55), has_coapplicant = c(0L, 0L, 0L))
stopifnot(!use_race)   # the cases carry no race value
cases[, predicted_interest_rate := predict(fit_rate, newdata = cases)]
cases[, predicted_approval_probability := predict(fit_appr, newdata = cases)]
# Flag any value outside what the model rows contain (numbers: below the smallest or above the largest; categories: never seen)
mf_r <- model.frame(fit_rate); mf_a <- model.frame(fit_appr)
outside_flag <- function(i) { out <- c()
  for (mf in list(mf_r, mf_a)) for (v in setdiff(names(mf), names(mf)[1])) { x <- cases[[v]][i]
    bad <- if (is.numeric(mf[[v]])) x < min(mf[[v]]) || x > max(mf[[v]]) else !(as.character(x) %in% as.character(mf[[v]]))
    if (bad) out <- c(out, v) }
  if (length(out)) paste("outside the data:", paste(unique(out), collapse = ", ")) else "all values inside the data" }
cases[, range_check := sapply(seq_len(.N), outside_flag)]
fwrite(cases, "output/tables/model_scenarios.csv")
# Arithmetic for case A, from the fitted equations
arith <- function(fit, i) { X <- model.matrix(delete.response(terms(fit)), cases[i], xlev = fit$xlevels); b <- coef(fit)
  used <- X[1, ] != 0; data.table(term = names(b)[used], x_value = X[1, used], estimate = b[used], product = X[1, used] * b[used]) }
aA <- rbind(cbind(model = "interest_rate", arith(fit_rate, 1)), cbind(model = "approved", arith(fit_appr, 1)))
fwrite(aA, "output/tables/model_scenario_case_A_arithmetic.csv")
stopifnot(abs(aA[model == "interest_rate", sum(product)] - cases$predicted_interest_rate[1]) < 1e-8,
          abs(aA[model == "approved", sum(product)] - cases$predicted_approval_probability[1]) < 1e-8)
print(cases); print(aA)

print(fit_tbl); print(conf)
cat("\nSaved: output/tables/model_*.csv, model_equations.md; output/figures/fig_model_*.png/.pdf\n")
