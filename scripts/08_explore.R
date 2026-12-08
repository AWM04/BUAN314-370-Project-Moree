# 08_explore.R
# Part 6, Prompt 6.2: one summary table for each sub-question in documentation/eda_plan.md.
# Prompt 6.4 (added 2026-12-07): the correlation matrix, its heat map, the pairs at 0.2 or more,
# and a comparison with the Part 2 screen.
# Numbers only: no charts and no interpretation. It reads the processed data and changes nothing in it.
# Every mean, median and percentage has its row count beside it, and any group with fewer than
# 30 rows is flagged in the column "Under 30 rows".
#
# Output: output/tables/qNN_*.csv (NN = sub-question number) and output/tables/eda_tables.md,
# which shows every table on one page.
#
# Rows used (as stated in the plan):
#   approval questions      = decided applications (approved is 0 or 1; action taken 1, 2 or 3)
#   interest-rate questions = originated loans (originated = 1) that have an interest rate
#   Rows missing the variable of a table drop out of that table only.
# Groupings used only inside these tables (approved by Austin on 2026-12-06): the publisher's
# debt-to-income categories, loan-amount quintiles, and four census tract income levels.
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then
#   source("scripts/08_explore.R")
# or from a terminal in the project folder:  Rscript scripts/08_explore.R
# Packages used: data.table, ggplot2. Nothing here is random.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open buan314-370-project-moree.Rproj, then run this again.",
       call. = FALSE)
}
library(data.table)

d <- readRDS("data/processed/hmda_clean.rds")
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)

# ---- Variable labels from the codebook -------------------------------------------------
cb <- readLines("documentation/codebook.md")
cb <- cb[grepl("^\\| [a-z_0-9]+ \\| ", cb)]
cb_name  <- trimws(sapply(strsplit(cb, "|", fixed = TRUE), `[`, 2))
cb_label <- trimws(sapply(strsplit(cb, "|", fixed = TRUE), `[`, 3))
cb_label <- sub(" \\(dictionary\\)$", "", cb_label)
cb_label <- sub(" \\(created in cleaning;.*\\)$", "", cb_label)
cb_label <- sub(" \\(assumed to be.*$", "", cb_label)
labels <- setNames(cb_label, cb_name)
lab <- function(v) paste0(unname(labels[v]), " [", v, "]")

# ---- Helpers ---------------------------------------------------------------------------
pct  <- function(x, n) round(100 * x / n, 1)
r3   <- function(x) round(x, 3)
flag <- function(n) ifelse(n < 30, "FLAG", "")
tables <- list()
save_tab <- function(t, file, title, note = NULL) {
  fwrite(t, file.path("output/tables", file))
  tables[[length(tables) + 1]] <<- list(t = t, file = file, title = title, note = note)
  cat("\n=== ", title, " (", file, ") ===\n", sep = ""); print(t, nrows = 200); if (!is.null(note)) cat("Note:", note, "\n")
}
num_summary <- function(x) {
  x <- x[!is.na(x)]
  q <- quantile(x, c(.25, .5, .75), names = FALSE)
  data.table(`Rows (n)` = length(x), Mean = r3(mean(x)), `Standard deviation` = r3(sd(x)),
             Minimum = r3(min(x)), `25th percentile` = r3(q[1]), Median = r3(q[2]),
             `75th percentile` = r3(q[3]), Maximum = r3(max(x)))
}
# approval rate for each group of one or more variables
approval_by <- function(dt, by) {
  t <- dt[, .(`Decided applications (n)` = .N, `Approved (n)` = sum(approved),
              `Approved (%)` = pct(sum(approved), .N)), keyby = by]
  t[, `Under 30 rows` := flag(`Decided applications (n)`)]
  t
}
# interest-rate summary for each group
rate_by <- function(dt, by) {
  t <- dt[, .(`Originated loans with a rate (n)` = .N, `Mean rate` = r3(mean(interest_rate)),
              `25th percentile` = r3(quantile(interest_rate, .25, names = FALSE)),
              `Median rate` = r3(median(interest_rate)),
              `75th percentile` = r3(quantile(interest_rate, .75, names = FALSE))), keyby = by]
  t[, `Under 30 rows` := flag(`Originated loans with a rate (n)`)]
  t
}
quintile_band <- function(x) {
  br <- unique(quantile(x, seq(0, 1, .2), na.rm = TRUE, names = FALSE))
  b <- cut(x, br, include.lowest = TRUE, dig.lab = 10)
  lv <- levels(b)
  levels(b) <- paste0("Q", seq_along(lv), " ", gsub(",", " to ", lv))
  b
}
rename_by <- function(t, vars) { for (v in vars) setnames(t, v, lab(v)); t }

