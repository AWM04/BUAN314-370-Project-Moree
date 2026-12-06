# 06_build_codebook.R
# Prompt 5.4: build the variable table of documentation/codebook.md, one row per variable
# in the processed data, between the markers <!-- VARIABLES START --> and <!-- VARIABLES END -->.
# The rest of the codebook (new variables, code lists, code meanings) is left as it is.
#
# Labels are taken from the publisher's data dictionary saved in data/raw (the "Source" is
# given for each). Where the dictionary is silent the label says UNDOCUMENTED for Austin to
# write. Types, ranges and missing shares are computed from data/processed/hmda_clean.rds,
# not copied from the dictionary. Reads only; changes no data.
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then
#   source("scripts/06_build_codebook.R")
# or from a terminal in the project folder:
#   Rscript scripts/06_build_codebook.R
# Packages used: data.table, xml2. Nothing here is random.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open ",
       "buan314-370-project-moree.Rproj in the project folder, then run this again.",
       call. = FALSE)
}
library(data.table)
library(xml2)

d <- readRDS("data/processed/hmda_clean.rds")
dict_file <- "data/raw/hmda_lar_data_fields_saved_2026-12-02.html"
codebook <- "documentation/codebook.md"
n <- nrow(d)
fmt <- function(x) format(x, big.mark = ",", trim = TRUE, scientific = FALSE)
esc <- function(x) gsub("\\|", "\\\\|", x)

# --- Descriptions from the dictionary page -------------------------------------
txt <- xml_text(xml_find_first(read_html(dict_file), "//body"))
txt <- gsub("​", "", txt); txt <- gsub("�|–", "-", txt); txt <- gsub("’", "'", txt)
lines <- trimws(unlist(strsplit(txt, "\n"))); lines <- lines[lines != ""]
raw_name <- function(col) {   # processed name -> raw name (step 3 changed "-" to "_")
  hy <- c("derived_msa_md" = "derived_msa-md", "open_end_line_of_credit" = "open-end_line_of_credit")
  if (col %in% names(hy)) return(hy[[col]])
  x <- sub("^co_applicant", "co-applicant", col)
  x <- sub("_([1-5])$", "-\\1", x)
  x
}
dict_desc <- function(col) {
  # the page runs the activity_year heading into its value list, so read its description directly
  if (col == "activity_year") return(sub("^Description: *", "", grep("^Description: The calendar year", lines, value = TRUE)[1]))
  heading <- if (col == "applicant_age") "ageapplicant" else raw_name(col)
  i <- which(lines == heading)[1]
  if (is.na(i) || !grepl("^Description:", lines[i + 1])) return(NA_character_)
  gsub(" +", " ", sub("^Description: *", "", lines[i + 1]))
}

# --- What we know about each variable beyond the dictionary --------------------
units <- c(loan_amount = "US dollars", loan_to_value_ratio = "percent", interest_rate = "percent",
  rate_spread = "percentage points", total_loan_costs = "US dollars", total_points_and_fees = "US dollars",
  origination_charges = "US dollars", discount_points = "US dollars", lender_credits = "US dollars",
  loan_term = "months", prepayment_penalty_term = "months", intro_rate_period = "months",
  property_value = "US dollars (rounded by the publisher to the midpoint of a $10,000 interval)",
  multifamily_affordable_units = "percent of total units", income = "thousands of US dollars per year",
  tract_population = "people", tract_minority_population_percent = "percent",
  ffiec_msa_md_median_family_income = "US dollars per year", tract_to_msa_income_percentage = "percent",
  tract_owner_occupied_units = "dwelling units", tract_one_to_four_family_homes = "homes",
  tract_median_age_of_housing_units = "years", dti_num = "percent")
