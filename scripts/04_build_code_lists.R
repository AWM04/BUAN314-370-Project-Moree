# 04_build_code_lists.R
# Documentation only: builds the code lists for every coded column and writes them into
# documentation/codebook.md, between the markers
#   <!-- CODE LISTS START --> and <!-- CODE LISTS END -->
# (the rest of the codebook is left as it is).
#
# For each coded column it lists every code with its meaning, taken from the publisher's
# data dictionary saved in data/raw, the page of the 2024 Filing Instructions Guide (FIG)
# that defines the same field, and how many rows of the raw file carry each code.
# It reads data/raw and changes no data.
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then
#   source("scripts/04_build_code_lists.R")
# or from a terminal in the project folder:
#   Rscript scripts/04_build_code_lists.R
# Packages used: data.table, xml2. Nothing here is random.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open ",
       "buan314-370-project-moree.Rproj in the project folder, then run this again.",
       call. = FALSE)
}
library(data.table)
library(xml2)

data_file <- "data/raw/county_06073.csv"
dict_file <- "data/raw/hmda_lar_data_fields_saved_2026-12-02.html"
codebook  <- "documentation/codebook.md"

hmda <- fread(data_file, colClasses = "character", na.strings = NULL)

# --- 1. Read the dictionary page as lines of text --------------------------------
txt <- xml_text(xml_find_first(read_html(dict_file), "//body"))
txt <- gsub("\u200b", "", txt)                # invisible zero-width spaces after headings
txt <- gsub("\ufffd|\u2013", "-", txt)         # broken or long dash characters on the page
lines <- trimws(unlist(strsplit(txt, "\n")))
lines <- lines[lines != ""]

dict_heading <- function(col) if (col == "applicant_age") "ageapplicant" else col
entry <- function(col) {
  i <- which(lines == dict_heading(col))[1]
  if (is.na(i)) return(NULL)
  j <- i + 1
  desc <- sub("^Description: *", "", lines[j])
  vals <- character(0)
  k <- j + 1
  while (k <= length(lines) && !(lines[k] %in% c(names(hmda), "ageapplicant", "combined_loan_to_value_ratio")) &&
         !grepl("^Census fields", lines[k])) {
    if (!grepl("^Values:|^Varying values", lines[k])) vals <- c(vals, lines[k])
    k <- k + 1
  }
  list(desc = desc, vals = vals)
}

# Split "1 - Loan originated" into code and meaning; "C (Conforming)" into C and Conforming;
# a bare value such as "Male" or "25-34" is its own meaning.
split_val <- function(v) {
  if (grepl("^[0-9]+ - ", v)) return(c(sub(" - .*", "", v), sub("^[0-9]+ - ", "", v)))
  if (grepl("^[A-Z]+ \\(.*\\)$", v)) return(c(sub(" .*", "", v), sub("^[A-Z]+ \\((.*)\\)$", "\\1", v)))
  c(v, v)
}

# Meanings for bare values that the dictionary lists without words.
bare_meaning <- function(col, code) {
  if (grepl("age$", col) && code == "8888") return("Not applicable (FIG p. 71)")
  if (grepl("age$", col) && code == "9999") return("No co-applicant (FIG p. 71)")
  if (grepl("age$", col)) return(paste0("Age band, in years: ", code))
  if (col == "debt_to_income_ratio") {
    if (code == "NA") return("Not applicable: the requirement to report does not apply (FIG p. 82, note a)")
    if (code == "Exempt") return("Exempt: lender not reporting under the 2018 HMDA Rule (FIG p. 82, note b)")
    if (grepl("^[0-9]+%$", code)) return(paste0("Exact ratio of ", code))
    return(paste0("Ratio in the range ", code))
  }
  if (col == "total_units") return(paste0("Number of units: ", code))
  if (grepl("above_62$", col) && code == "NA") return("NA: listed without a meaning (UNDOCUMENTED). In this file it occurs on exactly the rows where the matching age is 8888 or 9999")
  code
}

