# 18_page_data.R
# Part 11, Prompt 11.1: the data for the interactive HTML report (docs/index.html).
#
# What it does
#   1. Reruns the figure code of scripts 08, 10, 11 and 14 in a closed-off copy, with every file write switched
#      off, so it can read each figure's own title, subtitle, caption, axis titles and plotted data. The page then
#      shows exactly what the static figures show, and the wording of the figure titles cannot drift apart.
#   2. Builds the extra summaries the page needs (documentation/interactive_plan.md, "New summary tables"):
#      the explorer combinations, the Figure 3 split by loan type, the Figure 4 whisker ends, the binned counts of
#      the histograms, the Figure 7 denial-reason combinations, the 5,000-row sample behind the heat-map
#      click-through, approval in up to 10 groups for the heat-map pairs with approved, and the samples
#      behind the two model scatter plots.
#   3. Saves everything as one file, output/page_data.json, and writes the same data into the marked block of
#      docs/index.html (between the PAGE-DATA lines), so the page is rebuilt whenever the data change.
#
# Rounding and sampling (recorded in documentation/wrangling_log.md, step 11.1):
#   - Percentages are kept to 0.1 and rates as stored (up to 3 decimals). Model predictions and errors are rounded
#     to 0.001. Correlations to 0.001. Nothing else is rounded.
#   - Heat-map click-through: one random sample of 5,000 rows of data/processed/hmda_clean.rds (seed 314),
#     10 variables each, interest rate kept only for originated loans (as in Figure 1).
#   - Model scatter plots: a random sample of 5,000 of the 40,715 loans in the rate model (seed 314).
#     The 200-loan figure uses the same 200 loans as output/figures/fig_model_rate_sample_errors.
#   - No identifiers of people are exported: no lender id, census tract, or row number.
#
# Reads:  data/processed/hmda_clean.rds, data/processed/hmda_model.rds (through script 14), output/tables/*.csv,
#         documentation/plot_labels.csv
# Writes: output/page_data.json; the PAGE-DATA block of docs/index.html (if the file exists)
# How to run: open buan314-370-project-moree.Rproj in RStudio, then  source("scripts/18_page_data.R")
# Packages used: data.table, ggplot2, jsonlite (through scripts/09_figure_style.R). Random steps use set.seed(314).

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open buan314-370-project-moree.Rproj, then run this again.",
       call. = FALSE)
}
source("scripts/09_figure_style.R")
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

# ---- 1. Rerun the figure code with file writing switched off ----------------------------------------------
plots <- list()
run_quietly <- function(script) {
  env <- new.env(parent = globalenv())
  env$save_figure <- function(plot, name, ...) { plots[[name]] <<- plot; invisible(NULL) }
  env$ggsave <- function(filename, plot, ...) {
    plots[[sub("\\.(png|pdf)$", "", basename(filename))]] <<- plot; invisible(NULL) }
  env$fwrite <- function(...) invisible(NULL)
  env$writeLines <- function(...) invisible(NULL)
  src <- readLines(script)
  src <- src[!grepl('source\\("scripts/09_figure_style.R"\\)', src)]   # already loaded above
  invisible(capture.output(eval(parse(text = src), envir = env)))
  env
}
e08 <- run_quietly("scripts/08_explore.R")
e10 <- run_quietly("scripts/10_figures.R")
e11 <- run_quietly("scripts/11_question_figures.R")
e14 <- run_quietly("scripts/14_models.R")

