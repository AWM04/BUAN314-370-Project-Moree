# 02_audit_raw_data.R
# Prompt 5.1: read-only audit of the raw data, before any cleaning.
# It profiles every column and lists the problems it finds, with counts and
# three example rows each, and writes the report to documentation/data_audit.md.
# It does not change, drop or fill in anything, and saves no data file.
#
# How to run: in RStudio open buan314-370-project-moree.Rproj, then run
#   source("scripts/02_audit_raw_data.R")
# or from a terminal in the project folder:
#   Rscript scripts/02_audit_raw_data.R
#
# Packages used: data.table (already installed). Nothing here is random.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open ",
       "buan314-370-project-moree.Rproj in the project folder, then run this again.",
       call. = FALSE)
}

library(data.table)

data_file <- "data/raw/county_06073.csv"
out_file  <- "documentation/data_audit.md"

# Read every column as text, and keep the text "NA" as it is written,
# so nothing is converted or hidden before we look at it.
hmda <- fread(data_file, colClasses = "character", na.strings = NULL)
hmda[, row := .I]   # row number in the file (1 = first row after the header); used only to point at examples
cols <- setdiff(names(hmda), "row")
n <- nrow(hmda)

# A cell counts as missing when it is empty or holds the text "NA".
is_missing <- function(x) x == "" | x == "NA"

# ---------------------------------------------------------------------------
# Columns the data dictionary describes as amounts ("Varying values" that are numbers).
numeric_cols <- c("loan_amount", "loan_to_value_ratio", "interest_rate", "rate_spread",
  "total_loan_costs", "total_points_and_fees", "origination_charges", "discount_points",
  "lender_credits", "loan_term", "prepayment_penalty_term", "intro_rate_period",
  "property_value", "multifamily_affordable_units", "income",
  "tract_population", "tract_minority_population_percent",
  "ffiec_msa_md_median_family_income", "tract_to_msa_income_percentage",
  "tract_owner_occupied_units", "tract_one_to_four_family_homes",
  "tract_median_age_of_housing_units")

