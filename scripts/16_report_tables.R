# 16_report_tables.R
# Purpose: build the pieces of the static LaTeX report (report/static) straight from the project's
#          own files, so that no number in the report is typed by hand.
#          1. Tables: written as LaTeX from the CSV files in output/tables and the logs in documentation/.
#          2. Approved wording: Austin's approved sentences (problem statements, figure notes,
#             expected-vs-found, model reading, AI-use statement) are copied word for word from the
#             documentation files into small LaTeX files.
#          3. Figures: the PDF figures the report uses are copied from output/figures.
# Reads:   output/tables/*.csv, output/tables/race_side_look.md, output/figures/*.pdf,
#          documentation/proposal.md, figure_notes.md, expected_vs_found.md, eda_plan.md,
#          model_interpretation.md, report_draft.md, wrangling_log.md, codebook.md, data_provenance.md, README.md
# Reads also: data/processed/hmda_clean.rds and hmda_model.rds (read only, for the table below)
# Writes:  report/static/tables/*.tex, report/static/text/*.tex, report/static/figures/*.pdf,
#          output/tables/report_text_numbers.csv (numbers quoted in the text that no other table holds)
# Changes no data. Nothing here is random. Packages: none beyond base R.

if (!file.exists("CLAUDE.md")) stop("Run this from the project folder.", call. = FALSE)

out_tab <- "report/static/tables"
out_txt <- "report/static/text"
out_fig <- "report/static/figures"
for (d in c(out_tab, out_txt, out_fig)) dir.create(d, recursive = TRUE, showWarnings = FALSE)

# ---------------------------------------------------------------------------------------------
# Settings Austin can change
# ---------------------------------------------------------------------------------------------
# Cleaning steps shown in report section 3 (the full log is in Appendix B).
cleaning_steps_shown <- c("2", "5", "7", "8", "9", "10", "12", "15", "19", "21")
# Variables shown in the "key variables" table of report section 2.
key_variables <- c("action_taken", "approved", "interest_rate", "loan_type", "loan_purpose", "lien_status",
                   "open_end_line_of_credit", "loan_amount", "loan_term", "loan_to_value_ratio",
                   "debt_to_income_ratio", "dti_num", "has_coapplicant", "derived_race")
# Figure numbers used in documentation/figure_notes.md -> labels used in the LaTeX report.
note_labels <- c("1" = "fig:corr", "2" = "fig:q09", "3" = "fig:q10a", "4" = "fig:q05",
                 "5" = "fig:q04", "6" = "fig:q01", "7" = "fig:denial")

# ---------------------------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------------------------
read_lines <- function(f) readLines(f, encoding = "UTF-8", warn = FALSE)
write_tex  <- function(x, f) {
  con <- file(f, open = "wb"); on.exit(close(con))
  writeLines(enc2utf8(c("% Written by scripts/16_report_tables.R. Do not edit by hand: rerun the script.", x)),
             con, useBytes = TRUE)
}

# Markdown text -> LaTeX text, for one string. Words are not changed; only the markup is.
md2tex_one <- function(s) {
  s <- gsub("\\[([^]]+)\\]\\(([^)]+)\\)", "\\1", s)                 # [text](link) -> text
  keep <- character(0)
  stash <- function(s, pattern, wrap) {
    repeat {
      m <- regexpr(pattern, s, perl = TRUE)
      if (m < 0) break
      hit <- regmatches(s, m)
      keep[length(keep) + 1] <<- wrap(hit)
      regmatches(s, m) <- paste0("ZZKEEP", length(keep), "ZZ")
    }
    s
  }
  esc <- function(x) {
    x <- gsub("([&%$#_{}])", "\\\\\\1", x)
    x <- gsub("\\\\_", "\\\\_\\\\allowbreak ", x)      # long column names may break after an underscore
    x <- gsub("~", "\\\\textasciitilde{}", x)
    gsub("\\^", "\\\\textasciicircum{}", x)
  }
  s <- stash(s, "https?://[^ )|\"]*[^ )|\".,;:]", function(h) paste0("\\url{", h, "}"))
  s <- stash(s, "`[^`]+`", function(h) paste0("\\texttt{", gsub("/", "/\\\\allowbreak ", esc(gsub("`", "", h))), "}"))
  s <- esc(s)
  s <- gsub("\\*\\*(.+?)\\*\\*", "\\\\textbf{\\1}", s, perl = TRUE)
  s <- gsub("(?<![*\\\\])\\*([^*]+)\\*(?!\\*)", "\\\\emph{\\1}", s, perl = TRUE)     # *italic*
  s <- gsub("\"([^\"]*)\"", "``\\1''", s)
  uni <- c("−" = "$-$", "→" = "$\\\\rightarrow$", "×" = "$\\\\times$", "≥" = "$\\\\geq$",
           "≤" = "$\\\\leq$", "–" = "--", "—" = "---", "“" = "``", "”" = "''",
           "’" = "'", "‘" = "`", "·" = "$\\\\cdot$", "…" = "\\\\ldots{}")
  for (u in names(uni)) s <- gsub(u, uni[[u]], s, fixed = FALSE)
  s <- gsub("<", "\\\\textless{}", s); s <- gsub(">", "\\\\textgreater{}", s)
  for (i in seq_along(keep)) s <- sub(paste0("ZZKEEP", i, "ZZ"), gsub("\\\\", "\\\\\\\\", keep[i]), s)
  s
}
md2tex <- function(x) vapply(as.character(x), md2tex_one, "", USE.NAMES = FALSE)