decided <- d[!is.na(approved)]
orig    <- d[originated == 1 & !is.na(interest_rate)]
cat("Decided applications:", nrow(decided), " Originated loans with a rate:", nrow(orig),
    " (originated loans without a rate:", d[originated == 1 & is.na(interest_rate), .N], ")\n")

# ---- Q1. Interest rate on originated loans ---------------------------------------------
p99 <- quantile(orig$interest_rate, .99, names = FALSE)
p01 <- quantile(orig$interest_rate, .01, names = FALSE)
t1 <- num_summary(orig$interest_rate)
t1[, `1st percentile` := r3(p01)][, `99th percentile` := r3(p99)]
t1[, `Rows below 1st percentile (n)` := orig[interest_rate < p01, .N]]
t1[, `Rows below 1st percentile (%)` := pct(`Rows below 1st percentile (n)`, `Rows (n)`)]
t1[, `Rows above 99th percentile (n)` := orig[interest_rate > p99, .N]]
t1[, `Rows above 99th percentile (%)` := pct(`Rows above 99th percentile (n)`, `Rows (n)`)]
t1 <- cbind(Variable = lab("interest_rate"), t1)
save_tab(t1, "q01_interest_rate_distribution.csv", "Q1. Interest rate (percent), originated loans",
         paste0(d[originated == 1 & is.na(interest_rate), .N], " originated loans have no interest rate and are not in this table."))

# ---- Q2. Approval share and action taken -----------------------------------------------
t2a <- d[, .(`Rows (n)` = .N), keyby = .(action_taken)]
t2a[, `Share of all rows (%)` := pct(`Rows (n)`, nrow(d))]
t2a[, `Counted in approval target as` := fcase(action_taken %in% c("Loan originated", "Application approved but not accepted"), "approved = 1",
                                               action_taken == "Application denied", "approved = 0", default = "not used (no lender decision)")]
rename_by(t2a, "action_taken")
save_tab(t2a, "q02a_action_taken.csv", "Q2a. Action taken, all rows", paste0("Total rows: ", nrow(d)))
t2b <- decided[, .(`Rows (n)` = .N), keyby = .(approved)]
t2b[, `Share of decided applications (%)` := pct(`Rows (n)`, nrow(decided))]
rename_by(t2b, "approved")
save_tab(t2b, "q02b_approval_share.csv", "Q2b. Approved vs denied, decided applications",
         paste0("Decided applications: ", nrow(decided)))

# ---- Q3. Spread of the drivers (decided applications) ----------------------------------
cat_share <- function(v) {
  t <- decided[, .(`Decided applications (n)` = .N), keyby = c(v)]
  t[, `Share (%)` := pct(`Decided applications (n)`, nrow(decided))]
  t[, `Under 30 rows` := flag(`Decided applications (n)`)]
  setnames(t, v, "Category"); cbind(Variable = lab(v), t)
}
t3a <- rbindlist(lapply(c("loan_type", "loan_purpose", "lien_status", "debt_to_income_ratio"), cat_share))
t3a[, Category := as.character(Category)][is.na(Category), Category := "(missing)"]
save_tab(t3a, "q03a_driver_categories.csv", "Q3a. Loan type, purpose, lien position and debt-to-income categories, decided applications",
         paste0("Decided applications: ", nrow(decided), ". Shares use all decided applications, so a missing row is its own category."))