# Allowed values, copied from the saved data dictionary
# (data/raw/hmda_lar_data_fields_saved_2026-12-02.html).
yn   <- c("1", "2", "1111")
eth  <- c("1", "11", "12", "13", "14", "2")
race <- c("1", "2", "21", "22", "23", "24", "25", "26", "27", "3", "4", "41", "42", "43", "44", "5")
aus  <- c("1", "2", "3", "4", "7")
den  <- as.character(1:9)
obs  <- c("1", "2", "3")
allowed <- list(
  activity_year = "2024",
  derived_loan_product_type = c("Conventional:First Lien", "FHA:First Lien", "VA:First Lien",
    "FSA/RHS:First Lien", "Conventional:Subordinate Lien", "FHA:Subordinate Lien",
    "VA:Subordinate Lien", "FSA/RHS:Subordinate Lien"),
  derived_dwelling_category = c("Single Family (1-4 Units):Site-Built", "Multifamily:Site-Built (5+ Units)",
    "Single Family (1-4 Units):Manufactured", "Multifamily:Manufactured (5+ Units)"),
  conforming_loan_limit = c("C", "NC", "U", "NA"),
  derived_ethnicity = c("Hispanic or Latino", "Not Hispanic or Latino", "Joint",
    "Ethnicity Not Available", "Free Form Text Only"),
  derived_race = c("American Indian or Alaska Native", "Asian", "Black or African American",
    "Native Hawaiian or Other Pacific Islander", "White", "2 or more minority races", "Joint",
    "Free Form Text Only", "Race Not Available"),
  derived_sex = c("Male", "Female", "Joint", "Sex Not Available"),
  action_taken = as.character(1:8),
  purchaser_type = c("0", "1", "2", "3", "4", "5", "6", "71", "72", "8", "9"),
  preapproval = c("1", "2"),
  loan_type = c("1", "2", "3", "4"),
  loan_purpose = c("1", "2", "31", "32", "4", "5"),
  lien_status = c("1", "2"),
  reverse_mortgage = yn, `open-end_line_of_credit` = yn, business_or_commercial_purpose = yn,
  hoepa_status = c("1", "2", "3"),
  negative_amortization = yn, interest_only_payment = yn, balloon_payment = yn,
  other_nonamortizing_features = yn,
  construction_method = c("1", "2"),
  occupancy_type = c("1", "2", "3"),
  manufactured_home_secured_property_type = c("1", "2", "3", "1111"),
  manufactured_home_land_property_interest = c("1", "2", "3", "4", "5", "1111"),
  total_units = c("1", "2", "3", "4", "5-24", "25-49", "50-99", "100-149", ">149"),
  debt_to_income_ratio = c("<20%", "20%-<30%", "30%-<36%", as.character(36:49), "50%-60%", ">60%", "NA", "Exempt"),
  applicant_credit_score_type = c(as.character(1:9), "1111"),
  `co-applicant_credit_score_type` = c(as.character(1:15), "1111"),
  `applicant_ethnicity-1` = c(eth, "3", "4"),
  `applicant_ethnicity-2` = eth, `applicant_ethnicity-3` = eth,
  `applicant_ethnicity-4` = eth, `applicant_ethnicity-5` = eth,
  `co-applicant_ethnicity-1` = c(eth, "3", "4", "5"),
  `co-applicant_ethnicity-2` = eth, `co-applicant_ethnicity-3` = eth,
  `co-applicant_ethnicity-4` = eth, `co-applicant_ethnicity-5` = eth,
  applicant_ethnicity_observed = obs, `co-applicant_ethnicity_observed` = c(obs, "4"),
  `applicant_race-1` = c(race, "6", "7"),
  `applicant_race-2` = race, `applicant_race-3` = race, `applicant_race-4` = race, `applicant_race-5` = race,
  `co-applicant_race-1` = c(race, "6", "7", "8"),
  `co-applicant_race-2` = race, `co-applicant_race-3` = race, `co-applicant_race-4` = race, `co-applicant_race-5` = race,
  applicant_race_observed = obs, `co-applicant_race_observed` = c(obs, "4"),
  applicant_sex = c("1", "2", "3", "4", "6"),
  `co-applicant_sex` = c("1", "2", "3", "4", "5", "6"),
  applicant_sex_observed = obs, `co-applicant_sex_observed` = c(obs, "4"),
  applicant_age = c("<25", "25-34", "35-44", "45-54", "55-64", "65-74", ">74", "8888"),
  `co-applicant_age` = c("< 25", "25-34", "35-44", "45-54", "55-64", "65-74", "> 74", "8888", "9999"),
  applicant_age_above_62 = c("Yes", "No", "NA"),
  `co-applicant_age_above_62` = c("Yes", "No", "NA"),
  submission_of_application = c("1", "2", "3", "1111"),
  initially_payable_to_institution = c("1", "2", "3", "1111"),
  `aus-1` = c("1", "2", "3", "4", "5", "6", "7", "1111"),
  `aus-2` = c("1", "2", "3", "4", "5", "7"),
  `aus-3` = aus, `aus-4` = aus, `aus-5` = aus,
  `denial_reason-1` = c(den, "10"),
  `denial_reason-2` = den, `denial_reason-3` = den, `denial_reason-4` = den
)

# ---------------------------------------------------------------------------
# Helpers for writing Markdown
fmt  <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
pct  <- function(k) sprintf("%.2f%%", 100 * k / n)
esc  <- function(x) { x <- gsub("\\|", "\\\\|", x); x[x == ""] <- "(blank)"; x }
md_table <- function(dt) {
  dt <- as.data.table(dt)
  hdr <- paste0("| ", paste(names(dt), collapse = " | "), " |")
  sep <- paste0("| ", paste(rep("---", ncol(dt)), collapse = " | "), " |")
  body <- apply(dt, 1, function(r) paste0("| ", paste(esc(as.character(r)), collapse = " | "), " |"))
  c(hdr, sep, body)
}
num_or_na <- function(x) suppressWarnings(as.numeric(x))