# Markdown block (paragraphs, "1." lists, "-" lists) -> LaTeX lines.
block2tex <- function(lines) {
  out <- character(0); mode <- "none"
  close_mode <- function() {
    if (mode == "enum") out <<- c(out, "\\end{enumerate}")
    if (mode == "item") out <<- c(out, "\\end{itemize}")
    mode <<- "none"
  }
  for (l in lines) {
    if (grepl("^\\s*$", l)) { close_mode(); out <- c(out, ""); next }
    if (grepl("^\\d+\\. ", l)) {
      if (mode != "enum") { close_mode(); out <- c(out, "\\begin{enumerate}"); mode <- "enum" }
      out <- c(out, paste0("\\item ", md2tex(sub("^\\d+\\. ", "", l)))); next
    }
    if (grepl("^- ", l)) {
      if (mode != "item") { close_mode(); out <- c(out, "\\begin{itemize}"); mode <- "item" }
      out <- c(out, paste0("\\item ", md2tex(sub("^- ", "", l)))); next
    }
    close_mode(); out <- c(out, md2tex(l))
  }
  close_mode(); out
}

# Lines of a Markdown file between one heading and the next heading of the same or higher level.
md_section <- function(lines, heading_regex) {
  i <- grep(heading_regex, lines)[1]
  if (is.na(i)) stop("Heading not found: ", heading_regex, call. = FALSE)
  level <- nchar(sub("^(#+).*", "\\1", lines[i]))
  later <- which(seq_along(lines) > i & grepl(paste0("^#{1,", level, "} "), lines))
  j <- if (length(later)) later[1] - 1 else length(lines)
  lines[(i + 1):j]
}

# Markdown table rows -> data frame of text (first table found in the lines given).
md_table <- function(lines) {
  rows <- lines[grepl("^\\|", lines)]
  brk  <- which(diff(which(grepl("^\\|", lines))) > 1)
  if (length(brk)) rows <- rows[seq_len(brk[1])]
  cells <- lapply(rows, function(r) trimws(strsplit(sub("\\|\\s*$", "", sub("^\\|", "", r)), "|", fixed = TRUE)[[1]]))
  n <- length(cells[[1]])
  cells <- cells[!vapply(cells, function(cc) all(grepl("^:?-+:?$", cc)), TRUE)]
  cells <- lapply(cells, function(cc) { length(cc) <- n; cc[is.na(cc)] <- ""; cc })
  df <- as.data.frame(do.call(rbind, cells[-1]), stringsAsFactors = FALSE)
  names(df) <- cells[[1]]
  df
}

num  <- function(x, d = 0) formatC(as.numeric(x), format = "f", digits = d, big.mark = ",")
pval <- function(p) ifelse(as.numeric(p) < 0.001, "\\textless{}0.001", formatC(as.numeric(p), format = "f", digits = 3))

# A plain tabular (the report wraps it in a table with its caption).
tabular <- function(df, align, header = names(df), escape = TRUE, size = "\\small") {
  body <- df
  if (escape) body[] <- lapply(body, md2tex)
  rows <- apply(body, 1, function(r) paste0(paste(r, collapse = " & "), " \\\\"))
  c(size, paste0("\\begin{tabular}{", align, "}"), "\\toprule",
    paste0(paste(paste0("\\textbf{", header, "}"), collapse = " & "), " \\\\"), "\\midrule",
    rows, "\\bottomrule", "\\end{tabular}")
}
# A table that may run over several pages, with its caption and label.
longtab <- function(df, align, caption, label, header = names(df), size = "\\footnotesize") {
  body <- df; body[] <- lapply(body, md2tex)
  rows <- apply(body, 1, function(r) paste0(paste(r, collapse = " & "), " \\\\"))
  head <- paste0(paste(paste0("\\textbf{", header, "}"), collapse = " & "), " \\\\")
  c("{", size, "\\setlength{\\tabcolsep}{4pt}", paste0("\\begin{longtable}{", align, "}"),
    paste0("\\caption{", caption, "}\\label{", label, "}\\\\"), "\\toprule", head, "\\midrule", "\\endfirsthead",
    "\\toprule", head, "\\midrule", "\\endhead", "\\bottomrule", "\\endfoot",
    rows, "\\end{longtable}", "}")
}

csv <- function(name) read.csv(file.path("output/tables", name), check.names = FALSE, stringsAsFactors = FALSE)

# Display names for model terms (the column names are in the codebook; these are only labels).
term_label <- function(t) {
  t <- sub("^\\(Intercept\\)$", "Intercept (comparison loan)", t)
  t <- sub("^lien_status", "Lien position: ", t)
  t <- sub("^loan_purpose", "Loan purpose: ", t)
  t <- sub("^open_end_line_of_credit", "", t)
  t <- sub("^loan_type", "Loan type: ", t)
  t <- sub("^loan_term$", "Loan term (months)", t)
  t <- sub("^loan_to_value_ratio$", "Loan-to-value ratio (percent)", t)
  t <- sub("^dti_num$", "Debt-to-income ratio (percent)", t)
  t <- sub("^has_coapplicant$", "Has a co-applicant", t)
  t <- sub("Conventional \\(not insured or guaranteed by FHA, VA, RHS, or FSA\\)", "Conventional", t)
  t <- sub("Federal Housing Administration insured \\(FHA\\)", "FHA", t)
  t <- sub("Veterans Affairs guaranteed \\(VA\\)", "VA", t)
  t <- sub("USDA Rural Housing Service or Farm Service Agency guaranteed \\(RHS or FSA\\)", "USDA/FSA", t)
  t
}
var_label <- c(lien_status = "Lien position", loan_purpose = "Loan purpose", loan_type = "Loan type",
               open_end_line_of_credit = "Open-end line of credit", loan_term = "Loan term (months)",
               loan_to_value_ratio = "Loan-to-value ratio (percent)", dti_num = "Debt-to-income ratio (percent)",
               has_coapplicant = "Has a co-applicant")