t3b <- rbind(cbind(Variable = lab("loan_amount"), num_summary(decided$loan_amount),
                   `Missing (n)` = decided[is.na(loan_amount), .N],
                   `Above $10,000,000 (n)` = decided[loan_amount > 1e7, .N]),
             cbind(Variable = lab("dti_num"), num_summary(decided$dti_num),
                   `Missing (n)` = decided[is.na(dti_num), .N], `Above $10,000,000 (n)` = NA))
save_tab(t3b, "q03b_loan_amount_and_dti.csv", "Q3b. Loan amount (US dollars) and debt-to-income as a number (percent), decided applications",
         "dti_num uses 15, 25, 33, 55 and 65 for the range categories (cleaning plan step 15), so its spread is partly set by those choices.")

# ---- Q4. Approval rate by loan type, purpose, lien -------------------------------------
stack_groups <- function(fun, dt, vars) rbindlist(lapply(vars, function(v) {
  t <- fun(dt, v); setnames(t, v, "Group"); t[, Group := as.character(Group)]; cbind(Variable = lab(v), t) }))
t4 <- stack_groups(approval_by, decided, c("loan_type", "loan_purpose", "lien_status"))
save_tab(t4, "q04_approval_by_type_purpose_lien.csv", "Q4. Approval rate by loan type, loan purpose and lien position",
         paste0("Decided applications: ", nrow(decided)))

# ---- Q5. Interest rate by loan type, purpose, lien -------------------------------------
t5 <- stack_groups(rate_by, orig, c("loan_type", "loan_purpose", "lien_status"))
save_tab(t5, "q05_rate_by_type_purpose_lien.csv", "Q5. Interest rate (percent) by loan type, loan purpose and lien position",
         paste0("Originated loans with a rate: ", nrow(orig)))

# ---- Q6. Interest rate and loan amount -------------------------------------------------
orig[, loan_amount_quintile := quintile_band(loan_amount)]
c6 <- orig[!is.na(loan_amount), .(n = .N, r = cor(interest_rate, loan_amount), rl = cor(interest_rate, log10(loan_amount)))]
t6a <- data.table(Pair = paste(lab("interest_rate"), "with", lab("loan_amount")),
                  `Rows (n)` = c6$n, `Correlation (Pearson)` = r3(c6$r), `Correlation with log10 of loan amount` = r3(c6$rl))
save_tab(t6a, "q06a_rate_loan_amount_correlation.csv", "Q6a. Correlation of interest rate and loan amount, originated loans")
t6b <- rate_by(orig, "loan_amount_quintile")
setnames(t6b, "loan_amount_quintile", paste0(lab("loan_amount"), ", quintile of originated loans (US dollars)"))
save_tab(t6b, "q06b_rate_by_loan_amount_quintile.csv", "Q6b. Interest rate (percent) by loan-amount quintile, originated loans")

# ---- Q7. Interest rate and debt-to-income ----------------------------------------------
c7 <- orig[!is.na(dti_num), .(n = .N, r = cor(interest_rate, dti_num))]
t7a <- data.table(Pair = paste(lab("interest_rate"), "with", lab("dti_num")),
                  `Rows (n)` = c7$n, `Correlation (Pearson)` = r3(c7$r))
save_tab(t7a, "q07a_rate_dti_correlation.csv", "Q7a. Correlation of interest rate and debt-to-income (number), originated loans",
         paste0(orig[is.na(dti_num), .N], " originated loans with a rate have no debt-to-income value."))
t7b <- rate_by(orig, "debt_to_income_ratio")
t7b[, debt_to_income_ratio := as.character(debt_to_income_ratio)][is.na(debt_to_income_ratio), debt_to_income_ratio := "(missing)"]
rename_by(t7b, "debt_to_income_ratio")
save_tab(t7b, "q07b_rate_by_dti_category.csv", "Q7b. Interest rate (percent) by debt-to-income category, originated loans")