lab_of <- function(name) {
  l <- plots[[name]]$labels
  out <- lapply(c(title = "title", subtitle = "subtitle", caption = "caption", x = "x", y = "y"), function(k) {
    v <- l[[k]]; if (is.null(v) || inherits(v, "waiver") || !is.character(v)) NULL else gsub("\n", " ", v) })
  out[!vapply(out, is.null, logical(1))]
}
fig_names <- c("corr_heatmap", "fig_q09_approval_by_dti_loan_type", "fig_q10a_rate_by_loan_amount_lien",
               "fig_q05_rate_by_loan_type_lien", "fig_q04_approval_by_purpose", "fig_q01_interest_rate_distribution",
               "fig_denial_reasons", "fig_q02_approval_share", "fig_q03a_application_mix", "fig_q03b_loan_amount_distribution",
               "fig_q03c_dti_distribution", "fig_q06_rate_by_loan_amount", "fig_q07_rate_by_dti", "fig_q08a_approval_by_dti",
               "fig_q08b_approval_by_loan_amount", "fig_q10b_rate_by_loan_amount_within_purpose", "fig_q11_by_tract_income",
               "fig_q12a_missing_values", "fig_q12b_results_with_without_missing", "corr_heatmap_all",
               "fig_model_rate_pred_vs_actual", "fig_model_rate_residuals", "fig_model_rate_sample_errors",
               "fig_model_approval_pred_prob")
stopifnot(all(fig_names %in% names(plots)))
labels <- setNames(lapply(fig_names, lab_of), fig_names)

# ---- Shared pieces ---------------------------------------------------------------------------------------
d <- readRDS("data/processed/hmda_clean.rds")
d[, type := as.character(short_name("loan_type", loan_type))][, purpose := as.character(short_name("loan_purpose", loan_purpose))][
  , lien := as.character(short_name("lien_status", lien_status))]
decided <- d[!is.na(approved)]
orig    <- d[originated == 1 & !is.na(interest_rate)]
dti_lv  <- levels(d$debt_to_income_ratio)
dti_sh  <- function(x) { m <- c("<20%" = "<20", "20%-<30%" = "20-29", "30%-<36%" = "30-35", "50%-60%" = "50-60", ">60%" = ">60")
  ifelse(x %in% names(m), m[x], x) }
r1 <- function(x) round(x, 1)
cols <- function(dt) as.list(dt)                       # a table is stored column by column (smaller than row by row)

palette <- list(
  categories = lapply(split(palette_tbl, palette_tbl$variable), function(x) setNames(as.list(x$color), x$short)),
  fixed = fixed_colors)

# ---- Figure 1: report heat map, plus the click-through ------------------------------------------------------
f1 <- e10$f1
hm_vars <- e10$hm_vars; hm_lab <- unname(e10$hm_lab)
heat <- list(vars = hm_vars, labels = hm_lab,
             cells = cols(f1[, .(row = match(v_row, hm_vars) - 1L, col = match(v_col, hm_vars) - 1L, r = round(r, 3), n)]))
set.seed(314)
smp <- d[sample(.N, 5000)]
smp[originated != 1, interest_rate := NA]               # as in Figure 1: interest rate for originated loans only
heat$sample <- lapply(setNames(hm_vars, hm_vars), function(v) { x <- smp[[v]]; if (is.numeric(x)) round(x, 3) else x })
heat$sample_rows <- nrow(smp)
# Pairs with approved: approval % in up to 10 equal-size groups of the other variable, all decided applications.
# Tied values can make two of the 10 cut points equal; equal cut points are merged, so a few pairs have fewer groups.
heat$approved_groups <- lapply(setNames(setdiff(hm_vars, c("approved", "interest_rate")), setdiff(hm_vars, c("approved", "interest_rate"))), function(v) {
  a <- decided[!is.na(get(v)), .(x = get(v), approved)]
  br <- unique(quantile(a$x, seq(0, 1, 0.1), names = FALSE))
  a[, g := cut(x, br, include.lowest = TRUE, labels = FALSE)]
  t <- a[, .(lo = min(x), hi = max(x), n = .N, pct = r1(100 * mean(approved))), keyby = g]
  cols(t[, .(lo, hi, n, pct)]) })

