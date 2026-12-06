# 07_validate_data.R
# Prompt 5.5: tests that guard the processed data. It only checks; it changes nothing.
# Every test runs, the results are printed and saved to documentation/validation_results.md,
# and then, if any test failed, the script stops with a clear message naming the failures.
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then
#   source("scripts/07_validate_data.R")
# or from a terminal in the project folder:
#   Rscript scripts/07_validate_data.R
# Packages used: data.table, digest. Nothing here is random.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open ",
       "buan314-370-project-moree.Rproj in the project folder, then run this again.",
       call. = FALSE)
}
library(data.table)
library(digest)

d      <- readRDS("data/processed/hmda_clean.rds")
raw    <- fread("data/raw/county_06073.csv", colClasses = "character", na.strings = NULL)
ranges <- fread("documentation/codebook_ranges.csv")                       # from scripts/06_build_codebook.R
labs   <- fread("documentation/code_labels.csv", colClasses = "character", na.strings = NULL)  # from scripts/04
labs[, column := gsub("-", "_", column)]
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

results <- list()
check <- function(no, test, pass, detail) {
  results[[length(results) + 1]] <<- data.table(`#` = no, Test = test, Result = if (isTRUE(pass)) "PASS" else "FAIL", Detail = detail)
  cat(sprintf("%-3s %-4s %s | %s\n", no, if (isTRUE(pass)) "PASS" else "FAIL", test, detail))
}

# 1. The raw file is unchanged (checksum recorded in documentation/data_provenance.md)
expected_sha <- "1d3603da915a34464d0cc6ade81b9789828ce2a3a9970393e6a9f393bc2b5c06"
sha <- digest("data/raw/county_06073.csv", algo = "sha256", file = TRUE)
check(1, "Raw file unchanged (SHA-256 matches the provenance record)", sha == expected_sha, substr(sha, 1, 16))

# 2. The identifier is unique. The publisher removed the identifier, so there is none to test.
#    The nearest check: rows are unique apart from the extra copies that step 2 flagged.
dups <- duplicated(raw)
check(2, "Identifier unique: no identifier exists. Instead: every exact duplicate is flagged in duplicate_row, and nothing else is",
      identical(as.integer(dups), d$duplicate_row),
      paste0(fmt(sum(dups)), " duplicates in raw, ", fmt(sum(d$duplicate_row)), " flagged"))
key_cols <- setdiff(names(d), c("duplicate_row"))
check(3, "No exact duplicates among rows not flagged as duplicates",
      !any(duplicated(d[duplicate_row == 0, ..key_cols])),
      paste0(fmt(sum(duplicated(d[duplicate_row == 0, ..key_cols]))), " found"))

# 4. Row count
check(4, "Row count equals 92,854", nrow(d) == 92854, paste0(fmt(nrow(d)), " rows"))
cb <- readLines("documentation/codebook.md")
cb_rows <- length(grep("^\\| [a-z_0-9]+ \\| ", cb[seq(grep("VARIABLES START", cb), grep("VARIABLES END", cb))]))
check(5, "Column count equals 109 (and the codebook table has one row per column)",
      ncol(d) == 109 && cb_rows == ncol(d),
      paste0(ncol(d), " columns; ", cb_rows, " codebook rows"))
# Note: the first run (Prompt 5.5) subtracted 1 for a header row that the pattern above never matches
# (the header starts with a capital N), so it counted 108 and failed. Austin approved removing the "- 1".

# 6. Every numeric variable lies inside its codebook range
bad_num <- ranges[, {
  v <- d[[variable]]; v <- v[!is.na(v)]
  .(outside = sum(v < min | v > max | (strictly_positive & v <= 0)))
}, by = variable][outside > 0]
check(6, paste0("Every numeric variable (", nrow(ranges), ") lies inside its codebook range"),
      nrow(bad_num) == 0,
      if (nrow(bad_num)) paste(paste0(bad_num$variable, " (", fmt(bad_num$outside), ")"), collapse = ", ") else "0 values outside")
not_in_codebook <- setdiff(names(d)[sapply(d, is.numeric)], ranges$variable)
check(7, "Every numeric variable has a range in the codebook", length(not_in_codebook) == 0,
      if (length(not_in_codebook)) paste(not_in_codebook, collapse = ", ") else "all covered")