# --- 2. Which columns are coded, and where the FIG defines each one ----------------
# FIG page = PDF page of documentation/sources/2024-hmda-fig.pdf (printed page is one lower).
# "public file only" = a field the publisher adds to the public file; it is not in the FIG.
fig <- c(
  derived_loan_product_type = "public file only (built from loan_type and lien_status)",
  derived_dwelling_category = "public file only (built from construction_method and total_units)",
  conforming_loan_limit = "public file only",
  derived_ethnicity = "public file only (built from the ethnicity fields)",
  derived_race = "public file only (built from the race fields)",
  derived_sex = "public file only (built from the sex fields)",
  action_taken = "p. 61", purchaser_type = "pp. 72-73", preapproval = "p. 60", loan_type = "p. 59",
  loan_purpose = "pp. 59-60", lien_status = "p. 74", reverse_mortgage = "p. 93",
  `open-end_line_of_credit` = "pp. 93-94", business_or_commercial_purpose = "p. 94",
  hoepa_status = "p. 74", negative_amortization = "p. 84", interest_only_payment = "p. 84",
  balloon_payment = "p. 84", other_nonamortizing_features = "p. 85", construction_method = "p. 60",
  occupancy_type = "pp. 60-61", manufactured_home_secured_property_type = "p. 86",
  manufactured_home_land_property_interest = "p. 86",
  total_units = "p. 87 (lenders report the number; the public file groups 5 and more into ranges)",
  debt_to_income_ratio = "p. 82 (lenders report the number; the public file groups most values into ranges)",
  applicant_credit_score_type = "pp. 75-77", `co-applicant_credit_score_type` = "pp. 75-77",
  applicant_ethnicity_observed = "p. 66", `co-applicant_ethnicity_observed` = "p. 66",
  applicant_race_observed = "p. 69", `co-applicant_race_observed` = "p. 69",
  applicant_sex = "pp. 70-71", `co-applicant_sex` = "pp. 70-71",
  applicant_sex_observed = "p. 70", `co-applicant_sex_observed` = "p. 70",
  applicant_age = "p. 71 (lenders report age in years; the public file groups it into bands)",
  `co-applicant_age` = "p. 71 (lenders report age in years; the public file groups it into bands)",
  applicant_age_above_62 = "public file only", `co-applicant_age_above_62` = "public file only",
  submission_of_application = "pp. 87-88", initially_payable_to_institution = "p. 88"
)
for (i in 1:5) {
  fig[paste0("applicant_ethnicity-", i)] <- "pp. 64-65"; fig[paste0("co-applicant_ethnicity-", i)] <- "pp. 64-65"
  fig[paste0("applicant_race-", i)] <- "pp. 66-68";      fig[paste0("co-applicant_race-", i)] <- "pp. 66-68"
  fig[paste0("aus-", i)] <- "pp. 89-90"
}
for (i in 1:4) fig[paste0("denial_reason-", i)] <- "pp. 77-78"

# Codes that the FIG allows but the public dictionary leaves out of that column's list.
fig_extra <- list(
  applicant_credit_score_type = rbind(c("10", "No co-applicant (allowed for co-applicant only; FIG p. 76)"),
                                      c("11", "FICO Score 9 (FIG p. 76; edit p. 120)"),
                                      c("12", "FICO Score 8 (FIG p. 76; edit p. 120)"),
                                      c("13", "FICO Score 10 (FIG p. 76; edit p. 120)"),
                                      c("14", "FICO Score 10T (FIG p. 76; edit p. 120)"),
                                      c("15", "VantageScore 4.0 (FIG p. 76; edit p. 120)")),
  `denial_reason-1` = rbind(c("1111", "Exempt (FIG p. 78)")))
for (i in 2:5) fig_extra[[paste0("aus-", i)]] <- rbind(c("5", "Other (FIG p. 89; edit p. 135)"))
fig_extra[["aus-2"]] <- NULL   # the dictionary already lists 5 for aus-2

