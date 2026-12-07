# 11_question_figures.R
# Part 7 (added 2026-12-07 at Austin's request): one figure for each Part 6 sub-question that
# scripts/10_figures.R does not already draw (Q2, Q3, Q6, Q7, Q8, Q10b, Q11, Q12), so every question in
# documentation/eda_plan.md has a picture. Q1, Q4, Q5, Q9 and Q10a are drawn by scripts/10_figures.R.
#
# Each figure carries Austin's expectation from documentation/eda_plan.md ("What I expect") in its subtitle,
# and, where the expectation is a number, a dashed marker at that number, so the reader can compare
# expectation and result directly. The comparison is written out in documentation/expected_vs_found.md.
#
# Same rules as scripts/10_figures.R: project style (scripts/09_figure_style.R), 6.5 inches wide, PNG and PDF,
# a caption with the source and the rows shown, the table behind each figure saved as output/tables/fig_<name>_data.csv.
# Draws from the processed data only; changes nothing. Nothing here is random.
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then  source("scripts/11_question_figures.R")

source("scripts/09_figure_style.R")
d <- readRDS("data/processed/hmda_clean.rds")
decided <- d[!is.na(approved)]
orig    <- d[originated == 1 & !is.na(interest_rate)]
src <- "Source: 2024 HMDA loan-level data, San Diego County (FFIEC/CFPB); hmda_clean.rds; scripts/11_question_figures.R."
fmt  <- function(x) format(x, big.mark = ",", trim = TRUE)
wrap <- function(x, width = 115) paste(strwrap(x, width), collapse = "\n")
show_data <- function(t, name) { fwrite(t, file.path("output/tables", paste0(name, "_data.csv")))
  cat("\n--- Data behind ", name, " ---\n", sep = ""); print(t, nrows = 100) }
expect_col <- "#555555"                                   # dashed marker for Austin's expectation
pctlab <- function(x) paste0(x, "%")
dti_short <- function(x) { x <- as.character(x)
  c("<20%" = "<20", "20%-<30%" = "20-29", "30%-<36%" = "30-35", "50%-60%" = "50-60", ">60%" = ">60")[x] |> (\(y) ifelse(is.na(y), x, y))() }
k <- function(x) paste0("$", round(x / 1e3), "K")
quint <- function(x) {                                    # five equal-sized groups, labelled in dollars
  br <- quantile(x, seq(0, 1, .2), names = FALSE)
  labs_q <- c(paste0(k(br[1]), "-", k(br[2])), paste0(k(br[2:4]), "-", k(br[3:5])), paste0("over ", k(br[5])))
  factor(cut(x, br, include.lowest = TRUE, labels = FALSE), labels = labs_q)
}

# ---- Q2: what happened to every application -----------------------------------------------
f <- d[, .N, by = action_taken]
f[, role := fcase(action_taken %in% c("Loan originated", "Application approved but not accepted"), "Approved (approved = 1)",
                  action_taken == "Application denied", "Denied (approved = 0)",
                  default = "No lender decision (not used)")]
f[, role := factor(role, levels = c("Approved (approved = 1)", "Denied (approved = 0)", "No lender decision (not used)"))]
f[, action := factor(action_taken, levels = f[order(N), action_taken])]
show_data(f[order(role, -N), .(`Action taken` = action_taken, `Counted as` = role, `Rows (n)` = N)], "fig_q02")
n_dec <- nrow(decided); n_app <- sum(decided$approved)
p <- ggplot(f, aes(N, action)) +
  geom_col(fill = fixed_colors$neutral, width = 0.7) +
  geom_text(aes(label = fmt(N)), hjust = -0.1, size = 3) +
  facet_grid(role ~ ., scales = "free_y", space = "free_y", switch = "y") +
  scale_x_continuous(breaks = c(0, 25000, 50000), labels = fmt, expand = expansion(mult = c(0, 0.25))) +
  labs(title = paste0(sprintf("%.1f", 100 * n_app / n_dec), "% of decided applications were approved (",
                      fmt(n_app), " of ", fmt(n_dec), ")"),
       subtitle = "Expected: roughly 80% approved",
       x = "Applications (count)", y = NULL,
       caption = paste0(wrap(paste0("Rows: all ", fmt(nrow(d)), " applications. Approval rate = approved / (approved + denied); the ",
                                    fmt(f[role == "No lender decision (not used)", sum(N)]), " rows with no lender decision are left out of it.")), "\n", src)) +
  coord_cartesian(clip = "off") +
  theme(strip.placement = "outside", strip.text.y.left = element_text(angle = 0, hjust = 1, face = "bold"),
        panel.grid.major.y = element_blank(), plot.margin = margin(5.5, 28, 5.5, 5.5))
