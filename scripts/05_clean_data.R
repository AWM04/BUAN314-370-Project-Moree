# 05_clean_data.R
# Prompt 5.3: carry out the cleaning plan Austin approved (documentation/cleaning_plan.md,
# "Decision log"), and write the processed data to data/processed.
#
# It reads data/raw/county_06073.csv and never changes it. It applies only the approved
# steps. After every step it prints the rows before and after, checks the count against
# the number the plan predicted, and stops with a message if they differ.
# It writes:
#   data/processed/hmda_clean.rds   the processed data with R types (numbers, categories)
#   data/processed/hmda_clean.csv   the same data as plain text (about 139 MB; not on GitHub)
#   data/processed/hmda_clean_preview.csv   the first 300 rows, small enough to read on GitHub
#   documentation/cleaning_report.csv   one line per step (used for the wrangling log)
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then
#   source("scripts/05_clean_data.R")
# or from a terminal in the project folder:
#   Rscript scripts/05_clean_data.R
# Packages used: data.table. Nothing here is random.
#
# Order: the steps run in plan order, except that steps 5 (Exempt) and 7 (blank discount
# points and lender credits) run before step 4 (convert to numbers), because they act on
# the text values "Exempt" and blank, which no longer exist once a column is a number.
# Step 6 (code 1111 labelled "Exempt") is carried out inside step 17 (codes to labels).

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open ",
       "buan314-370-project-moree.Rproj in the project folder, then run this again.",
       call. = FALSE)
}
library(data.table)

raw_file <- "data/raw/county_06073.csv"
labels_file <- "documentation/code_labels.csv"   # made by scripts/04_build_code_lists.R
out_rds <- "data/processed/hmda_clean.rds"
out_csv <- "data/processed/hmda_clean.csv"
report_file <- "documentation/cleaning_report.csv"

d <- fread(raw_file, colClasses = "character", na.strings = NULL)
raw_rows <- nrow(d); raw_cols <- ncol(d); raw_names <- copy(names(d))

report <- list()
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
# Record a step; stop if the number affected differs from what the plan predicted.
step <- function(no, what, affected, expected, rows_before, cols_before) {
  if (!is.null(expected) && !isTRUE(all.equal(as.numeric(affected), as.numeric(expected)))) {
    stop("Step ", no, ": ", what, " affected ", fmt(affected), " but the plan predicted ",
         fmt(expected), ". Stopping so Austin can decide.", call. = FALSE)
  }
  report[[length(report) + 1]] <<- data.table(step = no, what = what, affected = fmt(affected),
    rows_before = rows_before, rows_after = nrow(d), cols_before = cols_before, cols_after = ncol(d))
  cat(sprintf("Step %-4s rows %s -> %s, columns %d -> %d | %s: %s\n", no, fmt(rows_before), fmt(nrow(d)),
              cols_before, ncol(d), what, fmt(affected)))
}
num <- function(x) suppressWarnings(as.numeric(x))

# --- Step 1: keep all rows -------------------------------------------------------
r0 <- nrow(d); c0 <- ncol(d)
step("1", "Rows kept (none removed)", nrow(d), 92854, r0, c0)

# --- Step 2: flag exact duplicate rows -------------------------------------------
r0 <- nrow(d); c0 <- ncol(d)
d[, duplicate_row := as.integer(duplicated(d))]
step("2", "Extra copies of identical rows flagged in duplicate_row", sum(d$duplicate_row), 101, r0, c0)

# --- Step 3: hyphens to underscores in column names ------------------------------
r0 <- nrow(d); c0 <- ncol(d)
old_names <- copy(names(d))   # copy, because setnames changes names in place
setnames(d, gsub("-", "_", names(d)))
step("3", "Column names changed from - to _", sum(old_names != names(d)), 38, r0, c0)