# ---- Figure 1 appendix version: all 31 variables -------------------------------------------------------------
R  <- fread("output/tables/corr_matrix.csv"); Nn <- fread("output/tables/corr_pair_counts.csv")
v31 <- R$Variable
pl <- fread("documentation/plot_labels.csv")
lab31 <- unname(setNames(paste0(pl$short_label, ifelse(pl$after_decision == "yes", " *", "")), pl$variable)[v31])
Rm <- as.matrix(R[, ..v31]); Nm <- as.matrix(Nn[match(v31, Nn$Variable), ..v31])
heat_all <- list(vars = v31, labels = lab31, r = round(Rm, 3), n = Nm)

# ---- Figure 2 (Q9) ----------------------------------------------------------------------------------------
f2 <- e10$f2_shown[order(type, dti)]
q09 <- cols(f2[, .(type = as.character(type), dti = dti_sh(as.character(dti)), n, approved = approved_n, pct = r1(pct))])

# ---- Figure 3 (Q10a): rate by loan amount, switchable split -----------------------------------------------
q_lab <- e10$q_lab
o3 <- e10$orig                                          # holds the quintile column made by script 10
o3[, `:=`(type_s = as.character(short_name("loan_type", loan_type)), purpose_s = as.character(short_name("loan_purpose", loan_purpose)),
          lien_s = as.character(short_name("lien_status", lien_status)))]
summ_rate <- function(by) { t <- o3[, .(n = .N, q25 = quantile(interest_rate, .25, names = FALSE), med = median(interest_rate),
                                        q75 = quantile(interest_rate, .75, names = FALSE)), keyby = c(by, "quintile")]
  setnames(t, by, "group"); t[, `:=`(q = match(as.character(quintile), q_lab) - 1L, quintile = NULL)]
  cols(t[, .(group, q, n, q25 = round(q25, 4), med = round(med, 4), q75 = round(q75, 4))]) }
q10 <- list(quintiles = q_lab, lien = summ_rate("lien_s"), purpose = summ_rate("purpose_s"), type = summ_rate("type_s"),
            rows = nrow(o3))

# ---- Figure 4 (Q5): box plot with whisker ends ------------------------------------------------------------
f4r <- e10$f4_rows
q05 <- f4r[, { q <- quantile(interest_rate, c(.25, .5, .75), names = FALSE); iqr <- q[3] - q[1]
  .(n = .N, q25 = q[1], med = q[2], q75 = q[3],
    lo = min(interest_rate[interest_rate >= q[1] - 1.5 * iqr]), hi = max(interest_rate[interest_rate <= q[3] + 1.5 * iqr])) },
  keyby = .(type, lien)]
q05 <- cols(q05[, .(type = as.character(type), lien = as.character(lien), n, q25, med = round(med, 4), q75, lo, hi)])

# ---- Figure 5 (Q4) ----------------------------------------------------------------------------------------
q04 <- cols(e10$f5[order(-pct), .(purpose = as.character(purpose), n, approved = approved_n, pct = r1(pct))])

# ---- Histograms: bars exactly as drawn by ggplot (Figure 6, fig_q03b, model approval figure) --------------
hist_bars <- function(name, layer) { b <- ggplot_build(plots[[name]])$data[[layer]]; as.data.table(b) }
h1 <- hist_bars("fig_q01_interest_rate_distribution", 1)
q01 <- list(bins = cols(h1[count > 0, .(lo = round(xmin, 4), hi = round(xmax, 4), n = count)]),
            summary = as.list(fread("output/tables/fig_q01_data.csv")))
h3b <- hist_bars("fig_q03b_loan_amount_distribution", 1)
q03b <- list(bins = cols(h3b[, .(lo = round(10^xmin), hi = round(10^xmax), n = count)]),
             summary = as.list(fread("output/tables/fig_q03b_data.csv")))

