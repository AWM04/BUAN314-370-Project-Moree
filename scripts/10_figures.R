# 10_figures.R
# Part 7, Prompt 7.2: the report and slide figures, one per chosen finding (documentation/eda_plan.md,
# "Findings chosen for the figures"). Titles are Austin's approved finding sentences (2026-12-07).
# Figure 1, the report version of the correlation heat map, is made here too (Prompt 7.3 fixes H1-H4);
# the full 31-variable heat map stays in scripts/08_explore.R as output/figures/corr_heatmap_all.
# Prompt 7.3 (2026-12-07): fixes Austin picked from documentation/figure_review.md are marked "7.3".
#
# Each figure is saved in output/figures as PNG and PDF, 6.5 inches wide, named after its sub-question.
# The summary table behind each figure is printed and saved as output/tables/figNN_*_data.csv,
# so the picture can be checked against the numbers. Draws from the processed data only; changes nothing.
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then  source("scripts/10_figures.R")
# Packages used: data.table, ggplot2, jsonlite (through the style script). Nothing here is random.

source("scripts/09_figure_style.R")      # style, colors, save_figure()
d <- readRDS("data/processed/hmda_clean.rds")
decided <- d[!is.na(approved)]
orig    <- d[originated == 1 & !is.na(interest_rate)]
src <- "Source: 2024 HMDA loan-level data, San Diego County (FFIEC/CFPB); data/processed/hmda_clean.rds; scripts/10_figures.R."
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
wrap <- function(x, width = 115) paste(strwrap(x, width), collapse = "\n")   # keeps long captions inside the figure
show_data <- function(t, name) { fwrite(t, file.path("output/tables", paste0(name, "_data.csv")))
  cat("\n--- Data behind ", name, " ---\n", sep = ""); print(t, nrows = 100) }

# ---- Figure 1: correlation heat map, report version (7.3: H1 readable size, H2 finding title, H3 one triangle, H4 project style)
hm_vars <- c("interest_rate", "approved", "loan_amount", "loan_to_value_ratio", "dti_num", "income",
             "property_value", "loan_term", "intro_rate_period", "prepayment_penalty_term")   # targets + applicant and loan variables
pl <- fread("documentation/plot_labels.csv")
hm_lab <- setNames(pl$short_label, pl$variable)[hm_vars]
M <- as.data.frame(d[, ..hm_vars])
M$interest_rate[d$originated != 1] <- NA                       # rate: originated loans only, as everywhere
cnt <- crossprod(!is.na(as.matrix(M)))
R <- suppressWarnings(cor(M, use = "pairwise.complete.obs")); R[cnt < 30] <- NA
lt <- which(lower.tri(R), arr.ind = TRUE)
f1 <- data.table(v_row = hm_vars[lt[, 1]], v_col = hm_vars[lt[, 2]], r = R[lt], n = cnt[lt])
show_data(f1[order(-abs(r)), .(`Variable 1` = hm_lab[v_row], `Variable 2` = hm_lab[v_col],
                               `Correlation (Pearson)` = round(r, 3), `Rows (n)` = n)], "fig_corr_heatmap")