save_figure(p, "fig_q02_approval_share", height = 4.2)

# ---- Q3a: mix of applications by loan type, purpose and lien ------------------------------
mix <- rbindlist(lapply(c("loan_type", "loan_purpose", "lien_status"), function(v) {
  x <- decided[, .N, by = c(v)]; setnames(x, v, "cat")
  x[, `:=`(variable = v, short = as.character(short_name(v, cat)), pct = 100 * N / sum(N))]
}))
mix[, panel := factor(c(loan_type = "Loan type", loan_purpose = "Loan purpose", lien_status = "Lien position")[variable],
                      levels = c("Loan type", "Loan purpose", "Lien position"))]
mix[, short_f := factor(short, levels = unique(mix[order(panel, pct), short]))]
show_data(mix[order(panel, -pct), .(Variable = panel, Category = short, `Decided applications (n)` = N, `Share (%)` = round(pct, 1))], "fig_q03a")
all_cols <- setNames(palette_tbl$color, palette_tbl$short)
exp3 <- data.table(panel = factor("Loan type", levels = levels(mix$panel)), short_f = factor("Conventional", levels = levels(mix$short_f)), x = 75)
p <- ggplot(mix, aes(pct, short_f, fill = short)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = paste0(sprintf("%.1f", pct), "%  (n = ", fmt(N), ")")), hjust = -0.05, size = 2.8) +
  geom_errorbar(data = exp3, aes(x = x, xmin = x, xmax = x, y = short_f), inherit.aes = FALSE,
                width = 0.9, linewidth = 0.8, linetype = "dashed", colour = "#222222") +
  geom_text(data = exp3, aes(x = x, y = short_f, label = "expected 75%"), inherit.aes = FALSE,
            hjust = 1.08, size = 2.6, colour = "white", fontface = "bold") +
  facet_grid(panel ~ ., scales = "free_y", space = "free_y") +
  scale_fill_manual(values = all_cols, guide = "none") +
  scale_x_continuous(limits = c(0, 118), breaks = seq(0, 100, 20), labels = pctlab, expand = c(0, 0)) +
  labs(title = "Conventional loans were 84.3% of decided applications;\nhome purchase and first liens were the largest groups",
       subtitle = "Expected: conventional about 75% (dashed line), the other loan types split evenly;\nmostly home purchase and first lien",
       x = "Share of decided applications (%)", y = NULL,
       caption = paste0("Rows: ", fmt(n_dec), " decided applications. n = decided applications in each category.\n", src)) +
  theme(panel.grid.major.y = element_blank(), strip.text.y = element_text(angle = 0, hjust = 0, face = "bold"))
save_figure(p, "fig_q03a_application_mix", height = 5.2)

# ---- Q3b: distribution of loan amount (log scale) -----------------------------------------
la <- decided$loan_amount
qa <- quantile(la, c(.25, .5, .75), names = FALSE)
show_data(data.table(`Decided applications (n)` = length(la), Minimum = min(la), `25th percentile` = qa[1], Median = qa[2],
                     Mean = round(mean(la)), `75th percentile` = qa[3], Maximum = max(la), `Above $10,000,000 (n)` = sum(la > 1e7)), "fig_q03b")