# What a blank cell means in the "extra entry" columns (FIG says to leave them blank).
blank_note <- function(col) {
  if (grepl("ethnicity-[2-5]$", col)) return("Left blank: no further ethnicity given (FIG p. 65, note e)")
  if (grepl("race-[2-5]$", col))      return("Left blank: no further race given (FIG p. 68, note e)")
  if (grepl("^aus-[2-5]$", col))      return("Left blank: no further underwriting system used (FIG p. 89, note a)")
  if (grepl("^denial_reason-[2-4]$", col)) return("Left blank: fewer reasons, or not applicable / exempt in reason 1 (FIG p. 78, notes b-d)")
  "Blank (meaning UNDOCUMENTED)"
}

# --- 3. Build one table per coded column ---------------------------------------
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
esc <- function(x) gsub("\\|", "\\\\|", x)
out <- c("<!-- CODE LISTS START -->",
  "## Code lists for every coded column",
  "",
  "Made by `scripts/04_build_code_lists.R` from the raw file (re-run it to rebuild this section). For each coded column: every code, its meaning and the number of raw-file rows that carry it (out of 92,854).",
  "",
  "- **Meaning** comes from the publisher's data dictionary saved in `data/raw/hmda_lar_data_fields_saved_2026-12-02.html`, unless the row says FIG.",
  "- **FIG** is the *Filing Instructions Guide for HMDA data collected in 2024*, `documentation/sources/2024-hmda-fig.pdf`. Page numbers are PDF pages; the printed page number is one lower. \"Public file only\" means the field is added to the public file by the publisher and does not appear in the FIG.",
  "- A code listed with 0 rows is allowed but does not occur in San Diego County 2024. A value marked **not in the dictionary's list** appears in the file but not in that column's list on the dictionary page.",
  "- Number columns (amounts, rates, terms, census figures) have no code list; their special values (NA, Exempt, blank) are explained in the section \"Code meanings in the raw data\" below.",
  "")