f1[, x := factor(hm_lab[v_col], levels = hm_lab)][, y := factor(hm_lab[v_row], levels = rev(hm_lab))]
f1[, txt := ifelse(is.na(r), "n/a", sprintf("%.2f", r))]
r_ir <- f1[v_row == "intro_rate_period" & v_col == "interest_rate"]; r_ap <- f1[v_row == "dti_num" & v_col == "approved"]
p1 <- ggplot(f1, aes(x, y, fill = r)) +
  geom_tile(colour = "white", linewidth = 0.6) +
  geom_text(aes(label = txt, colour = abs(r) > 0.45), size = 2.9, show.legend = FALSE) +
  scale_colour_manual(values = c(`TRUE` = "white", `FALSE` = "#222222"), na.value = "#444444") +
  scale_fill_gradient2(low = fixed_colors$diverging$negative, mid = fixed_colors$diverging$zero, high = fixed_colors$diverging$positive, midpoint = 0,
                       limits = c(-1, 1), breaks = c(-1, -0.5, 0, 0.5, 1), na.value = fixed_colors$diverging$missing, name = "Correlation") +
  scale_x_discrete(position = "bottom") +
  labs(title = paste0("Interest rate moves most with the intro rate period (r = ", sprintf("%.2f", r_ir$r),
                      "),\nand approval with debt-to-income (r = ", sprintf("%.2f", r_ap$r), ")"),
       subtitle = "Pearson correlation; red = move together, blue = move in opposite directions",
       x = NULL, y = NULL,
       caption = paste0(wrap(paste0("Rows: each cell uses the rows where both variables are present (", fmt(min(f1$n)), " to ", fmt(max(f1$n)),
                        "). Interest rate: originated loans only; approved: decided applications only. Shown: the two targets and the applicant and loan ",
                        "variables known when an application is turned in. n/a: every originated loan is approved, so approval does not vary where a rate exists. All 31 numeric variables are in output/figures/corr_heatmap_all. ",
                        "Correlation shows only how two variables move together, not that one changes the other.")), "\n", src)) +
  theme(panel.grid.major = element_blank(), axis.text.x = element_text(angle = 40, hjust = 1),
        legend.position = "right", legend.direction = "vertical")
save_figure(p1, "corr_heatmap", height = 6.2)

# ---- Figure 2 (Q9): approval by debt-to-income within loan type -------------------------
f2 <- decided[!is.na(debt_to_income_ratio),
              .(n = .N, approved_n = sum(approved), pct = 100 * mean(approved)),
              by = .(loan_type, debt_to_income_ratio)]
f2[, type := short_name("loan_type", loan_type)]
f2_shown <- f2[n >= 30 & type != "USDA/FSA"]
dti_labels <- c("<20%" = "<20", "20%-<30%" = "20-29", "30%-<36%" = "30-35", "50%-60%" = "50-60", ">60%" = ">60")
f2_shown[, dti := factor(debt_to_income_ratio, levels = levels(d$debt_to_income_ratio))]
show_data(f2_shown[order(type, dti), .(`Loan type` = type, `Debt-to-income ratio` = dti, `Decided applications (n)` = n,
                                       `Approved (n)` = approved_n, `Approved (%)` = round(pct, 1))], "fig_q09")
p2 <- ggplot(f2_shown, aes(dti, pct, colour = type, group = type)) +
  geom_line(linewidth = 0.8) + geom_point(size = 1.8) +
  scale_colour_project("loan_type", name = "Loan type") +
  scale_x_discrete(labels = function(x) ifelse(x %in% names(dti_labels), dti_labels[x], x)) +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 20), labels = function(x) paste0(x, "%")) +
  labs(title = "Approval falls sharply above 50% debt-to-income for conventional loans\nand above 60% for FHA; VA falls less, to 64%",   # 7.3: D1
       x = "Debt-to-income ratio (%, publisher's categories; 36 to 49 reported exactly)",
       y = "Approved (% of decided applications)",
       caption = paste0(wrap(paste0("Rows: ", fmt(sum(f2_shown$n)), " decided applications with a debt-to-income ratio. Not shown: USDA/FSA loans and any group under 30 rows (",
                        fmt(sum(f2$n) - sum(f2_shown$n)), " rows).")), "\n", src)) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
save_figure(p2, "fig_q09_approval_by_dti_loan_type", height = 4.6)

# ---- Figure 3 (Q10a): rate by loan-amount quintile within lien position ------------------
br <- quantile(orig$loan_amount, seq(0, 1, .2), names = FALSE)
k <- function(x) ifelse(x >= 1e6, paste0("$", format(round(x / 1e6, 1), nsmall = 1), "M"), paste0("$", round(x / 1e3), "K"))
q_lab <- c(paste0(k(br[1]), "-", k(br[2])), paste0(k(br[2:4]), "-", k(br[3:5])), paste0("over ", k(br[5])))
orig[, quintile := factor(cut(loan_amount, br, include.lowest = TRUE, labels = FALSE), labels = q_lab)]
f3 <- orig[, .(n = .N, q25 = quantile(interest_rate, .25, names = FALSE), median = median(interest_rate),
               q75 = quantile(interest_rate, .75, names = FALSE)), by = .(lien_status, quintile)]