# ---- Q8. Approval rate across debt-to-income and loan amount ---------------------------
t8a <- approval_by(decided, "debt_to_income_ratio")
t8a[, debt_to_income_ratio := as.character(debt_to_income_ratio)][is.na(debt_to_income_ratio), debt_to_income_ratio := "(missing)"]
rename_by(t8a, "debt_to_income_ratio")
save_tab(t8a, "q08a_approval_by_dti_category.csv", "Q8a. Approval rate by debt-to-income category, decided applications")
decided[, loan_amount_quintile := quintile_band(loan_amount)]
t8b <- approval_by(decided, "loan_amount_quintile")
setnames(t8b, "loan_amount_quintile", paste0(lab("loan_amount"), ", quintile of decided applications (US dollars)"))
save_tab(t8b, "q08b_approval_by_loan_amount_quintile.csv", "Q8b. Approval rate by loan-amount quintile, decided applications",
         "These quintiles are cut from decided applications, so their dollar limits differ from the quintiles of originated loans in Q6 and Q10.")

# ---- Q9. Debt-to-income and approval within each loan type -----------------------------
t9 <- approval_by(decided[!is.na(debt_to_income_ratio)], c("loan_type", "debt_to_income_ratio"))
rename_by(t9, c("loan_type", "debt_to_income_ratio"))
save_tab(t9, "q09_approval_by_dti_within_loan_type.csv", "Q9. Approval rate by debt-to-income category within each loan type",
         paste0("Decided applications with a debt-to-income category: ", decided[!is.na(debt_to_income_ratio), .N],
                ". Groups with fewer than 30 rows: ", t9[`Under 30 rows` == "FLAG", .N], " of ", nrow(t9), "."))

# ---- Q10. Loan amount and rate within lien position and within loan purpose ------------
t10a <- rate_by(orig, c("lien_status", "loan_amount_quintile"))
rename_by(t10a, "lien_status"); setnames(t10a, "loan_amount_quintile", paste0(lab("loan_amount"), ", quintile of originated loans (US dollars)"))
save_tab(t10a, "q10a_rate_by_loan_amount_within_lien.csv", "Q10a. Interest rate (percent) by loan-amount quintile within each lien position",
         paste0("Quintiles are the same ones as in Q6 (all originated loans with a rate). Groups with fewer than 30 rows: ", t10a[`Under 30 rows` == "FLAG", .N], "."))
t10b <- rate_by(orig, c("loan_purpose", "loan_amount_quintile"))
rename_by(t10b, "loan_purpose"); setnames(t10b, "loan_amount_quintile", paste0(lab("loan_amount"), ", quintile of originated loans (US dollars)"))
save_tab(t10b, "q10b_rate_by_loan_amount_within_purpose.csv", "Q10b. Interest rate (percent) by loan-amount quintile within each loan purpose",
         paste0("Groups with fewer than 30 rows: ", t10b[`Under 30 rows` == "FLAG", .N], " of ", nrow(t10b), "."))

# ---- Q11. Census tract income level ----------------------------------------------------
tract_level <- function(p) fcase(p < 50, "1 Low (under 50%)", p < 80, "2 Moderate (50% to under 80%)",
                                 p < 120, "3 Middle (80% to under 120%)", p >= 120, "4 Upper (120% or more)",
                                 default = "(missing)")
decided[, tract_income_level := tract_level(tract_to_msa_income_percentage)]
orig[,    tract_income_level := tract_level(tract_to_msa_income_percentage)]
d_tr <- d[, .(tract_income_level = tract_level(tract_to_msa_income_percentage[1])), by = census_tract]
t11 <- merge(d_tr[, .(`Census tracts (n)` = .N), keyby = tract_income_level],
             approval_by(decided, "tract_income_level"), by = "tract_income_level", all = TRUE)
