# 03_count_cleaning_options.R
# Prompt 5.2: counts behind each option in documentation/cleaning_plan.md.
# Read-only: it reads data/raw and prints counts. It changes nothing and saves no data.
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then
#   source("scripts/03_count_cleaning_options.R")
# or from a terminal in the project folder:
#   Rscript scripts/03_count_cleaning_options.R
# Packages used: data.table. Nothing here is random.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open ",
       "buan314-370-project-moree.Rproj in the project folder, then run this again.",
       call. = FALSE)
}
library(data.table)
h <- fread("data/raw/county_06073.csv", colClasses = "character", na.strings = NULL)
num <- function(x) suppressWarnings(as.numeric(x))
say <- function(label, k) cat(sprintf("%-70s %s\n", label, format(k, big.mark = ",")))

decided    <- h$action_taken %in% c("1", "2", "3")
originated <- h$action_taken == "1"
say("All rows", nrow(h))
say("Decided applications (action_taken 1, 2, 3)", sum(decided))
say("  approved (1 or 2)", sum(h$action_taken %in% c("1", "2")))
say("  denied (3)", sum(h$action_taken == "3"))
say("No lender decision (action_taken 4-8)", sum(!decided))
say("Originated loans (action_taken 1)", sum(originated))
ir <- num(h$interest_rate)
say("  originated with an interest rate above 0", sum(originated & ir > 0, na.rm = TRUE))
say("  originated with interest_rate Exempt", sum(originated & h$interest_rate == "Exempt"))
say("  originated with interest_rate NA", sum(originated & h$interest_rate == "NA"))

cat("\n-- Step: duplicates --\n")
say("Extra copies of identical rows", sum(duplicated(h)))
say("  of which decided", sum(duplicated(h) & decided))
say("  of which originated", sum(duplicated(h) & originated))

cat("\n-- Step: Exempt --\n")
numeric_cols <- c("loan_to_value_ratio", "interest_rate", "rate_spread", "total_loan_costs",
  "total_points_and_fees", "origination_charges", "discount_points", "lender_credits", "loan_term",
  "prepayment_penalty_term", "intro_rate_period", "property_value", "multifamily_affordable_units")
any_exempt <- Reduce(`|`, lapply(c(numeric_cols, "debt_to_income_ratio"), function(cn) h[[cn]] == "Exempt"))
say("Rows with Exempt in any numeric column or debt_to_income_ratio", sum(any_exempt))
say("  of which decided", sum(any_exempt & decided))
say("  of which originated", sum(any_exempt & originated))
code_cols <- c("reverse_mortgage", "open-end_line_of_credit", "business_or_commercial_purpose",
  "negative_amortization", "interest_only_payment", "balloon_payment", "other_nonamortizing_features",
  "manufactured_home_secured_property_type", "manufactured_home_land_property_interest",
  "applicant_credit_score_type", "co-applicant_credit_score_type", "submission_of_application",
  "initially_payable_to_institution", "aus-1", "denial_reason-1")
any_1111 <- Reduce(`|`, lapply(code_cols, function(cn) h[[cn]] == "1111"))
say("Rows with code 1111 (Exempt) in any coded column", sum(any_1111))
say("Rows with Exempt text or 1111 code anywhere above", sum(any_1111 | any_exempt))

cat("\n-- Step: discount points / lender credits blank --\n")
say("discount_points blank (none paid, per FIG p. 80)", sum(h$discount_points == ""))
say("lender_credits blank (none provided, per FIG p. 81)", sum(h$lender_credits == ""))

cat("\n-- Step: implausible values --\n")
ltv <- num(h$loan_to_value_ratio)
say("loan_to_value_ratio > 150: all rows", sum(ltv > 150, na.rm = TRUE))
say("  decided", sum(ltv > 150 & decided, na.rm = TRUE))
say("  originated", sum(ltv > 150 & originated, na.rm = TRUE))
inc <- num(h$income)
say("income <= 0: all rows", sum(inc <= 0, na.rm = TRUE))
say("  decided", sum(inc <= 0 & decided, na.rm = TRUE))
say("  originated", sum(inc <= 0 & originated, na.rm = TRUE))
say("income < 0: all rows", sum(inc < 0, na.rm = TRUE))
pv <- num(h$property_value)
say("property_value == 2147483647", sum(pv == 2147483647, na.rm = TRUE))
say("interest_rate == 0: all rows", sum(ir == 0, na.rm = TRUE))
say("  originated", sum(ir == 0 & originated, na.rm = TRUE))
la <- num(h$loan_amount)
say("loan_amount above $100,000,000", sum(la > 1e8))
say("loan_amount above $10,000,000", sum(la > 1e7))
say("  of which total_units 5 or more", sum(la > 1e7 & !(h$total_units %in% c("1", "2", "3", "4"))))

cat("\n-- Step: census fields --\n")
say("Rows with census_tract NA and census columns 0", sum(h$census_tract == "NA" & h$tract_population == "0"))
say("  decided", sum(h$census_tract == "NA" & h$tract_population == "0" & decided))
say("Rows with state_code NA", sum(h$state_code == "NA"))

cat("\n-- Step: debt-to-income --\n")
print(table(h$debt_to_income_ratio[decided]))
say("Decided rows with DTI NA or Exempt", sum(decided & h$debt_to_income_ratio %in% c("NA", "Exempt")))

cat("\n-- Step: special age codes --\n")
say("applicant_age 8888 (not applicable)", sum(h$applicant_age == "8888"))
say("co-applicant_age 9999 (no co-applicant)", sum(h$`co-applicant_age` == "9999"))
say("co-applicant_age 8888 (not applicable)", sum(h$`co-applicant_age` == "8888"))

cat("\n-- New variables --\n")
say("Has a co-applicant (co-applicant_sex not 5)", sum(h$`co-applicant_sex` != "5"))
say("No co-applicant (co-applicant_sex 5)", sum(h$`co-applicant_sex` == "5"))
say("co-applicant_sex 5 vs co-applicant_age 9999 disagree", sum((h$`co-applicant_sex` == "5") != (h$`co-applicant_age` == "9999")))

cat("\n-- Renaming --\n")
hy <- grep("-", names(h), value = TRUE)
say("Column names containing a hyphen", length(hy))
print(hy)

cat("\n-- 'Drop every row with any missing value' (the gotcha) --\n")
miss_any <- function(cols) Reduce(`|`, lapply(cols, function(cn) h[[cn]] %in% c("", "NA", "Exempt")))
say("Rows with a blank/NA/Exempt in ANY of the 99 columns", sum(miss_any(names(h))))
key <- c("interest_rate", "loan_amount", "loan_to_value_ratio", "debt_to_income_ratio", "income",
         "property_value", "loan_term")
say("Decided rows missing any of: rate, amount, LTV, DTI, income, value, term (rate is blank on every denial)",
    sum(decided & miss_any(key)))
key2 <- setdiff(key, "interest_rate")
say("Decided rows missing any of: amount, LTV, DTI, income, value, term", sum(decided & miss_any(key2)))
say("  of which denied", sum(decided & miss_any(key2) & h$action_taken == "3"))
say("  of which approved", sum(decided & miss_any(key2) & h$action_taken != "3"))