f3[, lien := short_name("lien_status", lien_status)]
show_data(f3[order(lien, quintile), .(`Lien position` = lien, `Loan amount (quintile of originated loans)` = quintile, `Originated loans (n)` = n,
                                      `25th percentile rate` = q25, `Median rate` = median, `75th percentile rate` = q75)], "fig_q10a")
# Both lien positions overlaid on one loan-amount axis (Austin, 2026-12-07); nudged apart so the bars do not hide each other
dodge <- position_dodge(width = 0.35)
p3 <- ggplot(f3, aes(quintile, median, colour = lien, group = lien)) +
  geom_errorbar(aes(ymin = q25, ymax = q75), width = 0.2, linewidth = 0.5, position = dodge) +
  geom_line(linewidth = 0.8, position = dodge) + geom_point(size = 2.2, position = dodge) +
  geom_text(aes(y = ifelse(lien == "First lien", q25, q75), label = paste0("n = ", fmt(n)),
                vjust = ifelse(lien == "First lien", 1.6, -0.6)), size = 2.5, position = dodge,
            show.legend = FALSE) +                                  # first lien below its bar, subordinate above                                  # 7.3: L1 loans behind each point
  scale_colour_project("lien_status", name = "Lien position") +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(title = "Bigger first-lien loans get lower rates; subordinate-lien rates stay near 8.75%",
       subtitle = "Median interest rate; bars span the middle half of rates (25th to 75th percentile)",
       x = "Loan amount (US dollars; five groups of equal size across all originated loans)", y = "Interest rate (%)",
       caption = paste0(wrap(paste0("Rows: ", fmt(nrow(orig)), " originated loans with an interest rate. n = loans behind each point; the groups are equal in size overall, not within each lien position.")), "\n", src)) +
  theme(axis.text.x = element_text(angle = 0))
save_figure(p3, "fig_q10a_rate_by_loan_amount_lien", height = 4.6)

# ---- Figure 4 (Q5): rate by loan type and lien position (box plot) ----------------------
orig[, type := short_name("loan_type", loan_type)][, lien := short_name("lien_status", lien_status)]
g4 <- orig[, .N, by = .(type, lien)]
f4_rows <- orig[g4[N >= 30 & type != "USDA/FSA"], on = .(type, lien)]
f4 <- f4_rows[, .(n = .N, q25 = quantile(interest_rate, .25, names = FALSE), median = median(interest_rate),
                  q75 = quantile(interest_rate, .75, names = FALSE)), keyby = .(type, lien)]
show_data(f4[, .(`Loan type` = type, `Lien position` = lien, `Originated loans (n)` = n,
                 `25th percentile rate` = q25, `Median rate` = median, `75th percentile rate` = q75)], "fig_q05")
n_type <- f4[, .(n = sum(n)), by = type]                           # 7.3: loans behind each loan type
type_lab <- setNames(paste0(n_type$type, "\n(n = ", fmt(n_type$n), ")"), n_type$type)
p4 <- ggplot(f4_rows, aes(type, interest_rate, fill = lien)) +
  geom_boxplot(outlier.shape = NA, width = 0.6, position = position_dodge2(preserve = "single"),
               colour = "#333333", linewidth = 0.35, coef = 1.5) +
  scale_fill_project("lien_status", name = "Lien position") +
  scale_x_discrete(labels = type_lab) +
  scale_y_continuous(labels = function(x) paste0(x, "%"), breaks = seq(2, 14, 2)) +
  coord_cartesian(ylim = c(2, 14)) +
  labs(title = "VA and FHA loans carry lower rates than conventional loans",   # 7.3: B1
       subtitle = paste0("Median rate: VA ", f4[type == "VA", median], "%, FHA ", round(f4[type == "FHA", median], 2), "%, conventional first lien ",
                         f4[type == "Conventional" & lien == "First lien", median], "%,\nconventional subordinate lien ",
                         f4[type == "Conventional" & lien == "Subordinate lien", median], "%. Boxes span the middle half of rates;\n",
                         "the line is the median. FHA and VA have no subordinate-lien loans."),
       x = "Loan type", y = "Interest rate (%)",
       caption = paste0(wrap(paste0("Rows: ", fmt(nrow(f4_rows)), " originated loans with an interest rate. Not shown: USDA/FSA loans (",
                        fmt(orig[type == "USDA/FSA", .N]), " rows). Whiskers reach 1.5 times the box height; single loans beyond them are not drawn.")), "\n", src))