t11 <- merge(t11, rate_by(orig, "tract_income_level")[, -"Under 30 rows"], by = "tract_income_level", all = TRUE)
setnames(t11, "tract_income_level", paste0(lab("tract_to_msa_income_percentage"), ", level"))
save_tab(t11, "q11_by_tract_income_level.csv", "Q11. Approval rate and interest rate by census tract income level",
         "Under 30 rows refers to decided applications. Tract counts use the distinct census_tract values in all rows; the census_tract value NA counts as one.")

# ---- Q12. Missing and unusual values ---------------------------------------------------
miss_vars <- c("interest_rate", "loan_amount", "debt_to_income_ratio", "dti_num", "loan_to_value_ratio",
               "income", "property_value", "loan_term", "tract_to_msa_income_percentage")
t12a <- rbindlist(lapply(miss_vars, function(v) data.table(
  Variable = lab(v),
  `Decided applications (n)` = nrow(decided), `Missing among decided (n)` = sum(is.na(decided[[v]])),
  `Missing among decided (%)` = pct(sum(is.na(decided[[v]])), nrow(decided)),
  `Originated loans (n)` = d[originated == 1, .N], `Missing among originated (n)` = sum(is.na(d[originated == 1][[v]])),
  `Missing among originated (%)` = pct(sum(is.na(d[originated == 1][[v]])), d[originated == 1, .N]))))
save_tab(t12a, "q12a_missing_by_variable.csv", "Q12a. Missing values by variable, decided applications and originated loans")

groups12 <- list(
  "All rows"                                         = quote(rep(TRUE, .N)),
  "Complete case = 1 (all model variables present)"  = quote(complete_case == 1),
  "Complete case = 0"                                = quote(complete_case == 0),
  "Debt-to-income present"                           = quote(!is.na(dti_num)),
  "Debt-to-income missing"                           = quote(is.na(dti_num)),
  "Exempt reporter = 1"                              = quote(exempt_reporter == 1),
  "Exempt reporter = 0"                              = quote(exempt_reporter == 0),
  "Duplicate row = 1"                                = quote(duplicate_row == 1),
  "Duplicate row = 0"                                = quote(duplicate_row == 0),
  "LTV above 150 in raw file = 1"                    = quote(ltv_implausible == 1),
  "Income at or below 0 in raw file = 1"             = quote(income_nonpositive == 1),
  "Loan amount above $10,000,000 = 1"                = quote(loan_over_10m == 1))
t12b <- rbindlist(lapply(names(groups12), function(g) {
  a <- decided[eval(groups12[[g]])]; r <- orig[eval(groups12[[g]])]
  data.table(`Rows` = g, `Decided applications (n)` = nrow(a), `Approved (%)` = if (nrow(a)) pct(sum(a$approved), nrow(a)) else NA_real_,
             `Originated loans with a rate (n)` = nrow(r), `Median rate` = if (nrow(r)) r3(median(r$interest_rate)) else NA_real_,
             `Mean rate` = if (nrow(r)) r3(mean(r$interest_rate)) else NA_real_,
             `Under 30 rows` = paste0(if (nrow(a) < 30) "FLAG (decided) " else "", if (nrow(r) < 30) "FLAG (originated)" else ""))
}))
save_tab(t12b, "q12b_results_with_and_without_flagged_rows.csv", "Q12b. Approval rate and interest rate with and without missing or flagged rows",
         "complete_case is defined for decided applications only; flags are from the cleaning plan (codebook, 'Variables created or changed by cleaning').")

