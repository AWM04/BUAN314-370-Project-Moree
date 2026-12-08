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
# 3. Numbers that are in no table: recompute them from the processed data (read only)
# ---------------------------------------------------------------------------------------------
clean <- readRDS("data/processed/hmda_clean.rds"); clean <- as.data.frame(clean)
model <- as.data.frame(readRDS("data/processed/hmda_model.rds"))
den <- clean[!is.na(clean$approved) & clean$approved == 0, ]
dr <- paste0("denial_reason_", 1:4)
any_reason <- function(lab) sum(Reduce(`|`, lapply(dr, function(cc) !is.na(den[[cc]]) & as.character(den[[cc]]) == lab)))
hi <- den[!is.na(den$debt_to_income_ratio) & as.character(den$debt_to_income_ratio) == ">60%", ]
rate_rows <- clean[clean$originated == 1 & !is.na(clean$interest_rate), ]
cc_rows <- model[model$complete_case == 1, ]                                   # the 56,042 complete cases
ap_rows <- cc_rows[!is.na(cc_rows$has_coapplicant), ]                           # the 55,919 rows the approval model used
rt_rows <- cc_rows[cc_rows$originated == 1 & !is.na(cc_rows$interest_rate), ]   # the 40,715 rows the rate model used
fp <- function(d) d$lien_status == "Secured by a first lien" & d$loan_purpose == "Home purchase"
oe <- function(d) d$open_end_line_of_credit == "Open-end line of credit"
sub_lien <- function(d) d$lien_status == "Secured by a subordinate lien"
pc <- function(a, b) round(100 * a / b, 1)
re <- c(
  den_any_dti = any_reason("Debt-to-income ratio"), den_any_inc = any_reason("Credit application incomplete"),
  den_any_hist = any_reason("Credit history"), den_any_coll = any_reason("Collateral"),
  den_multi = sum(!(as.character(den$denial_reason_2) %in% c("(blank)", "")) & !is.na(den$denial_reason_2)),
  den_hi = nrow(hi), den_hi_dti = sum(as.character(hi$denial_reason_1) == "Debt-to-income ratio"),
  rate_at_1 = sum(rate_rows$interest_rate == 1),
  na_purpose_appr = sum(ap_rows$loan_purpose == "Not applicable"), na_purpose_rate = sum(rt_rows$loan_purpose == "Not applicable"),
  ltv_q1 = unname(quantile(rt_rows$loan_to_value_ratio, 0.25)), ltv_q3 = unname(quantile(rt_rows$loan_to_value_ratio, 0.75)),
  cc_ltv90 = sum(cc_rows$loan_to_value_ratio > 90), cc_ltv60 = sum(cc_rows$loan_to_value_ratio <= 60),
  cc_oe = sum(oe(cc_rows)), cc_oe_sub = sum(oe(cc_rows) & sub_lien(cc_rows)),
  ap_ltv90 = sum(ap_rows$loan_to_value_ratio > 90), ap_ltv60 = sum(ap_rows$loan_to_value_ratio <= 60),
  ap_oe = sum(oe(ap_rows)), ap_oe_sub = sum(oe(ap_rows) & sub_lien(ap_rows)))
re["cc_fp90"] <- pc(sum(fp(cc_rows) & cc_rows$loan_to_value_ratio > 90), re["cc_ltv90"]); re["cc_fp60"] <- pc(sum(fp(cc_rows) & cc_rows$loan_to_value_ratio <= 60), re["cc_ltv60"])
re["ap_fp90"] <- pc(sum(fp(ap_rows) & ap_rows$loan_to_value_ratio > 90), re["ap_ltv90"]); re["ap_fp60"] <- pc(sum(fp(ap_rows) & ap_rows$loan_to_value_ratio <= 60), re["ap_ltv60"])
stopifnot(nrow(den) == 16515, nrow(cc_rows) == 56042, nrow(ap_rows) == 55919, nrow(rt_rows) == 40715)
f <- function(x) format(x, big.mark = ",")
recomputed <- function(tok, val, what, src) {
  x <- as.numeric(gsub("[,%$]", "", tok)); ok <- abs(x - val) < 0.051 * (decimals(tok) > 0) + 1e-9
  list(class = if (ok) "not in a table (recomputed: matches)" else "MISMATCH",
       source_file = src, cell = what, source_value = f(val), note = if (ok) "recomputed by this script from the processed data" else paste0("recomputed value is ", f(val)))
}
set <- function(file_rx, tok, r, sentence_rx = ".") {
  k <- which(grepl(file_rx, audit$report_file) & audit$number == tok & grepl(sentence_rx, audit$sentence))
  if (!length(k)) stop("Audit override did not find ", tok, " in ", file_rx, call. = FALSE)
  for (n in names(r)) audit[k, n] <<- r[[n]]
}
derived <- function(calc, src) list(class = "derived", source_file = src, cell = "", source_value = "", note = paste0("derived: ", calc))
label <- function(what) list(class = "label", source_file = "", cell = "", source_value = "", note = paste0("label: ", what))
CL <- "data/processed/hmda_clean.rds"; MO <- "data/processed/hmda_model.rds"; T <- function(x) paste0("output/tables/", x)

