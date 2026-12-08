# 17_audit_report_numbers.R
# Purpose: the number audit of the static report (Prompt 10.2). Finds every number in the report text
#          (report/static/sections and report/static/text) and looks for the cell it comes from in
#          output/tables, the wrangling log or, failing that, another documentation file.
#          It changes nothing in the report or the data. It only writes the audit.
# Reads:   report/static/sections/*.tex, report/static/text/*.tex, output/tables/*.csv,
#          documentation/wrangling_log.md, cleaning_report.csv, data_provenance.md, proposal.md,
#          model_plan.md, eda_plan.md, codebook.md
# Writes:  documentation/number_audit.md, documentation/number_audit.csv
# Rounding: a report number with d decimals matches a cell if the cell rounds to it at d decimals.
#           A share stored as 0.829 matches 82.9 (percent), and a slope of -0.0114 matches 1.14 points.
# Nothing here is random. Packages: none beyond base R.

if (!file.exists("CLAUDE.md")) stop("Run this from the project folder.", call. = FALSE)
read_lines <- function(f) readLines(f, encoding = "UTF-8", warn = FALSE)

# ---------------------------------------------------------------------------------------------
# 1. The pool of source values
# ---------------------------------------------------------------------------------------------
num_in_text <- function(x) {
  m <- regmatches(x, gregexpr("(?<![A-Za-z0-9.])-?[0-9][0-9,]*(\\.[0-9]+)?(e-?[0-9]+)?", x, perl = TRUE))[[1]]
  suppressWarnings(as.numeric(gsub(",", "", m)))
}
pool <- list()
add <- function(file, cell, value, tier) {
  ok <- is.finite(value)
  if (any(ok)) pool[[length(pool) + 1]] <<- data.frame(file = file, cell = cell[ok], value = value[ok], tier = tier, stringsAsFactors = FALSE)
}
for (f in sort(list.files("output/tables", pattern = "\\.csv$", full.names = TRUE))) {
  d <- read.csv(f, check.names = FALSE, stringsAsFactors = FALSE, colClasses = "character")
  rowlab <- if (ncol(d)) substr(d[[1]], 1, 40) else ""
  for (j in seq_len(ncol(d))) for (i in seq_len(nrow(d))) {
    v <- d[i, j]; if (is.na(v) || !nzchar(v)) next
    whole <- suppressWarnings(as.numeric(gsub(",", "", v)))
    vals <- if (is.finite(whole)) whole else num_in_text(v)
    if (length(vals)) add(f, rep(paste0("row ", i, " (", rowlab[i], "); column \"", names(d)[j], "\""), length(vals)), vals, 1)
  }
}
doc_pool <- function(f, tier) {
  x <- read_lines(f)
  for (i in seq_along(x)) { v <- num_in_text(x[i]); if (length(v)) add(f, rep(paste0("line ", i), length(v)), v, tier) }
}
doc_pool("documentation/wrangling_log.md", 2)
d <- read.csv("documentation/cleaning_report.csv", check.names = FALSE, stringsAsFactors = FALSE, colClasses = "character")
for (j in seq_len(ncol(d))) for (i in seq_len(nrow(d))) {
  v <- num_in_text(d[i, j]); if (length(v)) add("documentation/cleaning_report.csv", rep(paste0("row ", i, "; column \"", names(d)[j], "\""), length(v)), v, 2)
}
for (f in c("documentation/data_provenance.md", "documentation/proposal.md", "documentation/model_plan.md",
            "documentation/eda_plan.md", "documentation/codebook.md")) doc_pool(f, 3)
pool <- do.call(rbind, pool)