unit_src <- "units from the dictionary description"
# Allowed range for numbers: what the source or an approved cleaning step implies.
num_range <- list(
  loan_to_value_ratio = c(0, 150, "above 0; values above 150 removed in step 8"),
  interest_rate = c(0, Inf, "above 0; zeros removed in step 12"),
  income = c(0, Inf, "above 0; zero and negative removed in step 9"),
  multifamily_affordable_units = c(0, 100, "0 to 100 (a percent of total units)"),
  tract_minority_population_percent = c(0, 100, "0 to 100 (a percent)"),
  dti_num = c(15, 65, "15 to 65 (step 15)"),
  loan_amount = c(0, Inf, "above 0"), property_value = c(0, Inf, "above 0"),
  loan_term = c(0, Inf, "above 0"), total_loan_costs = c(0, Inf, "0 or more"),
  total_points_and_fees = c(0, Inf, "0 or more"), origination_charges = c(0, Inf, "0 or more"),
  discount_points = c(0, Inf, "0 or more (FIG p. 127: a number greater than 0, blank, Exempt or NA; blank set to 0 in step 7)"),
  lender_credits = c(0, Inf, "0 or more (FIG p. 128; blank set to 0 in step 7)"),
  prepayment_penalty_term = c(0, Inf, "above 0"), intro_rate_period = c(0, Inf, "above 0"),
  rate_spread = c(-Inf, Inf, "any number (can be negative)"),
  tract_population = c(0, Inf, "0 or more"), ffiec_msa_md_median_family_income = c(0, Inf, "above 0"),
  tract_to_msa_income_percentage = c(0, Inf, "0 or more"), tract_owner_occupied_units = c(0, Inf, "0 or more"),
  tract_one_to_four_family_homes = c(0, Inf, "0 or more"), tract_median_age_of_housing_units = c(0, Inf, "0 or more"))

transform <- list()
for (cn in names(units)) transform[[cn]] <- "Stored as a number; text NA set to missing (step 4)"
for (cn in c("loan_to_value_ratio", "interest_rate", "rate_spread", "total_loan_costs", "total_points_and_fees",
             "origination_charges", "discount_points", "lender_credits", "loan_term", "prepayment_penalty_term",
             "intro_rate_period", "property_value", "multifamily_affordable_units"))
  transform[[cn]] <- paste0(transform[[cn]], "; Exempt set to missing (step 5)")
transform$discount_points <- paste0(transform$discount_points, "; blank set to 0 (step 7)")
transform$lender_credits <- paste0(transform$lender_credits, "; blank set to 0 (step 7)")
transform$loan_to_value_ratio <- paste0(transform$loan_to_value_ratio, "; values above 150 set to missing (step 8)")
transform$income <- paste0(transform$income, "; values at or below 0 set to missing (step 9)")
transform$property_value <- paste0(transform$property_value, "; 2,147,483,647 set to missing (step 10)")
transform$interest_rate <- paste0(transform$interest_rate, "; 0 set to missing (step 12)")
for (cn in grep("^tract_", names(units), value = TRUE))
  transform[[cn]] <- paste0(transform[[cn]], "; set to missing on the 141 rows with census_tract NA (step 13)")
transform$debt_to_income_ratio <- "Ordered category with the publisher's 19 values; NA and Exempt set to missing (steps 5, 15)"
transform$applicant_age <- "Category; 8888 labelled 'Not applicable' (step 16)"
transform$co_applicant_age <- "Category; 8888 labelled 'Not applicable', 9999 'No co-applicant' (step 16)"

