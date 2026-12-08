# Reading the two models (draft for Austin's approval)

Status: **Written by Claude at Austin's request (2026-12-07: "give me some breakdowns that I can approve"); APPROVED by Austin 2026-12-07.** Austin approves, edits or rewrites each part. Prompt 8.5 then checks the final wording.

Numbers come from `output/tables/model_rate_estimates.csv`, `model_approval_estimates.csv`, `model_fit.csv`, `model_approval_confusion.csv` and `model_scenarios.csv` (all written by `scripts/14_models.R`). Every sentence describes an association in the rows the model was fitted to. None says that one thing causes another.

## 1. Interest-rate model

Fitted on 40,715 originated loans (complete cases), judged on those same loans. Comparison loan: first lien, home purchase, not open-end, conventional.

Each sentence holds the other predictors fixed.

1. **Lien.** Loans secured by a subordinate (second) lien carry rates 1.38 percentage points higher than first-lien loans.
2. **Purpose.** Compared with home purchase loans, rates are 0.93 points higher for "other purpose" loans, 0.65 higher for cash-out refinancing and 0.15 higher for home improvement. They are 0.16 points lower for plain refinancing. The "not applicable" group (+1.42) rests on 12 loans.
3. **Open-end.** Open-end lines of credit carry rates 0.70 points higher than other loans.
4. **Loan type.** Compared with conventional loans, rates are 0.85 points lower for FHA loans and 0.95 points lower for VA loans. The USDA figure (−4.28) rests on 15 loans.
5. **Term.** Each extra month of term goes with a rate 0.0002 points lower, which is about 0.07 points lower for 30 years against 0 years. This slope is not clearly different from zero (p = 0.051).
6. **Loan-to-value.** Each 1-point increase in loan-to-value goes with a rate 0.0085 points higher. Going from 52 to 80, the middle half of these loans, is about 0.24 points.

**Fit.** The model accounts for 51.6% of the variation in rates (R-squared 0.516). Its typical prediction error is 1.13 percentage points, measured on the same 40,715 loans it was fitted to.

**Against the expected directions.** All match what was expected before fitting except plain refinancing. That was expected to be about the same as purchase, and it came out 0.16 points lower.

## 2. Approval model (linear probability model)

Fitted on 55,919 decided applications (complete cases; 123 left out because the co-applicant columns disagree), judged on those same applications. Race is not in this model. Comparison application: home purchase, first lien, not open-end, no co-applicant.

Each sentence holds the other predictors fixed. Slopes are in percentage points of probability.

1. **Debt-to-income.** Each 1-point higher DTI goes with a 1.14 percentage point lower chance of approval. For example, 50% DTI against 40% is about 11 points lower.
2. **Purpose.** Compared with home purchase, the chance of approval is 24.0 points lower for "other purpose", 18.1 lower for home improvement, 12.2 lower for refinancing and 10.5 lower for cash-out refinancing. The "not applicable" group (−40.3) rests on 21 applications.
3. **Lien.** A subordinate lien goes with a 1.4 point lower chance of approval.
4. **Open-end.** An open-end line of credit goes with a 1.3 point higher chance of approval.
5. **Co-applicant.** Having a co-applicant goes with a 4.3 point higher chance of approval.
6. **Loan-to-value.** Each 1-point higher loan-to-value goes with a 0.06 point higher chance of approval. For example, 90 against 60 is about 1.9 points higher.

**Fit.** R-squared is 0.174. At a cutoff of 0.5, the model classifies 82.9% of applications correctly (46,360 of 55,919). Always guessing "approved" would be right 77.5% of the time (43,318 of 55,919). This is measured on the same rows it was fitted to.

**Known limits.**
- 4,709 predicted probabilities (8.4%) are above 1, which is not a possible probability. None is below 0.
- The model calls 8,818 of the 12,601 denied applications "approved".

**Against the expected directions.** Two slopes came out the other way.
- Loan-to-value: lower was expected, higher came out.
- Open-end: lower was expected, higher came out.

You need to be able to explain these at the checkpoint. One possible reason, a guess the models cannot confirm, is that both go together with other predictors. Among the approval model's rows, 86.1% of applications with loan-to-value above 90 are first-lien purchases (of 7,456), against 17.9% of those at 60 or below (of 20,776). And 91.9% of open-end lines are second liens (15,208 of 16,542). Once those predictors are held fixed, the remaining difference can change sign.

## 3. The three cases (Prompt 8.4)

| Case | Predicted rate | Predicted chance of approval |
| --- | --- | --- |
| A: first-time buyer (conventional purchase, LTV 90, DTI 43) | 6.86% | 86.9% |
| C: home-equity line for a renovation (second lien, open-end, LTV 60, DTI 44) | 8.83% | 65.6% |
| E: stretched FHA buyer (FHA purchase, LTV 96.5, DTI 55) | 6.07% | 73.7% |

All values for the three cases are inside the range of the data.

## 4. What the models cannot say

- Both models were judged on the rows they were fitted to. How well they would predict next year's applications is not known. Finding out would mean testing them on data they have not seen, which belongs to BUAN 381.
- The data have no credit score, so its effect is mixed into the other slopes.
- The slopes are associations, not causes.

## Austin's decision

- 2026-12-07: "i approve these look good, lets merge and be done for today" (all four parts approved as written).
- 2026-12-08: after the number audit (documentation/number_audit.md), Austin said "fix both". Five counts in section 2, in the paragraph beginning "One possible reason", were corrected so they are counted on the 55,919 rows the approval model used, as the sentence says, and not on the 56,042 complete cases: 7,474 to 7,456; 20,813 to 20,776; 18.0% to 17.9%; 16,543 to 16,542; 15,209 to 15,208. The 86.1% and 91.9% are the same on both sets of rows. No other wording changed.