# Denial reasons beyond the first reason (Figure note 7)
set("fignote_7", "7,183", recomputed("7,183", re["den_any_dti"], "denied applications listing debt-to-income among the four reasons", CL))
set("fignote_7", "2,898", recomputed("2,898", re["den_any_inc"], "denied applications listing credit application incomplete among the four reasons", CL))
set("fignote_7", "2,835", recomputed("2,835", re["den_any_hist"], "denied applications listing credit history among the four reasons", CL))
set("fignote_7", "2,598", recomputed("2,598", re["den_any_coll"], "denied applications listing collateral among the four reasons", CL))
set("fignote_7", "43.5%", recomputed("43.5%", pc(re["den_any_dti"], 16515), "share of the 16,515 denied applications", CL))
set("fignote_7", "17.5%", recomputed("17.5%", pc(re["den_any_inc"], 16515), "share of the 16,515 denied applications", CL))
set("fignote_7", "17.2%", recomputed("17.2%", pc(re["den_any_hist"], 16515), "share of the 16,515 denied applications", CL))
set("fignote_7", "15.7%", recomputed("15.7%", pc(re["den_any_coll"], 16515), "share of the 16,515 denied applications", CL))
set("fignote_7", "3,069", recomputed("3,069", re["den_multi"], "denied applications with a second reason listed", CL))
set("fignote_7", "18.6%", recomputed("18.6%", pc(re["den_multi"], 16515), "share of the 16,515 denied applications", CL))
set("fignote_7", "5,246", recomputed("5,246", re["den_hi"], "denied applications with debt-to-income above 60%", CL))
set("fignote_7", "3,856", recomputed("3,856", re["den_hi_dti"], "of those, first reason is debt-to-income", CL))
set("fignote_7", "73.5%", recomputed("73.5%", pc(re["den_hi_dti"], re["den_hi"]), "3,856 / 5,246", CL))
# Interest rates of exactly 1.0%
for (fl in c("qshow_1", "qcmp_1")) set(fl, "105", recomputed("105", re["rate_at_1"], "originated loans with an interest rate of exactly 1", CL))
# Model text: group sizes inside the model rows
set("model_approval", "21", recomputed("21", re["na_purpose_appr"], "approval-model rows with loan purpose Not applicable", MO))
set("model_rate", "12", recomputed("12", re["na_purpose_rate"], "rate-model rows with loan purpose Not applicable", MO))
# The passage on loan-to-value and open-end lines says "among the approval model's rows" (55,919)
both <- function(tok, cc, ap, what) {
  x <- as.numeric(gsub("[,%]", "", tok))
  list(class = if (abs(x - ap) < 1e-9) "not in a table (recomputed: matches)" else "MISMATCH", source_file = MO, cell = what, source_value = f(ap),
       note = if (abs(x - ap) < 1e-9) "recomputed by this script from the processed data"
              else paste0("the text says the approval model's rows (55,919): recomputed there it is ", f(ap), "; the report's ", tok,
                          if (abs(x - cc) < 1e-9) " is the value on the 56,042 complete cases" else " matches neither"))
}
set("model_approval", "86.1%", both("86.1%", re["cc_fp90"], re["ap_fp90"], "share of first-lien purchases among rows with loan-to-value above 90"))
set("model_approval", "7,474", both("7,474", re["cc_ltv90"], re["ap_ltv90"], "rows with loan-to-value above 90"))
set("model_approval", "18.0%", both("18.0%", re["cc_fp60"], re["ap_fp60"], "share of first-lien purchases among rows with loan-to-value of 60 or below"))
set("model_approval", "20,813", both("20,813", re["cc_ltv60"], re["ap_ltv60"], "rows with loan-to-value of 60 or below"))
set("model_approval", "91.9%", both("91.9%", pc(re["cc_oe_sub"], re["cc_oe"]), pc(re["ap_oe_sub"], re["ap_oe"]), "share of open-end lines that are subordinate liens"))
set("model_approval", "15,209", both("15,209", re["cc_oe_sub"], re["ap_oe_sub"], "open-end lines that are subordinate liens"))
set("model_approval", "16,543", both("16,543", re["cc_oe"], re["ap_oe"], "open-end lines"))
set("model_rate", "52", recomputed("52", round(re["ltv_q1"]), "25th percentile of loan-to-value on the rate-model rows (52.381)", MO))
set("model_rate", "80", recomputed("80", re["ltv_q3"], "75th percentile of loan-to-value on the rate-model rows", MO))
# The worked example in section 8 uses made-up values, as it says
k <- grepl("room_where", audit$report_file)
audit[k, c("class", "source_file", "cell", "source_value", "note")] <- list("label", "documentation/proposal.md", "Room to grow", "", "label: the made-up example copied from the proposal")
# Derived by arithmetic from numbers that have a source
for (fl in c("summary", "findings", "model_approval", "modelfig_pred_prob", "next_steps"))
  set(fl, "12,601", derived("3,783 + 8,818 = 12,601 (the two Denied rows)", T("model_approval_confusion.csv")))