# ---- Figure 7: denial reasons, 4 loan types x 8 debt-to-income choices --------------------------------------
den <- d[approved == 0]
dv <- as.character(den$debt_to_income_ratio)
den[, dti_grp := fifelse(is.na(dv), "Not reported", fifelse(grepl("^[0-9]+$", dv), "36%-49%", dv))]   # display group for the filter only
rs <- paste0("denial_reason_", 1:4); for (r in rs) den[, (r) := as.character(get(r))]
reasons <- as.character(e10$f7[order(-n), reason])
type_opts <- c("All", "Conventional", "FHA", "VA")      # USDA/FSA stays in "All" only, as in the explorer
dti_opts  <- c("All", "<20%", "20%-<30%", "30%-<36%", "36%-49%", "50%-60%", ">60%", "Not reported")
sel <- function(x, v) if (v == "All") rep(TRUE, length(x)) else x == v
den_combos <- list()
for (ty in type_opts) for (g in dti_opts) {
  a <- den[sel(type, ty) & sel(dti_grp, g)]
  den_combos[[paste(ty, g, sep = "|")]] <- list(n = nrow(a),
    first = unname(vapply(reasons, function(r) sum(a$denial_reason_1 == r), numeric(1))),
    any = unname(vapply(reasons, function(r) sum(a$denial_reason_1 == r | a$denial_reason_2 == r |
                                                   a$denial_reason_3 == r | a$denial_reason_4 == r, na.rm = TRUE), numeric(1)))) }
denial <- list(reasons = reasons, types = type_opts, dti = dti_opts, combos = den_combos)

# ---- The question figures (tables already saved by scripts 10 and 11, used as they are) -----------------
q02  <- cols(e11$f[order(role, -N), .(action = as.character(action_taken), role = as.character(role), n = N)])
q03a <- cols(e11$mix[order(panel, -pct), .(panel = as.character(panel), cat = short, n = N, pct = r1(pct))])
q03c <- cols(e11$dt[order(cat), .(cat = as.character(cat), kind, n = N)])
q06  <- cols(e11$f6[, .(group = as.character(quintile), n, q25, med = median, q75)])
q07  <- cols(e11$f7[, .(group = as.character(cat), n, q25, med = median, q75)])
q08a <- cols(e11$f8a[, .(group = as.character(cat), n, approved = approved_n, pct = r1(pct))])
q08b <- cols(e11$f8b[, .(group = as.character(quintile), n, approved = approved_n, pct = r1(pct))])
q10b <- list(groups = levels(e11$orig$quintile),
             rows = cols(e11$f10s[, .(purpose = as.character(purpose), q = as.integer(quintile) - 1L, n, q25, med = median, q75)]))
q11  <- cols(e11$f11[, .(tract = gsub("\n", " ", as.character(tract)), measure, value = round(value, 3), n)])
q12a <- cols(e11$f12a[, .(variable = as.character(variable), group, n, missing, pct = r1(pct))])
q12b <- cols(e11$f12b[, .(group = as.character(group), n, pct = r1(pct), n_rate, med = median)])

# ---- Explorer: 4 loan types x 7 purposes x 3 liens = 84 combinations ----------------------------------------
ex_types <- c("All", "Conventional", "FHA", "VA")      # USDA/FSA not offered (Austin, 2026-12-07); still counted in All
ex_purp  <- c("All", palette_tbl[variable == "loan_purpose", short])
ex_lien  <- c("All", palette_tbl[variable == "lien_status", short])
ex <- list()
for (ty in ex_types) for (pu in ex_purp) for (li in ex_lien) {
  a <- decided[sel(type, ty) & sel(purpose, pu) & sel(lien, li)]
  r <- orig[sel(type, ty) & sel(purpose, pu) & sel(lien, li)]
  byd <- a[!is.na(debt_to_income_ratio), .(n = .N, k = sum(approved)), keyby = debt_to_income_ratio]
  byd <- byd[match(dti_lv, as.character(debt_to_income_ratio))]
  ex[[paste(ty, pu, li, sep = "|")]] <- list(n_dec = nrow(a), n_app = sum(a$approved), n_rate = nrow(r),
    med = if (nrow(r)) median(r$interest_rate) else NULL,
    n = ifelse(is.na(byd$n), 0L, byd$n), k = ifelse(is.na(byd$k), 0L, byd$k)) }
explorer <- list(types = ex_types, purposes = ex_purp, liens = ex_lien, dti = dti_sh(dti_lv), combos = ex)