# ---------------------------------------------------------------------------------------------
# 1. Figures: copy the PDFs the report uses
# ---------------------------------------------------------------------------------------------
figs <- c("fig_q02_approval_share", "fig_q03a_application_mix", "fig_q03b_loan_amount_distribution",
          "fig_q03c_dti_distribution", "fig_q01_interest_rate_distribution", "fig_q05_rate_by_loan_type_lien",
          "fig_q06_rate_by_loan_amount", "fig_q10a_rate_by_loan_amount_lien",
          "fig_q10b_rate_by_loan_amount_within_purpose", "fig_q07_rate_by_dti", "fig_q04_approval_by_purpose",
          "fig_q08a_approval_by_dti", "fig_q09_approval_by_dti_loan_type", "fig_q08b_approval_by_loan_amount",
          "fig_denial_reasons", "fig_q11_by_tract_income", "corr_heatmap", "corr_heatmap_all",
          "fig_q12a_missing_values", "fig_q12b_results_with_without_missing",
          "fig_model_rate_pred_vs_actual", "fig_model_rate_residuals", "fig_model_rate_sample_errors",
          "fig_model_approval_pred_prob")
for (f in figs) {
  src <- file.path("output/figures", paste0(f, ".pdf"))
  if (!file.exists(src)) stop("Missing figure: ", src, call. = FALSE)
  file.copy(src, file.path(out_fig, paste0(f, ".pdf")), overwrite = TRUE)
}
# The two scatter figures hold tens of thousands of points and are about 2 MB each as PDF, which is slow
# in Overleaf. The report uses the PNG copies of those two (same figure, same script).
for (f in c("fig_model_rate_pred_vs_actual", "fig_model_rate_residuals")) {
  file.remove(file.path(out_fig, paste0(f, ".pdf")))
  file.copy(file.path("output/figures", paste0(f, ".png")), file.path(out_fig, paste0(f, ".png")), overwrite = TRUE)
}

# ---------------------------------------------------------------------------------------------
# 2. Approved wording, copied from the documentation
# ---------------------------------------------------------------------------------------------
proposal <- read_lines("documentation/proposal.md")
for (k in c("Descriptive", "Predictive", "Prescriptive")) {
  l <- proposal[grepl(paste0("^\\*\\*", k, "\\.\\*\\*"), proposal)][1]
  write_tex(md2tex(l), file.path(out_txt, paste0("statement_", tolower(k), ".tex")))
}
# The prescriptive statement again without its own bold label, for section 8, where the paragraph
# already has the heading "The prescriptive statement." (the wording itself is unchanged).
l <- proposal[grepl("^\\*\\*Prescriptive\\.\\*\\*", proposal)][1]
write_tex(md2tex(sub("^\\*\\*Prescriptive\\.\\*\\*\\s*", "", l)),
          file.path(out_txt, "statement_prescriptive_nolabel.tex"))
scope <- proposal[grepl("^This project carries out the descriptive statement", proposal)][1]
scope <- sub(" (see Room to grow)", " (see Section~\\ref{sec:next})", md2tex(scope), fixed = TRUE)
write_tex(scope, file.path(out_txt, "scope.tex"))

# Data source table (proposal.md)
ds <- md_table(md_section(proposal, "^## Data source"))
write_tex(tabular(ds, ">{\\raggedright}p{0.22\\textwidth}>{\\raggedright\\arraybackslash}p{0.70\\textwidth}"),
          file.path(out_tab, "tab_data_source.tex"))

# Room to grow (proposal.md): text before and after the formula, the missing-pieces table, the plan
rtg <- md_section(proposal, "^## Room to grow")
i_formula <- grep("^E\\[income\\]", rtg)[1]
rtg_first <- rtg[which(nzchar(rtg))[1]]            # two sentences: the first stays in section 8, the second leads into the formula (appendix)
rtg_split <- regmatches(rtg_first, regexpr("\\. ", rtg_first), invert = TRUE)[[1]]
stopifnot(length(rtg_split) == 2)
write_tex(md2tex(paste0(rtg_split[1], ".")), file.path(out_txt, "room_intro.tex"))
write_tex(md2tex(rtg_split[2]), file.path(out_txt, "room_formula_lead.tex"))
write_tex(md2tex(rtg[i_formula + which(nzchar(rtg[(i_formula + 1):length(rtg)]))[1]]), file.path(out_txt, "room_where.tex"))
mp <- md_table(rtg)
write_tex(tabular(mp, paste0(">{\\raggedright}p{0.14\\textwidth}>{\\raggedright}p{0.16\\textwidth}>{\\raggedright}p{0.22\\textwidth}",
                             ">{\\raggedright}p{0.13\\textwidth}>{\\raggedright\\arraybackslash}p{0.19\\textwidth}"),
                  size = "\\footnotesize"), file.path(out_tab, "tab_missing_pieces.tex"))