set("modelfig_pred_prob", "466", list(class = "NO SOURCE FOUND", source_file = "", cell = "", source_value = "",
    note = "printed on the figure by scripts/14_models.R but saved in no table; 466 + 4,243 = 4,709 agrees with model_fit.csv"))
set("modelfig_pred_prob", "4,243", list(class = "NO SOURCE FOUND", source_file = "", cell = "", source_value = "",
    note = "printed on the figure by scripts/14_models.R but saved in no table; 466 + 4,243 = 4,709 agrees with model_fit.csv"))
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
mis <- audit[audit$class == "MISMATCH", ]; nos <- audit[audit$class %in% c("NO SOURCE FOUND", "not in a table (recomputed: matches)"), ]
cnt <- table(audit$class)
out <- c("# Number audit of the static report (Prompt 10.2)", "",
  paste0("Made by `scripts/17_audit_report_numbers.R` on ", format(Sys.Date()), ". The script changes nothing in the report or the data."), "",
  "**What was checked.** Every number in the report text: the section files in `report/static/sections` and the wording files in `report/static/text`. The report's tables are not in this list because `scripts/16_report_tables.R` writes them cell for cell from the files in `output/tables`.", "",
  "**How a number is matched.** A number matches a cell if the cell rounds to it at the number of decimals the report shows. A share stored as 0.829 matches 82.9%, and a slope stored as -0.0114 matches 1.14 points; the Note column says \"rounded\" or \"x100\" where that was used. The script looks first in the tables that belong to the passage, then in every table, then in the wrangling log, then in other documentation. Small whole numbers can match more than one cell, so the cell shown is the first one found in the tables for that passage.", "",
  "**Kinds.**", "",
  "- table: found in a file in `output/tables`.", "- wrangling log: found in `documentation/wrangling_log.md` or `cleaning_report.csv`.",
  "- other documentation: found only in another documentation file.", "- derived: arithmetic on numbers that have a source; the Note shows the sum.",
  "- label: a category name, date, cutoff, example value or expectation, not a data value.",
  "- not in a table (recomputed: matches): saved in no table, but the script recomputed it from the processed data and it agrees.",
  "- MISMATCH: differs from its source.", "- NO SOURCE FOUND: no source file holds it.", "",
  "**Counts.**", "", "| Kind | Numbers |", "| --- | --- |", sprintf("| %s | %d |", names(cnt), as.integer(cnt)), sprintf("| Total | %d |", nrow(audit)), "",
  "## List 1: numbers that do not match their source", "", if (nrow(mis)) tab(mis) else "None.", "",
  "## List 2: numbers with no source in output/tables or the wrangling log", "",
  "Those marked \"recomputed: matches\" are correct but are saved in no table.", "", if (nrow(nos)) tab(nos) else "None.", "",
  "## Every number", "", tab(audit))
con <- file("documentation/number_audit.md", open = "wb"); writeLines(enc2utf8(out), con, useBytes = TRUE); close(con)
cat("Numbers found:", nrow(audit), "\n"); print(cnt)
cat("Mismatches:", nrow(mis), "  No source in a table:", nrow(nos), "\nSaved documentation/number_audit.md and number_audit.csv\n")