# ---- Model figures -------------------------------------------------------------------------------------------
fr <- e14$fr_in_order
set.seed(314)
ms <- fr[sort(sample(.N, 5000))]
lien_levels <- levels(fr$lien)
models <- list(
  lien_levels = lien_levels,
  lien_counts = as.list(setNames(fr[, .N, keyby = lien]$N, as.character(fr[, .N, keyby = lien]$lien))),
  rate_rows = nrow(fr),
  rate_sample = cols(ms[, .(p = round(predicted, 3), a = actual, e = round(residual, 3), l = as.integer(lien) - 1L)]),
  rate_mae_all = round(mean(abs(fr$actual - fr$predicted)), 4),
  sample200 = cols(e14$fs[, .(p = round(predicted, 3), a = actual, l = as.integer(lien) - 1L)]),
  approval_hist = { b <- hist_bars("fig_model_approval_pred_prob", 2); pan <- levels(e14$fa$actual)   # Denied, Approved
    cols(b[count > 0, .(actual = pan[as.integer(PANEL)], lo = round(xmin, 4), hi = round(xmax, 4), n = count)]) },
  approval_counts = cols(e14$n_out[, .(actual = as.character(actual), n, above1)]),
  fit = cols(fread("output/tables/model_fit.csv")[, .(model, measure, value = signif(value, 6), note)]),
  confusion = cols(fread("output/tables/model_approval_confusion.csv")),
  scenarios = cols(fread("output/tables/model_scenarios.csv")[, .(case, lien_status, loan_purpose, open_end_line_of_credit,
    loan_type, loan_term, loan_to_value_ratio, dti_num, rate = round(predicted_interest_rate, 2),
    prob = round(predicted_approval_probability, 3))]))
# Interactive model views (Austin, 2026-12-08: "the models need to be interactive"):
#  - the fitted equations, so the page can compute both predictions for an application the reader describes;
#  - the range of each number in the model rows, so the page can warn when a value is outside the data;
#  - the average error by lien position across all loans in the rate model, for the lien switch.
coef_list <- function(f) { e <- fread(f); as.list(setNames(e$estimate, e$term)) }
models$coef <- list(rate = coef_list("output/tables/model_rate_estimates.csv"), approval = coef_list("output/tables/model_approval_estimates.csv"))
rr <- e14$rate_rows; ar <- e14$appr_rows
models$ranges <- list(loan_term = range(rr$loan_term), ltv_rate = range(rr$loan_to_value_ratio),
                      dti = range(ar$dti_num), ltv_appr = range(ar$loan_to_value_ratio))
models$rate_error_by_lien <- cols(fr[, .(n = .N, mae = round(mean(abs(actual - predicted)), 3),
                                         rmse = round(sqrt(mean((actual - predicted)^2)), 3)), keyby = .(lien = as.character(lien))][
  , rbind(.SD, data.table(lien = "All", n = nrow(fr), mae = round(mean(abs(fr$actual - fr$predicted)), 3),
                          rmse = round(sqrt(mean((fr$actual - fr$predicted)^2)), 3)))])
# Check: the equations give the three case predictions in output/tables/model_scenarios.csv
sc <- fread("output/tables/model_scenarios.csv"); cr <- models$coef$rate; ca <- models$coef$approval
g <- function(l, k) if (is.null(l[[k]])) 0 else l[[k]]
pr_r <- sc[, cr[["(Intercept)"]] + sapply(paste0("lien_status", lien_status), g, l = cr) + sapply(paste0("loan_purpose", loan_purpose), g, l = cr) +
  sapply(paste0("open_end_line_of_credit", open_end_line_of_credit), g, l = cr) + sapply(paste0("loan_type", loan_type), g, l = cr) +
  cr$loan_term * loan_term + cr$loan_to_value_ratio * loan_to_value_ratio]
