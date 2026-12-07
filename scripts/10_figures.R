# 10_figures.R
# Part 7, Prompt 7.2: the report and slide figures, one per chosen finding (documentation/eda_plan.md,
# "Findings chosen for the figures"). Titles are Austin's approved finding sentences (2026-12-07).
# Figure 1, the correlation heat map, is made by scripts/08_explore.R.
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
  labs(title = "Approval collapses above 60% debt-to-income for conventional and FHA\nloans, but not for VA",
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
  scale_colour_project("lien_status", name = "Lien position") +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(title = "Bigger first-lien loans get lower rates; subordinate-lien rates stay near 8.75%",
       subtitle = "Median interest rate; bars span the middle half of rates (25th to 75th percentile)",
       x = "Loan amount (US dollars, five equal-sized groups of originated loans)", y = "Interest rate (%)",
       caption = paste0("Rows: ", fmt(nrow(orig)), " originated loans with an interest rate. Smallest group: ", fmt(min(f3$n)), " loans.\n", src)) +
  theme(axis.text.x = element_text(angle = 0))
save_figure(p3, "fig_q10a_rate_by_loan_amount_lien", height = 4.4)

# ---- Figure 4 (Q5): rate by loan type and lien position (box plot) ----------------------
orig[, type := short_name("loan_type", loan_type)][, lien := short_name("lien_status", lien_status)]
g4 <- orig[, .N, by = .(type, lien)]
f4_rows <- orig[g4[N >= 30 & type != "USDA/FSA"], on = .(type, lien)]
f4 <- f4_rows[, .(n = .N, q25 = quantile(interest_rate, .25, names = FALSE), median = median(interest_rate),
                  q75 = quantile(interest_rate, .75, names = FALSE)), keyby = .(type, lien)]
show_data(f4[, .(`Loan type` = type, `Lien position` = lien, `Originated loans (n)` = n,
                 `25th percentile rate` = q25, `Median rate` = median, `75th percentile rate` = q75)], "fig_q05")
p4 <- ggplot(f4_rows, aes(type, interest_rate, fill = lien)) +
  geom_boxplot(outlier.shape = NA, width = 0.6, position = position_dodge2(preserve = "single"),
               colour = "#333333", linewidth = 0.35, coef = 1.5) +
  scale_fill_project("lien_status", name = "Lien position") +
  scale_y_continuous(labels = function(x) paste0(x, "%"), breaks = seq(2, 14, 2)) +
  coord_cartesian(ylim = c(2, 14)) +
  labs(title = "Subordinate liens carry rates about 2 points higher than first liens",
       subtitle = "Boxes span the middle half of rates; the line is the median.\nFHA and VA have no subordinate-lien loans",
       x = "Loan type", y = "Interest rate (%)",
       caption = paste0(wrap(paste0("Rows: ", fmt(nrow(f4_rows)), " originated loans with an interest rate. Not shown: USDA/FSA loans (",
                        fmt(orig[type == "USDA/FSA", .N]), " rows). Whiskers reach 1.5 times the box height; single loans beyond them are not drawn.")), "\n", src))
save_figure(p4, "fig_q05_rate_by_loan_type_lien", height = 4.4)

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
  geom_vline(xintercept = qs, linetype = c("dashed", "solid", "dashed"), colour = "#222222", linewidth = 0.5) +
  annotate("label", x = qs, y = c(4300, 4900, 3700), vjust = 1, hjust = c(1.05, -0.06, -0.06), size = 3,
           fill = "white", linewidth = 0, label.padding = unit(0.1, "lines"),
           label = c(paste0("25th pct ", qs[1], "%"), paste0("Median ", qs[2], "%"), paste0("75th pct ", qs[3], "%"))) +
  scale_x_continuous(breaks = seq(0, 18, 2), labels = function(x) paste0(x, "%")) +
  scale_y_continuous(labels = function(x) format(x, big.mark = ",")) +
  labs(title = "Most originated loans carry rates between 6.25% and 8.2%",
       x = "Interest rate (%; bars 0.25 points wide)", y = "Originated loans (count)",
       caption = paste0("Rows: ", fmt(nrow(orig)), " originated loans with an interest rate (", fmt(d[originated == 1 & is.na(interest_rate), .N]),
                        " originated loans have none).\n", src))
save_figure(p6, "fig_q01_interest_rate_distribution", height = 4.0)

# ---- What each figure maps (Prompt 7.2, Verify) -----------------------------------------
mapping <- data.table(
  Figure = c("fig_q09", "fig_q10a", "fig_q05", "fig_q04", "fig_q01"),
  `x axis` = c("debt-to-income category (ordered category)", "loan-amount quintile (ordered category, from a number)",
               "loan type (unordered category)", "approval % (number)", "interest rate (number, continuous)"),
  `y axis` = c("approval % (number)", "median interest rate (number), with 25th-75th percentile bars",
               "interest rate (number)", "loan purpose (unordered category, sorted by approval %)", "count of loans (number)"),
  Color = c("loan type (unordered category)", "lien position (unordered category)",
            "lien position (unordered category)", "loan purpose (repeats the y axis)", "none (one neutral color)"),
  Size = "none", Shape = "none",
  Panels = c("none (overlay)", "none (overlay)", "none (side by side within each loan type)", "none", "none"))
fwrite(mapping, "output/tables/fig_mappings.csv")
cat("\nMappings:\n"); print(mapping)