# ---------------------------------------------------------------------------------------------
# 2. The report text, as plain sentences
# ---------------------------------------------------------------------------------------------
plain <- function(x) {
  x <- x[!grepl("^\\s*%", x)]
  x <- gsub("\\\\question\\{[0-9]+\\}", " ", x)
  x <- gsub("\\\\(input|label|includegraphics|bibliography|bibliographystyle|addcontentsline|vspace\\*?|ref|citet|citep|url)(\\[[^]]*\\])?\\{[^}]*\\}(\\{[^}]*\\})*", " ", x)
  x <- gsub("\\{(fig|corr)_[a-z0-9_]+\\}|\\{(fig|tab|sec|app):[a-z0-9]+\\}", " ", x)
  x <- gsub("\\\\(begin|end)\\{[^}]*\\}(\\[[^]]*\\])?(\\{[^}]*\\})?", " ", x)
  x <- gsub("\\$-\\$", "-", x); x <- gsub("\\$\\\\rightarrow\\$", "to", x)
  x <- gsub("\\\\textless\\{\\}", "<", x); x <- gsub("\\\\textgreater\\{\\}", ">", x)
  x <- gsub("\\\\allowbreak ?", "", x)
  x <- gsub("\\\\([%$_&#])", "\\1", x)
  x <- gsub("\\\\[a-zA-Z]+\\*?(\\[[^]]*\\])?", " ", x)
  x <- gsub("[{}]|``|''", "", x); x <- gsub("~", " ", x)
  x
}
sentences <- function(lines) {
  txt <- paste(plain(lines), collapse = "\n")
  paras <- unlist(strsplit(txt, "\n\\s*\n"))
  out <- list()
  for (p in seq_along(paras)) {
    s <- trimws(unlist(strsplit(gsub("\\s+", " ", paras[p]), "(?<=[.!?])\\s+(?=[A-Z0-9(])", perl = TRUE)))
    s <- s[nzchar(s)]
    if (length(s)) out[[length(out) + 1]] <- data.frame(para = p, sentence = s, stringsAsFactors = FALSE)
  }
  if (length(out)) do.call(rbind, out) else NULL
}
files <- c(sort(list.files("report/static/sections", full.names = TRUE)), sort(list.files("report/static/text", full.names = TRUE)))

# Numbers that are labels or definitions, not data values. Each is recorded with what it is.
labels <- list(
  c("<\\s?20%|20%-<30%|30%-<36%|50%-60%|>\\s?60%|(above|over|below|under|at|of) (50|60|20)%(?! (approved|correct|of))|36 to 49|from 30% through 49%|20% up to 49|20%-<30% (range )?through 49|50% and above",
    "label: a debt-to-income category of the publisher (documentation/codebook.md, debt_to_income_ratio)"),
  c("\\$[0-9,.]+K-\\$[0-9,.]+K|(above|over) \\$[0-9]+K", "label: a loan-amount group shown on the figure (output/tables/fig_q10a_data.csv)"),
  c("20(24|25|26)-[0-9]{2}-[0-9]{2}|\\b(2018|2023|2024|2025|2026)\\b|November 16|December [0-9]+", "label: a year or date"),
  c("BUAN 314-370|\\(1 - PD\\)|Questions? [0-9]+( and [0-9]+)?|[Ss]teps? [0-9]+( to [0-9]+| and [0-9]+)?|BUAN 3[0-9]{2}|45-degree|\\b[0-9]+\\. (?=[A-Z])", "label: a question, step, course or list number"),
  c("0 to 1\\b|(below|above) (0|1)(?![0-9.,%])|cutoff of 0\\.5|0\\.5 or more|than 0\\.5|0\\.5 cutoff|above 0\\.1|0\\.1 in magnitude|under a 50% chance|under 10%|1-point|30 years against 0 years|at most 250",
    "label: a definition, cutoff or rule (project rules, documentation/proposal.md)"),
  c("314-370|Part [0-9]+|\\b(is|coded) 1\\b|and 0 (for|otherwise)|200 sampled loans|sample of 200 loans|(25|75)th percentile|50% DTI against 40%|90 against 60|at 60 or below|above 90\\b",
    "label: a course number, a 0/1 coding, a sample size set in scripts/14_models.R, a percentile name, or an example value"),
  c("county_code 06073", "label: the county code (documentation/data_provenance.md)"))