# ---------------------------------------------------------------------------
# Part 1: profile of every column
profile <- rbindlist(lapply(cols, function(cn) {
  x    <- hmda[[cn]]
  miss <- sum(is_missing(x))
  isnum <- cn %in% numeric_cols
  stats <- c("—", "—", "—", "—")
  top   <- "—"
  if (isnum) {
    v <- num_or_na(x)
    text_vals <- sort(unique(x[is.na(v) & !is_missing(x)]))
    v <- v[!is.na(v)]
    stats <- c(fmt(signif(min(v), 6)), fmt(signif(median(v), 6)),
               fmt(signif(mean(v), 6)), fmt(signif(max(v), 6)))
    top <- if (length(text_vals)) paste0("non-number text: ",
             paste(sapply(text_vals, function(t) paste0(t, " (", fmt(sum(x == t)), ")")), collapse = ", ")) else "—"
  } else {
    tb <- sort(table(x), decreasing = TRUE)
    k  <- head(tb, 5)
    top <- paste(paste0(esc(names(k)), " (", fmt(as.integer(k)), ")"), collapse = "; ")
  }
  data.table(Column = cn,
             Type = if (isnum) "numeric (stored as text)" else "categorical / code (text)",
             `Share missing` = paste0(pct(miss), " (", fmt(miss), ")"),
             `Distinct values` = fmt(uniqueN(x)),
             Min = stats[1], Median = stats[2], Mean = stats[3], Max = stats[4],
             `Most common values (count)` = top)
}))

# ---------------------------------------------------------------------------
# Part 2: problems. Each problem gets a count and three example rows.
problems <- list()
add_problem <- function(title, count, explain, example_rows, show_cols, k = 3) {
  ex <- hmda[row %in% head(example_rows, k), c("row", unique(show_cols)), with = FALSE]
  problems[[length(problems) + 1]] <<- list(title = title, count = count,
                                            explain = explain, ex = ex)
}

# 1. No identifier, and exact duplicate rows
dup_any  <- duplicated(hmda[, ..cols]) | duplicated(hmda[, ..cols], fromLast = TRUE)
dup_extra <- sum(duplicated(hmda[, ..cols]))
dup_groups <- uniqueN(hmda[dup_any, ..cols])
first_grp <- hmda[dup_any][, key := do.call(paste, c(.SD, sep = "\r")), .SDcols = cols][order(key)]
ex_rows <- c(first_grp[key == unique(first_grp$key)[1], row][1:2], first_grp[key == unique(first_grp$key)[2], row][1:2])
add_problem("No identifier column, and exact duplicate rows",
  paste0(fmt(dup_extra), " extra copies (", fmt(sum(dup_any)), " rows in ", fmt(dup_groups), " groups of identical rows)"),
  paste0("The file has no column that identifies an application (the publisher removes it), so 'duplicated identifier' ",
         "cannot be checked directly. Instead every one of the 99 columns was compared: ", fmt(sum(dup_any)),
         " rows are identical to at least one other row. Keeping one copy of each would remove ", fmt(dup_extra),
         " rows. The examples show two groups, two identical rows each. Without an identifier we cannot tell a true double entry from two different applications that look the same."),
  ex_rows, c("lei", "census_tract", "action_taken", "loan_amount", "interest_rate", "income", "property_value"), k = 4)

# 2. Implausible values named in the project rules, plus negative income
num <- function(cn) num_or_na(hmda[[cn]])
ltv <- num("loan_to_value_ratio"); inc <- num("income"); pv <- num("property_value"); ir <- num("interest_rate")
r <- hmda$row[which(ltv > 150)]
add_problem("loan_to_value_ratio above 150", fmt(length(r)),
  "A loan-to-value ratio is a percentage; above 150 means the debt is more than 1.5 times the property value.",
  r, c("loan_to_value_ratio", "loan_amount", "property_value", "action_taken"))
r <- hmda$row[which(inc <= 0)]
add_problem("income at or below 0", paste0(fmt(length(r)), " (", fmt(sum(inc == 0, na.rm = TRUE)), " equal to 0, ",
  fmt(sum(inc < 0, na.rm = TRUE)), " below 0)"),
  "Income is in thousands of dollars per year. Zero or negative income is implausible for a mortgage applicant.",
  c(hmda$row[which(inc < 0)][1:2], hmda$row[which(inc == 0)][1]), c("income", "loan_amount", "action_taken", "debt_to_income_ratio"))
r <- hmda$row[which(pv == 2147483647)]
add_problem("property_value of 2,147,483,647", fmt(length(r)),
  "2,147,483,647 is the largest number many computer systems can store, so it looks like a placeholder, not a real value.",
  r, c("property_value", "loan_amount", "loan_to_value_ratio", "action_taken"))
r <- hmda$row[which(ir == 0)]
add_problem("interest_rate of 0", paste0(fmt(length(r)), " (", fmt(sum(ir == 0 & hmda$action_taken == "1", na.rm = TRUE)),
  " of them on originated loans)"),
  "A 0% mortgage rate is implausible for nearly all loans.",
  r, c("interest_rate", "action_taken", "loan_type", "loan_purpose", "loan_amount"))