p <- ggplot(decided, aes(loan_amount)) +
  geom_histogram(bins = 60, fill = fixed_colors$neutral, colour = "white", linewidth = 0.15) +
  annotate("segment", x = c(qa[2], mean(la)), xend = c(qa[2], mean(la)), y = 0, yend = c(9300, 9300),
           linetype = c("solid", "dashed"), colour = "#222222", linewidth = 0.5) +
  annotate("text", x = c(qa[2], mean(la)), y = c(9300, 9300), hjust = c(1.05, -0.05), vjust = 0.5, size = 3,
           label = c(paste0("Median $", fmt(qa[2])), paste0("Mean $", fmt(round(mean(la)))))) +
  scale_x_log10(breaks = c(1e4, 1e5, 1e6, 1e7, 1e8, 1e9), labels = c("$10K", "$100K", "$1M", "$10M", "$100M", "$1B")) +
  scale_y_continuous(labels = fmt, limits = c(0, 9800)) +
  labs(title = "Loan amounts are right-skewed: the mean ($569,566) sits above the median ($405,000)",
       subtitle = "Expected: right-skewed (matches)",
       x = "Loan amount (US dollars, log scale: each step is ten times the last)", y = "Decided applications (count)",
       caption = paste0(wrap(paste0("Rows: ", fmt(length(la)), " decided applications. ", fmt(sum(la > 1e7)),
                                    " applications above $10,000,000 are included (kept in cleaning step 11).")), "\n", src)) +
  theme(plot.title = element_text(size = rel(0.95)))
save_figure(p, "fig_q03b_loan_amount_distribution", height = 3.9)

# ---- Q3c: distribution of debt-to-income categories --------------------------------------
dt <- decided[, .N, by = debt_to_income_ratio]
dt[, cat := ifelse(is.na(debt_to_income_ratio), "Missing", dti_short(debt_to_income_ratio))]
dt[, cat := factor(cat, levels = c(dti_short(levels(d$debt_to_income_ratio)), "Missing"))]
dt[, kind := fifelse(cat == "Missing", "Missing", fifelse(grepl("-|<|>", cat), "Range (several values)", "Single value"))]
show_data(dt[order(cat), .(`Debt-to-income ratio` = cat, `Decided applications (n)` = N, `Share (%)` = round(100 * N / sum(N), 1))], "fig_q03c")
p <- ggplot(dt, aes(cat, N, fill = kind)) +
  geom_col(width = 0.75) +
  scale_fill_manual(values = c("Single value" = fixed_colors$neutral, "Range (several values)" = "#9AA5B1", "Missing" = fixed_colors$diverging$missing),
                    name = NULL) +
  scale_y_continuous(labels = fmt) +
  labs(title = "Debt-to-income bunches at 49 (4,602) and in the 50%-60% (7,203)\nand above-60% (6,183) ranges",
       subtitle = "Expected: bunched (matches)",
       x = "Debt-to-income ratio (%, publisher's categories)", y = "Decided applications (count)",
       caption = paste0(wrap(paste0("Rows: ", fmt(n_dec), " decided applications, ", fmt(dt[cat == "Missing", N]),
                                    " with no debt-to-income ratio. Lighter bars are ranges that cover several values, so they are not directly comparable with the single values 36 to 49.")), "\n", src)) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "top")
save_figure(p, "fig_q03c_dti_distribution", height = 4.3)

# ---- Q6: interest rate by loan-amount quintile (all originated loans) ---------------------
orig[, quintile := quint(loan_amount)]
f6 <- orig[, .(n = .N, q25 = quantile(interest_rate, .25, names = FALSE), median = median(interest_rate),
               q75 = quantile(interest_rate, .75, names = FALSE)), keyby = quintile]
show_data(f6[, .(`Loan amount (quintile of originated loans)` = quintile, `Originated loans (n)` = n,
                 `25th percentile rate` = q25, `Median rate` = median, `75th percentile rate` = q75)], "fig_q06")