i_plan <- grep("^\\*\\*Plan if the data were collected\\*\\*", rtg)
i_lim  <- grep("^\\*\\*Limits of the plan:\\*\\*", rtg)
write_tex(block2tex(rtg[(i_plan + 1):(i_lim - 1)]), file.path(out_txt, "room_plan.tex"))
write_tex(md2tex(rtg[i_lim]), file.path(out_txt, "room_limits.tex"))

# Figure notes (figure_notes.md): takeaway, numbers, what the figure cannot show
notes <- read_lines("documentation/figure_notes.md")
fix_refs <- function(s) {
  lab <- function(n) paste0("\\\\ref{", note_labels[[n]], "}")
  repeat {
    m <- regmatches(s, regexec("Figures (\\d) to (\\d)", s))[[1]]
    if (!length(m)) break
    ns <- as.character(seq(as.integer(m[2]), as.integer(m[3])))
    refs <- vapply(ns, lab, "")
    s <- sub("Figures \\d to \\d", paste0("Figures~", paste(refs[-length(refs)], collapse = ", "), " and ", refs[length(refs)]), s)
  }
  repeat {
    m <- regmatches(s, regexec("Figures (\\d) and (\\d)", s))[[1]]
    if (!length(m)) break
    s <- sub("Figures \\d and \\d", paste0("Figures~", lab(m[2]), " and ", lab(m[3])), s)
  }
  repeat {
    m <- regmatches(s, regexec("Figure (\\d)(?![0-9])", s, perl = TRUE))[[1]]
    if (!length(m)) break
    s <- sub("Figure \\d(?![0-9])", paste0("Figure~", lab(m[2])), s, perl = TRUE)
  }
  s
}
for (k in names(note_labels)) {
  sec <- md_section(notes, paste0("^## Figure ", k, "[ .]"))
  get <- function(tag) {
    l <- sec[grepl(paste0("^- \\*\\*", tag, ":\\*\\*"), sec)][1]
    if (is.na(l)) stop("Figure note ", k, " has no line '", tag, "'", call. = FALSE)
    fix_refs(md2tex(trimws(sub(paste0("^- \\*\\*", tag, ":\\*\\* *"), "", l))))
  }
  write_tex(c(paste0("\\textbf{What it shows.} ", get("Takeaway")), "",
              paste0("\\textbf{Numbers.} ", get("Numbers")), "",
              paste0("\\textbf{What it cannot show.} ", get("Cannot show"))),
            file.path(out_txt, paste0("fignote_", k, ".tex")))
}

# Expected vs found (expected_vs_found.md) and the sub-question wording (eda_plan.md)
evf <- md_table(read_lines("documentation/expected_vs_found.md"))
eda <- md_table(md_section(read_lines("documentation/eda_plan.md"), "^## Sub-questions"))
stopifnot(nrow(evf) == 12, nrow(eda) == 12)
for (k in 1:12) {
  r <- evf[evf[[1]] == as.character(k), ]
  write_tex(md2tex(eda[eda[[1]] == as.character(k), 2]), file.path(out_txt, paste0("qtitle_", k, ".tex")))
  write_tex(paste0("\\textbf{What I expected.} ", md2tex(r[[3]])), file.path(out_txt, paste0("qexp_", k, ".tex")))
  write_tex(paste0("\\textbf{What the data show.} ", md2tex(r[[4]])), file.path(out_txt, paste0("qshow_", k, ".tex")))
  write_tex(paste0("\\textbf{Compared with my expectation: ", md2tex(tolower(r[[5]])), ".} ", md2tex(r[[6]])),
            file.path(out_txt, paste0("qcmp_", k, ".tex")))
}

# Model reading (model_interpretation.md), sections 1, 2 and 4
mi <- read_lines("documentation/model_interpretation.md")
write_tex(block2tex(md_section(mi, "^## 1\\. Interest-rate model")), file.path(out_txt, "model_rate.tex"))
appr <- md_section(mi, "^## 2\\. Approval model")
# One sentence in the approved file is a reminder to Austin, not report text; it is left out here.
appr <- sub("You need to be able to explain these at the checkpoint. ", "", appr, fixed = TRUE)
write_tex(block2tex(appr), file.path(out_txt, "model_approval.tex"))
cases <- md_section(mi, "^## 3\\. The three cases")
write_tex(md2tex(cases[grepl("^All values for the three cases", cases)][1]), file.path(out_txt, "model_cases_note.tex"))
write_tex(block2tex(md_section(mi, "^## 4\\. What the models cannot say")), file.path(out_txt, "model_limits.tex"))

# Race side look (race_side_look.md): disclosure and notes
rs <- read_lines("output/tables/race_side_look.md")
write_tex(md2tex(gsub("^\\*|\\*$", "", rs[grepl("^\\*Disclosure:", rs)][1])), file.path(out_txt, "race_disclosure.tex"))
write_tex(md2tex(rs[grepl("^Not part of the final models", rs)][1]), file.path(out_txt, "race_note.tex"))
write_tex(md2tex(rs[grepl("^Rate model: R-squared", rs)][1]), file.path(out_txt, "race_fit.tex"))
write_tex(md2tex(rs[grepl("^A slope is the difference", rs)][1]), file.path(out_txt, "race_slope_note.tex"))

