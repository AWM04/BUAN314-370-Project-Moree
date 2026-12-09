# Proposal: Mortgage Approvals and Pricing in San Diego County

Austin Moree · BUAN 314-370 · Milestone 1

## Problem statements

**Descriptive.** The credit manager of a San Diego County mortgage lender wants to see how approval rates (% of decided applications) and interest rates (percent) differed by loan type, loan purpose, lien position, loan amount, and debt-to-income ratio across the county's 2024 mortgage applications. This is done to learn how loans are priced and which applications get approved, so they can change their pricing and their approval guidelines.

**Predictive.** Based on the San Diego County mortgage applications using 2024 data, when an application is turned in, the credit manager wants two estimates from what the application states: 1. the interest rate the loan would carry if approved, in percent, 2. whether the application will be approved (yes or no). They would use this to quote rates up front or flag applications likely to be denied.

**Prescriptive.** Given those predictions, what maximum debt-to-income and loan-to-value ratios should the credit manager accept on San Diego County mortgage applications, to maximize expected interest income (in dollars) from approved loans while keeping the share of high-risk approvals (those the model gives under a 50% chance of approval) under 10% of all approvals? This would give underwriters clear, consistent approval guidelines and raise interest income while keeping risk controlled.

Assumptions to confirm (from my Proposal Notes, Nov 30, 2026): the 10% cap and the value sentence were set by default, not chosen yet. The 50% line matches the Part 8 classification cutoff; revisit it after fitting if few predictions fall below it.

This project carries out the descriptive statement in full and makes a first pass at the predictive statement with linear regression. The prescriptive statement stays a proposal (see Room to grow).

## Data source

| Item | Value |
| --- | --- |
| Name | HMDA Modified Loan/Application Register data, 2024 |
| Publisher | Consumer Financial Protection Bureau, for the FFIEC member agencies |
| Address | https://ffiec.cfpb.gov/data-browser/data/ |
| File | county_06073.csv, about 35 MB |
| Rows and columns | 92,854 rows, 99 columns |
| One row | One mortgage application or loan record reported by a lender |
| Coverage | San Diego County (county code 06073), calendar year 2024, 705 lenders |
| How obtained | Manual download from the HMDA Data Browser: year 2024, California, San Diego County, all public fields, CSV |
| Date accessed | November 16, 2026 |
| Edition | One-year dataset for activity year 2024 |
| Personal identifiers | None; the publisher modifies the public file to protect privacy |
| Data dictionary | https://ffiec.cfpb.gov/documentation/publications/loan-level-datasets/lar-data-fields/ |

## Viability scorecard

| Criterion | Score | Evidence | What resolves a concern |
| --- | --- | --- | --- |
| Access | Pass | Downloaded the file myself; no payment or sign-in | |
| License | Pass | Data.gov lists the dataset's access level as public; no license is stated. File is under 50 MB | Note "no license stated" in the provenance record |
| Relevance | Pass | Contains approval (action taken), interest rate, and every driver in my statements | |
| Granularity | Concern | One row is one application, but there is no unique identifier and 101 rows are exact duplicates | Decide in Part 5 whether the duplicates are true repeats |
| Size | Pass | 92,854 rows; 66,815 decided applications; 46,668 originated loans with an interest rate | |
| Variable mix | Pass | Numeric: interest rate, loan amount, loan term, loan-to-value, debt-to-income. Categorical: loan purpose, loan type, lien status. Two-category: approved | |
| Correlation | Pass | Interest rate with lien status 0.61; approved with debt-to-income -0.32 | |
| Documentation | Pass | The publisher's Public HMDA LAR Data Fields page defines each field | Save a copy in data/raw |
| Provenance | Pass | Filed by financial institutions under HMDA; collected and published by the CFPB; modified for privacy | |
| Privacy and ethics | Pass | No names or addresses. Sex and race used with the disclosure below | |
| Room to grow | Concern | The cutoffs are a lever the credit manager controls, but HMDA has no repayment or default outcome | Cannot be solved with HMDA alone; see Room to grow |

**Quotes relied on** (open each page and confirm before submitting)

- Provenance: "The published data contain loan-level information filed by financial institutions and modified to protect consumer privacy." https://www.consumerfinance.gov/about-us/newsroom/2024-hmda-data-on-mortgage-lending-now-available/
- Provenance: "HMDA data are collected, processed, and published by the CFPB on behalf of the Federal Reserve System, the Federal Deposit Insurance Corporation, the National Credit Union Administration, the Office of the Comptroller of the Currency, and the Department of Housing and Urban Development." https://www.consumerfinance.gov/about-us/blog/cfpb-publishes-beginners-guide-to-accessing-and-using-home-mortgage-disclosure-act-data
- License: "Access Level: public" (the page has no license field; checked 2026-12-02). https://catalog.data.gov/dataset/hmda-public-data-starting-in-2017

## Targets and candidate predictors

- **Regression target:** interest rate (percent), originated loans only, 46,668 rows.
- **Classification target:** approved, coded 1 = originated or approved but not accepted (action taken 1 or 2), 0 = denied (action taken 3). 50,300 of 66,815 decided applications approved (75.3%).
- **Second numeric y for plots:** loan amount (0.60 with property value, 0.48 with income).

Correlations from a first read-only screen, run in Python before the project folder existed; to be rebuilt in R in Part 6. Categorical variables with more than two categories use the correlation ratio (0 to 1, unsigned).