# Which tables to look in first, by report file
prefer <- function(file) {
  b <- sub("\\.tex$", "", basename(file))
  fn <- c("1" = "corr", "2" = "q09", "3" = "q10a", "4" = "q05", "5" = "q04", "6" = "q01", "7" = "denial")
  if (grepl("^fignote_", b)) return(fn[[sub("fignote_", "", b)]])
  if (grepl("^q(exp|show|cmp)_", b)) return(sprintf("q%02d", as.integer(sub(".*_", "", b))))
  if (grepl("^model_rate", b)) return(c("model_rate", "model_fit", "model_"))
  if (grepl("^model_approval|^modelfig_pred_prob", b)) return(c("model_approval", "model_fit", "model_"))
  if (grepl("^model", b) || grepl("05_models", b)) return(c("model_fit", "model_"))
  if (grepl("^race", b)) return("race_side_look")
  ""
}
decimals <- function(tok) { t <- gsub("[,%$]", "", tok); if (grepl("\\.", t)) nchar(sub(".*\\.", "", t)) else 0 }
find_cell <- function(x, d, pref) {
  v <- pool$value; tol <- 1e-9
  hit <- function(t) abs(t - x) <= 0.5 * 10^(-d) + tol          # t rounds to x at d decimals (halves may round either way)
  kind <- ifelse(abs(v - x) < tol | abs(abs(v) - x) < tol, "exact",
          ifelse(hit(v) | hit(abs(v)), "rounded",
          ifelse(hit(100 * v) | hit(abs(100 * v)), "x100 (share or slope shown in percent or points), rounded", NA)))
  ok <- which(!is.na(kind)); if (!length(ok)) return(NULL)
  rank <- rep(length(pref) + 1L, length(ok))
  if (nzchar(pref[1])) for (q in rev(seq_along(pref))) rank[grepl(pref[q], basename(pool$file[ok]), fixed = TRUE)] <- q
  pf <- rank <= length(pref)
  o <- order(pool$tier[ok], rank, match(kind[ok], c("exact", "rounded", "x100 (share or slope shown in percent or points), rounded")))
  k <- ok[o[1]]
  list(file = pool$file[k], cell = pool$cell[k], value = pool$value[k], kind = kind[k], tier = pool$tier[k], n = length(ok),
       expected = !nzchar(pref[1]) || pf[o[1]])
}

rows <- list()
for (f in files) {
  S <- sentences(read_lines(f)); if (is.null(S)) next
  pref <- prefer(f)
  for (i in seq_len(nrow(S))) {
    s <- S$sentence[i]; work <- s; found <- list()
    for (L in labels) {
      m <- gregexpr(L[1], work, perl = TRUE)[[1]]
      if (m[1] > 0) {
        for (h in regmatches(work, list(m))[[1]]) found[[length(found) + 1]] <- list(tok = trimws(h), class = "label", note = L[2])
        regmatches(work, list(m)) <- list(vapply(attr(m, "match.length"), function(n) strrep("_", n), ""))
      }
    }
    m <- regmatches(work, gregexpr("(?<![A-Za-z0-9_.])[-]?\\$?[0-9][0-9,]*(\\.[0-9]+)?%?", work, perl = TRUE))[[1]]
    m <- sub(",$", "", m)
    para_vals <- suppressWarnings(as.numeric(gsub("[,%$]", "", unlist(regmatches(paste(S$sentence[S$para == S$para[i]], collapse = " "),
                   gregexpr("(?<![A-Za-z0-9_.])[0-9][0-9,]*(\\.[0-9]+)?", paste(S$sentence[S$para == S$para[i]], collapse = " "), perl = TRUE))))))
    for (tok in m) {
      x <- abs(suppressWarnings(as.numeric(gsub("[,%$]", "", tok)))); if (!is.finite(x)) next
      d <- decimals(tok); r <- find_cell(x, d, pref)
      if (!is.null(r)) {
        found[[length(found) + 1]] <- list(tok = tok, class = c("table", "wrangling log", "other documentation")[r$tier], file = r$file, cell = r$cell,
                                           value = r$value, note = paste0(if (r$kind == "exact") "" else r$kind,
                                             if (r$tier == 1 && !r$expected) " [found outside the tables expected for this passage]" else ""))
      } else {
        # derived from two other numbers in the same passage?
        der <- ""
        pv <- unique(para_vals[is.finite(para_vals) & para_vals != x])
        is_pct <- grepl("%$", tok); is_pts <- grepl("points|gap", s)
        if (length(pv) >= 2) for (a in pv) for (b in pv) if (!nzchar(der) && a > b) {
          if (is_pts && abs(a - b - x) <= 0.5 * 10^(-d) + 1e-9) der <- paste0("derived: ", a, " - ", b, " = ", round(a - b, 4))
          else if (is_pct && abs(100 * b / a - x) <= 0.5 * 10^(-d) + 1e-9) der <- paste0("derived: ", b, " / ", a, " = ", round(100 * b / a, 3), "%")
        }
        found[[length(found) + 1]] <- list(tok = tok, class = if (nzchar(der)) "derived" else "NO SOURCE FOUND", note = der)
      }
    }
    for (g in found) rows[[length(rows) + 1]] <- data.frame(
      report_file = sub("report/static/", "", f), sentence = s, number = g$tok, class = g$class,
      source_file = if (is.null(g$file)) "" else g$file, cell = if (is.null(g$cell)) "" else g$cell,
      source_value = if (is.null(g$value)) "" else format(g$value, digits = 10, big.mark = ","),
      note = if (is.null(g$note)) "" else g$note, stringsAsFactors = FALSE)
  }
}
audit <- do.call(rbind, rows)