new_vars <- list(
  duplicate_row = list(label = "1 if the row is an exact copy of an earlier row", from = "all 99 raw columns", step = "2"),
  exempt_reporter = list(label = "1 if any numeric column or debt_to_income_ratio said Exempt", from = "22 numeric columns, debt_to_income_ratio", step = "5"),
  ltv_implausible = list(label = "1 if the raw loan_to_value_ratio was above 150 (now missing)", from = "loan_to_value_ratio", step = "8"),
  income_nonpositive = list(label = "1 if the raw income was at or below 0 (now missing)", from = "income", step = "9"),
  loan_over_10m = list(label = "1 if the loan amount is above $10,000,000", from = "loan_amount", step = "11"),
  dti_num = list(label = "Debt-to-income ratio as a number: exact for 36-49; 15, 25, 33, 55, 65 for the ranges", from = "debt_to_income_ratio", step = "15"),
  approved = list(label = "Classification target: 1 approved (action taken 1 or 2), 0 denied (3)", from = "action_taken", step = "19"),
  originated = list(label = "1 if the loan was originated (action taken 1); rows for the interest-rate target", from = "action_taken", step = "19"),
  has_coapplicant = list(label = "1 if there is a co-applicant, 0 if not; missing where the co-applicant columns conflict", from = "co-applicant_sex, co-applicant_age, co-applicant_ethnicity-1, co-applicant_race-1", step = "19"),
  complete_case = list(label = "1 for decided applications with loan amount, LTV, dti_num, income, property value and loan term all present; rows used to fit models", from = "approved, loan_amount, loan_to_value_ratio, dti_num, income, property_value, loan_term", step = "21"))

not_predictor <- c("rate_spread", "hoepa_status", "purchaser_type", "total_loan_costs", "total_points_and_fees",
                   "origination_charges", "discount_points", "lender_credits", paste0("denial_reason_", 1:4))
sex_race <- c("derived_sex", "derived_race", "derived_ethnicity", "applicant_sex", "co_applicant_sex",
              grep("race|ethnicity|_sex", names(d), value = TRUE))
fig_only <- c("applicant_credit_score_type" = "dictionary omits codes 11-15 for the applicant; they come from FIG p. 76",
              "aus_3" = "code 5 (Other) comes from FIG p. 89", "aus_4" = "code 5 (Other) comes from FIG p. 89",
              "aus_5" = "code 5 (Other) comes from FIG p. 89", "denial_reason_1" = "code 1111 (Exempt) comes from FIG p. 78")