pr_a <- sc[, ca[["(Intercept)"]] + ca$dti_num * dti_num + sapply(paste0("loan_purpose", loan_purpose), g, l = ca) + sapply(paste0("lien_status", lien_status), g, l = ca) +
  sapply(paste0("open_end_line_of_credit", open_end_line_of_credit), g, l = ca) + ca$has_coapplicant * has_coapplicant + ca$loan_to_value_ratio * loan_to_value_ratio]
stopifnot(all(abs(pr_r - sc$predicted_interest_rate) < 1e-9), all(abs(pr_a - sc$predicted_approval_probability) < 1e-9))
# Check: the approval histogram's bars give the classification table at the 0.5 cutoff (used by the cutoff slider)
ah <- as.data.table(models$approval_hist)
stopifnot(ah[actual == "Denied" & lo >= 0.5 - 1e-9, sum(n)] == e14$conf["Approved (>= 0.5)", "Denied"],
          ah[actual == "Approved" & lo >= 0.5 - 1e-9, sum(n)] == e14$conf["Approved (>= 0.5)", "Approved"])
# Race side look (report section 5.4; tables from scripts/15_race_side_look.R). Shown in the page with the disclosure.
rsl <- fread("output/tables/race_side_look_slopes.csv")
models$race <- list(
  groups = cols(fread("output/tables/race_side_look_groups.csv")),
  slopes = cols(merge(rsl[model == "interest_rate", .(group, rate_rows = group_rows, rate_slope = round(slope, 3), rate_p = signif(p_value, 3))],
                      rsl[model == "approved", .(group, appr_rows = group_rows, appr_slope = round(100 * slope, 2), appr_p = signif(p_value, 3))],
                      by = "group", sort = FALSE)),
  r2 = cols(unique(rsl[, .(model, rows_used, without = round(r_squared_without_race, 4), with = round(r_squared_with_race, 4))])))
# The same check the figure caption makes: the average error in the 200-loan sample
stopifnot(abs(mean(abs(e14$fs$actual - e14$fs$predicted)) - mean(abs(models$sample200$a - models$sample200$p))) < 0.001)

# ---- Save ------------------------------------------------------------------------------------------------
page <- list(
  note = "Written by scripts/18_page_data.R from data/processed/hmda_clean.rds and the tables in output/tables. Do not edit by hand.",
  palette = palette, labels = labels,
  heat = heat, heat_all = heat_all, q09 = q09, q10 = q10, q05 = q05, q04 = q04, q01 = q01, denial = denial,
  q02 = q02, q03a = q03a, q03b = q03b, q03c = q03c, q06 = q06, q07 = q07, q08a = q08a, q08b = q08b, q10b = q10b,
  q11 = q11, q12a = q12a, q12b = q12b, explorer = explorer, models = models)
js <- toJSON(page, auto_unbox = TRUE, na = "null", null = "null", digits = NA)
js <- gsub("</", "<\\/", js, fixed = TRUE)               # so the data can sit safely inside the page's <script> block
writeLines(js, "output/page_data.json", useBytes = TRUE)

page_file <- "docs/index.html"
if (file.exists(page_file)) {
  h <- readLines(page_file, warn = FALSE, encoding = "UTF-8")
  a <- grep("PAGE-DATA-START", h, fixed = TRUE); b <- grep("PAGE-DATA-END", h, fixed = TRUE)
  if (length(a) != 1 || length(b) != 1 || b <= a) stop("docs/index.html must hold one PAGE-DATA-START line and one PAGE-DATA-END line.")
  h <- c(h[1:a], paste0('<script id="page-data" type="application/json">', js, "</script>"), h[b:length(h)])
  writeLines(h, page_file, useBytes = TRUE)
  cat("Wrote the data block of", page_file, "\n")
} else cat(page_file, "does not exist yet; only output/page_data.json was written.\n")