save_figure(p4, "fig_q05_rate_by_loan_type_lien", height = 4.8)

# ---- Figure 5 (Q4): approval rate by loan purpose (bar chart) ---------------------------
f5 <- decided[, .(n = .N, approved_n = sum(approved), pct = 100 * mean(approved)), by = loan_purpose]
f5[, purpose := short_name("loan_purpose", loan_purpose)]
f5[, purpose := factor(purpose, levels = f5[order(pct), purpose])]
show_data(f5[order(-pct), .(`Loan purpose` = purpose, `Decided applications (n)` = n, `Approved (n)` = approved_n, `Approved (%)` = round(pct, 1))], "fig_q04")
p5 <- ggplot(f5, aes(pct, purpose, fill = purpose)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = paste0(sprintf("%.1f", pct), "%  (n = ", fmt(n), ")")), hjust = -0.05, size = 3.2, colour = "#222222") +
  scale_fill_project("loan_purpose", guide = "none") +
  scale_x_continuous(limits = c(0, 115), breaks = seq(0, 100, 20), labels = function(x) paste0(x, "%"), expand = c(0, 0)) +
  labs(title = "Home purchase applications are approved most often (87.5%), other-purpose least (54.2%)",
       x = "Approved (% of decided applications)", y = "Loan purpose",
       caption = paste0("Rows: ", fmt(nrow(decided)), " decided applications (approved, or denied). n = decided applications in each group.\n", src)) +
  theme(panel.grid.major.y = element_blank(), plot.title = element_text(size = rel(0.95)))
save_figure(p5, "fig_q04_approval_by_purpose", height = 3.8)

# ---- Figure 6 (Q1): distribution of interest rates (histogram) --------------------------
qs <- quantile(orig$interest_rate, c(.25, .5, .75), names = FALSE)
f6 <- data.table(`Originated loans (n)` = nrow(orig), Minimum = min(orig$interest_rate), `25th percentile` = qs[1],
                 Median = qs[2], `75th percentile` = qs[3], Maximum = max(orig$interest_rate),
                 `Loans between 4% and 12% (n)` = orig[interest_rate >= 4 & interest_rate <= 12, .N])
show_data(f6, "fig_q01")
p6 <- ggplot(orig, aes(interest_rate)) +
  geom_histogram(binwidth = 0.25, boundary = 0, fill = fixed_colors$neutral, colour = "white", linewidth = 0.15) +
  # 7.3: R2 lines stop below the labels, and the labels sit above the bars so nothing overlaps
  annotate("segment", x = qs, xend = qs, y = 0, yend = c(5250, 5700, 5250), linetype = c("dashed", "solid", "dashed"),
           colour = "#222222", linewidth = 0.5) +
  annotate("text", x = qs + c(-0.12, 0, 0.12), y = c(5250, 5750, 5250), hjust = c(1, 0.5, 0), vjust = c(0.5, 0, 0.5), size = 3,
           colour = "#222222",
           label = c(paste0("25th percentile ", qs[1], "%"), paste0("Median ", qs[2], "%"), paste0("75th percentile ", qs[3], "%"))) +   # 7.3: R5
  scale_x_continuous(breaks = seq(2, 16, 2), labels = function(x) paste0(x, "%")) +   # 7.3: R3 no clipped 18% label
  coord_cartesian(xlim = c(0.75, 17.5), expand = FALSE, clip = "off") +
  scale_y_continuous(labels = function(x) format(x, big.mark = ","), limits = c(0, 6100)) +
  labs(title = "The middle half of originated loans carry rates between 6.25% and 8.2%",   # 7.3: R1
       x = "Interest rate (%; bars 0.25 points wide)", y = "Originated loans (count)",
       caption = paste0(wrap(paste0("Rows: ", fmt(nrow(orig)), " originated loans with an interest rate (", fmt(d[originated == 1 & is.na(interest_rate), .N]),
                        " originated loans have none). The bar at 1% is ", fmt(orig[interest_rate == 1, .N]),
                        " loans reported at exactly 1.0%.")), "\n", src))