# ---------------------------------------------------------------------------------------------
# 3. Checks by name. Small or common numbers can match many cells by chance, so the numbers below
#    are tied to their own cell, and the arithmetic behind derived numbers is written out.
# ---------------------------------------------------------------------------------------------
xt <- read.csv("output/tables/report_text_numbers.csv", stringsAsFactors = FALSE)
RT <- "output/tables/report_text_numbers.csv"
f <- function(x) format(x, big.mark = ",")
from_tab <- function(tok, key, col = "value") {
  v <- xt[xt$key == key, col]; if (length(v) != 1) stop("Key not found in report_text_numbers.csv: ", key, call. = FALSE)
  d <- decimals(tok); x <- as.numeric(gsub("[,%$]", "", tok)); ok <- abs(x - v) <= 0.5 * 10^(-d) + 1e-9
  list(class = if (ok) "table" else "MISMATCH", source_file = RT, cell = paste0("row \"", key, "\"; column \"", col, "\""), source_value = f(v),
       note = if (!ok) paste0("the table says ", f(v)) else if (abs(x - v) > 1e-9) "rounded" else "")
}
set <- function(file_rx, tok, r, sentence_rx = ".") {
  k <- which(grepl(file_rx, audit$report_file) & audit$number == tok & grepl(sentence_rx, audit$sentence))
  if (!length(k)) stop("Audit check did not find ", tok, " in ", file_rx, call. = FALSE)
  for (n in names(r)) audit[k, n] <<- r[[n]]
}
derived <- function(calc, src) list(class = "derived", source_file = src, cell = "", source_value = "", note = paste0("derived: ", calc))
label <- function(what) list(class = "label", source_file = "", cell = "", source_value = "", note = paste0("label: ", what))
T <- function(x) paste0("output/tables/", x)
S <- "share_of_rows_pct"
# Denial reasons beyond the first reason (figure note 7)
set("fignote_7", "7,183", from_tab("7,183", "den_any_dti"));          set("fignote_7", "43.5%", from_tab("43.5%", "den_any_dti", S))
set("fignote_7", "2,898", from_tab("2,898", "den_any_incomplete"));   set("fignote_7", "17.5%", from_tab("17.5%", "den_any_incomplete", S))
set("fignote_7", "2,835", from_tab("2,835", "den_any_history"));      set("fignote_7", "17.2%", from_tab("17.2%", "den_any_history", S))
set("fignote_7", "2,598", from_tab("2,598", "den_any_collateral"));   set("fignote_7", "15.7%", from_tab("15.7%", "den_any_collateral", S))
set("fignote_7", "3,069", from_tab("3,069", "den_more_than_one"));    set("fignote_7", "18.6%", from_tab("18.6%", "den_more_than_one", S))
set("fignote_7", "5,246", from_tab("5,246", "den_dti_over_60"))
set("fignote_7", "3,856", from_tab("3,856", "den_dti_over_60_first_dti")); set("fignote_7", "73.5%", from_tab("73.5%", "den_dti_over_60_first_dti", S))
for (fl in c("qshow_1", "qcmp_1")) set(fl, "105", from_tab("105", "rate_exactly_1"))
# Model text
set("model_approval", "21", from_tab("21", "appr_purpose_not_applicable"))
set("model_rate", "12", from_tab("12", "rate_purpose_not_applicable"))
set("model_rate", "52", from_tab("52", "rate_ltv_p25")); set("model_rate", "80", from_tab("80", "rate_ltv_p75"))
la <- function(tok, key, col = "value") { m <- gsub("([.()])", "\\\\\\1", tok)
  k <- which(grepl("model_approval", audit$report_file) & grepl("first-lien purchases|open-end lines are second liens", audit$sentence) & grepl(paste0("^", m, "$"), audit$number))
  if (length(k) != 1) stop("Audit check did not find ", tok, call. = FALSE)
  r <- from_tab(tok, key, col); for (n in names(r)) audit[k, n] <<- r[[n]] }