numeric_cols <- c("loan_amount", "loan_to_value_ratio", "interest_rate", "rate_spread",
  "total_loan_costs", "total_points_and_fees", "origination_charges", "discount_points",
  "lender_credits", "loan_term", "prepayment_penalty_term", "intro_rate_period",
  "property_value", "multifamily_affordable_units", "income",
  "tract_population", "tract_minority_population_percent",
  "ffiec_msa_md_median_family_income", "tract_to_msa_income_percentage",
  "tract_owner_occupied_units", "tract_one_to_four_family_homes",
  "tract_median_age_of_housing_units")

# --- Step 5: "Exempt" in numeric columns and debt_to_income_ratio -> missing, flag rows
r0 <- nrow(d); c0 <- ncol(d)
ex_cols <- c(numeric_cols, "debt_to_income_ratio")
ex_mat <- d[, lapply(.SD, function(x) x == "Exempt"), .SDcols = ex_cols]
d[, exempt_reporter := as.integer(Reduce(`|`, ex_mat))]
ex_cells <- sum(as.matrix(ex_mat))
for (cn in ex_cols) set(d, which(d[[cn]] == "Exempt"), cn, NA_character_)
step("5", "Rows flagged in exempt_reporter", sum(d$exempt_reporter), 231, r0, c0)
step("5", "Exempt cells set to missing", ex_cells, NULL, r0, ncol(d))

# --- Step 7: blank discount_points and lender_credits -> 0 -------------------------
r0 <- nrow(d); c0 <- ncol(d)
b1 <- which(d$discount_points == ""); b2 <- which(d$lender_credits == "")
set(d, b1, "discount_points", "0"); set(d, b2, "lender_credits", "0")
step("7", "Blank discount_points set to 0", length(b1), 20041, r0, c0)
step("7", "Blank lender_credits set to 0", length(b2), 23147, r0, c0)

# --- Step 4: amount columns to numbers; the text NA becomes missing ----------------
r0 <- nrow(d); c0 <- ncol(d)
na_text <- 0
for (cn in numeric_cols) {
  x <- d[[cn]]
  is_na_text <- !is.na(x) & x == "NA"
  na_text <- na_text + sum(is_na_text)
  v <- num(x)
  bad <- !is.na(x) & !is_na_text & is.na(v)
  if (any(bad)) stop("Step 4: ", cn, " has text that is not a number: ",
                     paste(head(unique(x[bad])), collapse = ", "), call. = FALSE)
  set(d, j = cn, value = v)
}
step("4", "Columns converted to numbers", length(numeric_cols), 22, r0, c0)
step("4", "Text NA cells in those columns now missing", na_text, NULL, r0, c0)

# --- Step 8: loan_to_value_ratio above 150 -> missing, flag ----------------------
r0 <- nrow(d); c0 <- ncol(d)
i <- which(d$loan_to_value_ratio > 150)
d[, ltv_implausible := 0L]; set(d, i, "ltv_implausible", 1L); set(d, i, "loan_to_value_ratio", NA_real_)
step("8", "loan_to_value_ratio above 150 set to missing and flagged", length(i), 52, r0, c0)

# --- Step 9: income at or below 0 -> missing, flag -------------------------------
r0 <- nrow(d); c0 <- ncol(d)
i <- which(d$income <= 0)
d[, income_nonpositive := 0L]; set(d, i, "income_nonpositive", 1L); set(d, i, "income", NA_real_)
step("9", "income at or below 0 set to missing and flagged", length(i), 1915, r0, c0)

# --- Step 10: property_value 2,147,483,647 -> missing ----------------------------
r0 <- nrow(d); c0 <- ncol(d)
i <- which(d$property_value == 2147483647)
set(d, i, "property_value", NA_real_)
step("10", "property_value 2,147,483,647 set to missing", length(i), 1, r0, c0)

# --- Step 11: flag loans above $10 million ---------------------------------------
r0 <- nrow(d); c0 <- ncol(d)
d[, loan_over_10m := as.integer(loan_amount > 1e7)]
step("11", "Loans above $10,000,000 flagged in loan_over_10m", sum(d$loan_over_10m), 57, r0, c0)