| Variable | Type | With interest rate | With approved |
| --- | --- | --- | --- |
| Lien status | Categorical | 0.61 | 0.23 |
| Loan purpose | Categorical | 0.54 | 0.28 |
| Open-end line of credit | Categorical | 0.48 | 0.15 |
| Loan type | Categorical | 0.38 | 0.08 |
| Debt-to-income ratio | Numeric | -0.04 | -0.32 |
| Loan amount | Numeric | -0.30 | 0.15 |
| Loan term | Numeric | -0.29 | 0.02 |
| Applicant age (band midpoints) | Numeric | 0.19 | -0.10 |
| Loan-to-value ratio | Numeric | -0.18 | 0.10 |
| Business purpose | Categorical | 0.15 | 0.03 |
| Occupancy type | Categorical | 0.14 | 0.02 |
| Applicant sex | Categorical | 0.14 | 0.10 |
| Has a co-applicant | Categorical | 0.12 | 0.12 |
| Race (approved exception, below the 0.1 cutoff) | Categorical | 0.08 | 0.06 |

Below 0.1 for both targets: income, property value, race (0.08), ethnicity (0.08), and all census-tract columns. Race stays a candidate predictor with Dr. Levkoff's approval although it does not meet the cutoff; this is noted wherever race is used. Excluded because they are recorded at or after the decision: rate spread, HOEPA status, purchaser type, loan costs, discount points, denial reason.

**Disclosure.** This analysis includes applicant sex and race to describe patterns in public data for a course project. It is not a lending tool. U.S. fair-lending law prohibits lenders from using these characteristics in credit decisions, and any differences shown here are associations that may reflect variables the data do not contain, such as credit score. *(Reviewed by Austin on 2026-12-09 and kept as written. Neither final model uses sex or race; race appears only in the separate side look, report section 5.4, which carries this disclosure.)*

## Room to grow

The prescriptive question cannot be answered with HMDA alone. Expected income per approved loan for one year is

E[income] = (1 - PD) x r x L - PD x LGD x L

where PD is the probability of default, r the interest rate, L the loan amount and LGD the share lost if the loan defaults. HMDA gives r and L but not PD or LGD. Example with made-up PD and LGD: L = $500,000, r = 6.5%, PD = 2%, LGD = 25% gives 0.98 x 0.065 x 500,000 - 0.02 x 0.25 x 500,000 = $31,850 - $2,500 = $29,350.

| Missing piece | Why the model needs it | Where it could come from | Access | Link to HMDA |
| --- | --- | --- | --- | --- |
| Default or delinquency outcome | PD in the objective; a real definition of high risk | Freddie Mac Single-Family Loan-Level Dataset; Fannie Mae Single-Family Loan Performance Data | Free, registration required; redistribution restricted | No shared loan ID. Match by bands of debt-to-income, loan-to-value, loan purpose and year |
| Loss when a loan defaults | LGD in the objective | Freddie Mac dataset's actual loss data | Same | Same banding |
| Credit score | Strongest known risk driver, absent from public HMDA | Both GSE datasets above | Same | Same banding |
| Lender's cost of funds and servicing cost | Turns interest income into profit | The lender's own records | Private | Lender's loan ID |
| Performance of jumbo, second-lien and open-end loans | GSE data cover only loans they bought | The lender's own portfolio | Private | Lender's loan ID |

**Plan if the data were collected**

1. Register for the Freddie Mac or Fannie Mae dataset and download loans originated in California, 2018-2023, with at least two years of performance history.
2. Compute the default rate and average loss for each band of debt-to-income x loan-to-value.
3. Attach those rates to the 2024 HMDA applications by the same bands.
4. Test each pair of cutoffs and choose the pair with the highest expected income whose high-risk share stays under 10%.

**Limits of the plan:** the GSE data cover conforming, fixed-rate first mortgages only, so the answer would not extend to jumbo loans, second liens or credit lines. Registration means the source would score a concern on Access, and its terms mean the repository would carry a download script, not the file.

**Where this comes back later:** the Part 6 and Part 8 "Think about it" questions on what description and in-sample fit cannot support; report section 7 (Limitations) and section 8 (Next steps); and the closing 3 minutes of the presentation (Part 12 presentation: not required: my professor dropped this part on 2026-12-09).

Data that could fill the gap: the Freddie Mac Single-Family Loan-Level Dataset or Fannie Mae Single-Family Loan Performance Data (free with registration; loan-level performance and loss data), joined to HMDA by bands of debt-to-income, loan-to-value, loan purpose and year; plus the lender's own cost and portfolio records. These cover only conforming fixed-rate first mortgages.

## Instructor feedback

| Date | Decision |
| --- | --- |
| Nov 30, 2026 | Sex and race may be used as predictors, with a disclosure that this is not a professional lending setting. Race may be used although it is below the 0.1 cutoff, and that must be noted |
| Nov 16, 2026 | The mortgage idea is a good start. Build a correlation matrix and keep only columns with a correlation above 0.1 in magnitude |
| Nov 16, 2026 | Use one year of data (2024), not several, to keep rates comparable (my choice, not the instructor's) |

Still to confirm with Dr. Levkoff: whether the 0.1 rule is measured against the two targets only (income and property value drop out) or against any variable (they stay).