# Known limits of the data (data_provenance.md), items 1 to 5 (item 6 points to the cleaning, covered in section 3)
prov <- md_table(read_lines("documentation/data_provenance.md"))
write_tex(md2tex(prov[prov[[1]] == "Source and publisher", 2]), file.path(out_txt, "data_source_para.tex"))
write_tex(md2tex(prov[prov[[1]] == "What it covers", 2]), file.path(out_txt, "data_covers_para.tex"))
kl <- prov[prov[[1]] == "Known limits", 2]
items <- trimws(strsplit(kl, "\\(\\d\\) ")[[1]]); items <- items[nzchar(items)][1:5]
write_tex(c("\\begin{itemize}", paste0("\\item ", md2tex(items)), "\\end{itemize}"), file.path(out_txt, "data_limits.tex"))

# Austin's approved text for the executive summary and sections 5 to 8 (report_draft.md)
rd <- read_lines("documentation/report_draft.md")
if (!any(grepl("APPROVED by Austin", rd))) stop("documentation/report_draft.md is not marked as approved.", call. = FALSE)
rd_part <- function(heading) { x <- md_section(rd, heading); x[!grepl("^\\*Sources:", x)] }
write_tex(block2tex(rd_part("^## 1\\. Executive summary")), file.path(out_txt, "summary.tex"))
write_tex(block2tex(rd_part("^## 2\\. Section 6")), file.path(out_txt, "findings.tex"))
mf <- rd_part("^## 3\\. Section 5")
mf_one <- function(start) { l <- mf[grepl(start, mf, fixed = TRUE)]; stopifnot(length(l) == 1); md2tex(l) }
write_tex(mf_one("**Predicted against actual rate"), file.path(out_txt, "modelfig_pred_actual.tex"))
write_tex(mf_one("**Prediction errors against predicted rate"), file.path(out_txt, "modelfig_residuals.tex"))
write_tex(mf_one("**Predicted probability of approval"), file.path(out_txt, "modelfig_pred_prob.tex"))
write_tex(block2tex(rd_part("^## 4\\. Section 7")), file.path(out_txt, "limits_more.tex"))
write_tex(block2tex(rd_part("^## 5\\. Section 8")), file.path(out_txt, "next_steps.tex"))

# AI-use statement (README.md)
readme <- read_lines("README.md")
ai <- md_section(readme, "^## AI use"); ai <- ai[nzchar(ai)][1]
write_tex(md2tex(ai), file.path(out_txt, "ai_use.tex"))

# ---------------------------------------------------------------------------------------------
# 3. Tables
# ---------------------------------------------------------------------------------------------
# Key variables and Appendix A (codebook.md variable table)
cb_lines <- read_lines("documentation/codebook.md")
cb <- md_table(md_section(cb_lines, "^## Variables in the processed data"))
stopifnot(all(key_variables %in% cb$Name))
kv <- cb[match(key_variables, cb$Name), c("Name", "Label", "Type", "Units", "Missing")]
kv$Name <- paste0("`", kv$Name, "`")
write_tex(tabular(kv, paste0(">{\\raggedright}p{0.20\\textwidth}>{\\raggedright}p{0.35\\textwidth}>{\\raggedright}p{0.10\\textwidth}",
                             ">{\\raggedright}p{0.08\\textwidth}>{\\raggedright\\arraybackslash}p{0.11\\textwidth}"),
                  header = c("Name", "Label", "Type", "Units", "Missing: share (rows)"), size = "\\footnotesize"),
          file.path(out_tab, "tab_key_variables.tex"))
cba <- cb[, c("Name", "Label", "Type", "Units", "Observed", "Missing")]
cba$Name <- paste0("`", cba$Name, "`")
write_tex(longtab(cba, paste0(">{\\raggedright}p{0.21\\textwidth}>{\\raggedright}p{0.28\\textwidth}>{\\raggedright}p{0.09\\textwidth}",
                              ">{\\raggedright}p{0.09\\textwidth}>{\\raggedright}p{0.12\\textwidth}>{\\raggedright\\arraybackslash}p{0.09\\textwidth}"),
                  caption = paste0("Codebook: the ", nrow(cba), " variables of the processed data."), label = "tab:codebook",
                  header = c("Name", "Label", "Type", "Units", "Observed", "Missing: share (rows)")),
          file.path(out_tab, "tab_codebook.tex"))
newv <- md_table(md_section(cb_lines, "^## Variables created or changed by cleaning"))
newv$Name <- paste0("`", newv$Name, "`")
write_tex(longtab(newv, paste0(">{\\raggedright}p{0.16\\textwidth}>{\\raggedright}p{0.34\\textwidth}>{\\raggedright}p{0.19\\textwidth}",
                               ">{\\raggedright}p{0.14\\textwidth}>{\\raggedright\\arraybackslash}p{0.05\\textwidth}"),
                  caption = "Codebook: variables created in cleaning.", label = "tab:newvars",
                  header = c("Name", "Definition", "Values (rows)", "From", "Step")),
          file.path(out_tab, "tab_new_variables.tex"))

# Wrangling log: selected steps for section 3, the full log for Appendix B
wl_lines <- read_lines("documentation/wrangling_log.md")
tabs <- which(grepl("^\\| Step ", wl_lines))
wl1 <- md_table(wl_lines[tabs[1]:(tabs[2] - 1)]); wl2 <- md_table(wl_lines[tabs[2]:length(wl_lines)])
wl <- rbind(wl1, wl2)
stopifnot(all(cleaning_steps_shown %in% wl$Step))
sel <- wl[match(cleaning_steps_shown, wl$Step), c("Step", "What changed", "Why", "Rows before", "Rows after")]
write_tex(tabular(sel, paste0("r>{\\raggedright}p{0.36\\textwidth}>{\\raggedright}p{0.30\\textwidth}",
                              ">{\\raggedleft}p{0.07\\textwidth}>{\\raggedleft\\arraybackslash}p{0.07\\textwidth}"),
                  size = "\\footnotesize"), file.path(out_tab, "tab_cleaning.tex"))