p <- ggplot(f6, aes(quintile, median, group = 1)) +
  geom_errorbar(aes(ymin = q25, ymax = q75), width = 0.15, colour = fixed_colors$neutral, linewidth = 0.5) +
  geom_line(colour = fixed_colors$neutral, linewidth = 0.8) + geom_point(colour = fixed_colors$neutral, size = 2.2) +
  geom_text(aes(label = paste0(median, "%")), hjust = -0.2, vjust = -0.9, size = 3) +
  geom_text(aes(y = q25, label = paste0("n = ", fmt(n))), vjust = 1.7, size = 2.6, colour = "#555555") +
  scale_y_continuous(labels = pctlab, limits = c(5.4, 10.2)) +
  labs(title = "The median rate falls from 8.75% for the smallest loans to 6.5%,\nthen rises only slightly (6.625%) for the largest",
       subtitle = "Expected: a U shape, with middle-sized loans getting the best rates. Bars span the middle half of rates.",
       x = "Loan amount (US dollars; five groups of equal size)", y = "Interest rate (%)",
       caption = paste0(wrap(paste0("Rows: ", fmt(nrow(orig)), " originated loans with an interest rate. n = loans in each group. ",
                                    "Correlation with loan amount -0.016, with its log -0.487 (output/tables/q06a_rate_loan_amount_correlation.csv). Figure 3 splits this by lien position.")), "\n", src)) +
  theme(plot.subtitle = element_text(size = rel(0.85)))
save_figure(p, "fig_q06_rate_by_loan_amount", height = 4.2)

# ---- Q7: interest rate by debt-to-income category -----------------------------------------
f7 <- orig[!is.na(debt_to_income_ratio), .(n = .N, q25 = quantile(interest_rate, .25, names = FALSE), median = median(interest_rate),
                                           q75 = quantile(interest_rate, .75, names = FALSE)), keyby = debt_to_income_ratio]
f7[, cat := factor(dti_short(debt_to_income_ratio), levels = dti_short(levels(d$debt_to_income_ratio)))]
show_data(f7[, .(`Debt-to-income ratio` = debt_to_income_ratio, `Originated loans (n)` = n, `25th percentile rate` = q25,
                 `Median rate` = median, `75th percentile rate` = q75)], "fig_q07")
p <- ggplot(f7, aes(cat, median, group = 1)) +
  geom_errorbar(aes(ymin = q25, ymax = q75), width = 0.3, colour = fixed_colors$neutral, linewidth = 0.5) +
  geom_point(colour = fixed_colors$neutral, size = 2.2) +
  scale_y_continuous(labels = pctlab, limits = c(5.5, 9)) +
  labs(title = "Median rates stay between 6.99% and 7.05% for debt-to-income 36 to 49",
       subtitle = "Expected: a slightly positive relationship. Correlation -0.035 (42,228 loans). Bars span the middle half of rates.",
       x = "Debt-to-income ratio (%, publisher's categories; 36 to 49 reported exactly)", y = "Interest rate (%)",
       caption = paste0(wrap(paste0("Rows: ", fmt(sum(f7$n)), " originated loans with an interest rate and a debt-to-income ratio (",
                                    fmt(orig[is.na(debt_to_income_ratio), .N]), " have no debt-to-income ratio). Smallest group: ",
                                    fmt(min(f7$n)), " loans (>60%).")), "\n", src)) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), plot.subtitle = element_text(size = rel(0.85)))
save_figure(p, "fig_q07_rate_by_dti", height = 4.2)

# ---- Q8a: approval by debt-to-income category (all loan types) ---------------------------
f8a <- decided[!is.na(debt_to_income_ratio), .(n = .N, approved_n = sum(approved), pct = 100 * mean(approved)), keyby = debt_to_income_ratio]
f8a[, cat := factor(dti_short(debt_to_income_ratio), levels = dti_short(levels(d$debt_to_income_ratio)))]
show_data(f8a[, .(`Debt-to-income ratio` = debt_to_income_ratio, `Decided applications (n)` = n, `Approved (n)` = approved_n,
                  `Approved (%)` = round(pct, 1))], "fig_q08a")