save_figure(p6, "fig_q01_interest_rate_distribution", height = 4.0)

# ---- Figure 7 (Q8, Q9): reasons given for denied applications (bar chart) -----------------
# Added 2026-12-07 (Austin: "no i want a new static"), the static version of the HTML denial reasons view.
# Denial reasons are recorded at the decision: shown here as a description of denied applications only, never as a predictor.
den <- d[approved == 0]                                          # denied applications (action_taken 3)
f7 <- den[, .(n = .N), by = .(reason = as.character(denial_reason_1))]
f7[, pct := 100 * n / nrow(den)][, reason := factor(reason, levels = f7[order(n), reason])]
show_data(f7[order(-n), .(`First denial reason` = reason, `Denied applications (n)` = n, `Share of denied (%)` = round(pct, 1))], "fig_denial_reasons")
p7 <- ggplot(f7, aes(n, reason)) +
  geom_col(width = 0.7, fill = fixed_colors$neutral) +
  geom_text(aes(label = paste0(fmt(n), "  (", ifelse(pct < 0.05, "under 0.1", sprintf("%.1f", pct)), "%)")), hjust = -0.05, size = 3.2, colour = "#222222") +
  scale_x_continuous(limits = c(0, max(f7$n) * 1.32), breaks = seq(0, 6000, 2000), labels = function(x) format(x, big.mark = ","), expand = c(0, 0)) +
  labs(title = paste0("Debt-to-income is the first reason given for ", sprintf("%.1f", f7[reason == "Debt-to-income ratio", pct]),
                      "% of denied applications"),
       x = "Denied applications (count)", y = "First denial reason listed",
       caption = paste0(wrap(paste0("Rows: ", fmt(nrow(den)), " denied applications (action taken 3). Each is counted once, under the first of up to four reasons ",
                        "the lender listed. Denial reasons are recorded at the decision and are described here only; they are not used as predictors.")), "\n", src)) +
  coord_cartesian(clip = "off") +
  theme(panel.grid.major.y = element_blank())
save_figure(p7, "fig_denial_reasons", height = 4.0)

# ---- What each figure maps (Prompt 7.2, Verify) -----------------------------------------
mapping <- data.table(
  Figure = c("corr_heatmap", "fig_q09", "fig_q10a", "fig_q05", "fig_q04", "fig_q01", "fig_denial_reasons"),
  `x axis` = c("variable (10 numeric variables, grouped: targets first)", "debt-to-income category (ordered category)", "loan-amount quintile (ordered category, from a number)",
               "loan type (unordered category)", "approval % (number)", "interest rate (number, continuous)", "count of denied applications (number)"),
  `y axis` = c("variable (same 10, lower triangle only)", "approval % (number)", "median interest rate (number), with 25th-75th percentile bars",
               "interest rate (number)", "loan purpose (unordered category, sorted by approval %)", "count of loans (number)", "first denial reason (unordered category, sorted by count)"),
  Color = c("Pearson correlation (number, diverging scale -1 to 1)", "loan type (unordered category)", "lien position (unordered category)",
            "lien position (unordered category)", "loan purpose (repeats the y axis)", "none (one neutral color)", "none (one neutral color)"),
  Size = "none", Shape = "none",
  Panels = c("none", "none (overlay)", "none (overlay)", "none (side by side within each loan type)", "none", "none", "none"))
fwrite(mapping, "output/tables/fig_mappings.csv")
cat("\nMappings:\n"); print(mapping)