# ---- Prompt 6.4. Correlation matrix of the numeric variables ---------------------------
# Every numeric column of the processed data, including the 0/1 variables (targets and flags).
# ffiec_msa_md_median_family_income is left out because it has one value in every row, so it
# cannot correlate with anything. Each cell uses the rows where both variables are present
# (pairwise). Interest rate is taken for originated loans only (the regression target), and
# approved exists only for decided applications, as everywhere in this project.
library(ggplot2)
dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)
pl <- fread("documentation/plot_labels.csv")
num_vars <- names(d)[sapply(d, is.numeric)]
constant <- num_vars[sapply(num_vars, function(v) uniqueN(na.omit(d[[v]])) < 2)]
cm_vars <- intersect(pl$variable, setdiff(num_vars, constant))       # order from plot_labels.csv
stopifnot(setequal(cm_vars, setdiff(num_vars, constant)))
M <- as.data.frame(d[, ..cm_vars])
M$interest_rate[d$originated != 1] <- NA
present <- !is.na(as.matrix(M))
cnt <- crossprod(present)                                             # rows behind each cell
R <- suppressWarnings(cor(M, use = "pairwise.complete.obs"))
R[cnt < 30] <- NA                                                     # too few rows to report
short <- setNames(paste0(pl$short_label, ifelse(pl$after_decision == "yes", " *", "")), pl$variable)[cm_vars]

t_cm <- data.table(Variable = cm_vars, Label = sapply(cm_vars, function(v) labels[[v]]), round(R, 3))
save_tab(t_cm, "corr_matrix.csv", "6.4a. Correlation matrix (Pearson), all numeric variables",
         paste0(length(cm_vars), " variables; ", constant, " left out (one value in every row). NA = no variation in the shared rows or fewer than 30 shared rows. Rows behind each cell: output/tables/corr_pair_counts.csv"))
t_cnt <- data.table(Variable = cm_vars, cnt)
fwrite(t_cnt, "output/tables/corr_pair_counts.csv")
off <- cnt[upper.tri(cnt) & !is.na(R)]                               # cells that show a value
cat("Rows behind a reported cell: from", min(off), "to", max(off), "; cells with n/a:", sum(is.na(R[upper.tri(R)])), "\n")

ut <- which(upper.tri(R), arr.ind = TRUE)
pairs <- data.table(v1 = cm_vars[ut[, 1]], v2 = cm_vars[ut[, 2]], r = R[ut], n = cnt[ut])
pairs <- pairs[!is.na(r) & abs(r) >= 0.2][order(-abs(r))]
t_pairs <- pairs[, .(`Variable 1` = lab(v1), `Variable 2` = lab(v2), `Correlation (Pearson)` = round(r, 3),
                     `Rows (n)` = n,
                     `Recorded at or after the decision` = ifelse(pl[match(v1, variable), after_decision] == "yes" |
                                                                  pl[match(v2, variable), after_decision] == "yes", "yes", ""),
                     `Involves a target` = ifelse(v1 %in% c("interest_rate", "approved") | v2 %in% c("interest_rate", "approved"), "yes", ""))]
save_tab(t_pairs, "corr_pairs_02.csv", "6.4b. Pairs with a correlation of 0.2 or more in absolute value, strongest first",
         paste0(nrow(t_pairs), " pairs. Variables recorded at or after the decision may never be used as predictors (CLAUDE.md)."))
for (tg in c("interest_rate", "approved")) {
  x <- pairs[v1 == tg | v2 == tg][, other := ifelse(v1 == tg, v2, v1)]
  cat("Strongest with", tg, ":", paste0(x$other[1:min(3, nrow(x))], " (", round(x$r[1:min(3, nrow(x))], 3), ")", collapse = ", "), "\n")
}

# Heat map of all 31 variables. Kept for the appendix and for checking; the report version
# (fewer variables, lower triangle, finding title) is made by scripts/10_figures.R (Prompt 7.3, 2026-12-07).
hm <- data.table(x = factor(rep(short, each = length(cm_vars)), levels = short),
                 y = factor(rep(short, times = length(cm_vars)), levels = rev(short)),
                 r = as.vector(R))