p <- ggplot(f8a, aes(cat, pct, group = 1)) +
  geom_line(colour = fixed_colors$neutral, linewidth = 0.8) + geom_point(colour = fixed_colors$neutral, size = 2) +
  geom_text(data = f8a[cat %in% c("<20", "49", "50-60", ">60")],
            aes(label = paste0(sprintf("%.1f", pct), "%"), hjust = ifelse(cat == ">60", 1.25, -0.25)),
            vjust = -0.5, size = 2.9) +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 20), labels = pctlab) +
  labs(title = "Approval holds between 83.6% and 88.2% up to 49% debt-to-income,\nthen falls to 63.2% at 50%-60% and 15.2% above 60%",
       subtitle = "Expected: stable at low debt-to-income, large differences at high debt-to-income (matches)",
       x = "Debt-to-income ratio (%, publisher's categories; 36 to 49 reported exactly)", y = "Approved (% of decided applications)",
       caption = paste0(wrap(paste0("Rows: ", fmt(sum(f8a$n)), " decided applications with a debt-to-income ratio. Smallest group: ",
                                    fmt(min(f8a$n)), ". Figure 2 splits this by loan type.")), "\n", src)) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
save_figure(p, "fig_q08a_approval_by_dti", height = 4.2)

# ---- Q8b: approval by loan-amount quintile ------------------------------------------------
decided[, quintile := quint(loan_amount)]
f8b <- decided[, .(n = .N, approved_n = sum(approved), pct = 100 * mean(approved)), keyby = quintile]
show_data(f8b[, .(`Loan amount (quintile of decided applications)` = quintile, `Decided applications (n)` = n,
                  `Approved (n)` = approved_n, `Approved (%)` = round(pct, 1))], "fig_q08b")
p <- ggplot(f8b, aes(quintile, pct)) +
  geom_col(fill = fixed_colors$neutral, width = 0.65) +
  geom_text(aes(label = paste0(sprintf("%.1f", pct), "%\n(n = ", fmt(n), ")")), vjust = -0.3, size = 2.9, lineheight = 0.9) +
  scale_y_continuous(limits = c(0, 105), breaks = seq(0, 100, 20), labels = pctlab, expand = c(0, 0)) +
  labs(title = "Approval rises from 61.2% for the smallest loans to 86.3% for the largest",
       subtitle = "No expectation was recorded for loan amount (the Q8 expectation was about debt-to-income)",
       x = "Loan amount (US dollars; five groups of equal size of decided applications)", y = "Approved (% of decided applications)",
       caption = paste0("Rows: ", fmt(nrow(decided)), " decided applications. n = decided applications in each group.\n", src)) +
  theme(panel.grid.major.x = element_blank())
save_figure(p, "fig_q08b_approval_by_loan_amount", height = 4.0)

# ---- Q10b: rate by loan-amount quintile within loan purpose (small multiples) -------------
orig[, purpose := short_name("loan_purpose", loan_purpose)]
f10 <- orig[, .(n = .N, q25 = quantile(interest_rate, .25, names = FALSE), median = median(interest_rate),
                q75 = quantile(interest_rate, .75, names = FALSE)), keyby = .(purpose, quintile)]
show_data(f10[, .(`Loan purpose` = purpose, `Loan amount (quintile of originated loans)` = quintile, `Originated loans (n)` = n,
                  `25th percentile rate` = q25, `Median rate` = median, `75th percentile rate` = q75)], "fig_q10b")
f10s <- f10[n >= 30 & purpose != "Not applicable"]
q_short <- setNames(c("1 smallest", "2", "3", "4", "5 largest"), levels(orig$quintile))
f10s[, panel := factor(gsub(" ", "\n", purpose), levels = gsub(" ", "\n", levels(purpose)))]
p <- ggplot(f10s, aes(quintile, median, colour = purpose, group = purpose)) +
  geom_errorbar(aes(ymin = q25, ymax = q75), width = 0.25, linewidth = 0.45) +
  geom_line(linewidth = 0.8) + geom_point(size = 1.8) +
  facet_wrap(~ panel, nrow = 1) +
  scale_colour_project("loan_purpose", guide = "none") +
  scale_x_discrete(labels = q_short) +
  scale_y_continuous(labels = pctlab) +
  labs(title = "Median rates fall from the smallest to the larger loans for every purpose\nexcept home improvement",
       subtitle = "Expected: the pattern would hold only overall. Median rate; bars span the middle half of rates.",
       x = "Loan amount group (fifths of originated loans, the same dollar groups as Figure 3)",
       y = "Interest rate (%)",
       caption = paste0(wrap(paste0("Rows: ", fmt(sum(f10s$n)), " originated loans with an interest rate. Not shown: the 'Not applicable' purpose (",
                                    fmt(f10[purpose == "Not applicable", sum(n)]), " loans, every group under 30). Smallest group shown: ",
                                    fmt(min(f10s$n)), " loans (home improvement, $605K-$815K). Groups 1 to 5: ", paste(levels(orig$quintile), collapse = ", "), ".")), "\n", src)) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1, size = rel(0.85)), axis.title.x = element_text(size = rel(0.8)),
        strip.text = element_text(face = "bold", size = rel(0.85)))