# ---- Report: size of the file and number of records per view (Prompt 11.1) --------------------------------
recs <- function(x) if (is.list(x) && !is.null(names(x)) && all(lengths(x) == length(x[[1]])) && length(x[[1]]) > 1) length(x[[1]]) else length(x)
size_kb <- file.size("output/page_data.json") / 1024
cat(sprintf("\noutput/page_data.json: %.0f KB\n", size_kb))
cat("Records per view:\n")
cat(sprintf("  Figure 1 heat map: %d cells; click-through sample %s rows x %d variables; %d approval group tables\n",
            length(heat$cells$r), fmt(heat$sample_rows), length(hm_vars), length(heat$approved_groups)))
cat(sprintf("  Full heat map: %d x %d variables\n", length(v31), length(v31)))
cat(sprintf("  Figure 2 (Q9): %d points\n", length(q09$n)))
cat(sprintf("  Figure 3 (Q10a): lien %d, purpose %d, loan type %d groups\n", length(q10$lien$n), length(q10$purpose$n), length(q10$type$n)))
cat(sprintf("  Figure 4 (Q5): %d boxes\n", length(q05$n)))
cat(sprintf("  Figure 5 (Q4): %d bars\n", length(q04$n)))
cat(sprintf("  Figure 6 (Q1): %d bars\n", length(q01$bins$n)))
cat(sprintf("  Figure 7 denial reasons: %d combinations x %d reasons\n", length(den_combos), length(reasons)))
for (nm in c("q02", "q03a", "q03c", "q06", "q07", "q08a", "q08b", "q11", "q12a", "q12b"))
  cat(sprintf("  %s: %d rows\n", nm, length(page[[nm]][[1]])))
cat(sprintf("  q03b: %d bars; q10b: %d points\n", length(q03b$bins$n), length(q10b$rows$n)))
cat(sprintf("  Explorer: %d combinations x %d debt-to-income groups\n", length(ex), length(dti_lv)))
cat(sprintf("  Models: %s sampled loans (of %s), 200-loan sample, %d histogram bars, %d scenario rows\n",
            fmt(length(models$rate_sample$p)), fmt(nrow(fr)), length(models$approval_hist$n), length(models$scenarios$case)))