hm[, txt := ifelse(is.na(r), "n/a", sprintf("%.2f", r))]
p_hm <- ggplot(hm, aes(x, y, fill = r)) +
  geom_tile(colour = "white", linewidth = 0.3) +
  geom_text(aes(label = txt, colour = abs(r) > 0.6), size = 2.1, show.legend = FALSE) +
  scale_colour_manual(values = c(`TRUE` = "white", `FALSE` = "grey15"), na.value = "grey40") +
  scale_fill_gradient2(low = "#2166ac", mid = "white", high = "#b2182b", midpoint = 0,
                       limits = c(-1, 1), na.value = "grey85", name = "Correlation") +
  labs(title = "Correlations among all 31 numeric variables, San Diego County HMDA 2024 (appendix version)",
       subtitle = paste0("Pearson correlation, rows where both variables are present (", format(min(off), big.mark = ","),
                         " to ", format(max(off), big.mark = ","), " rows per cell). Interest rate: originated loans only. ",
                         "Approved: decided applications only."),
       caption = paste0("* recorded at or after the lending decision; never used as a predictor. n/a: no variation in the shared rows or fewer than 30 shared rows.\n",
                        "Correlation shows only how two variables move together, not that one changes the other. Source: data/processed/hmda_clean.rds; scripts/08_explore.R."),
       x = NULL, y = NULL) +
  theme_minimal(base_size = 9) +
  theme(axis.text.x = element_text(angle = 50, hjust = 1), panel.grid = element_blank(),
        plot.title.position = "plot", plot.caption = element_text(hjust = 0))
ggsave("output/figures/corr_heatmap_all.png", p_hm, width = 13, height = 12, dpi = 300, bg = "white", device = ragg::agg_png)  # ragg named (Part 9)
ggsave("output/figures/corr_heatmap_all.pdf", p_hm, width = 13, height = 12, bg = "white")
cat("Saved output/figures/corr_heatmap_all.png and .pdf\n")

# Comparison with the Part 2 screen (Prompt 2.3, run in Python before cleaning; values from documentation/proposal.md)
eta <- function(y, g) { ok <- !is.na(y) & !is.na(g); y <- y[ok]; g <- as.factor(as.character(g[ok]))
  sqrt(sum((ave(y, g) - mean(y))^2) / sum((y - mean(y))^2)) }
ir_o <- M$interest_rate
raw <- fread("data/raw/county_06073.csv", colClasses = "character",
             select = c("action_taken", "interest_rate", "loan_amount", "loan_term", "loan_to_value_ratio"))
rnum <- function(x) suppressWarnings(as.numeric(x))
raw_ir <- ifelse(raw$action_taken == "1", rnum(raw$interest_rate), NA)
raw_ap <- ifelse(raw$action_taken %in% c("1", "2"), 1, ifelse(raw$action_taken == "3", 0, NA))
part2 <- data.table(
  item = c("Lien status", "Loan purpose", "Open-end line of credit", "Loan type", "Debt-to-income ratio", "Loan amount",
           "Loan term", "Applicant age (band midpoints)", "Loan-to-value ratio", "Business purpose", "Occupancy type",
           "Applicant sex", "Has a co-applicant", "Race (derived_race)"),
  var  = c("lien_status", "loan_purpose", "open_end_line_of_credit", "loan_type", "dti_num", "loan_amount", "loan_term",
           "applicant_age", "loan_to_value_ratio", "business_or_commercial_purpose", "occupancy_type", "applicant_sex",
           "has_coapplicant", "derived_race"),
  p2_rate = c(0.61, 0.54, 0.48, 0.38, -0.04, -0.30, -0.29, 0.19, -0.18, 0.15, 0.14, 0.14, 0.12, 0.08),
  p2_appr = c(0.23, 0.28, 0.15, 0.08, -0.32, 0.15, 0.02, -0.10, 0.10, 0.03, 0.02, 0.10, 0.12, 0.06))
