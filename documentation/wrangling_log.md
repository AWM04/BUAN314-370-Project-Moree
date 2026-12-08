# Wrangling log

| Step | What changed | Why | Rows before | Rows after | Script |
| --- | --- | --- | --- | --- | --- |
| 1 | No rows removed; all 92,854 kept (columns 99 → 99) | Austin's decision 1A: keep every row; targets are blank where they do not apply | 92,854 | 92,854 | scripts/05_clean_data.R |
| 2 | Added flag duplicate_row = 1 on the 101 extra copies of identical rows (99 → 100 columns) | Decision 2A: no identifier, so identical rows may be different applications; flag allows checking both ways | 92,854 | 92,854 | scripts/05_clean_data.R |
| 3 | Renamed 38 columns: "-" changed to "_" (for example co-applicant_age → co_applicant_age) | Decision 3A: names still match the dictionary and work in R without backticks | 92,854 | 92,854 | scripts/05_clean_data.R |
| 5 | Added flag exempt_reporter (231 rows); set 2,573 "Exempt" cells in the 22 numeric columns and debt_to_income_ratio to missing (100 → 101 columns) | Decision 5A: Exempt means the lender was not required to report (FIG); rest of each row is usable | 92,854 | 92,854 | scripts/05_clean_data.R |
| 7 | Set blank discount_points (20,041 cells) and lender_credits (23,147 cells) to 0 | Decision 7A: FIG pp. 80-81 say blank means none paid or provided | 92,854 | 92,854 | scripts/05_clean_data.R |
| 4 | Converted 22 amount columns to numbers; 710,459 cells holding the text NA became missing | Decision 4A: numbers are needed for averages and models; FIG says NA means the field does not apply. Runs after steps 5 and 7, which act on the text values | 92,854 | 92,854 | scripts/05_clean_data.R |
| 8 | Set 52 loan_to_value_ratio values above 150 to missing; added flag ltv_implausible (101 → 102 columns) | Decision 8B: such values cannot be real ratios | 92,854 | 92,854 | scripts/05_clean_data.R |
| 9 | Set 1,915 income values at or below 0 to missing; added flag income_nonpositive (102 → 103 columns) | Decision 9B: implausible incomes would distort averages and models; rows kept | 92,854 | 92,854 | scripts/05_clean_data.R |
| 10 | Set the 1 property_value of 2,147,483,647 to missing | Decision 10A: a computer placeholder, not a value | 92,854 | 92,854 | scripts/05_clean_data.R |
| 11 | Added flag loan_over_10m on 57 loans above $10,000,000 (103 → 104 columns) | Decision 11A: mostly 5+ unit properties; keep and allow results with and without them | 92,854 | 92,854 | scripts/05_clean_data.R |
| 12 | Set 76 interest_rate values of 0 to missing | Decision 12B: a 0% mortgage rate is implausible; rows still count for approval | 92,854 | 92,854 | scripts/05_clean_data.R |
| 13 | On the 141 rows with census_tract NA, set the 6 tract_ columns (which were 0) to missing | Decision 13A: the 0s are placeholders for an unknown tract. ffiec_msa_md_median_family_income was left as is because it is never 0 (see correction note in the cleaning plan) | 92,854 | 92,854 | scripts/05_clean_data.R |
| 14 | No change: state_code left as written (46 rows say NA) | Decision 14A: no analysis uses state_code | 92,854 | 92,854 | scripts/05_clean_data.R |
| 15 | debt_to_income_ratio made an ordered category (NA and Exempt now missing); added dti_num with exact values 36-49 and 15, 25, 33, 55, 65 for the ranges; 60,158 rows have a value (104 → 105 columns) | Decision 15 A and B: category for tables, number for models; open ends 15 and 65 chosen by Austin | 92,854 | 92,854 | scripts/05_clean_data.R |
| 16 | Age codes labelled: applicant_age 8888 → Not applicable (8,198); co_applicant_age 9999 → No co-applicant (45,522), 8888 → Not applicable (7,018) | Decision 16A: FIG p. 71 meanings; no co-applicant is real information | 92,854 | 92,854 | scripts/05_clean_data.R |
| 6 | Code 1111 labelled "Exempt" in the coded columns (190 rows) | Decision 6A: a real reported answer (FIG); label stops it being read as a number | 92,854 | 92,854 | scripts/05_clean_data.R |
| 17 | 69 coded columns turned into labelled categories using documentation/code_labels.csv (publisher's labels); blanks kept as the level "(blank)" | Decision 17A: tables read in words; codes are never averaged by mistake | 92,854 | 92,854 | scripts/05_clean_data.R |
| 18 | No change: 2,772 values left in the file's spelling (Multifamily labels without "(5+ Units)", <25 and >74) | Decision 18A: one spelling per column, so no category is split | 92,854 | 92,854 | scripts/05_clean_data.R |
| 19 | Added approved (1: 50,300; 0: 16,515; missing: 26,039), originated (1: 46,847) and has_coapplicant (0: 45,319; 1: 47,276; missing: 259) (105 → 108 columns) | Decision 19: targets as defined in the project rules; has_coapplicant only where the four co-applicant columns agree | 92,854 | 92,854 | scripts/05_clean_data.R |
| 20 | No change: all 99 original columns kept | Decision 20A: the codebook marks which columns may not be predictors | 92,854 | 92,854 | scripts/05_clean_data.R |
| 21 | Added flag complete_case on 56,042 decided applications with loan amount, LTV, DTI, income, property value and loan term all present (108 → 109 columns) | Decision 21: A plus flag; models use flagged rows, descriptive tables use all rows | 92,854 | 92,854 | scripts/05_clean_data.R |

**Row accounting (2026-12-05):** 92,854 rows in the raw file − 0 rows removed in steps 1 to 21 = 92,854 rows in `data/processed/hmda_clean.rds`. Columns: 99 raw + 10 new = 109. Step numbers are those of `documentation/cleaning_plan.md`; steps 5 and 7 ran before step 4 (see the script header). Full step-by-step counts: `documentation/cleaning_report.csv`.

**Part 8 analysis file (2026-12-07).** `hmda_clean.rds` is not changed. A separate, slimmer file is saved for the models.

| Step | What changed | Why | Rows before | Rows after | Script |
| --- | --- | --- | --- | --- | --- |
| M1 | Saved data/processed/hmda_model.rds with 17 of the 109 columns (targets, row flags, the approved predictors, derived_race, debt_to_income_ratio, duplicate_row, loan_over_10m); values identical to hmda_clean.rds; no rows removed (109 → 17 columns in the new file) | Approved by Austin 2026-12-07 (documentation/model_plan.md): lowers the risk of using a banned or duplicate column in the models | 92,854 | 92,854 | scripts/13_build_model_data.R |

**Part 11 page data (2026-12-08).** `hmda_clean.rds` and `hmda_model.rds` are not changed, and no rows or columns are removed from them. `scripts/18_page_data.R` saves summaries for the interactive report in `output/page_data.json` and in the data block of `docs/index.html`. How they are summarized, sampled and rounded (Prompt 11.1):

| Step | What changed | Why | Rows before | Rows after | Script |
| --- | --- | --- | --- | --- | --- |
| P1 | Summaries only: counts, approval %, medians and quartiles by group, as in output/tables; approval % kept to 0.1, rates as stored, correlations to 0.001, model predictions and errors to 0.001 | The page needs only what each view draws (documentation/interactive_plan.md) | 92,854 | 92,854 (not changed) | scripts/18_page_data.R |
| P2 | Heat-map click-through: random sample of 5,000 rows (set.seed(314)), 10 numeric variables, interest rate kept only for originated loans; pairs with approved use approval % in up to 10 equal-size groups of all decided applications (equal cut points from tied values merged) | Keeps the page small; the r shown is still the one from all rows | 92,854 | 5,000 (sample, page only) | scripts/18_page_data.R |
| P3 | Model scatter plots: random sample of 5,000 of the 40,715 loans in the rate model (set.seed(314)); the 200-loan figure uses the same 200 loans as fig_model_rate_sample_errors; the approval histogram uses the figure's own 0.02-wide bars | Keeps the page small; the report figure draws all loans | 40,715 | 5,000 (sample, page only) | scripts/18_page_data.R |
| P4 | Denial-reason filter: debt-to-income values 36 to 49 shown as one display group "36%-49%", and missing shown as "Not reported" (filter labels only; the data are not recoded) | 8 filter choices instead of 21 | 16,515 denied | 16,515 | scripts/18_page_data.R |