# --- Step 12: interest_rate of 0 -> missing --------------------------------------
r0 <- nrow(d); c0 <- ncol(d)
i <- which(d$interest_rate == 0)
set(d, i, "interest_rate", NA_real_)
step("12", "interest_rate of 0 set to missing", length(i), 76, r0, c0)

# --- Step 13: census columns that are 0 where census_tract is NA -> missing -------
# The six tract_ columns are 0 on these rows. ffiec_msa_md_median_family_income is the
# area figure (119,500 on every row, never 0), so it is left as it is (see the plan's
# correction note for step 13).
r0 <- nrow(d); c0 <- ncol(d)
tract_cols <- c("tract_population", "tract_minority_population_percent", "tract_to_msa_income_percentage",
                "tract_owner_occupied_units", "tract_one_to_four_family_homes", "tract_median_age_of_housing_units")
i <- which(d$census_tract == "NA" & d$tract_population == 0)
for (cn in tract_cols) set(d, i, cn, NA_real_)
step("13", "Rows with unknown tract: 6 tract columns set to missing", length(i), 141, r0, c0)

# --- Step 14: state_code left as is ----------------------------------------------
step("14", "state_code unchanged (rows with NA)", sum(d$state_code == "NA"), 46, nrow(d), ncol(d))

# --- Step 15: debt_to_income_ratio as an ordered category, plus dti_num ----------
r0 <- nrow(d); c0 <- ncol(d)
dti_levels <- c("<20%", "20%-<30%", "30%-<36%", as.character(36:49), "50%-60%", ">60%")
x <- d$debt_to_income_ratio
x[!is.na(x) & x == "NA"] <- NA
if (any(!is.na(x) & !(x %in% dti_levels))) stop("Step 15: unexpected debt_to_income_ratio value", call. = FALSE)
dti_value <- c(`<20%` = 15, `20%-<30%` = 25, `30%-<36%` = 33, `50%-60%` = 55, `>60%` = 65)
d[, dti_num := ifelse(x %in% names(dti_value), dti_value[x], num(x))]
d[, debt_to_income_ratio := factor(x, levels = dti_levels, ordered = TRUE)]
step("15", "debt_to_income_ratio made an ordered category; dti_num added (rows with a value)", sum(!is.na(d$dti_num)), 92854 - 32522 - 174, r0, c0)

# --- Steps 16, 17 and 6: codes to labelled categories ----------------------------
# Labels come from the publisher's dictionary (and the 2024 FIG where the dictionary
# leaves a code out), via documentation/code_labels.csv. Age codes 8888 and 9999 become
# "Not applicable" and "No co-applicant" (step 16); code 1111 becomes "Exempt" (step 6).
# Values are kept as written in the file (step 18); blanks stay as the level "(blank)".
r0 <- nrow(d); c0 <- ncol(d)
labs <- fread(labels_file, colClasses = "character", na.strings = NULL)
labs[, column := gsub("-", "_", column)]
label_cols <- setdiff(unique(labs$column), c("debt_to_income_ratio", "total_units"))
exempt_rows <- rep(FALSE, nrow(d))
for (cn in label_cols) {
  m <- labs[column == cn]
  x <- d[[cn]]
  missing_vals <- setdiff(unique(x), m$value_in_file)
  if (length(missing_vals)) stop("Step 17: ", cn, " has values with no label: ", paste(missing_vals, collapse = ", "), call. = FALSE)
  exempt_rows <- exempt_rows | (x == "1111")
  set(d, j = cn, value = factor(x, levels = m$value_in_file, labels = m$label))
}
age16 <- c(sum(d$applicant_age == "Not applicable"), sum(d$co_applicant_age == "No co-applicant"),
           sum(d$co_applicant_age == "Not applicable"))
step("16", "applicant_age 8888 now 'Not applicable'", age16[1], 8198, r0, c0)
step("16", "co_applicant_age 9999 now 'No co-applicant'", age16[2], 45522, r0, c0)
step("16", "co_applicant_age 8888 now 'Not applicable'", age16[3], 7018, r0, c0)
step("6", "Rows with code 1111 now labelled 'Exempt'", sum(exempt_rows), 190, r0, c0)
step("17", "Coded columns turned into labelled categories", length(label_cols), 69, r0, c0)