# --- Build the rows ------------------------------------------------------------
rows <- list(); outside <- list()
for (cn in names(d)) {
  x <- d[[cn]]
  miss <- sum(is.na(x))
  type <- if (is.ordered(x)) "ordered category" else if (is.factor(x)) "category" else
          if (is.integer(x)) "whole number (0/1)" else if (is.numeric(x)) "number" else "text"
  notes <- character(0)
  if (cn %in% names(new_vars)) {
    nv <- new_vars[[cn]]
    label <- paste0(nv$label, " (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step ", nv$step, ")")
    from <- nv$from; trans <- paste0("Created in step ", nv$step)
  } else {
    desc <- dict_desc(cn)
    if (cn == "loan_to_value_ratio") {
      # Label written by Austin's choice on 2026-12-06 ("use yours"); the publisher does not define this name.
      label <- "Combined loan-to-value ratio: total debt secured by the property as a percent of the property's value (assumed to be the dictionary's combined_loan_to_value_ratio; the publisher does not state this) (label chosen by Austin, 2026-12-06)"
    } else if (is.na(desc)) {
      label <- "UNDOCUMENTED (for Austin to write)"
    } else label <- paste0(desc, " (dictionary)")
    if (cn == "applicant_age") notes <- c(notes, "dictionary entry heading reads 'ageapplicant'; match to this column UNCONFIRMED")
    from <- raw_name(cn)
    trans <- if (!is.null(transform[[cn]])) transform[[cn]] else
             if (is.factor(x)) paste0("Codes replaced by the publisher's labels (step 17)", if ("Exempt" %in% levels(x)) "; 1111 labelled Exempt (step 6)" else "") else "None"
    if (raw_name(cn) != cn) trans <- paste0(trans, "; renamed from ", raw_name(cn), " (step 3)")
  }
  if (is.factor(x)) {
    lv <- levels(x); used <- lv[lv %in% as.character(x)]
    allowed <- if (length(lv) <= 12) paste(lv, collapse = "; ") else paste0(length(lv), " values; see Code lists below")
    obs_rng <- paste0(length(used), " of ", length(lv), " values occur")
    if ("(blank)" %in% lv) notes <- c(notes, paste0("'(blank)' in ", fmt(sum(x == "(blank)", na.rm = TRUE)), " rows"))
    unit <- "none"
  } else if (is.numeric(x)) {
    v <- x[!is.na(x)]
    obs_rng <- if (length(v)) paste0(fmt(signif(min(v), 6)), " to ", fmt(signif(max(v), 6))) else "no values"
    unit <- if (!is.null(units[cn]) && !is.na(units[cn])) units[[cn]] else "none"
    if (cn %in% names(num_range)) {
      r <- num_range[[cn]]; lo <- as.numeric(r[1]); hi <- as.numeric(r[2]); allowed <- r[3]
      strictly_pos <- grepl("^above 0", allowed)
      bad <- sum(v < lo | v > hi | (strictly_pos & v <= 0))
      if (bad > 0) outside[[cn]] <- data.table(variable = cn, stated = allowed, observed = obs_rng, rows_outside = bad)
    } else if (all(v %in% c(0, 1))) allowed <- "0 or 1" else allowed <- "UNDOCUMENTED"
  } else {
    allowed <- switch(cn, census_tract = "11-digit census tract code, or NA", county_code = "5-digit state-county FIPS code",
                      state_code = "Two-letter state code", activity_year = "2017 to 2025 (the dictionary's list of years)",
                      derived_msa_md = "5-digit MSA/MD code", lei = "20-character Legal Entity Identifier",
                      total_units = "1; 2; 3; 4; 5-24; 25-49; 50-99; 100-149; >149", "UNDOCUMENTED")
    obs_rng <- paste0(fmt(uniqueN(x)), " distinct values")
    unit <- "none"
    if (cn == "total_units") unit <- "dwelling units (5 and more grouped by the publisher)"
    if (cn %in% c("census_tract", "state_code")) notes <- c(notes, paste0("the text NA appears in ", fmt(sum(x == "NA")), " rows (kept as written; steps 13-14)"))
  }
  if (cn %in% not_predictor) notes <- c(notes, "not a predictor: recorded at or after the decision")
  if (cn %in% sex_race) notes <- c(notes, "sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording")
  if (cn == "derived_race") notes <- c(notes, "used by instructor exception although its correlation (about 0.08) is below the 0.1 cutoff")
  if (cn %in% names(fig_only)) notes <- c(notes, fig_only[[cn]])
  if (grepl("age_above_62$", cn)) notes <- c(notes, paste0("the value NA (", fmt(sum(x == "NA")), " rows) is listed without a meaning (UNDOCUMENTED); it occurs exactly where the matching age is 8888 or 9999"))
  if (cn %in% c("tract_to_msa_income_percentage", "tract_owner_occupied_units", "tract_one_to_four_family_homes", "tract_median_age_of_housing_units") && any(x == 0, na.rm = TRUE))
    notes <- c(notes, paste0("0 in ", fmt(sum(x == 0, na.rm = TRUE)), " rows with a known tract (not covered by the cleaning plan; meaning UNDOCUMENTED)"))
  if (cn %in% c("activity_year", "derived_msa_md", "county_code", "ffiec_msa_md_median_family_income"))
    notes <- c(notes, "one value on every row")
  rows[[cn]] <- data.table(Name = cn, Label = label, Type = type, Units = unit,
    `Allowed values or range` = allowed, `Observed` = obs_rng,
    Missing = paste0(sprintf("%.1f%%", 100 * miss / n), " (", fmt(miss), ")"),
    From = from, Transformation = trans, Notes = if (length(notes)) paste(notes, collapse = "; ") else "")
}
tab <- rbindlist(rows)
# Machine-readable ranges, used by scripts/07_validate_data.R
rng <- rbindlist(lapply(names(d), function(cn) {
  x <- d[[cn]]
  if (cn %in% names(num_range)) {
    r <- num_range[[cn]]
    data.table(variable = cn, min = as.numeric(r[1]), max = as.numeric(r[2]), strictly_positive = grepl("^above 0", r[3]), stated = r[3])
  } else if (is.numeric(x) && all(x[!is.na(x)] %in% c(0, 1))) {
    data.table(variable = cn, min = 0, max = 1, strictly_positive = FALSE, stated = "0 or 1")
  } else NULL
}))
fwrite(rng, "documentation/codebook_ranges.csv")
out_tab <- rbindlist(outside)