write_tex(longtab(wl, paste0("r>{\\raggedright}p{0.25\\textwidth}>{\\raggedright}p{0.23\\textwidth}",
                             ">{\\raggedleft}p{0.065\\textwidth}>{\\raggedleft}p{0.065\\textwidth}>{\\raggedright\\arraybackslash}p{0.14\\textwidth}"),
                  caption = "Wrangling log: every step that changed rows or columns.", label = "tab:wrangling"),
          file.path(out_tab, "tab_wrangling_log.tex"))
write_tex(md2tex(wl_lines[grepl("^\\*\\*Row accounting", wl_lines)][1]), file.path(out_txt, "row_accounting.tex"))

# Action taken (q02a)
at <- csv("q02a_action_taken.csv")
at[[2]] <- num(at[[2]]); at[[3]] <- num(at[[3]], 1)
write_tex(tabular(at, ">{\\raggedright}p{0.32\\textwidth}r>{\\raggedleft}p{0.14\\textwidth}>{\\raggedright\\arraybackslash}p{0.30\\textwidth}", header = c("Action taken", "Rows", "Share of all rows (\\%)", "Counted in the approval target as")),
          file.path(out_tab, "tab_action_taken.tex"))

# Predictors and the evidence behind them (model_candidates_evidence.csv)
ev <- csv("model_candidates_evidence.csv")
pred_table <- function(target, vars, file) {
  e <- ev[ev$target == target, ]
  e$variable <- sub("_f$", "", e$variable)        # the evidence file calls the co-applicant category has_coapplicant_f
  e <- e[match(vars, e$variable), ]
  stopifnot(!anyNA(e$variable))
  d <- data.frame(a = unname(var_label[e$variable]), b = paste0("`", e$variable, "`"), c = e$type, d = e$measure,
                  e = sub("^-", "\u2212", formatC(e$value, format = "f", digits = 3)), f = num(e$rows_n), stringsAsFactors = FALSE)
  write_tex(tabular(d, paste0(">{\\raggedright}p{0.24\\textwidth}>{\\raggedright}p{0.20\\textwidth}l>{\\raggedright}p{0.14\\textwidth}",
                              ">{\\raggedleft}p{0.08\\textwidth}r"),
                    header = c("Predictor", "Column", "Kind", "Measure", "With the target", "Rows"), size = "\\footnotesize"),
            file.path(out_tab, file))
}
est_rate <- csv("model_rate_estimates.csv"); est_appr <- csv("model_approval_estimates.csv")
vars_of <- function(est) {
  v <- names(var_label)[vapply(names(var_label), function(p) any(startsWith(est$term, p)), TRUE)]
  v[order(vapply(v, function(p) which(startsWith(est$term, p))[1], 1L))]
}
pred_table("interest_rate", vars_of(est_rate), "tab_predictors_rate.tex")
pred_table("approved", vars_of(est_appr), "tab_predictors_approval.tex")

# Estimates
est_table <- function(est, digits, file) {
  d <- data.frame(a = term_label(est$term), b = formatC(est$estimate, format = "f", digits = digits),
                  c = formatC(est$std_error, format = "f", digits = digits), d = pval(est$p_value), stringsAsFactors = FALSE)
  d$a <- md2tex(d$a); d$b <- sub("^-", "$-$", d$b)
  write_tex(tabular(d, "lrrr", header = c("Term", "Estimate", "Standard error", "p-value"), escape = FALSE), file.path(out_tab, file))
}
est_table(est_rate, 4, "tab_rate_estimates.tex")
est_table(est_appr, 5, "tab_approval_estimates.tex")

# Fitted equations, one term per line
equation <- function(est, lhs, digits, file) {
  b <- est$estimate; lab <- md2tex(term_label(est$term))
  terms <- paste0(ifelse(b[-1] < 0, "- ", "+ "), formatC(abs(b[-1]), format = "f", digits = digits),
                  " \\times [\\text{", lab[-1], "}]")
  write_tex(c("{\\small", "\\begin{align*}",
              paste0("\\widehat{\\text{", lhs, "}} = {} & ", formatC(b[1], format = "f", digits = digits), " \\\\"),
              paste0(" & ", terms, c(rep(" \\\\", length(terms) - 1), "")), "\\end{align*}", "}"), file.path(out_tab, file))
}
equation(est_rate, "interest rate", 4, "eq_rate.tex")
equation(est_appr, "approved", 5, "eq_approval.tex")

# Fit measures (model_fit.csv)
fit <- csv("model_fit.csv")
fit <- fit[!grepl("^share of yes rows", fit$measure), ]
fit$model <- ifelse(fit$model == "interest_rate", "Interest rate", "Approval")
is_count <- grepl("rows|count", fit$measure)
fit$value <- ifelse(is_count, num(fit$value), formatC(fit$value, format = "f", digits = 3))
write_tex(tabular(fit, ">{\\raggedright}p{0.13\\textwidth}>{\\raggedright}p{0.42\\textwidth}r>{\\raggedright\\arraybackslash}p{0.24\\textwidth}",
                  header = c("Model", "Measure", "Value", "Note")), file.path(out_tab, "tab_model_fit.tex"))

