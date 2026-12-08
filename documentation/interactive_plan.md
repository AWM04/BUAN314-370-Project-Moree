# Plan for the HTML versions of the figures (Prompt 7.5)

Written 2026-12-07 after Austin said "go". Approved by Austin on 2026-12-07 ("i approve the html as long as it fits in the instruction parameters"), after a check against Prompt 7.5 and the course rules (see "Check against the course instructions" at the end). This is a plan only, and nothing is built yet. The HTML report is one hand-written file. Its CSS and JavaScript are inside it, it loads no libraries from the web, and the data it needs are written into the page by a script (Part 11).

- **Decision-maker:** the credit manager of a San Diego County mortgage lender.
- **Interactions chosen in Prompt 7.4** (documentation/interaction_trials.md, Austin's decisions of 2026-12-07):
  - the explorer (trial 5)
  - the switchable rate chart (trial 6, the HTML version of Figure 3)
  - the heat map with click-through (trial 8, the HTML version of Figure 1)
  - the denial reasons breakdown (trial 9, the HTML version of Figure 7)
  - The loan scatter (trial 7) was dropped.
- **Course rule:** the page shows the report's figures, at least three of them interactive, plus one explorer in which at least two controls change a chart and a summary.
  - **Interactive:** Figures 1, 3 and 7.
  - **Explorer:** has its own row below.
- **Which figures count:** the report's layout is chosen later in Overleaf (documentation/figure_list.md). This plan therefore covers every figure that could appear in the report: the 7 report figures, the 12 question figures, and the full 31-variable heat map. Only fig00_palette, the color reference, is left out.

**Definitions used in the table:**
- **Decided applications:** the 66,815 rows with approved = 0 or 1 (action taken 1, 2 or 3).
- **Originated loans:** the 46,668 rows with action taken 1 and an interest rate.
- **Denied applications:** the 16,515 rows with approved = 0.
- All data come from data/processed/hmda_clean.rds. The "Data points" column counts the numbers the page would draw for that view, all well under the limit of about 5,000.

## The plan, one row per figure plus the explorer

| # | Figure (report file) | Sub-question | In the page | What the reader can do | What changes on screen | Rows and summary table it needs | Data points |
| --- | --- | --- | --- | --- | --- | --- | --- |
| E | **Explorer** (trial 5) | Q8, Q9 (approval across debt-to-income, within loan type, purpose and lien) | **Interactive: explorer** | Choose a loan type, a loan purpose and a lien position from three menus. Hover a point to see its count. | The approval-by-debt-to-income line redraws for the chosen applications. A summary table updates with decided applications, approved, approval rate, originated loans with a rate, and median rate. Points resting on fewer than 30 applications are hidden. | Decided applications, summarized for every combination of 4 loan types (All, Conventional, FHA, VA) × 7 purposes (All and 6) × 3 liens (All, first, subordinate) = 84 combinations. For each one: n and approved % in each of the 19 debt-to-income groups, plus the five summary numbers. Originated loans give the rate count and the median. New export (Part 11); the trial computes the same numbers. | 84 × 19 × 2 + 84 × 5 = 3,612 |
| 1 | Figure 1, corr_heatmap | Prompt 6.4 (which numeric variables move with the two targets) | **Interactive** | Hover a cell for the two variable names, r and the number of rows. Click a cell to draw the data behind that correlation beside the map. | A side panel shows a scatter of the two variables. For pairs that involve approved (0/1), it shows approval % in 10 equal-size groups of the other variable instead, because a 0/1 scatter is two flat lines. | (a) output/tables/fig_corr_heatmap_data.csv: 45 cells with r and n. (b) A sample of 5,000 rows drawn with set.seed(314), holding the 10 heat-map variables, with the interest rate kept only for originated loans, as in the figure. (c) For the 9 pairs with approved, approval % and n in 10 groups, computed from all decided applications. | 45 cells, plus up to 5,000 points per scatter drawn |
| 2 | Figure 2, fig_q09_approval_by_dti_loan_type | Q9 | Static, with hover for counts | Hover a point. | A tooltip shows approval % and the decided applications behind it. | output/tables/fig_q09_data.csv (57 rows: 3 loan types × 19 debt-to-income groups). | 57 × 3 |
| 3 | Figure 3, fig_q10a_rate_by_loan_amount_lien | Q10 (does the loan-amount pattern hold within lien, purpose and type?) | **Interactive** | Three buttons switch the split between lien position (the starting view, the same as the report figure), loan purpose and loan type. Hover for n and the middle half. | The lines and legend redraw for the chosen split, using the same five loan-amount groups. Groups under 30 loans are hidden. | Originated loans summarized by loan-amount fifth × lien (fig_q10a_data.csv, 10 rows), × purpose (fig_q10b_data.csv, 29 rows) and × loan type (new, about 20 rows). Each row holds n, 25th percentile, median and 75th percentile. | about 60 × 5 = 300 |
| 4 | Figure 4, fig_q05_rate_by_loan_type_lien | Q5 | Static, with hover for counts | Hover a box. | A tooltip shows n, quartiles and median. | output/tables/fig_q05_data.csv (4 boxes). The page also needs the whisker ends, which the CSV does not yet hold. Add the lowest and highest rate within 1.5 × the middle-half range of each box (new, 4 rows). Single outlying loans are not drawn, the same as the report figure. | 4 × 7 |
| 5 | Figure 5, fig_q04_approval_by_purpose | Q4 | Static | Nothing. | Nothing. Labels already show % and n. | output/tables/fig_q04_data.csv (6 rows). | 6 × 3 |
| 6 | Figure 6, fig_q01_interest_rate_distribution | Q1 | Static, with hover for counts | Hover a bar. | A tooltip shows the rate range and the number of loans. | Originated loans counted in 0.25-point bins from 1% to 17.125% (new, about 65 rows). The current fig_q01_data.csv holds only the summary line: n, quartiles and maximum. | about 65 × 2, plus 3 percentile lines |
| 7 | Figure 7, fig_denial_reasons | Q8, Q9 (what lenders record for denied applications) | **Interactive** | Choose a loan type (All, Conventional, FHA, VA), a debt-to-income group (All, 6 groups, Not reported), and whether to count the first reason or any of the four. Hover for the count and share. | The bars and their labels redraw. A line states how many denied applications are in the choice. The starting view (All, All, first reason) is the report figure. Choices with fewer than 30 denied applications show a message instead of bars. | Denied applications, summarized for 4 types × 8 debt-to-income choices = 32 combinations, each with n, and the first-reason and any-reason counts for 10 reasons. The starting view equals output/tables/fig_denial_reasons_data.csv. New export (Part 11). | 32 × 21 = 672 |
| 8 | fig_q02_approval_share | Q2 | Static | Nothing. | Nothing. | output/tables/fig_q02_data.csv (8 rows). | 8 × 2 |
| 9 | fig_q03a_application_mix | Q3 | Static | Nothing. | Nothing. | output/tables/fig_q03a_data.csv (12 rows), plus the "expected 75%" marker. | 12 × 2 |
| 10 | fig_q03b_loan_amount_distribution | Q3 | Static, with hover for counts | Hover a bar. | A tooltip shows the dollar range and the count. | Decided applications counted in 60 bins on a log scale of loan amount (new, 60 rows). fig_q03b_data.csv holds only the summary line. | 60 × 2 |
| 11 | fig_q03c_dti_distribution | Q3 | Static | Nothing. | Nothing. | output/tables/fig_q03c_data.csv (20 rows). | 20 × 2 |
| 12 | fig_q06_rate_by_loan_amount | Q6 | Static | Nothing. | Nothing. | output/tables/fig_q06_data.csv (5 rows). | 5 × 4 |
| 13 | fig_q07_rate_by_dti | Q7 | Static | Nothing. | Nothing. | output/tables/fig_q07_data.csv (19 rows). | 19 × 4 |
| 14 | fig_q08a_approval_by_dti | Q8 | Static | Nothing. The explorer, set to All, All, All, shows this same line interactively. | Nothing. | output/tables/fig_q08a_data.csv (19 rows). | 19 × 2 |
| 15 | fig_q08b_approval_by_loan_amount | Q8 | Static | Nothing. | Nothing. | output/tables/fig_q08b_data.csv (5 rows). | 5 × 3 |
| 16 | fig_q10b_rate_by_loan_amount_within_purpose | Q10 | Static | Nothing. The same numbers appear in Figure 3's "Loan purpose" setting. | Nothing. | output/tables/fig_q10b_data.csv (29 rows). | 29 × 4 |
| 17 | fig_q11_by_tract_income | Q11 | Static | Nothing. | Nothing. | output/tables/fig_q11_data.csv (8 rows). | 8 × 2 |
| 18 | fig_q12a_missing_values | Q12 | Static | Nothing. | Nothing. | output/tables/fig_q12a_data.csv (16 rows). | 16 × 2 |
| 19 | fig_q12b_results_with_without_missing | Q12 | Static | Nothing. | Nothing. | output/tables/fig_q12b_data.csv (5 rows). | 5 × 4 |
| 20 | corr_heatmap_all (31 variables, appendix version) | Prompt 6.4 | Static, with hover for r and n | Hover a cell. | A tooltip shows the two names, r and n. | output/tables/corr_matrix.csv and corr_pair_counts.csv (31 × 31). | 465 cells, one triangle |

## The explorer

- **Controls, with their starting values:** Loan type = All, Loan purpose = All, Lien position = All. The course asks for at least two controls; this explorer has three.
  - **Loan type:** All, Conventional, FHA, VA. USDA/FSA is not offered: it has 23 decided applications, and every debt-to-income point rests on fewer than 30. Those 23 still count in All (Austin, 2026-12-07).
  - **Loan purpose:** All plus the 6 purposes.
  - **Lien position:** All, first lien, subordinate lien.
- **Chart that responds:** approval (% of decided applications) across the 19 debt-to-income groups for the chosen applications. Points resting on fewer than 30 applications are hidden, and the hover text says so.
- **Summary that updates:** a small table with decided applications, approved, approval rate, originated loans with a rate, and median rate. At the starting values it reads 66,815; 50,300; 75.3%; 46,668; 6.99%.
- **Question it lets the credit manager answer:** for applications like the ones they handle (one loan type, purpose and lien), how approval changes across debt-to-income, and how many applications each point rests on.

## Reason for each interaction (one sentence each)

- **Explorer:** It lets the reader see approval by debt-to-income for any of 84 combinations of loan type, purpose and lien. That would take 84 static charts.
- **Figure 1, heat map click-through:** A single r cannot show whether a relationship is straight, curved or driven by a few loans, and clicking a cell shows the data behind it.
- **Figure 3, switchable split:** The rate-by-loan-amount pattern can then be checked within lien, purpose and loan type in one chart. Today that takes three separate figures.
- **Figure 7, denial reasons filters:** The reader can see whether the mix of recorded reasons changes with loan type and debt-to-income across 64 views. A single static chart cannot show this.
- **Hover on Figures 2, 4 and 6, fig_q03b and corr_heatmap_all:** It shows the count behind a point, bar or cell without crowding the chart.

## Views flagged as no better with interaction

- **Hover on Figures 2, 4, 6, fig_q03b and corr_heatmap_all.** The same information can be shown nearly as well without it:
  - Figures 2 and 4 already carry their key counts in the caption.
  - Figure 6 marks its quartiles on the chart.
  - The full heat map prints r in each cell.
  - Hover is a convenience only and is not counted toward the three interactive figures.
- **Figure 2 interactive (trial 1, hover and toggle) is not needed.** The explorer covers the same comparison by loan type.
- **fig_q08a and fig_q10b stay static.** The explorer and Figure 3's interactive view already show the same numbers.

## Size check: at most about 5,000 data points per view

- **Every view is within the limit**, because each draws on summary tables, not on individual rows. The largest is the explorer, at about 3,600 numbers.
- **One view uses a sample:** the Figure 1 click-through scatter, which draws 5,000 rows sampled with set.seed(314). Some heat-map pairs have up to 90,804 rows behind them, so this sample is a small share of them. The sample loses:
  - rare loans, such as the 53 applications above $10,000,000 or the 105 loans at exactly 1.0%, which may be missing or appear only a few times;
  - the exact r value, so the scatter's own r would differ a little from the cell. The page will show the r computed from all rows, from fig_corr_heatmap_data.csv.
- **Pairs that involve approved** use approval % in 10 groups computed from all decided applications. Nothing is sampled there, but the detail within each group is lost.
- **Histograms (Figure 6 and fig_q03b)** use binned counts from all rows. Nothing is sampled, but detail within a bin is lost: 0.25 rate points for Figure 6, and one of 60 log-scale bins for fig_q03b.
- **Box plot (Figure 4)** uses five numbers per box. Single outlying loans are not drawn, the same as in the report figure.

## Completeness check

- **Every figure in documentation/figure_list.md has a row.** That is the 7 report figures (Figures 1 to 7), the 12 question figures and corr_heatmap_all: 20 rows, plus the explorer.
- **Interactive figures:** Figures 1, 3 and 7, plus the explorer, each with a reason above.
- **New summary tables needed in Part 11:**
  - explorer combinations
  - Figure 3 split by loan type
  - Figure 4 whisker ends
  - Figure 6 rate bins
  - fig_q03b loan-amount bins
  - Figure 7 combinations
  - the Figure 1 sample of 5,000 rows, plus approval in 10 groups
  - All other views use tables already saved in output/tables.
- **Colors and numbers:** each view uses the project palette (scripts/09_figure_style.R), so the HTML and static reports match.
- **Sex and race:** no view uses applicant sex or race, so the disclosure in documentation/proposal.md is not needed here.

## Check against the course instructions

Checked 2026-12-07 against Prompt 7.5, the Part 7 checkpoint and the interactive-report rubric in the course instructions.

| Requirement | Where the plan meets it |
| --- | --- |
| A table with one row for every report figure plus the explorer | 20 figure rows plus row E |
| Each row: sub-question, static or interactive, what the reader can do, what changes, which rows or summary tables | The table's columns |
| The explorer: name the controls, their starting values and the summary that updates | "The explorer" section. It has three controls, where at least two are required. |
| At most about 5,000 data points per view; where data are larger, a summary or a sample and what is lost | "Size check" section |
| A one-sentence reason for each interaction | "Reason for each interaction" section |
| Flag views that work as well without interaction | "Views flagged" section |
| Confirm that no report figure is missing | "Completeness check" section |
| At least three interactive figures plus one explorer | Figures 1, 3 and 7, plus the explorer |
| One hand-written HTML file, its own CSS and JavaScript, no web libraries, data written in by a script | Stated at the top. Building happens in Part 11. |
| Numbers and colors consistent with the static report | Same summary tables and the project palette |

One reading to note: the Figure 1 sample is 5,000 rows, and each scatter draws at most 5,000 points. The page stores 10 values per sampled row so that any pair can be drawn. If "data points" is read as values rather than points drawn, the sample can be cut to 500 rows per pair. The plan uses the first reading.

## Part 11 additions (2026-12-08)

- Austin confirmed the plan for Part 11 by asking to go ahead ("okay i want you to finish 11"), and asked that the model figures be interactive ("i believe the models need to be interactice"). The plan above was written before the models, so the 4 model figures were added in Part 11:
  - **Figures 21 to 23 (predicted against actual rate, prediction errors, 200-loan sample):** buttons show both lien positions, first liens only or subordinate liens only; one choice applies to all three. A line above each figure gives the number of loans drawn and the average and typical error for that lien position across all loans in the model. The two scatters draw a random 5,000 of the 40,715 loans (seed 314); the size limit above is kept.
  - **Figure 24 (predicted probability of approval):** a slider moves the cutoff from 0.30 to 1.26 in steps of 0.02 (the width of the bars). The dashed line, the shading of the bars and a table (correctly classified, approved called approved, denied called denied, and the two kinds of error, each with its count) follow it. At 0.50 the table gives the report's numbers.
  - **Try an application:** menus and boxes for the predictors of both models; the page applies the two fitted equations (from output/tables) and gives both predictions, with a warning when a value is outside the model's data or the predicted probability is above 1 or below 0. scripts/18_page_data.R checks that the equations give the three case predictions in output/tables/model_scenarios.csv.
- Audit: documentation/page_audit.md.