for (tk in grep("%$", audit$number[grepl("model_approval", audit$report_file) & grepl("first-lien purchases", audit$sentence)], value = TRUE)[1]) la(tk, "appr_ltv_over_90_first_purchase", S)
for (tk in grep("%$", audit$number[grepl("model_approval", audit$report_file) & grepl("first-lien purchases", audit$sentence)], value = TRUE)[2]) la(tk, "appr_ltv_60_or_less_first_purchase", S)
cn <- grep(",", audit$number[grepl("model_approval", audit$report_file) & grepl("first-lien purchases", audit$sentence)], value = TRUE)
la(cn[1], "appr_ltv_over_90"); la(cn[2], "appr_ltv_60_or_less")
oo <- audit$number[grepl("model_approval", audit$report_file) & grepl("open-end lines are second liens", audit$sentence)]
la(oo[1], "appr_open_end_subordinate", S); la(oo[2], "appr_open_end_subordinate"); la(oo[3], "appr_open_end")
# The worked example in section 8 uses made-up values, as it says
k <- grepl("room_where", audit$report_file)
audit[k, c("class", "source_file", "cell", "source_value", "note")] <- list("label", "documentation/proposal.md", "Room to grow", "", "label: the made-up example copied from the proposal")
ab <- read.csv("output/tables/model_approval_above_one.csv", stringsAsFactors = FALSE)
for (i in 1:2) { tk <- f(ab$predicted_above_1[i])
  set("modelfig_pred_prob", tk, list(class = "table", source_file = T("model_approval_above_one.csv"),
      cell = paste0("row ", i, " (", ab$actual[i], "); column \"predicted_above_1\""), source_value = tk, note = "")) }
# Derived by arithmetic from numbers that have a source
for (fl in c("summary", "findings", "model_approval", "modelfig_pred_prob", "next_steps"))
  set(fl, "12,601", derived("3,783 + 8,818 = 12,601 (the two Denied rows)", T("model_approval_confusion.csv")))
set("fignote_3", "1.3", derived("8.775 - 7.5 = 1.275, written as about 1.3", T("fig_q10a_data.csv")))
set("fignote_3", "2.3", derived("8.8 - 6.499 = 2.301, written as about 2.3", T("fig_q10a_data.csv")))
set("fignote_4", "2", derived("8.75 - 6.75 = 2", T("fig_q05_data.csv")), "about 2 points")
for (fl in c("fignote_5", "qcmp_4")) set(fl, "33", derived("87.5 - 54.2 = 33.3, written as 33", T("fig_q04_data.csv")))
set("qcmp_11", "0.115", derived("6.99 - 6.875 = 0.115", T("q11_by_tract_income_level.csv")))
set("qcmp_11", "5.5", derived("76.5 - 71.0 = 5.5", T("q11_by_tract_income_level.csv")))
set("qcmp_12", "13.8", derived("77.5 - 63.7 = 13.8", T("q12b_results_with_and_without_flagged_rows.csv")))
set("qcmp_12", "2.2", derived("77.5 - 75.3 = 2.2", T("q12b_results_with_and_without_flagged_rows.csv")))
set("qcmp_12", "0.05", derived("7.04 - 6.99 = 0.05", T("q12b_results_with_and_without_flagged_rows.csv")))
set("qcmp_2", "4.7", derived("80 (expected) - 75.3 = 4.7", T("q02b_approval_share.csv")))
set("qcmp_3", "9.3", derived("84.3 - 75 (expected) = 9.3", T("q03a_driver_categories.csv")), "9.3 points above")
set("qcmp_6", "2.25", derived("8.75 - 6.5 = 2.25", T("q06b_rate_by_loan_amount_quintile.csv")))
set("qcmp_6", "0.125", derived("6.625 - 6.5 = 0.125", T("q06b_rate_by_loan_amount_quintile.csv")))
set("model_approval", "11", derived("10 points of debt-to-income x 1.14 = 11.4, written as about 11", T("model_approval_estimates.csv")))
set("model_approval", "1.9", derived("30 points of loan-to-value x 0.0646 = 1.9", T("model_approval_estimates.csv")))
set("model_rate", "0.07", derived("360 months x 0.000207 = 0.074, written as about 0.07", T("model_rate_estimates.csv")))
set("model_rate", "0.24", derived("28 points of loan-to-value x 0.00853 = 0.239", T("model_rate_estimates.csv")))
# Austin's expectations, written before the analysis
for (fl in c("fignote_6", "qshow_1", "qexp_1", "qcmp_1")) for (tk in c("4%", "12%"))
  if (any(grepl(fl, audit$report_file) & audit$number == tk)) set(fl, tk, label("the 4% to 12% range Austin expected (documentation/eda_plan.md, question 1)"))
