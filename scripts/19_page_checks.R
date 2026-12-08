# 19_page_checks.R
# Part 11, Prompts 11.3 and 11.4 (Verify): values to read off the interactive page, computed here straight from
# data/processed/hmda_clean.rds, independently of scripts/18_page_data.R, and compared with the data inside
# docs/index.html. Changes no data.
#
# For each interactive figure: three values to read off the page and what each should be.
# For the explorer: three combinations of settings and the summary the page should show for each.
#
# Reads:  data/processed/hmda_clean.rds, docs/index.html (its data block)
# Writes: documentation/page_checks.md
# How to run: open buan314-370-project-moree.Rproj in RStudio, then  source("scripts/19_page_checks.R")
# Packages used: data.table, jsonlite. Nothing here is random.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open buan314-370-project-moree.Rproj, then run this again.",
       call. = FALSE)
}
library(data.table); library(jsonlite)
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

d <- readRDS("data/processed/hmda_clean.rds")
dec  <- d[action_taken %in% c("Loan originated", "Application approved but not accepted", "Application denied")]
orig <- d[action_taken == "Loan originated" & !is.na(interest_rate)]
den  <- d[action_taken == "Application denied"]
stopifnot(nrow(dec) == sum(!is.na(d$approved)))

# The page's data, read from its marked block
h <- readLines("docs/index.html", warn = FALSE, encoding = "UTF-8")
line <- h[grep('<script id="page-data"', h, fixed = TRUE)]
P <- fromJSON(sub('</script>$', "", sub('^<script id="page-data" type="application/json">', "", line)), simplifyVector = TRUE)

conv <- "Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA)"
fha  <- "Federal Housing Administration insured (FHA)"
va   <- "Veterans Affairs guaranteed (VA)"
out <- list()
add <- function(view, setting, value, expected, page) out[[length(out) + 1]] <<-
  data.table(View = view, Setting = setting, Value = value, `Should be (processed data)` = expected, `Page data` = page)

# ---- Figure 8 (report Figure 3): rate by loan amount, three splits ------------------------------------------
br <- quantile(orig$loan_amount, seq(0, 1, .2), names = FALSE)
orig[, q := cut(loan_amount, br, include.lowest = TRUE, labels = FALSE)]
a <- orig[lien_status == "Secured by a first lien" & q == 1]
p <- as.data.table(P$q10$lien)[group == "First lien" & q == 0]
add("Figure 8, split by lien", "First lien, $15K-$155K", "median rate (%), loans", paste0(median(a$interest_rate), ", ", fmt(nrow(a))), paste0(p$med, ", ", fmt(p$n)))
a <- orig[loan_type == fha & q == 3]
p <- as.data.table(P$q10$type)[group == "FHA" & q == 2]
add("Figure 8, split by loan type", "FHA, $375K-$605K", "median rate (%), loans", paste0(median(a$interest_rate), ", ", fmt(nrow(a))), paste0(p$med, ", ", fmt(p$n)))
a <- orig[loan_purpose == "Refinancing" & q == 5]
p <- as.data.table(P$q10$purpose)[group == "Refinancing" & q == 4]
add("Figure 8, split by loan purpose", "Refinancing, over $815K", "25th / 75th percentile (%), loans",
    paste0(quantile(a$interest_rate, .25, names = FALSE), " / ", quantile(a$interest_rate, .75, names = FALSE), ", ", fmt(nrow(a))),
    paste0(p$q25, " / ", p$q75, ", ", fmt(p$n)))

# ---- Figure 15 (report Figure 6): denial reasons -------------------------------------------------------------
any_r <- function(x, r) x[, sum(denial_reason_1 == r | denial_reason_2 == r | denial_reason_3 == r | denial_reason_4 == r, na.rm = TRUE)]
dti_reason <- "Debt-to-income ratio"
ri <- match(dti_reason, P$denial$reasons)
a <- den[loan_type == fha & debt_to_income_ratio == ">60%"]
p <- P$denial$combos[["FHA|>60%"]]
add("Figure 15, first reason", "FHA, debt-to-income >60%", "denied applications; first reason debt-to-income",
    paste0(fmt(nrow(a)), "; ", fmt(a[denial_reason_1 == dti_reason, .N])), paste0(fmt(p$n), "; ", fmt(p$first[ri])))
a <- den[loan_type == va]
p <- P$denial$combos[["VA|All"]]
add("Figure 15, any reason", "VA, all debt-to-income", "denied applications; any reason debt-to-income",
    paste0(fmt(nrow(a)), "; ", fmt(any_r(a, dti_reason))), paste0(fmt(p$n), "; ", fmt(p$any[ri])))
a <- den[is.na(debt_to_income_ratio)]
p <- P$denial$combos[["All|Not reported"]]
ci <- match("Credit application incomplete", P$denial$reasons)
add("Figure 15, first reason", "All loan types, debt-to-income not reported", "denied applications; first reason credit application incomplete",
    paste0(fmt(nrow(a)), "; ", fmt(a[denial_reason_1 == "Credit application incomplete", .N])), paste0(fmt(p$n), "; ", fmt(p$first[ci])))

