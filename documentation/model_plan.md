# Model plan (Part 8, Prompt 8.1)

Status: **APPROVED by Austin (2026-12-07): predictor lists, rows, comparison categories and the expected directions (LTV by lending logic). Race was first included, then excluded by Austin; the final approval model has no race predictor.**

Evidence comes from `scripts/12_model_candidates.R`, saved in `output/tables/model_candidates_evidence.csv` (one number per candidate, with row counts), `model_candidates_groups.csv` (the target's average in each category, with row counts) and `model_candidates_pairs.csv` (how strongly each pair of candidates goes together).

**Moment of prediction** (from the predictive statement in `documentation/proposal.md`): when the application is turned in. Every proposed predictor below is something the application itself states, so all pass this check. None of them is on the banned list in CLAUDE.md (rate_spread, hoepa_status, purchaser_type, loan costs, points and fees, origination charges, discount points, lender credits, denial reasons).

How to read the evidence: for a number, the Pearson correlation r (with sign). For a category, the correlation ratio eta (0 to 1, no sign), which can be compared with the 0.1 rule. Working guide from the course: under 0.1 negligible, 0.1 to 0.3 weak, 0.3 to 0.5 moderate, above 0.5 strong.

## Rows each model would use

Cleaning step 21 (decided 2026-12-05, "okay lets do A with the complete case flag") says the models use the rows with `complete_case = 1`: decided applications with loan amount, loan-to-value ratio, debt-to-income ratio, income, property value and loan term all present. No row is removed from any file; the model simply uses those rows.

| Model | Rows of the target | Rows the model would use | Left out, and why |
| --- | --- | --- | --- |
| Interest rate (originated loans with a rate) | 46,668 | 40,715 (`complete_case = 1`) | 5,953: one or more of the six complete-case columns missing |
| Approval (decided applications) | 66,815 | 56,042 (`complete_case = 1`); 55,919 if co-applicant is used | 10,773 not complete cases; plus 123 more where the co-applicant columns disagree (`has_coapplicant` missing) |

In the approval rows used, 77.5% are approved (43,437 of 56,042), compared with 75.3% (50,300 of 66,815) of all decided applications.

## Regression model: interest_rate (percent)

| # | Predictor | Kind | Evidence (on 46,668 rate rows) | Rows behind it | Group averages / note | Your expected direction (you write this) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | lien_status | category | eta 0.606 | 46,668 | first lien 6.72% (31,877); subordinate 8.93% (14,791) | |
| 2 | loan_purpose | category | eta 0.537 | 46,668 | purchase 6.74% (21,826); refinancing 6.66% (6,322); cash-out 8.02% (7,569); home improvement 8.56% (6,347); other 9.17% (4,557); not applicable 8.42% (47) | |
| 3 | open_end_line_of_credit | category | eta 0.481 | 46,668 | not open-end 6.97% (35,922); open-end 8.92% (10,744); Exempt 8.38% (2) | |
| 4 | loan_type | category | eta 0.384 | 46,668 | conventional 7.72% (38,538); VA 5.89% (4,955); FHA 6.21% (3,160); USDA 3.55% (15) | |
| 5 | loan_term (months) | number | r = -0.291 | 45,965 | | |
| 6 | loan_to_value_ratio (%) | number | r = -0.176 | 44,447 | Also one of the two levers in the prescriptive statement | |

Two numeric and four categorical predictors.

## Classification model (linear probability model): approved (1 = approved, 0 = denied)

| # | Predictor | Kind | Evidence (on 66,815 decided rows) | Rows behind it | Group % approved | Your expected direction (you write this) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | dti_num (debt-to-income, %) | number | r = -0.319 | 59,918 | Also one of the two levers in the prescriptive statement | |
| 2 | loan_purpose | category | eta 0.277 | 66,815 | purchase 87.5% (26,417); refinancing 78.4% (8,793); cash-out 71.7% (11,266); home improvement 65.1% (10,723); other 54.2% (9,558); not applicable 82.8% (58) | |
| 3 | lien_status | category | eta 0.232 | 66,815 | first lien 83.2% (40,924); subordinate 62.7% (25,891) | |
| 4 | open_end_line_of_credit | category | eta 0.147 | 66,815 | not open-end 79.2% (48,238); open-end 65.0% (18,466); Exempt 92.8% (111) | |
| 5 | has_coapplicant (0/1) | number (0/1) | eta 0.120 | 66,672 | no co-applicant 70.2% (34,095); has one 80.6% (32,577) | |
| 6 | loan_to_value_ratio (%) | number | r = +0.103 | 62,636 | Lever in the prescriptive statement | |
| 7 (optional) | derived_race | category | eta 0.055 | 66,815 | **Below the 0.1 rule; instructor-approved exception (Nov 30, 2026).** White 75.9% (35,585); Asian 76.6% (8,537); Black 69.9% (2,016); Joint 82.2% (2,844); not available 73.2% (16,778); smaller groups in the groups table | |

The course asks for up to six candidates; race would be a seventh, allowed only through the instructor's exception. If it is used, every table, figure and model output that includes it carries the disclosure from `documentation/proposal.md`, and the text must say it scores 0.055 here (about 0.08 in the Part 2 screen) and was kept by exception.

## Flags (Prompt 8.1 asks for these)

- **Not known at the moment of prediction:** none of the proposed predictors.
- **Another version of the target:** none. (rate_spread and the cost columns would be, and are banned.)
- **Pairs above 0.8:** none among the proposed predictors. Highest: lien_status with loan_purpose, Cramer's V 0.754 (rate rows) and 0.744 (approval rows); lien_status with open_end, 0.665 and 0.639. These are below 0.8 but close; their slopes can move when the others are in the model.
- **Very small categories:** loan_purpose "Not applicable" (12 rate rows and 21 approval rows among the rows used) and loan_type USDA (15 rate rows). They stay unless you say otherwise; their slopes will rest on very few rows. open_end "Exempt" has 0 rows among the complete cases, so it drops out on its own.

## Left out, and why

| Candidate | Evidence | Why not proposed |
| --- | --- | --- |
| intro_rate_period | rate r = -0.559 (12,051 rows); approval r = +0.197 (18,689 rows) | Present for only 26% of rate rows and 28% of approval rows, so using it would remove most rows; also goes with open_end at eta 0.868 (above 0.8) |
| prepayment_penalty_term | rate r = 0.125 (1,291 rows); approval r = -0.169 (2,484 rows) | Present for 3% to 4% of rows |
| applicant_age (bands) | rate eta 0.264; approval eta 0.121 | Passes the rule; seventh-strongest for rate, so outside the six. Can swap in for any one above |
| derived_sex | rate eta 0.143; approval eta 0.098 | Passes for rate only; not proposed. Would need the disclosure |
| business_or_commercial_purpose, occupancy_type | rate eta 0.150, 0.144 | Pass for rate but weaker than the six |
| income, loan_amount, property_value, preapproval | all below 0.1 for both targets | Fail the 0.1 rule |

## Comparison categories (needed for the category predictors)

Each category predictor's slopes are read against one category. Proposed: first lien; home purchase; conventional; **not** an open-end line of credit; no co-applicant; and for race, White (largest group). R would otherwise compare against "Open-end line of credit" for the open-end column, because of the order of its labels. Choosing the comparison category changes how the slopes read, not the predictions, and it is set inside the model script, not in the data.

## Slimmer analysis file (to build after approval)

A new script, `scripts/13_build_model_data.R`, would save `data/processed/hmda_model.rds`: **all 92,854 rows** and only these 17 columns. `hmda_clean.rds` (109 columns) is not changed.

| Column | Why it is in the file |
| --- | --- |
| action_taken | To check the targets against their source |
| originated | Marks rows for the rate model |
| approved | Classification target |
| complete_case | Marks rows the models use (step 21) |
| interest_rate | Regression target |
| lien_status, loan_purpose, open_end_line_of_credit, loan_to_value_ratio | Predictors in both models |
| loan_type, loan_term | Rate predictors |
| dti_num, has_coapplicant | Approval predictors |
| derived_race | Approval predictor by exception (only if you keep it) |
| debt_to_income_ratio | The publisher's DTI categories, needed for the planned check that refits with 10 and 70 for the open ranges (cleaning step 15) |
| duplicate_row, loan_over_10m | Flags kept in cleaning so results can be checked with and without those rows (steps 2 and 11) |

## Expected directions (drafted by Claude, agreed by Austin 2026-12-07 before fitting; for LTV Austin chose lending logic)

The course asks for one sentence per predictor, written before fitting, saying why it should matter and in which direction. These drafts use reasoning about lending plus the exploration numbers above. Where the two disagree it is said, because the course checkpoint asks you to explain any slope that comes out the other way.

**Interest-rate model** (each one holding the other predictors fixed)
1. Lien status: a subordinate (second) lien should carry a **higher** rate than a first lien, because the lender is paid back second if the loan fails.
2. Loan purpose: compared with home purchase, cash-out refinancing, home improvement and other purposes should carry **higher** rates (these are often smaller, second-lien or riskier loans); plain refinancing should be about **the same**.
3. Open-end line of credit: should carry a **higher** rate than a regular loan, because these lines are usually variable-rate home-equity lines.
4. Loan type: FHA and VA loans should carry **lower** rates than conventional loans, because the government insures or guarantees them.
5. Loan term: a longer term should go with a **lower** rate in this data (r = -0.291), mainly because 30-year first mortgages are cheaper than short home-equity loans; textbook pricing alone would say longer terms cost slightly more.
6. Loan-to-value ratio: lending logic says a **higher** LTV (less owner equity) should mean a **higher** rate, but the exploration found the opposite sign (r = -0.176), likely because high-LTV loans are mostly first-lien purchases. Your call which you expect once lien and purpose are held fixed.

**Approval model** (slopes read in percentage points of probability)
1. Debt-to-income: a higher DTI should **lower** the chance of approval, because the borrower has less room to make payments (r = -0.319).
2. Loan purpose: compared with home purchase, every other purpose should have a **lower** chance of approval (purchase 87.5% approved vs 54.2% to 78.4% for the others).
3. Lien status: a subordinate lien should have a **lower** chance of approval than a first lien (62.7% vs 83.2%).
4. Open-end line of credit: should have a **lower** chance of approval (65.0% vs 79.2%).
5. Co-applicant: having one should **raise** the chance of approval, because two incomes back the loan (80.6% vs 70.2%).
6. Loan-to-value ratio: lending logic says a higher LTV should **lower** approval, but the exploration found a small positive sign (r = +0.103), again likely because high-LTV loans are mostly first-lien purchases. Your call.
7. Race (only if used): no direction is predicted; the course project only records any association, and no wording may suggest a cause.

## Austin's decision

- 2026-12-07: "i like this lets move forward" (in reply to the breakdown of both models with the predictor lists above). Taken as approval of both predictor lists, the rows (complete_case), the comparison categories and the 17-column analysis file. The analysis file was then built (scripts/13_build_model_data.R).
- 2026-12-07, before any model was fitted: "lets use race but keep a disclosure and i agree to use logic". So: derived_race is in the approval model (instructor-approved exception; eta 0.055, below the 0.1 rule; disclosure carried on every output that uses it), the drafted directions are agreed, and for loan-to-value ratio Austin expects the lending-logic direction: a **higher** LTV goes with a **higher** rate and a **lower** chance of approval.
- 2026-12-07, after the first fit and while choosing the Prompt 8.4 cases: "okay then maybe we exclude race and then do A, C, E". Read as removing derived_race from the approval model (the cases could not be predicted without choosing a race value). The approval model was refitted without race (55,919 rows; R-squared 0.1744). The fit with race is in the git history (commit "Fit the interest-rate regression and the approval linear probability model"). derived_race stays in hmda_model.rds unused. Cases A, C and E predicted (output/tables/model_scenarios.csv).
- 2026-12-07: "notes these changes and can we single out race as something to look at just for my curioosity". Changes noted above (race removed from the approval model; cases A, C, E predicted). Race is looked at separately in scripts/15_race_side_look.R (output/tables/race_side_look.md): group figures and the race slopes when race is added to each final model. It is not part of the final models and carries the disclosure.