# 3. Very large values worth a look (no threshold set; the three largest are shown)
for (cn in c("loan_amount", "income")) {
  v <- num(cn); o <- order(-v)[1:3]
  add_problem(paste0("Largest values of ", cn, " (for you to judge)"),
    paste0("max = ", fmt(max(v, na.rm = TRUE))),
    paste0("No rule says these are wrong; they are shown so you can decide.",
           if (cn == "income") paste0(" Income is in thousands, so the maximum means a yearly income of about $",
                                      fmt(max(v, na.rm = TRUE) * 1000), ".") else
             " The file writes some large amounts in scientific notation (2.650005E9 = 2,650,005,000)."),
    hmda$row[o], c(cn, "loan_amount", "income", "property_value", "total_units", "action_taken"))
}

# 4. Census tract fields equal to 0
tract0 <- hmda$tract_population == "0"
add_problem("Census tract fields equal to 0", paste0(fmt(sum(tract0)), " rows with tract_population = 0"),
  paste0("On these rows census_tract is NA (", fmt(sum(tract0 & hmda$census_tract == "NA")), " of ", fmt(sum(tract0)), "), and the census columns hold 0 instead of being blank, so the 0s are not real counts."),
  hmda$row[tract0], c("census_tract", "state_code", "tract_population", "tract_to_msa_income_percentage",
                      "tract_median_age_of_housing_units"))

# 5. "Exempt" and "NA" text inside numeric columns
ex_tab <- rbindlist(lapply(numeric_cols, function(cn) data.table(Column = cn,
  Exempt = sum(hmda[[cn]] == "Exempt"), `Text NA` = sum(hmda[[cn]] == "NA"), Blank = sum(hmda[[cn]] == ""))))
ex_tab <- ex_tab[Exempt + `Text NA` + Blank > 0]
r <- hmda$row[hmda$interest_rate == "Exempt"]
add_problem("Text \"Exempt\" inside numeric columns",
  paste0(fmt(sum(hmda[, ..numeric_cols] == "Exempt")), " cells in ", sum(ex_tab$Exempt > 0), " columns (", fmt(length(r)),
         " rows have Exempt in interest_rate)"),
  "Small lenders are exempt from reporting some fields, so the word Exempt appears where a number should be. Per-column counts are in the table below.",
  r, c("lei", "interest_rate", "rate_spread", "loan_to_value_ratio", "property_value", "action_taken"))

# 6. Codes 1111, 8888, 9999
code_tab <- rbindlist(lapply(cols, function(cn) data.table(Column = cn,
  `1111` = sum(hmda[[cn]] == "1111"), `8888` = sum(hmda[[cn]] == "8888"), `9999` = sum(hmda[[cn]] == "9999"))))
code_tab <- code_tab[`1111` + `8888` + `9999` > 0]
r <- c(hmda$row[hmda$reverse_mortgage == "1111"][1], hmda$row[hmda$applicant_age == "8888"][1],
       hmda$row[hmda$`co-applicant_age` == "9999"][1])
add_problem("Special codes 1111, 8888 and 9999",
  paste0(fmt(sum(code_tab$`1111`)), " cells of 1111, ", fmt(sum(code_tab$`8888`)), " of 8888, ",
         fmt(sum(code_tab$`9999`)), " of 9999"),
  paste0("The dictionary labels 1111 as Exempt. It lists 8888 and 9999 as allowed age values but does not say what they mean ",
         "(UNDOCUMENTED on the saved page). If these columns are ever treated as numbers, these codes would be read as real values. ",
         "Per-column counts are in the table below. In income and tract_one_to_four_family_homes the number 1111 is probably a real amount, ",
         "not a code, because the dictionary lists no codes for those columns."),
  r, c("reverse_mortgage", "applicant_age", "co-applicant_age", "applicant_credit_score_type"))