coded <- names(fig)
coded <- coded[order(match(coded, names(hmda)))]
summary_rows <- list()
label_rows <- list()   # machine-readable labels for the cleaning script (documentation/code_labels.csv)
for (col in coded) {
  e <- entry(col)
  vals <- if (length(e$vals)) do.call(rbind, lapply(e$vals, split_val)) else matrix(character(0), ncol = 2)
  src <- rep("dictionary", nrow(vals))
  if (!is.null(fig_extra[[col]])) {
    ex <- fig_extra[[col]]
    if (col == "applicant_credit_score_type") ex <- ex[ex[, 1] != "10", , drop = FALSE]
    vals <- rbind(vals, ex); src <- c(src, rep("FIG", nrow(ex)))
  }
  obs <- table(hmda[[col]])
  # the public file writes some bands without the space the dictionary uses (for example "<25" for "< 25")
  norm <- function(x) sub("^([0-9]+)%$", "\\1", gsub(" ", "", x))   # "< 25" = "<25"; "36%" = "36"
  key <- norm(vals[, 1])
  n_rows <- sapply(key, function(k) { m <- names(obs)[norm(names(obs)) == k]; if (length(m)) sum(obs[m]) else 0L })
  shown_as <- sapply(key, function(k) { m <- names(obs)[norm(names(obs)) == k]; if (length(m) && !(m %in% vals[, 1])) paste0(" (written \"", m, "\" in the file)") else "" })
  mean_txt <- ifelse(vals[, 1] == vals[, 2], mapply(bare_meaning, col, vals[, 1]), vals[, 2])
  tab <- data.table(Code = vals[, 1], Meaning = paste0(mean_txt, shown_as),
                    Source = src, Rows = as.integer(n_rows))
  # short labels, matched to the value as it is written in the file
  file_val <- sapply(key, function(k) { m <- names(obs)[norm(names(obs)) == k]; if (length(m)) m[1] else NA_character_ })
  short <- ifelse(vals[, 1] != vals[, 2], sub(" \\(FIG.*$", "", vals[, 2]),
                  ifelse(grepl("age$", col) & vals[, 1] == "8888", "Not applicable",
                  ifelse(grepl("age$", col) & vals[, 1] == "9999", "No co-applicant",
                  ifelse(is.na(file_val), vals[, 1], file_val))))   # bare values keep the file's spelling (step 18)
  lab <- data.table(column = col, value_in_file = ifelse(is.na(file_val), vals[, 1], file_val), label = short)
  # values in the file that match nothing in the list
  left <- setdiff(names(obs), names(obs)[norm(names(obs)) %in% key])
  for (v in left) {
    if (col == "derived_dwelling_category") {
      m <- paste0("Same as \"", v, " (5+ Units)\" in the dictionary; the file leaves off \"(5+ Units)\"; the publisher does not say why")
      s <- "dictionary"
    } else if (v == "") { m <- blank_note(col); s <- if (grepl("UNDOCUMENTED", m)) "-" else "FIG" }
    else { m <- "**not in the dictionary's list** (meaning UNDOCUMENTED)"; s <- "-" }
    tab <- rbind(tab, data.table(Code = if (v == "") "(blank)" else v, Meaning = m, Source = s, Rows = as.integer(obs[which(names(obs) == v)])))
    lab <- rbind(lab, data.table(column = col, value_in_file = v, label = if (v == "") "(blank)" else v))
  }
  label_rows[[col]] <- lab
  if (sum(tab$Rows) != nrow(hmda)) { print(col); print(tab); stop("row counts do not add up for ", col) }   # every row is accounted for in each column
  undocumented <- sum(tab$Rows[grepl("UNDOCUMENTED", tab$Meaning)])
  summary_rows[[col]] <- data.table(Column = col, Codes = nrow(tab), `Rows with an undocumented value` = undocumented)
  out <- c(out, paste0("### ", col), "",
           paste0("*", esc(e$desc), "*  "),
           paste0("FIG: ", fig[[col]]), "",
           "| Code | Meaning | Source | Rows |", "| --- | --- | --- | --- |",
           paste0("| ", esc(tab$Code), " | ", esc(tab$Meaning), " | ", tab$Source, " | ", fmt(tab$Rows), " |"), "")
}
summ <- rbindlist(summary_rows)
out <- c(out, "### Check", "",
  paste0(nrow(summ), " coded columns listed. In every one, the row counts add up to 92,854. ",
         sum(summ$`Rows with an undocumented value` > 0), " columns have values whose meaning is UNDOCUMENTED: ",
         if (any(summ$`Rows with an undocumented value` > 0))
           paste(paste0(summ[`Rows with an undocumented value` > 0]$Column, " (", fmt(summ[`Rows with an undocumented value` > 0]$`Rows with an undocumented value`), " rows)"), collapse = ", ")
         else "none", "."),
  "<!-- CODE LISTS END -->")

# --- 4. Put the section into the codebook (replace it if it is already there) ---
cb <- readLines(codebook)
s <- grep("<!-- CODE LISTS START -->", cb, fixed = TRUE); f <- grep("<!-- CODE LISTS END -->", cb, fixed = TRUE)
if (length(s) && length(f)) {
  cb <- c(cb[seq_len(s - 1)], out, cb[-seq_len(f)])
} else {
  at <- grep("^## Code meanings in the raw data", cb)
  cb <- if (length(at)) c(cb[seq_len(at - 1)], out, "", cb[at:length(cb)]) else c(cb, "", out)
}
writeLines(cb, codebook)
fwrite(rbindlist(label_rows), "documentation/code_labels.csv")
cat("Wrote documentation/code_labels.csv (one row per column and value, with its label)\n")
cat("Wrote code lists for", nrow(summ), "coded columns into", codebook, "\n")
print(summ[`Rows with an undocumented value` > 0])