# Classification table (model_approval_confusion.csv)
cf <- csv("model_approval_confusion.csv")
cell <- function(p, a) cf$N[cf$predicted == p & cf$actual == a]
preds <- unique(cf$predicted); acts <- c("Denied", "Approved")
cm <- data.frame(a = paste0("Actually ", tolower(acts)),
                 b = num(vapply(acts, function(a) cell(preds[grepl("^Denied", preds)], a), 1)),
                 c = num(vapply(acts, function(a) cell(preds[grepl("^Approved", preds)], a), 1)),
                 d = num(vapply(acts, function(a) sum(cf$N[cf$actual == a]), 1)), stringsAsFactors = FALSE)
cm <- rbind(cm, data.frame(a = "Total", b = num(sum(cf$N[grepl("^Denied", cf$predicted)])),
                           c = num(sum(cf$N[grepl("^Approved", cf$predicted)])), d = num(sum(cf$N))))
write_tex(tabular(cm, "lrrr", header = c("", "Predicted denied (below 0.5)", "Predicted approved (0.5 or more)", "Total")),
          file.path(out_tab, "tab_confusion.tex"))

# The three cases (model_scenarios.csv), one column per case
sc <- csv("model_scenarios.csv")
rowsc <- list("Lien position" = sc$lien_status, "Loan purpose" = sc$loan_purpose, "Open-end line of credit" = sc$open_end_line_of_credit,
              "Loan type" = term_label(paste0("loan_type", sc$loan_type)), "Loan term (months)" = num(sc$loan_term),
              "Loan-to-value ratio (percent)" = formatC(sc$loan_to_value_ratio, format = "fg"),
              "Debt-to-income ratio (percent)" = formatC(sc$dti_num, format = "fg"),
              "Has a co-applicant" = ifelse(sc$has_coapplicant == 1, "Yes", "No"),
              "\\textbf{Predicted interest rate (percent)}" = formatC(sc$predicted_interest_rate, format = "f", digits = 2),
              "\\textbf{Predicted chance of approval (percent)}" = formatC(100 * sc$predicted_approval_probability, format = "f", digits = 1),
              "Range check" = sc$range_check)
rowsc[["Loan type"]] <- sub("^Loan type: ", "", rowsc[["Loan type"]])
scd <- data.frame(a = names(rowsc), do.call(rbind, lapply(rowsc, md2tex)), stringsAsFactors = FALSE)
write_tex(tabular(scd, paste0(">{\\raggedright}p{0.27\\textwidth}", paste(rep(">{\\raggedright}p{0.20\\textwidth}", 2), collapse = ""),
                              ">{\\raggedright\\arraybackslash}p{0.20\\textwidth}"),
                  header = c("", md2tex(sc$case)), escape = FALSE), file.path(out_tab, "tab_scenarios.tex"))

# Race side look
race_align <- paste0(">{\\raggedright}p{0.27\\textwidth}", paste(rep(">{\\raggedleft}p{0.11\\textwidth}", 4), collapse = ""),
                     ">{\\raggedleft\\arraybackslash}p{0.11\\textwidth}")
rg <- csv("race_side_look_groups.csv")
rgd <- data.frame(a = rg$derived_race, b = num(rg$decided_n), c = num(rg$approved_n), d = num(rg$approved_pct, 1),
                  e = num(rg$originated_n), f = formatC(rg$mean_rate, format = "f", digits = 3), stringsAsFactors = FALSE)
write_tex(tabular(rgd, race_align, header = c("Race group", "Decided applications", "Approved", "\\% approved",
                                            "Originated loans", "Mean interest rate (\\%)")),
          file.path(out_tab, "tab_race_groups.tex"))
rsl <- csv("race_side_look_slopes.csv")
ra <- rsl[rsl$model == "interest_rate", ]; rb <- rsl[rsl$model != "interest_rate", ]
rb <- rb[match(ra$group, rb$group), ]
sgn <- function(x, d) paste0(ifelse(x < 0, "$-$", "+"), formatC(abs(x), format = "f", digits = d))
ap_scale <- if (max(abs(rb$slope)) < 1) 100 else 1     # approval slopes shown in percentage points
rsd <- data.frame(a = md2tex(ra$group), b = paste0(num(ra$group_rows), " / ", num(rb$group_rows)), c = sgn(ra$slope, 3),
                  d = pval(ra$p_value), e = sgn(ap_scale * rb$slope, 2), f = pval(rb$p_value), stringsAsFactors = FALSE)
write_tex(tabular(rsd, race_align, header = c("Race group", "Rows (rate / approval)", "Rate slope (points)", "p-value",
                                            "Approval slope (points)", "p-value"), escape = FALSE, size = "\\footnotesize"),
          file.path(out_tab, "tab_race_slopes.tex"))