# --- Step 18: spellings left as written ------------------------------------------
step("18", "Values left in the file's spelling (Multifamily labels, <25 and >74)",
     sum(d$derived_dwelling_category %in% c("Multifamily:Site-Built", "Multifamily:Manufactured")) +
     sum(d$co_applicant_age %in% c("<25", ">74")), 2772, nrow(d), ncol(d))

# --- Step 19: new variables ------------------------------------------------------
r0 <- nrow(d); c0 <- ncol(d)
act <- as.character(fread(raw_file, select = "action_taken", colClasses = "character")$action_taken)
d[, approved := fifelse(act %in% c("1", "2"), 1L, fifelse(act == "3", 0L, NA_integer_))]
d[, originated := as.integer(act == "1")]
raw_co <- fread(raw_file, select = c("co-applicant_sex", "co-applicant_age", "co-applicant_ethnicity-1", "co-applicant_race-1"),
                colClasses = "character", na.strings = NULL)
says_none <- cbind(raw_co[[1]] == "5", raw_co[[2]] == "9999", raw_co[[3]] == "5", raw_co[[4]] == "8")
k <- rowSums(says_none)
d[, has_coapplicant := fifelse(k == 4, 0L, fifelse(k == 0, 1L, NA_integer_))]
step("19", "approved = 1", sum(d$approved == 1, na.rm = TRUE), 50300, r0, c0)
step("19", "approved = 0", sum(d$approved == 0, na.rm = TRUE), 16515, r0, c0)
step("19", "approved missing (no lender decision)", sum(is.na(d$approved)), 26039, r0, c0)
step("19", "originated = 1", sum(d$originated), 46847, r0, c0)
step("19", "has_coapplicant = 0", sum(d$has_coapplicant == 0, na.rm = TRUE), 45319, r0, c0)
step("19", "has_coapplicant = 1", sum(d$has_coapplicant == 1, na.rm = TRUE), 47276, r0, c0)
step("19", "has_coapplicant missing (columns conflict)", sum(is.na(d$has_coapplicant)), 259, r0, ncol(d))

# --- Step 20: keep all original columns ------------------------------------------
step("20", "Original columns kept", sum(gsub("-", "_", raw_names) %in% names(d)), 99, nrow(d), ncol(d))

# --- Step 21: complete_case flag ---------------------------------------------------
r0 <- nrow(d); c0 <- ncol(d)
key_cols <- c("loan_amount", "loan_to_value_ratio", "dti_num", "income", "property_value", "loan_term")
d[, complete_case := as.integer(!is.na(approved) & complete.cases(d[, key_cols, with = FALSE]))]
step("21", "Decided applications flagged complete_case (plan: fewer than 56,837)", sum(d$complete_case), NULL, r0, c0)
if (sum(d$complete_case) > 56837) stop("Step 21: more complete cases than the raw count; check the step.", call. = FALSE)

# --- Accounting and output ---------------------------------------------------------
cat("\nRow accounting: raw", fmt(raw_rows), "- removed 0 =", fmt(nrow(d)), "rows in the processed file\n")
cat("Columns: raw", raw_cols, "+ new", ncol(d) - raw_cols, "=", ncol(d), "\n")
stopifnot(nrow(d) == raw_rows)
dir.create("data/processed", showWarnings = FALSE)
saveRDS(d, out_rds)
fwrite(d, out_csv)
fwrite(rbindlist(report), report_file)
# Small preview (first 300 rows, all columns; GitHub shows tables only for files under about 512 KB) that GitHub can show as a table in the browser.
fwrite(head(d, 300), "data/processed/hmda_clean_preview.csv")
cat("Wrote", out_rds, "(", fmt(file.size(out_rds)), "bytes ) and", out_csv, "(", fmt(file.size(out_csv)), "bytes )\n")