# 7. debt_to_income_ratio mixes exact values with ranges
dti <- hmda$debt_to_income_ratio
is_exact <- grepl("^[0-9]+$", dti)
is_range <- dti %in% c("<20%", "20%-<30%", "30%-<36%", "50%-60%", ">60%")
add_problem("debt_to_income_ratio mixes exact values with ranges",
  paste0(fmt(sum(is_exact)), " exact values (36 to 49), ", fmt(sum(is_range)), " ranges, ",
         fmt(sum(dti == "NA")), " NA, ", fmt(sum(dti == "Exempt")), " Exempt"),
  "The publisher reports 36 to 49 as exact whole numbers and everything else as a range, so the column cannot be used as a number without a decision.",
  c(hmda$row[is_exact][1], hmda$row[dti == "<20%"][1], hmda$row[dti == ">60%"][1]),
  c("debt_to_income_ratio", "income", "loan_amount", "action_taken"))

# 8. Same number written more than one way
fmt_tab <- rbindlist(lapply(numeric_cols, function(cn) {
  x <- hmda[[cn]]; v <- num_or_na(x); ok <- !is.na(v)
  d <- data.table(txt = x[ok], val = v[ok])[, .(spellings = uniqueN(txt), rows = .N), by = val][spellings > 1]
  data.table(Column = cn, `Numbers written more than one way` = nrow(d), `Rows involved` = sum(d$rows))
}))[`Numbers written more than one way` > 0]
r <- c(hmda$row[hmda$loan_to_value_ratio == "80"][1], hmda$row[hmda$loan_to_value_ratio == "80.00000"][1],
       hmda$row[hmda$interest_rate == "7.000"][1])
add_problem("The same number written more than one way",
  paste0(nrow(fmt_tab), " numeric columns (table below)"),
  "For example 80 and 80.00000 in loan_to_value_ratio. As text these look like different categories; as numbers they are the same. This disappears once the column is stored as a number.",
  r, c("loan_to_value_ratio", "loan_amount", "interest_rate"))

# 9. Two ways of writing 'missing' in the same column
two_na <- rbindlist(lapply(cols, function(cn) data.table(Column = cn,
  Blank = sum(hmda[[cn]] == ""), `Text NA` = sum(hmda[[cn]] == "NA"))))[Blank > 0 & `Text NA` > 0]
r <- c(hmda$row[hmda$discount_points == ""][1:2], hmda$row[hmda$discount_points == "NA"][1])
add_problem("Missing written two ways (blank and \"NA\") in the same column",
  paste0(nrow(two_na), " columns: ", paste(two_na$Column, collapse = ", ")),
  "Some missing cells are empty and some hold the text NA. The dictionary does not say whether the two mean different things (UNDOCUMENTED).",
  r, c("discount_points", "lender_credits", "action_taken"))

# 10. Values that are not in the dictionary's list of allowed values
bad_tab <- rbindlist(lapply(names(allowed), function(cn) {
  x <- hmda[[cn]]; bad <- x[!(x %in% allowed[[cn]]) & x != ""]
  if (!length(bad)) return(NULL)
  tb <- table(bad)
  data.table(Column = cn, `Values not in the dictionary (count)` =
    paste(paste0(names(tb), " (", fmt(as.integer(tb)), ")"), collapse = "; "), Rows = length(bad))
}))
r <- c(hmda$row[hmda$derived_dwelling_category == "Multifamily:Site-Built"][1],
       hmda$row[hmda$applicant_credit_score_type == "11"][1],
       hmda$row[hmda$`co-applicant_age` == "<25"][1])
add_problem("Values spelled differently from, or missing in, the data dictionary",
  paste0(nrow(bad_tab), " columns (table below)"),
  paste0("Checked every coded column against the saved dictionary. Some are spelling differences (the file writes ",
         "'Multifamily:Site-Built' where the dictionary writes 'Multifamily:Site-Built (5+ Units)'); some are codes the dictionary ",
         "lists only for a different column (codes 10 to 15 in applicant_credit_score_type are listed only under co-applicant)."),
  r, c("derived_dwelling_category", "applicant_credit_score_type", "co-applicant_age"))

# 11. Missing state_code
r <- hmda$row[hmda$state_code == "NA"]
add_problem("state_code written as NA", fmt(length(r)),
  "The county_code is 06073 (San Diego, California) on every row, but state_code says NA on these rows.",
  r, c("state_code", "county_code", "census_tract", "tract_population"))

# 12. Dates outside the stated period
add_problem("Dates outside the stated period (2024)", paste0(fmt(sum(hmda$activity_year != "2024")), " rows"),
  "activity_year is the only date in the file and it is 2024 on every row. No problem found.",
  integer(0), c("activity_year"))