# --- Write into the codebook ---------------------------------------------------
md <- c("<!-- VARIABLES START -->",
  "## Variables in the processed data",
  "",
  paste0("One row per column of `data/processed/hmda_clean.rds` (", fmt(n), " rows, ", ncol(d), " columns). Made by `scripts/06_build_codebook.R`; re-run it to rebuild this table."),
  "",
  "- **Label:** the publisher's description from the data dictionary saved in `data/raw` (marked \"dictionary\"), our own definition for variables created in cleaning, or UNDOCUMENTED where no source describes the column. An UNDOCUMENTED label is for Austin to write.",
  "- **Allowed values or range:** what the source or an approved cleaning step says the values can be. **Observed** and **Missing** are computed from the processed file, not copied from the dictionary.",
  "- **From:** the raw column name. **Transformation:** step numbers refer to `documentation/cleaning_plan.md` and `documentation/wrangling_log.md`.",
  "",
  paste0("| ", paste(names(tab), collapse = " | "), " |"),
  paste0("| ", paste(rep("---", ncol(tab)), collapse = " | "), " |"),
  apply(tab, 1, function(r) paste0("| ", paste(esc(r), collapse = " | "), " |")),
  "",
  "### Checks",
  "",
  paste0("- Rows in this table: ", nrow(tab), ". Columns in the processed file: ", ncol(d), ". ",
         if (nrow(tab) == ncol(d)) "They match." else "**They do not match.**"),
  if (any(grepl("^UNDOCUMENTED", tab$Label))) paste0("- Labels still UNDOCUMENTED: ", sum(grepl("^UNDOCUMENTED", tab$Label)), " (",
         paste(tab$Name[grepl("^UNDOCUMENTED", tab$Label)], collapse = ", "), ").") else "- No label reads UNDOCUMENTED.",
  if (nrow(out_tab)) c("- Variables with observed values outside their stated range:", "",
    "| Variable | Stated range | Observed | Rows outside |", "| --- | --- | --- | --- |",
    paste0("| ", out_tab$variable, " | ", out_tab$stated, " | ", out_tab$observed, " | ", fmt(out_tab$rows_outside), " |"))
  else "- No variable has observed values outside its stated range.",
  "<!-- VARIABLES END -->")

cb <- readLines(codebook)
s <- grep("<!-- VARIABLES START -->", cb, fixed = TRUE); f <- grep("<!-- VARIABLES END -->", cb, fixed = TRUE)
if (length(s) && length(f)) {
  cb <- c(cb[seq_len(s - 1)], md, cb[-seq_len(f)])
} else {
  # first run: replace the empty template table under the title
  hdr <- grep("^\\| Name \\| Label \\|", cb)[1]
  cb <- c(cb[seq_len(hdr - 1)], md, cb[-seq_len(hdr + 1)])
}
writeLines(cb, codebook)
cat("Codebook rows:", nrow(tab), "| processed columns:", ncol(d), "\n")
cat("UNDOCUMENTED labels:", paste(tab$Name[grepl("^UNDOCUMENTED", tab$Label)], collapse = ", "), "\n")
if (nrow(out_tab)) { cat("Outside stated range:\n"); print(out_tab) } else cat("Nothing outside its stated range.\n")