part2[, measure := ifelse(var %in% cm_vars & var != "has_coapplicant", "Pearson", "Correlation ratio (0 to 1)")]
part2[, now_rate := mapply(function(v, m) if (m == "Pearson") cor(ir_o, d[[v]], use = "p") else eta(ir_o, d[[v]]), var, measure)]
part2[, now_appr := mapply(function(v, m) if (m == "Pearson") cor(d$approved, d[[v]], use = "p") else eta(d$approved, d[[v]]), var, measure)]
part2[, raw_rate := sapply(var, function(v) if (v %in% names(raw)) cor(raw_ir, rnum(raw[[v]]), use = "p") else NA_real_)]
part2[, raw_appr := sapply(var, function(v) if (v %in% names(raw)) cor(raw_ap, rnum(raw[[v]]), use = "p") else NA_real_)]
keep <- d$loan_amount <= 1e7
la_rate <- cor(ir_o[keep], d$loan_amount[keep], use = "p"); la_appr <- cor(d$approved[keep], d$loan_amount[keep], use = "p")
part2[, changed := ifelse(abs(now_rate - p2_rate) > 0.05 | abs(now_appr - p2_appr) > 0.05, "yes", "")]
part2[, explanation := fcase(
  var == "loan_amount", sprintf("No cleaning step changed it: the raw file gives %.3f and %.3f. The cleaned matrix keeps the 57 loans above $10,000,000 (cleaning step 11, kept and flagged). Without them: %.3f and %.3f, within 0.05 of Part 2, so the Part 2 screen most likely left those loans out (its exact rule was not recorded).", raw_rate, raw_appr, la_rate, la_appr),
  var == "applicant_age", "Not the same measure: Part 2 turned the age bands into midpoints; cleaning step 19c decided against a numeric age, so the bands are compared with the correlation ratio here.",
  changed == "yes", "UNDOCUMENTED: change not traced to a cleaning step",
  default = "")]
t_cmp <- part2[, .(Variable = item, `Measure now` = measure,
                   `Part 2: with interest rate` = p2_rate, `Now: with interest rate` = round(now_rate, 3),
                   `Part 2: with approved` = p2_appr, `Now: with approved` = round(now_appr, 3),
                   `Raw file in R: with interest rate` = round(raw_rate, 3), `Raw file in R: with approved` = round(raw_appr, 3),
                   `Changed by more than 0.05` = changed, `Cleaning step responsible` = explanation)]
save_tab(t_cmp, "corr_compare_part2.csv", "6.4c. Correlations with the two targets: Part 2 screen vs cleaned data",
         paste0("Now: interest rate uses ", sum(!is.na(ir_o)), " originated loans with a rate; approved uses ", nrow(decided),
                " decided applications; each value uses the rows where the other variable is present. Variables with more than two categories use the correlation ratio, as in Part 2. Raw-file columns: numeric columns only, converted to numbers with no other cleaning."))

# ---- One page with every table ---------------------------------------------------------
md <- c("# Part 6 exploration tables", "",
        "Made by scripts/08_explore.R from data/processed/hmda_clean.rds. Numbers only, no interpretation.",
        paste0("Decided applications: ", format(nrow(decided), big.mark = ","), ". Originated loans with a rate: ",
               format(nrow(orig), big.mark = ","), ". FLAG = fewer than 30 rows."), "")
for (x in tables) {
  t <- copy(x$t); t[] <- lapply(t, function(c) { c <- as.character(c); c[is.na(c)] <- ""; c })
  md <- c(md, paste0("## ", x$title), "", paste0("File: output/tables/", x$file), "",
          paste0("| ", paste(names(t), collapse = " | "), " |"),
          paste0("|", paste(rep(" --- |", ncol(t)), collapse = "")),
          apply(t, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")), "",
          if (!is.null(x$note)) c(paste0("Note: ", x$note), "") else NULL)
}
writeLines(md, "output/tables/eda_tables.md")
cat("\nSaved", length(tables), "tables in output/tables and the combined page output/tables/eda_tables.md\n")