# 13. Columns stored as the wrong type
wrong_type <- c(numeric_cols[sapply(numeric_cols, function(cn) any(is.na(num_or_na(hmda[[cn]][!is_missing(hmda[[cn]])]))))])
r <- c(hmda$row[hmda$interest_rate == "Exempt"][1], hmda$row[hmda$total_units == "5-24"][1], hmda$row[hmda$census_tract != ""][1])
add_problem("Columns that would be read as the wrong type",
  paste0(length(wrong_type), " numeric columns contain text; plus total_units, census_tract and county_code (see explanation)"),
  paste0("Numeric columns that contain text such as Exempt would be read by R as text: ", paste(wrong_type, collapse = ", "),
         ". total_units mixes counts (1 to 4) with ranges (5-24 and up). census_tract and county_code look like numbers ",
         "but are codes with a leading zero (06073...) and must stay text, or the zero is lost. Coded columns such as ",
         "action_taken are numbers that stand for categories."),
  r, c("interest_rate", "total_units", "census_tract", "county_code"))

# 14. Columns the data dictionary does not explain
add_problem("Columns the data dictionary does not explain", "2 columns: loan_to_value_ratio, applicant_age",
  paste0("loan_to_value_ratio has no entry under that name; the dictionary has an entry called combined_loan_to_value_ratio, ",
         "and no file column has that name. Whether the two are the same field is not stated on the saved page (UNCONFIRMED). ",
         "applicant_age has no entry with that name; the page shows an entry headed 'ageapplicant' with the description ",
         "'The age of the applicant', which appears to be the same field with a broken heading (UNCONFIRMED). ",
         "Also: ffiec_msa_md_median_family_income takes one value (119,500) on every row, and derived_msa-md and county_code ",
         "also take one value, so these columns cannot separate one application from another."),
  hmda$row[1:3], c("loan_to_value_ratio", "applicant_age", "ffiec_msa_md_median_family_income", "derived_msa-md"))

# ---------------------------------------------------------------------------
# Write the report
out <- c("# Data audit",
  "",
  "Prompt 5.1: what the raw data looked like before cleaning. Made by `scripts/02_audit_raw_data.R`,",
  "which only reads `data/raw/county_06073.csv` and changes nothing. Re-run the script to rebuild this page.",
  "",
  paste0("- File: `", data_file, "`, ", fmt(n), " rows, ", length(cols), " columns."),
  "- One row is one mortgage application or loan record. The file has **no identifier column**.",
  "- Every column was read as text so that nothing was converted before being checked.",
  "- A cell counts as **missing** when it is empty or holds the text `NA`. Note that in some columns the publisher uses `NA` as a real code (for example conforming_loan_limit NA = Not Applicable), so the missing share there includes that code.",
  "- Numeric columns: statistics use only cells that read as numbers; text such as Exempt is counted separately in the last column. Special codes (1111, 8888, 9999) are not in numeric columns.",
  "- 'Row' in the examples is the row number in the raw file, counting the first row after the header as 1.",
  "",
  "## 1. Profile of every column",
  "",
  md_table(profile),
  "",
  "## 2. Problems found",
  "",
  "Summary (details and three example rows for each are below):",
  "",
  md_table(data.table(`#` = seq_along(problems),
                      Problem = sapply(problems, `[[`, "title"),
                      Count = sapply(problems, `[[`, "count"))),
  "")
for (i in seq_along(problems)) {
  p <- problems[[i]]
  out <- c(out, paste0("### ", i, ". ", p$title), "", paste0("**Count:** ", p$count), "", p$explain, "")
  if (nrow(p$ex)) {
    ex <- copy(p$ex)[, row := fmt(row)]
    out <- c(out, "Example rows:", "", md_table(ex), "")
  }
  if (grepl("^Text \"Exempt\"", p$title)) out <- c(out, "Per-column counts of non-number text in numeric columns:", "", md_table(ex_tab), "")
  if (grepl("^Special codes", p$title)) out <- c(out, "Per-column counts:", "", md_table(code_tab), "")
  if (grepl("more than one way", p$title)) out <- c(out, md_table(fmt_tab), "")
  if (grepl("^Values spelled", p$title)) out <- c(out, md_table(bad_tab), "")
}
writeLines(out, out_file)
cat("Wrote", out_file, "with", nrow(profile), "column profiles and", length(problems), "problems.\n")