# ---------------------------------------------------------------------------------------------
# 3b. Numbers quoted in the report text that no other table holds (found by the number audit, Prompt 10.2)
#     Counted here from the processed data so that each has a source cell. Read only.
# ---------------------------------------------------------------------------------------------
clean <- as.data.frame(readRDS("data/processed/hmda_clean.rds"))
model <- as.data.frame(readRDS("data/processed/hmda_model.rds"))
den <- clean[!is.na(clean$approved) & clean$approved == 0, ]
dr <- paste0("denial_reason_", 1:4)
any_reason <- function(lab) sum(Reduce(`|`, lapply(dr, function(cc) !is.na(den[[cc]]) & as.character(den[[cc]]) == lab)))
hi <- den[!is.na(den$debt_to_income_ratio) & as.character(den$debt_to_income_ratio) == ">60%", ]
rate_all <- clean[clean$originated == 1 & !is.na(clean$interest_rate), ]
cc_rows <- model[model$complete_case == 1, ]
ap_rows <- cc_rows[!is.na(cc_rows$has_coapplicant), ]                           # rows the approval model used
rt_rows <- cc_rows[cc_rows$originated == 1 & !is.na(cc_rows$interest_rate), ]   # rows the interest-rate model used
fp  <- ap_rows$lien_status == "Secured by a first lien" & ap_rows$loan_purpose == "Home purchase"
oe  <- ap_rows$open_end_line_of_credit == "Open-end line of credit"
sl  <- ap_rows$lien_status == "Secured by a subordinate lien"
l90 <- ap_rows$loan_to_value_ratio > 90; l60 <- ap_rows$loan_to_value_ratio <= 60
pc1 <- function(a, b) round(100 * a / b, 1)
D <- "denied applications"; A <- "rows the approval model used"; R <- "rows the interest-rate model used"
extra <- data.frame(stringsAsFactors = FALSE,
  key = c("den_any_dti", "den_any_incomplete", "den_any_history", "den_any_collateral", "den_more_than_one", "den_dti_over_60", "den_dti_over_60_first_dti",
          "rate_exactly_1", "appr_purpose_not_applicable", "rate_purpose_not_applicable", "rate_ltv_p25", "rate_ltv_p75",
          "appr_ltv_over_90", "appr_ltv_over_90_first_purchase", "appr_ltv_60_or_less", "appr_ltv_60_or_less_first_purchase", "appr_open_end", "appr_open_end_subordinate"),
  what = c("Debt-to-income ratio is any of the four denial reasons", "Credit application incomplete is any of the four denial reasons",
           "Credit history is any of the four denial reasons", "Collateral is any of the four denial reasons", "A second denial reason is listed",
           "Debt-to-income ratio above 60%", "Debt-to-income ratio above 60% and first denial reason is debt-to-income ratio",
           "Interest rate of exactly 1 percent", "Loan purpose is Not applicable", "Loan purpose is Not applicable",
           "Loan-to-value ratio, 25th percentile", "Loan-to-value ratio, 75th percentile",
           "Loan-to-value ratio above 90", "Loan-to-value ratio above 90 and a first-lien home purchase",
           "Loan-to-value ratio of 60 or below", "Loan-to-value ratio of 60 or below and a first-lien home purchase",
           "Open-end line of credit", "Open-end line of credit secured by a subordinate lien"),
  rows_counted_in = c(rep(D, 5), D, "denied applications with debt-to-income ratio above 60%", "originated loans with an interest rate", A, R, R, R,
                      A, "approval-model rows with loan-to-value ratio above 90", A, "approval-model rows with loan-to-value ratio of 60 or below", A, "approval-model open-end lines of credit"),
  rows_n = c(rep(nrow(den), 6), nrow(hi), nrow(rate_all), nrow(ap_rows), nrow(rt_rows), nrow(rt_rows), nrow(rt_rows),
             nrow(ap_rows), sum(l90), nrow(ap_rows), sum(l60), nrow(ap_rows), sum(oe)),
  value = c(any_reason("Debt-to-income ratio"), any_reason("Credit application incomplete"), any_reason("Credit history"), any_reason("Collateral"),
            sum(!is.na(den$denial_reason_2) & !(as.character(den$denial_reason_2) %in% c("(blank)", ""))),
            nrow(hi), sum(as.character(hi$denial_reason_1) == "Debt-to-income ratio"), sum(rate_all$interest_rate == 1),
            sum(ap_rows$loan_purpose == "Not applicable"), sum(rt_rows$loan_purpose == "Not applicable"),
            unname(quantile(rt_rows$loan_to_value_ratio, 0.25)), unname(quantile(rt_rows$loan_to_value_ratio, 0.75)),
            sum(l90), sum(l90 & fp), sum(l60), sum(l60 & fp), sum(oe), sum(oe & sl)),
  unit = c(rep("count", 10), "percent", "percent", rep("count", 6)))
extra$share_of_rows_pct <- ifelse(extra$unit == "count", pc1(extra$value, extra$rows_n), NA)
extra$value <- round(extra$value, 3)
write.csv(extra, "output/tables/report_text_numbers.csv", row.names = FALSE, na = "")

# ---------------------------------------------------------------------------------------------
# 4. Check: pdfLaTeX needs plain characters, so list anything left over
# ---------------------------------------------------------------------------------------------
made <- c(list.files(out_tab, full.names = TRUE), list.files(out_txt, full.names = TRUE))
bad <- character(0)
for (f in made) {
  x <- read_lines(f); hit <- grepl("[^\\x01-\\x7F]", x, perl = TRUE)
  if (any(hit)) bad <- c(bad, paste0(f, ": ", x[hit]))
}
cat("Report pieces written:", length(list.files(out_tab)), "table files,", length(list.files(out_txt)), "text files,",
    length(list.files(out_fig)), "figures\n")
if (length(bad)) { cat("Lines with characters pdfLaTeX may not accept:\n"); cat(bad, sep = "\n"); stop("Fix the characters above.", call. = FALSE) }
cat("All generated files use plain characters.\n")