# 8. Every categorical variable takes only its codebook values
fac <- names(d)[sapply(d, is.factor)]
bad_cat <- rbindlist(lapply(fac, function(cn) {
  allowed <- if (cn == "debt_to_income_ratio") c("<20%", "20%-<30%", "30%-<36%", as.character(36:49), "50%-60%", ">60%") else labs[column == cn, label]
  obs <- unique(as.character(d[[cn]])); obs <- obs[!is.na(obs)]
  extra <- setdiff(obs, allowed)
  if (length(extra)) data.table(variable = cn, values = paste(extra, collapse = "; ")) else NULL
}))
check(8, paste0("Every categorical variable (", length(fac), ") takes only its codebook values"), nrow(bad_cat) == 0,
      if (nrow(bad_cat)) paste(paste0(bad_cat$variable, ": ", bad_cat$values), collapse = " / ") else "no other values")
na_fac <- fac[sapply(fac, function(cn) cn != "debt_to_income_ratio" && anyNA(d[[cn]]))]
check(9, "No category column has a value that failed to match a label (would show as missing)", length(na_fac) == 0,
      if (length(na_fac)) paste(na_fac, collapse = ", ") else "none")

# 10. The row accounting in the wrangling log adds up
wl <- readLines("documentation/wrangling_log.md")
wl_rows <- grep("^\\| [0-9]+ \\|", wl, value = TRUE)
parts <- lapply(strsplit(wl_rows, " \\| "), trimws)
before <- as.numeric(gsub(",", "", sapply(parts, function(p) p[length(p) - 2])))
after  <- as.numeric(gsub(",", "", sapply(parts, function(p) p[length(p) - 1])))
removed <- sum(before - after)
check(10, "Wrangling log accounting: raw rows minus rows removed equals processed rows",
      nrow(raw) - removed == nrow(d) && before[1] == nrow(raw) && tail(after, 1) == nrow(d),
      paste0(fmt(nrow(raw)), " - ", fmt(removed), " = ", fmt(nrow(raw) - removed), "; processed ", fmt(nrow(d)),
             "; ", length(wl_rows), " steps logged"))
check(11, "Wrangling log covers all 21 plan steps", setequal(as.numeric(sapply(parts, function(p) gsub("\\|", "", p[1]))), 1:21),
      paste0(length(unique(sapply(parts, `[`, 1))), " distinct steps"))

# 12-15. The targets and flags agree with the raw file and the plan
act <- raw$action_taken
check(12, "approved = 1 for action 1-2, 0 for action 3, missing otherwise",
      identical(d$approved, fifelse(act %in% c("1", "2"), 1L, fifelse(act == "3", 0L, NA_integer_))),
      paste0("1: ", fmt(sum(d$approved == 1, na.rm = TRUE)), ", 0: ", fmt(sum(d$approved == 0, na.rm = TRUE)), ", missing: ", fmt(sum(is.na(d$approved)))))
check(13, "originated = 1 exactly for action 1", identical(d$originated, as.integer(act == "1")), paste0(fmt(sum(d$originated)), " originated"))
cc <- as.integer(!is.na(d$approved) & complete.cases(d[, c("loan_amount", "loan_to_value_ratio", "dti_num", "income", "property_value", "loan_term"), with = FALSE]))
check(14, "complete_case matches its definition", identical(cc, d$complete_case), paste0(fmt(sum(d$complete_case)), " rows flagged"))
check(15, "Interest rate is present only where a rate can exist (no rate on denied applications)",
      !any(!is.na(d$interest_rate) & act == "3"), paste0(fmt(sum(!is.na(d$interest_rate) & act == "3")), " denied rows with a rate"))

# --- Report -------------------------------------------------------------------------
res <- rbindlist(results)
n_fail <- sum(res$Result == "FAIL")
md <- c("# Validation results (Prompt 5.5)", "",
  paste0("Made by `scripts/07_validate_data.R` on ", format(Sys.Date()), ". The script only checks the processed data in `data/processed/hmda_clean.rds`; it changes nothing. ",
         nrow(res), " tests: ", sum(res$Result == "PASS"), " pass, ", n_fail, " fail."), "",
  "| # | Test | Result | Detail |", "| --- | --- | --- | --- |",
  paste0("| ", res$`#`, " | ", gsub("\\|", "\\\\|", res$Test), " | ", res$Result, " | ", gsub("\\|", "\\\\|", res$Detail), " |")),
  "", "## History", "",
  "- First run: 14 pass, 1 fail. Test 5 failed because the test itself subtracted 1 for a header row that its pattern never matched, so it counted 108 codebook rows instead of 109. The data and the codebook were not at fault.",
  "- Austin approved correcting the test (removing the \"- 1\"). Nothing else in any test was changed. Second run: results above.")
writeLines(md, "documentation/validation_results.md")
cat("\n", nrow(res), "tests:", sum(res$Result == "PASS"), "pass,", n_fail, "fail. Saved to documentation/validation_results.md\n")
if (n_fail > 0) stop("Validation failed: ", paste(res[Result == "FAIL", paste0("#", `#`, " ", Test)], collapse = "; "), call. = FALSE)