save_figure(p, "fig_q10b_rate_by_loan_amount_within_purpose", height = 4.4)

# ---- Q11: approval and rate by census tract income level ---------------------------------
tl <- function(p) factor(fcase(p < 50, "Low\n(under 50%)", p < 80, "Moderate\n(50-79%)", p < 120, "Middle\n(80-119%)", p >= 120, "Upper\n(120%+)"),
                         levels = c("Low\n(under 50%)", "Moderate\n(50-79%)", "Middle\n(80-119%)", "Upper\n(120%+)"))
decided[, tract := tl(tract_to_msa_income_percentage)]; orig[, tract := tl(tract_to_msa_income_percentage)]
a11 <- decided[!is.na(tract), .(n = .N, value = 100 * mean(approved)), keyby = tract][, measure := "Approved (% of decided applications)"]
r11 <- orig[!is.na(tract), .(n = .N, value = median(interest_rate)), keyby = tract][, measure := "Median interest rate (%)"]
f11 <- rbind(a11, r11)
show_data(f11[, .(`Tract income level` = gsub("\n", " ", tract), Measure = measure, Value = round(value, 3), `Rows (n)` = n)], "fig_q11")
p <- ggplot(f11, aes(tract, value)) +
  geom_col(fill = fixed_colors$neutral, width = 0.65) +
  geom_text(aes(label = paste0(ifelse(grepl("Approved", measure), sprintf("%.1f", value), value), "%\nn = ", fmt(n))),
            vjust = -0.25, size = 2.6, lineheight = 0.9) +
  facet_wrap(~ measure, scales = "free_y") +
  scale_y_continuous(labels = pctlab, expand = expansion(mult = c(0, 0.22))) +
  labs(title = "Approval rises from 71.0% in low-income tracts to 76.5% in upper-income tracts;\nmedian rates differ by 0.12 points or less",
       subtitle = "Expected: rates would differ most in low- and moderate-income areas",
       x = "Census tract income level (tract median family income as % of the area median; FFIEC levels)", y = NULL,
       caption = paste0(wrap(paste0("Rows: ", fmt(sum(a11$n)), " decided applications and ", fmt(sum(r11$n)),
                                    " originated loans with a rate that have a tract income value (", fmt(decided[is.na(tract), .N]),
                                    " decided applications have none). The two panels have different scales.")), "\n", src)) +
  theme(panel.grid.major.x = element_blank(), strip.text = element_text(face = "bold"),
        axis.text.x = element_text(size = rel(0.85)), axis.title.x = element_text(size = rel(0.8)))
save_figure(p, "fig_q11_by_tract_income", height = 4.2)

# ---- Q12: missing values, and results with and without incomplete or flagged rows -------
mv <- c(interest_rate = "Interest rate", debt_to_income_ratio = "Debt-to-income ratio", income = "Income",
        loan_to_value_ratio = "Loan-to-value ratio", property_value = "Property value", loan_term = "Loan term",
        tract_to_msa_income_percentage = "Tract income %", loan_amount = "Loan amount")
f12a <- rbindlist(lapply(names(mv), function(v) data.table(variable = mv[[v]],
  group = c("Decided applications", "Originated loans"),
  n = c(nrow(decided), d[originated == 1, .N]),
  missing = c(sum(is.na(decided[[v]])), sum(is.na(d[originated == 1][[v]]))))))