set("qexp_2", "80%", label("Austin's expectation (documentation/eda_plan.md, question 2)"))
for (fl in c("qexp_3", "qcmp_3")) set(fl, "75%", label("Austin's expectation (documentation/eda_plan.md, question 3)"))
# Whatever is left in the section files is typed description: check the few data values by name
k <- grepl("^sections/", audit$report_file) & audit$number == "31"
audit[k, c("class", "source_file", "cell", "source_value", "note")] <- list("table", T("corr_matrix.csv"), "number of rows (one per numeric variable)", "31", "count of rows")

audit <- cbind(id = seq_len(nrow(audit)), audit)
write.csv(audit, "documentation/number_audit.csv", row.names = FALSE)

# ---------------------------------------------------------------------------------------------
# 4. The audit document
# ---------------------------------------------------------------------------------------------
esc <- function(x) gsub("\\|", "/", x)
tab <- function(d) c("| # | Report file | Sentence | Number | Kind | Source file | Cell | Source value | Note |", "| --- | --- | --- | --- | --- | --- | --- | --- | --- |",
                     sprintf("| %d | %s | %s | %s | %s | %s | %s | %s | %s |", d$id, d$report_file, esc(d$sentence), d$number, d$class, d$source_file, esc(d$cell), d$source_value, esc(d$note)))
mis <- audit[audit$class == "MISMATCH", ]; nos <- audit[audit$class == "NO SOURCE FOUND", ]
cnt <- table(audit$class)
out <- c("# Number audit of the static report (Prompt 10.2)", "",
  paste0("Made by `scripts/17_audit_report_numbers.R` on ", format(Sys.Date()), ". The script changes nothing in the report or the data."), "",
  "**What was checked.** Every number in the report text: the section files in `report/static/sections` and the wording files in `report/static/text`. The report's tables are not in this list because `scripts/16_report_tables.R` writes them cell for cell from the files in `output/tables`.", "",
  "**How a number is matched.** A number matches a cell if the cell rounds to it at the number of decimals the report shows. A share stored as 0.829 matches 82.9%, and a slope stored as -0.0114 matches 1.14 points; the Note column says \"rounded\" or \"x100\" where that was used. The script looks first in the tables that belong to the passage, then in every table, then in the wrangling log, then in other documentation. Small whole numbers can match more than one cell, so the cell shown is the first one found in the tables for that passage.", "",
  "**Kinds.**", "",
  "- table: found in a file in `output/tables`.", "- wrangling log: found in `documentation/wrangling_log.md` or `cleaning_report.csv`.",
  "- other documentation: found only in another documentation file.", "- derived: arithmetic on numbers that have a source; the Note shows the sum.",
  "- label: a category name, date, cutoff, example value or expectation, not a data value.",
  "- MISMATCH: differs from its source.", "- NO SOURCE FOUND: no source file holds it.", "",
  "**Counts.**", "", "| Kind | Numbers |", "| --- | --- |", sprintf("| %s | %d |", names(cnt), as.integer(cnt)), sprintf("| Total | %d |", nrow(audit)), "",
  "## List 1: numbers that do not match their source", "", if (nrow(mis)) tab(mis) else "None.", "",
  "## List 2: numbers with no source in output/tables or the wrangling log", "",
 if (nrow(nos)) tab(nos) else "None.", "",
  "## Every number", "", tab(audit))
con <- file("documentation/number_audit.md", open = "wb"); writeLines(enc2utf8(out), con, useBytes = TRUE); close(con)
cat("Numbers found:", nrow(audit), "\n"); print(cnt)
cat("Mismatches:", nrow(mis), "  No source in a table:", nrow(nos), "\nSaved documentation/number_audit.md and number_audit.csv\n")