# ---- Verify (Prompt 11.1): one total or average per view, next to output/tables ------------------------------
tb <- function(f) fread(file.path("output/tables", f))
chk <- rbindlist(list(
  data.table(view = "Figure 1 heat map", number = "r, intro rate period with interest rate",
             page = f1[v_row == "intro_rate_period" & v_col == "interest_rate", round(r, 3)],
             tables = tb("fig_corr_heatmap_data.csv")[`Variable 1` == "Intro rate period (months)" & `Variable 2` == "Interest rate (%)", `Correlation (Pearson)`]),
  data.table(view = "Full heat map", number = "r, dti_num with approved", page = heat_all$r[match("dti_num", v31), match("approved", v31)],
             tables = round(R[Variable == "dti_num", approved], 3)),
  data.table(view = "Figure 2 (Q9)", number = "decided applications, all points", page = sum(q09$n), tables = sum(tb("fig_q09_data.csv")$`Decided applications (n)`)),
  data.table(view = "Figure 3 (Q10a)", number = "originated loans, lien split", page = sum(q10$lien$n), tables = sum(tb("fig_q10a_data.csv")$`Originated loans (n)`)),
  data.table(view = "Figure 3, purpose split", number = "originated loans", page = sum(q10$purpose$n), tables = sum(tb("fig_q10b_data.csv")$`Originated loans (n)`)),
  data.table(view = "Figure 4 (Q5)", number = "median, conventional first lien", page = q05$med[q05$type == "Conventional" & q05$lien == "First lien"],
             tables = tb("fig_q05_data.csv")[`Loan type` == "Conventional" & `Lien position` == "First lien", `Median rate`]),
  data.table(view = "Figure 5 (Q4)", number = "approved, all purposes", page = sum(q04$approved), tables = sum(tb("fig_q04_data.csv")$`Approved (n)`)),
  data.table(view = "Figure 6 (Q1)", number = "originated loans in the bars", page = sum(q01$bins$n), tables = tb("fig_q01_data.csv")$`Originated loans (n)`),
  data.table(view = "Figure 7 denial reasons", number = "first reason, debt-to-income (All, All)", page = den_combos[["All|All"]]$first[1],
             tables = tb("fig_denial_reasons_data.csv")[`First denial reason` == "Debt-to-income ratio", `Denied applications (n)`]),
  data.table(view = "fig_q02", number = "rows", page = sum(q02$n), tables = sum(tb("fig_q02_data.csv")$`Rows (n)`)),
  data.table(view = "fig_q03a", number = "decided applications, loan type", page = sum(q03a$n[q03a$panel == "Loan type"]),
             tables = sum(tb("fig_q03a_data.csv")[Variable == "Loan type", `Decided applications (n)`])),
  data.table(view = "fig_q03b", number = "decided applications in the bars", page = sum(q03b$bins$n), tables = tb("fig_q03b_data.csv")$`Decided applications (n)`),
  data.table(view = "fig_q03c", number = "decided applications", page = sum(q03c$n), tables = sum(tb("fig_q03c_data.csv")$`Decided applications (n)`)),
  data.table(view = "fig_q06", number = "median, smallest fifth", page = q06$med[1], tables = tb("fig_q06_data.csv")$`Median rate`[1]),
  data.table(view = "fig_q07", number = "originated loans", page = sum(q07$n), tables = sum(tb("fig_q07_data.csv")$`Originated loans (n)`)),
  data.table(view = "fig_q08a", number = "approved", page = sum(q08a$approved), tables = sum(tb("fig_q08a_data.csv")$`Approved (n)`)),
  data.table(view = "fig_q08b", number = "approved", page = sum(q08b$approved), tables = sum(tb("fig_q08b_data.csv")$`Approved (n)`)),
  data.table(view = "fig_q10b", number = "originated loans shown", page = sum(q10b$rows$n),
             tables = sum(tb("fig_q10b_data.csv")[`Loan purpose` != "Not applicable" & `Originated loans (n)` >= 30, `Originated loans (n)`])),
  data.table(view = "fig_q11", number = "approved %, upper tracts", page = q11$value[q11$tract == "Upper (120%+)" & grepl("Approved", q11$measure)],
             tables = tb("fig_q11_data.csv")[`Tract income level` == "Upper (120%+)" & grepl("Approved", Measure), Value]),
  data.table(view = "fig_q12a", number = "missing, all rows", page = sum(q12a$missing), tables = sum(tb("fig_q12a_data.csv")$`Missing (n)`)),
  data.table(view = "fig_q12b", number = "approved %, complete rows", page = q12b$pct[q12b$group == "Complete (all model variables present)"],
             tables = tb("fig_q12b_data.csv")[Rows == "Complete (all model variables present)", `Approved (%)`]),
  data.table(view = "Explorer (All, All, All)", number = "approval rate %", page = r1(100 * ex[["All|All|All"]]$n_app / ex[["All|All|All"]]$n_dec),
             tables = tb("fig_q02_data.csv")[, round(100 * sum(`Rows (n)`[grepl("approved = 1", `Counted as`)]) / sum(`Rows (n)`[!grepl("No lender", `Counted as`)]), 1)]),
  data.table(view = "Explorer (All, All, All)", number = "median rate", page = ex[["All|All|All"]]$med, tables = tb("fig_q01_data.csv")$Median),
  data.table(view = "Model figures", number = "loans in the rate model", page = models$rate_rows,
             tables = tb("model_fit.csv")[model == "interest_rate" & measure == "rows used", value]),
  data.table(view = "Model approval figure", number = "applications in the histogram", page = sum(models$approval_hist$n),
             tables = tb("model_fit.csv")[model == "approved" & measure == "rows used", value])))
chk[, same := abs(page - tables) < 1e-9]
cat("\nCheck: one number per view, from the page data and from output/tables\n"); print(chk)
if (!all(chk$same)) stop("Page data and output/tables disagree; see the table above.")
cat("All", nrow(chk), "checks match.\n")