f12a[, pct := 100 * missing / n]
f12a[, variable := factor(variable, levels = rev(mv))]
show_data(f12a[, .(Variable = variable, Rows = group, `Rows (n)` = n, `Missing (n)` = missing, `Missing (%)` = round(pct, 1))], "fig_q12a")
p <- ggplot(f12a, aes(pct, variable)) +
  geom_col(fill = fixed_colors$neutral, width = 0.65) +
  geom_text(aes(label = paste0(sprintf("%.1f", pct), "% (", fmt(missing), ")")), hjust = -0.08, size = 2.7) +
  facet_wrap(~ group) +
  scale_x_continuous(limits = c(0, 42), breaks = c(0, 10, 20, 30), labels = pctlab, expand = c(0, 0)) +
  labs(title = "Few values are missing on originated loans; interest rate is missing\nmainly where no loan was made",
       subtitle = "Expected: missing values occur systematically and would distort results",
       x = "Missing (% of rows; count in brackets)", y = NULL,
       caption = paste0(wrap(paste0("Rows: ", fmt(nrow(decided)), " decided applications; ", fmt(d[originated == 1, .N]),
                                    " originated loans. A denied application has no interest rate by design.")), "\n", src)) +
  theme(panel.grid.major.y = element_blank(), strip.text = element_text(face = "bold"), panel.spacing = unit(1.2, "lines"))
save_figure(p, "fig_q12a_missing_values", height = 4.0)

grp <- list("All decided applications" = quote(rep(TRUE, .N)),
            "Complete (all model variables present)" = quote(complete_case == 1),
            "Incomplete (a model variable missing)" = quote(complete_case == 0),
            "Debt-to-income missing" = quote(is.na(dti_num)),
            "Income at or below 0 in raw file" = quote(income_nonpositive == 1))
f12b <- rbindlist(lapply(names(grp), function(g) { a <- decided[eval(grp[[g]])]; r <- orig[eval(grp[[g]])]
  data.table(group = g, n = nrow(a), pct = 100 * mean(a$approved), n_rate = nrow(r), median = median(r$interest_rate)) }))
f12b[, group := factor(group, levels = rev(names(grp)))]
show_data(f12b[, .(Rows = group, `Decided applications (n)` = n, `Approved (%)` = round(pct, 1),
                   `Originated loans with a rate (n)` = n_rate, `Median rate` = median)], "fig_q12b")
p <- ggplot(f12b, aes(pct, group)) +
  geom_vline(xintercept = f12b[group == "All decided applications", pct], linetype = "dashed", colour = expect_col) +
  geom_segment(aes(x = 0, xend = pct, yend = group), colour = "#9AA5B1", linewidth = 0.6) +
  geom_point(colour = fixed_colors$neutral, size = 3) +
  geom_text(aes(x = 81, label = paste0(sprintf("%.1f", pct), "% (n = ", fmt(n), "); median rate ", median, "%")), hjust = 0, size = 2.7) +
  scale_x_continuous(limits = c(0, 150), breaks = seq(0, 100, 20), labels = pctlab, expand = c(0, 0)) +
  labs(title = "Incomplete applications were approved less often (63.7%) than complete ones (77.5%);\nthe median rate barely moved (7.04% vs 6.99%)",
       subtitle = "Expected: missing and unusual entries would heavily distort approval and interest rates. Dashed line: all rows (75.3%).",
       x = "Approved (% of decided applications)", y = NULL,
       caption = paste0(wrap(paste0("Rows: ", fmt(nrow(decided)), " decided applications; the groups overlap (an application with debt-to-income missing is also incomplete). ",
                                    "Median rate uses the originated loans with a rate in each group. All groups and flags: output/tables/q12b_results_with_and_without_flagged_rows.csv.")), "\n", src)) +
  theme(panel.grid.major.y = element_blank(), plot.title = element_text(size = rel(0.92)), plot.subtitle = element_text(size = rel(0.8)))
save_figure(p, "fig_q12b_results_with_without_missing", height = 3.8)

cat("\nDone: 11 figures for Q2, Q3a-c, Q6, Q7, Q8a-b, Q10b, Q11, Q12a-b.\n")