# ---- Figure 19 (report Figure 7): heat map and its click-through ---------------------------------------------
rate_o <- fifelse(d$action_taken == "Loan originated", d$interest_rate, NA_real_)
ok <- !is.na(rate_o) & !is.na(d$intro_rate_period)
cells <- as.data.table(P$heat$cells); v <- P$heat$vars
p <- cells[v[row + 1] == "intro_rate_period" & v[col + 1] == "interest_rate"]
add("Figure 19, heat-map cell", "Intro rate period with interest rate", "r, rows", paste0(sprintf("%.3f", cor(rate_o[ok], d$intro_rate_period[ok])), ", ", fmt(sum(ok))),
    paste0(sprintf("%.3f", p$r), ", ", fmt(p$n)))
ok <- !is.na(d$loan_to_value_ratio) & !is.na(d$loan_amount)
p <- cells[v[row + 1] == "loan_to_value_ratio" & v[col + 1] == "loan_amount"]
add("Figure 19, heat-map cell", "Loan-to-value with loan amount", "r, rows", paste0(sprintf("%.3f", cor(d$loan_to_value_ratio[ok], d$loan_amount[ok])), ", ", fmt(sum(ok))),
    paste0(sprintf("%.3f", p$r), ", ", fmt(p$n)))
a <- dec[!is.na(dti_num) & dti_num >= 55]          # the two top debt-to-income groups of the click-through bars (55 and 65)
g <- as.data.table(P$heat$approved_groups$dti_num)[lo >= 55]
add("Figure 19, click-through bars", "Approved with debt-to-income, groups at 55 and above", "decided applications; approved (%)",
    paste0(fmt(nrow(a)), "; ", sprintf("%.1f", 100 * mean(a$action_taken != "Application denied"))),
    paste0(fmt(sum(g$n)), "; ", sprintf("%.1f", sum(g$n * g$pct) / sum(g$n))))

# ---- Explorer: three combinations ---------------------------------------------------------------------------
combo <- function(ty, pu, li, key) {
  a <- dec[(is.na(ty) | loan_type == ty) & (is.na(pu) | loan_purpose == pu) & (is.na(li) | lien_status == li)]
  r <- orig[(is.na(ty) | loan_type == ty) & (is.na(pu) | loan_purpose == pu) & (is.na(li) | lien_status == li)]
  k <- a[action_taken != "Application denied", .N]
  exp <- if (nrow(a) == 0) "0; 0; n/a; 0; n/a (message: no decided applications)" else
    paste0(fmt(nrow(a)), "; ", fmt(k), "; ", sprintf("%.1f", 100 * k / nrow(a)), "%; ", fmt(nrow(r)), "; ", median(r$interest_rate), "%")
  p <- P$explorer$combos[[key]]
  pg <- if (p$n_dec == 0) "0; 0; n/a; 0; n/a (message: no decided applications)" else
    paste0(fmt(p$n_dec), "; ", fmt(p$n_app), "; ", sprintf("%.1f", 100 * p$n_app / p$n_dec), "%; ", fmt(p$n_rate), "; ", p$med, "%")
  add("Explorer", gsub("\\|", ", ", key), "decided; approved; approval rate; originated with a rate; median rate", exp, pg)
}
combo(va, "Cash-out refinancing", NA, "VA|Cash-out refinancing|All")
combo(conv, "Home purchase", "Secured by a first lien", "Conventional|Home purchase|First lien")
combo(fha, "Home improvement", "Secured by a subordinate lien", "FHA|Home improvement|Subordinate lien")
# One point on the explorer line: Conventional, Home purchase, First lien at debt-to-income 50%-60%
a <- dec[loan_type == conv & loan_purpose == "Home purchase" & lien_status == "Secured by a first lien" & debt_to_income_ratio == "50%-60%"]
p <- P$explorer$combos[["Conventional|Home purchase|First lien"]]; i <- match("50-60", P$explorer$dti)
add("Explorer, one point on the line", "Conventional, Home purchase, First lien; debt-to-income 50%-60%", "approved (%) of decided applications",
    paste0(sprintf("%.1f", 100 * mean(a$action_taken != "Application denied")), "% of ", fmt(nrow(a))), paste0(sprintf("%.1f", 100 * p$k[i] / p$n[i]), "% of ", fmt(p$n[i])))

res <- rbindlist(out)
res[, Match := `Should be (processed data)` == `Page data`]
print(res)
md <- c("# Page checks (Prompts 11.3 and 11.4, Verify)", "",
        "Written by scripts/19_page_checks.R. Each \"Should be\" value is computed directly from data/processed/hmda_clean.rds,",
        "without using scripts/18_page_data.R. \"Page data\" is the same number read from the data block inside docs/index.html.",
        "Read the value off the page (hover over or tap the point or bar, or read the explorer table) and compare.", "",
        "| View | Setting on the page | Value | Should be (processed data) | Page data | Match |", "| --- | --- | --- | --- | --- | --- |",
        res[, sprintf("| %s | %s | %s | %s | %s | %s |", View, gsub("\\|", "/", Setting), Value, `Should be (processed data)`, `Page data`, ifelse(Match, "yes", "NO"))], "",
        sprintf("%d of %d values match.", sum(res$Match), nrow(res)))
writeLines(md, "documentation/page_checks.md")
cat("\nWrote documentation/page_checks.md:", sum(res$Match), "of", nrow(res), "values match.\n")
if (!all(res$Match)) stop("Some page values do not match the processed data; see documentation/page_checks.md.")
