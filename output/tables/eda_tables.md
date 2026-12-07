# Part 6 exploration tables

Made by scripts/08_explore.R from data/processed/hmda_clean.rds. Numbers only, no interpretation.
Decided applications: 66,815. Originated loans with a rate: 46,668. FLAG = fewer than 30 rows.

## Q1. Interest rate (percent), originated loans

File: output/tables/q01_interest_rate_distribution.csv

| Variable | Rows (n) | Mean | Standard deviation | Minimum | 25th percentile | Median | 75th percentile | Maximum | 1st percentile | 99th percentile | Rows below 1st percentile (n) | Rows below 1st percentile (%) | Rows above 99th percentile (n) | Rows above 99th percentile (%) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| The interest rate for the covered loan or application [interest_rate] | 46668 | 7.421 | 1.7 | 1 | 6.25 | 6.99 | 8.2 | 17.125 | 4.875 | 12.767 | 409 | 0.9 | 467 | 1 |

Note: 179 originated loans have no interest rate and are not in this table.

## Q2a. Action taken, all rows

File: output/tables/q02a_action_taken.csv

| The action taken on the covered loan or application [action_taken] | Rows (n) | Share of all rows (%) | Counted in approval target as |
| --- | --- | --- | --- |
| Loan originated | 46847 | 50.5 | approved = 1 |
| Application approved but not accepted | 3453 | 3.7 | approved = 1 |
| Application denied | 16515 | 17.8 | approved = 0 |
| Application withdrawn by applicant | 13709 | 14.8 | not used (no lender decision) |
| File closed for incompleteness | 4888 | 5.3 | not used (no lender decision) |
| Purchased loan | 7184 | 7.7 | not used (no lender decision) |
| Preapproval request denied | 71 | 0.1 | not used (no lender decision) |
| Preapproval request approved but not accepted | 187 | 0.2 | not used (no lender decision) |

Note: Total rows: 92854

## Q2b. Approved vs denied, decided applications

File: output/tables/q02b_approval_share.csv

| Classification target: 1 approved (action taken 1 or 2), 0 denied (3) [approved] | Rows (n) | Share of decided applications (%) |
| --- | --- | --- |
| 0 | 16515 | 24.7 |
| 1 | 50300 | 75.3 |

Note: Decided applications: 66815

## Q3a. Loan type, purpose, lien position and debt-to-income categories, decided applications

File: output/tables/q03a_driver_categories.csv

| Variable | Category | Decided applications (n) | Share (%) | Under 30 rows |
| --- | --- | --- | --- | --- |
| The type of covered loan or application [loan_type] | Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 56354 | 84.3 |  |
| The type of covered loan or application [loan_type] | Federal Housing Administration insured (FHA) | 4256 | 6.4 |  |
| The type of covered loan or application [loan_type] | Veterans Affairs guaranteed (VA) | 6182 | 9.3 |  |
| The type of covered loan or application [loan_type] | USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 23 | 0 | FLAG |
| The purpose of covered loan or application [loan_purpose] | Home purchase | 26417 | 39.5 |  |
| The purpose of covered loan or application [loan_purpose] | Home improvement | 10723 | 16 |  |
| The purpose of covered loan or application [loan_purpose] | Refinancing | 8793 | 13.2 |  |
| The purpose of covered loan or application [loan_purpose] | Cash-out refinancing | 11266 | 16.9 |  |
| The purpose of covered loan or application [loan_purpose] | Other purpose | 9558 | 14.3 |  |
| The purpose of covered loan or application [loan_purpose] | Not applicable | 58 | 0.1 |  |
| Lien status of the property securing the covered loan, or in the case of an application, proposed to secure the covered loan [lien_status] | Secured by a first lien | 40924 | 61.2 |  |
| Lien status of the property securing the covered loan, or in the case of an application, proposed to secure the covered loan [lien_status] | Secured by a subordinate lien | 25891 | 38.8 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | (missing) | 6897 | 10.3 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | <20% | 2449 | 3.7 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 20%-<30% | 5456 | 8.2 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 30%-<36% | 6561 | 9.8 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 36 | 1449 | 2.2 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 37 | 1580 | 2.4 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 38 | 1595 | 2.4 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 39 | 1812 | 2.7 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 40 | 1937 | 2.9 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 41 | 2093 | 3.1 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 42 | 2461 | 3.7 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 43 | 2230 | 3.3 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 44 | 2913 | 4.4 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 45 | 2257 | 3.4 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 46 | 2209 | 3.3 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 47 | 2287 | 3.4 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 48 | 2641 | 4 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 49 | 4602 | 6.9 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 50%-60% | 7203 | 10.8 |  |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | >60% | 6183 | 9.3 |  |

Note: Decided applications: 66815. Shares use all decided applications, so a missing row is its own category.

## Q3b. Loan amount (US dollars) and debt-to-income as a number (percent), decided applications

File: output/tables/q03b_loan_amount_and_dti.csv

| Variable | Rows (n) | Mean | Standard deviation | Minimum | 25th percentile | Median | 75th percentile | Maximum | Missing (n) | Above $10,000,000 (n) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| The amount of the covered loan, or the amount applied for [loan_amount] | 66815 | 569566.49 | 10313988.669 | 5000 | 155000 | 405000 | 715000 | 2650005000 | 0 | 53 |
| Debt-to-income ratio as a number: exact for 36-49; 15, 25, 33, 55, 65 for the ranges [dti_num] | 59918 | 43.113 | 12.186 | 15 | 36 | 44 | 49 | 65 | 6897 |  |

Note: dti_num uses 15, 25, 33, 55 and 65 for the range categories (cleaning plan step 15), so its spread is partly set by those choices.

## Q4. Approval rate by loan type, loan purpose and lien position

File: output/tables/q04_approval_by_type_purpose_lien.csv

| Variable | Group | Decided applications (n) | Approved (n) | Approved (%) | Under 30 rows |
| --- | --- | --- | --- | --- | --- |
| The type of covered loan or application [loan_type] | Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 56354 | 41657 | 73.9 |  |
| The type of covered loan or application [loan_type] | Federal Housing Administration insured (FHA) | 4256 | 3340 | 78.5 |  |
| The type of covered loan or application [loan_type] | Veterans Affairs guaranteed (VA) | 6182 | 5285 | 85.5 |  |
| The type of covered loan or application [loan_type] | USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 23 | 18 | 78.3 | FLAG |
| The purpose of covered loan or application [loan_purpose] | Home purchase | 26417 | 23115 | 87.5 |  |
| The purpose of covered loan or application [loan_purpose] | Home improvement | 10723 | 6984 | 65.1 |  |
| The purpose of covered loan or application [loan_purpose] | Refinancing | 8793 | 6890 | 78.4 |  |
| The purpose of covered loan or application [loan_purpose] | Cash-out refinancing | 11266 | 8083 | 71.7 |  |
| The purpose of covered loan or application [loan_purpose] | Other purpose | 9558 | 5180 | 54.2 |  |
| The purpose of covered loan or application [loan_purpose] | Not applicable | 58 | 48 | 82.8 |  |
| Lien status of the property securing the covered loan, or in the case of an application, proposed to secure the covered loan [lien_status] | Secured by a first lien | 40924 | 34061 | 83.2 |  |
| Lien status of the property securing the covered loan, or in the case of an application, proposed to secure the covered loan [lien_status] | Secured by a subordinate lien | 25891 | 16239 | 62.7 |  |

Note: Decided applications: 66815

## Q5. Interest rate (percent) by loan type, loan purpose and lien position

File: output/tables/q05_rate_by_type_purpose_lien.csv

| Variable | Group | Originated loans with a rate (n) | Mean rate | 25th percentile | Median rate | 75th percentile | Under 30 rows |
| --- | --- | --- | --- | --- | --- | --- | --- |
| The type of covered loan or application [loan_type] | Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 38538 | 7.719 | 6.578 | 7.25 | 8.75 |  |
| The type of covered loan or application [loan_type] | Federal Housing Administration insured (FHA) | 3160 | 6.209 | 5.75 | 6.2 | 6.625 |  |
| The type of covered loan or application [loan_type] | Veterans Affairs guaranteed (VA) | 4955 | 5.89 | 5.625 | 5.99 | 6.25 |  |
| The type of covered loan or application [loan_type] | USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 15 | 3.55 | 1 | 1 | 6.25 | FLAG |
| The purpose of covered loan or application [loan_purpose] | Home purchase | 21826 | 6.736 | 6.125 | 6.625 | 7.125 |  |
| The purpose of covered loan or application [loan_purpose] | Home improvement | 6347 | 8.563 | 7.75 | 7.999 | 9.387 |  |
| The purpose of covered loan or application [loan_purpose] | Refinancing | 6322 | 6.658 | 5.75 | 6.25 | 7.125 |  |
| The purpose of covered loan or application [loan_purpose] | Cash-out refinancing | 7569 | 8.017 | 6.625 | 7.75 | 9.25 |  |
| The purpose of covered loan or application [loan_purpose] | Other purpose | 4557 | 9.17 | 7.875 | 9 | 10.2 |  |
| The purpose of covered loan or application [loan_purpose] | Not applicable | 47 | 8.417 | 7.438 | 7.99 | 9.75 |  |
| Lien status of the property securing the covered loan, or in the case of an application, proposed to secure the covered loan [lien_status] | Secured by a first lien | 31877 | 6.72 | 6.03 | 6.624 | 7.125 |  |
| Lien status of the property securing the covered loan, or in the case of an application, proposed to secure the covered loan [lien_status] | Secured by a subordinate lien | 14791 | 8.933 | 7.75 | 8.75 | 9.86 |  |

Note: Originated loans with a rate: 46668

## Q6a. Correlation of interest rate and loan amount, originated loans

File: output/tables/q06a_rate_loan_amount_correlation.csv

| Pair | Rows (n) | Correlation (Pearson) | Correlation with log10 of loan amount |
| --- | --- | --- | --- |
| The interest rate for the covered loan or application [interest_rate] with The amount of the covered loan, or the amount applied for [loan_amount] | 46668 | -0.016 | -0.487 |

## Q6b. Interest rate (percent) by loan-amount quintile, originated loans

File: output/tables/q06b_rate_by_loan_amount_quintile.csv

| The amount of the covered loan, or the amount applied for [loan_amount], quintile of originated loans (US dollars) | Originated loans with a rate (n) | Mean rate | 25th percentile | Median rate | 75th percentile | Under 30 rows |
| --- | --- | --- | --- | --- | --- | --- |
| Q1 [15000 to 155000] | 10553 | 8.874 | 7.75 | 8.75 | 9.86 |  |
| Q2 (155000 to 375000] | 8139 | 7.97 | 6.74 | 7.75 | 9.05 |  |
| Q3 (375000 to 605000] | 9502 | 6.799 | 6.125 | 6.625 | 7.125 |  |
| Q4 (605000 to 815000] | 9169 | 6.563 | 5.99 | 6.5 | 6.99 |  |
| Q5 (815000 to 2650005000] | 9305 | 6.775 | 6 | 6.625 | 7.125 |  |

## Q7a. Correlation of interest rate and debt-to-income (number), originated loans

File: output/tables/q07a_rate_dti_correlation.csv

| Pair | Rows (n) | Correlation (Pearson) |
| --- | --- | --- |
| The interest rate for the covered loan or application [interest_rate] with Debt-to-income ratio as a number: exact for 36-49; 15, 25, 33, 55, 65 for the ranges [dti_num] | 42228 | -0.035 |

Note: 4440 originated loans with a rate have no debt-to-income value.

## Q7b. Interest rate (percent) by debt-to-income category, originated loans

File: output/tables/q07b_rate_by_dti_category.csv

| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | Originated loans with a rate (n) | Mean rate | 25th percentile | Median rate | 75th percentile | Under 30 rows |
| --- | --- | --- | --- | --- | --- | --- |
| (missing) | 4440 | 7.293 | 5.75 | 6.75 | 8.875 |  |
| <20% | 1475 | 7.84 | 6.625 | 7.499 | 8.745 |  |
| 20%-<30% | 4230 | 7.387 | 6.375 | 6.999 | 7.99 |  |
| 30%-<36% | 5359 | 7.402 | 6.451 | 6.999 | 7.99 |  |
| 36 | 1190 | 7.448 | 6.375 | 6.99 | 8.125 |  |
| 37 | 1297 | 7.426 | 6.49 | 6.999 | 8 |  |
| 38 | 1299 | 7.426 | 6.49 | 6.99 | 8 |  |
| 39 | 1457 | 7.431 | 6.375 | 6.99 | 8.07 |  |
| 40 | 1599 | 7.433 | 6.49 | 6.99 | 8.038 |  |
| 41 | 1719 | 7.403 | 6.375 | 6.99 | 7.99 |  |
| 42 | 2013 | 7.559 | 6.49 | 7.045 | 8.5 |  |
| 43 | 1820 | 7.462 | 6.375 | 6.999 | 8.35 |  |
| 44 | 2356 | 7.528 | 6.375 | 6.99 | 8.525 |  |
| 45 | 1808 | 7.381 | 6.375 | 6.99 | 7.99 |  |
| 46 | 1735 | 7.379 | 6.375 | 6.99 | 7.99 |  |
| 47 | 1823 | 7.39 | 6.375 | 6.99 | 7.99 |  |
| 48 | 2141 | 7.444 | 6.375 | 6.99 | 7.99 |  |
| 49 | 3754 | 7.694 | 6.5 | 7 | 8.748 |  |
| 50%-60% | 4257 | 7.168 | 5.99 | 6.5 | 8 |  |
| >60% | 896 | 7.147 | 6.125 | 6.625 | 8.462 |  |

## Q8a. Approval rate by debt-to-income category, decided applications

File: output/tables/q08a_approval_by_dti_category.csv

| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | Decided applications (n) | Approved (n) | Approved (%) | Under 30 rows |
| --- | --- | --- | --- | --- |
| (missing) | 6897 | 5060 | 73.4 |  |
| <20% | 2449 | 1641 | 67 |  |
| 20%-<30% | 5456 | 4561 | 83.6 |  |
| 30%-<36% | 6561 | 5692 | 86.8 |  |
| 36 | 1449 | 1267 | 87.4 |  |
| 37 | 1580 | 1371 | 86.8 |  |
| 38 | 1595 | 1383 | 86.7 |  |
| 39 | 1812 | 1551 | 85.6 |  |
| 40 | 1937 | 1687 | 87.1 |  |
| 41 | 2093 | 1833 | 87.6 |  |
| 42 | 2461 | 2152 | 87.4 |  |
| 43 | 2230 | 1932 | 86.6 |  |
| 44 | 2913 | 2547 | 87.4 |  |
| 45 | 2257 | 1957 | 86.7 |  |
| 46 | 2209 | 1881 | 85.2 |  |
| 47 | 2287 | 1957 | 85.6 |  |
| 48 | 2641 | 2279 | 86.3 |  |
| 49 | 4602 | 4059 | 88.2 |  |
| 50%-60% | 7203 | 4553 | 63.2 |  |
| >60% | 6183 | 937 | 15.2 |  |

## Q8b. Approval rate by loan-amount quintile, decided applications

File: output/tables/q08b_approval_by_loan_amount_quintile.csv

| The amount of the covered loan, or the amount applied for [loan_amount], quintile of decided applications (US dollars) | Decided applications (n) | Approved (n) | Approved (%) | Under 30 rows |
| --- | --- | --- | --- | --- |
| Q1 [5000 to 105000] | 13728 | 8403 | 61.2 |  |
| Q2 (105000 to 275000] | 13332 | 8971 | 67.3 |  |
| Q3 (275000 to 535000] | 13324 | 10155 | 76.2 |  |
| Q4 (535000 to 765000] | 13272 | 11416 | 86 |  |
| Q5 (765000 to 2650005000] | 13159 | 11355 | 86.3 |  |

Note: These quintiles are cut from decided applications, so their dollar limits differ from the quintiles of originated loans in Q6 and Q10.

## Q9. Approval rate by debt-to-income category within each loan type

File: output/tables/q09_approval_by_dti_within_loan_type.csv

| The type of covered loan or application [loan_type] | The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | Decided applications (n) | Approved (n) | Approved (%) | Under 30 rows |
| --- | --- | --- | --- | --- | --- |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | <20% | 2336 | 1567 | 67.1 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 20%-<30% | 5247 | 4399 | 83.8 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 30%-<36% | 6172 | 5362 | 86.9 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 36 | 1346 | 1179 | 87.6 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 37 | 1462 | 1274 | 87.1 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 38 | 1476 | 1282 | 86.9 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 39 | 1653 | 1423 | 86.1 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 40 | 1776 | 1549 | 87.2 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 41 | 1904 | 1665 | 87.4 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 42 | 2262 | 1979 | 87.5 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 43 | 2027 | 1748 | 86.2 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 44 | 2664 | 2319 | 87 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 45 | 1986 | 1719 | 86.6 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 46 | 1911 | 1623 | 84.9 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 47 | 1990 | 1693 | 85.1 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 48 | 2324 | 1999 | 86 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 49 | 4292 | 3786 | 88.2 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | 50%-60% | 4136 | 1926 | 46.6 |  |
| Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | >60% | 5208 | 417 | 8 |  |
| Federal Housing Administration insured (FHA) | <20% | 35 | 14 | 40 |  |
| Federal Housing Administration insured (FHA) | 20%-<30% | 59 | 38 | 64.4 |  |
| Federal Housing Administration insured (FHA) | 30%-<36% | 138 | 112 | 81.2 |  |
| Federal Housing Administration insured (FHA) | 36 | 48 | 37 | 77.1 |  |
| Federal Housing Administration insured (FHA) | 37 | 51 | 40 | 78.4 |  |
| Federal Housing Administration insured (FHA) | 38 | 39 | 32 | 82.1 |  |
| Federal Housing Administration insured (FHA) | 39 | 70 | 50 | 71.4 |  |
| Federal Housing Administration insured (FHA) | 40 | 63 | 54 | 85.7 |  |
| Federal Housing Administration insured (FHA) | 41 | 82 | 74 | 90.2 |  |
| Federal Housing Administration insured (FHA) | 42 | 91 | 75 | 82.4 |  |
| Federal Housing Administration insured (FHA) | 43 | 96 | 85 | 88.5 |  |
| Federal Housing Administration insured (FHA) | 44 | 133 | 119 | 89.5 |  |
| Federal Housing Administration insured (FHA) | 45 | 135 | 113 | 83.7 |  |
| Federal Housing Administration insured (FHA) | 46 | 153 | 128 | 83.7 |  |
| Federal Housing Administration insured (FHA) | 47 | 149 | 127 | 85.2 |  |
| Federal Housing Administration insured (FHA) | 48 | 158 | 132 | 83.5 |  |
| Federal Housing Administration insured (FHA) | 49 | 136 | 116 | 85.3 |  |
| Federal Housing Administration insured (FHA) | 50%-60% | 1410 | 1153 | 81.8 |  |
| Federal Housing Administration insured (FHA) | >60% | 204 | 28 | 13.7 |  |
| Veterans Affairs guaranteed (VA) | <20% | 78 | 60 | 76.9 |  |
| Veterans Affairs guaranteed (VA) | 20%-<30% | 148 | 123 | 83.1 |  |
| Veterans Affairs guaranteed (VA) | 30%-<36% | 247 | 215 | 87 |  |
| Veterans Affairs guaranteed (VA) | 36 | 54 | 50 | 92.6 |  |
| Veterans Affairs guaranteed (VA) | 37 | 67 | 57 | 85.1 |  |
| Veterans Affairs guaranteed (VA) | 38 | 79 | 68 | 86.1 |  |
| Veterans Affairs guaranteed (VA) | 39 | 88 | 77 | 87.5 |  |
| Veterans Affairs guaranteed (VA) | 40 | 98 | 84 | 85.7 |  |
| Veterans Affairs guaranteed (VA) | 41 | 105 | 93 | 88.6 |  |
| Veterans Affairs guaranteed (VA) | 42 | 105 | 96 | 91.4 |  |
| Veterans Affairs guaranteed (VA) | 43 | 106 | 98 | 92.5 |  |
| Veterans Affairs guaranteed (VA) | 44 | 115 | 108 | 93.9 |  |
| Veterans Affairs guaranteed (VA) | 45 | 132 | 121 | 91.7 |  |
| Veterans Affairs guaranteed (VA) | 46 | 144 | 129 | 89.6 |  |
| Veterans Affairs guaranteed (VA) | 47 | 148 | 137 | 92.6 |  |
| Veterans Affairs guaranteed (VA) | 48 | 158 | 147 | 93 |  |
| Veterans Affairs guaranteed (VA) | 49 | 174 | 157 | 90.2 |  |
| Veterans Affairs guaranteed (VA) | 50%-60% | 1657 | 1474 | 89 |  |
| Veterans Affairs guaranteed (VA) | >60% | 770 | 492 | 63.9 |  |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 20%-<30% | 2 | 1 | 50 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 30%-<36% | 4 | 3 | 75 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 36 | 1 | 1 | 100 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 38 | 1 | 1 | 100 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 39 | 1 | 1 | 100 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 41 | 2 | 1 | 50 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 42 | 3 | 2 | 66.7 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 43 | 1 | 1 | 100 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 44 | 1 | 1 | 100 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 45 | 4 | 4 | 100 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 46 | 1 | 1 | 100 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 48 | 1 | 1 | 100 | FLAG |
| USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | >60% | 1 | 0 | 0 | FLAG |

Note: Decided applications with a debt-to-income category: 59918. Groups with fewer than 30 rows: 13 of 70.

## Q10a. Interest rate (percent) by loan-amount quintile within each lien position

File: output/tables/q10a_rate_by_loan_amount_within_lien.csv

| Lien status of the property securing the covered loan, or in the case of an application, proposed to secure the covered loan [lien_status] | The amount of the covered loan, or the amount applied for [loan_amount], quintile of originated loans (US dollars) | Originated loans with a rate (n) | Mean rate | 25th percentile | Median rate | 75th percentile | Under 30 rows |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Secured by a first lien | Q1 [15000 to 155000] | 1026 | 7.766 | 6.625 | 7.5 | 8.875 |  |
| Secured by a first lien | Q2 (155000 to 375000] | 3847 | 6.977 | 6.25 | 6.75 | 7.375 |  |
| Secured by a first lien | Q3 (375000 to 605000] | 8725 | 6.632 | 6 | 6.5 | 7 |  |
| Secured by a first lien | Q4 (605000 to 815000] | 9069 | 6.539 | 5.99 | 6.499 | 6.99 |  |
| Secured by a first lien | Q5 (815000 to 2650005000] | 9210 | 6.757 | 6 | 6.625 | 7.125 |  |
| Secured by a subordinate lien | Q1 [15000 to 155000] | 9527 | 8.993 | 7.875 | 8.775 | 9.95 |  |
| Secured by a subordinate lien | Q2 (155000 to 375000] | 4292 | 8.859 | 7.75 | 8.75 | 9.75 |  |
| Secured by a subordinate lien | Q3 (375000 to 605000] | 777 | 8.681 | 7.49 | 8.75 | 9.6 |  |
| Secured by a subordinate lien | Q4 (605000 to 815000] | 100 | 8.748 | 7.75 | 8.8 | 9.3 |  |
| Secured by a subordinate lien | Q5 (815000 to 2650005000] | 95 | 8.501 | 7.25 | 8.5 | 9.5 |  |

Note: Quintiles are the same ones as in Q6 (all originated loans with a rate). Groups with fewer than 30 rows: 0.

## Q10b. Interest rate (percent) by loan-amount quintile within each loan purpose

File: output/tables/q10b_rate_by_loan_amount_within_purpose.csv

| The purpose of covered loan or application [loan_purpose] | The amount of the covered loan, or the amount applied for [loan_amount], quintile of originated loans (US dollars) | Originated loans with a rate (n) | Mean rate | 25th percentile | Median rate | 75th percentile | Under 30 rows |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Home purchase | Q1 [15000 to 155000] | 564 | 7.093 | 6.25 | 7.875 | 9.4 |  |
| Home purchase | Q2 (155000 to 375000] | 2210 | 7.095 | 6.375 | 6.75 | 7.437 |  |
| Home purchase | Q3 (375000 to 605000] | 5737 | 6.656 | 6.125 | 6.625 | 6.999 |  |
| Home purchase | Q4 (605000 to 815000] | 6555 | 6.608 | 6.125 | 6.5 | 6.99 |  |
| Home purchase | Q5 (815000 to 2650005000] | 6760 | 6.782 | 6.125 | 6.625 | 7.125 |  |
| Home improvement | Q1 [15000 to 155000] | 4072 | 8.641 | 7.75 | 8 | 9.5 |  |
| Home improvement | Q2 (155000 to 375000] | 1790 | 8.427 | 7.75 | 7.99 | 9.248 |  |
| Home improvement | Q3 (375000 to 605000] | 360 | 8.424 | 6.99 | 8.625 | 9.5 |  |
| Home improvement | Q4 (605000 to 815000] | 51 | 8.474 | 6.99 | 8.85 | 9.5 |  |
| Home improvement | Q5 (815000 to 2650005000] | 74 | 8.228 | 6.99 | 7.906 | 9.75 |  |
| Refinancing | Q1 [15000 to 155000] | 445 | 8.335 | 7.375 | 7.99 | 9.11 |  |
| Refinancing | Q2 (155000 to 375000] | 1005 | 7.39 | 6.375 | 6.99 | 8.2 |  |
| Refinancing | Q3 (375000 to 605000] | 1653 | 6.398 | 5.75 | 6.125 | 6.875 |  |
| Refinancing | Q4 (605000 to 815000] | 1633 | 6.165 | 5.625 | 5.999 | 6.5 |  |
| Refinancing | Q5 (815000 to 2650005000] | 1586 | 6.502 | 5.749 | 6.125 | 6.875 |  |
| Cash-out refinancing | Q1 [15000 to 155000] | 2485 | 8.954 | 7.875 | 8.875 | 9.875 |  |
| Cash-out refinancing | Q2 (155000 to 375000] | 2111 | 8.332 | 6.99 | 8 | 9.55 |  |
| Cash-out refinancing | Q3 (375000 to 605000] | 1438 | 7.16 | 6.24 | 6.875 | 7.625 |  |
| Cash-out refinancing | Q4 (605000 to 815000] | 823 | 6.696 | 5.99 | 6.5 | 7.25 |  |
| Cash-out refinancing | Q5 (815000 to 2650005000] | 712 | 7.07 | 6.233 | 6.875 | 7.75 |  |
| Other purpose | Q1 [15000 to 155000] | 2987 | 9.542 | 8.113 | 9.3 | 10.5 |  |
| Other purpose | Q2 (155000 to 375000] | 1018 | 8.885 | 7.621 | 8.75 | 9.99 |  |
| Other purpose | Q3 (375000 to 605000] | 299 | 7.96 | 6.99 | 7.6 | 9.25 |  |
| Other purpose | Q4 (605000 to 815000] | 98 | 7.868 | 6.213 | 7.49 | 9.674 |  |
| Other purpose | Q5 (815000 to 2650005000] | 155 | 7.044 | 5.8 | 6.375 | 7.875 |  |
| Not applicable | Q2 (155000 to 375000] | 5 | 7.95 | 7.375 | 7.5 | 7.75 | FLAG |
| Not applicable | Q3 (375000 to 605000] | 15 | 9.143 | 7.5 | 9.75 | 10.25 | FLAG |
| Not applicable | Q4 (605000 to 815000] | 9 | 8.333 | 7.5 | 7.875 | 9.75 | FLAG |
| Not applicable | Q5 (815000 to 2650005000] | 18 | 7.984 | 7.406 | 7.87 | 8.562 | FLAG |

Note: Groups with fewer than 30 rows: 4 of 29.

## Q11. Approval rate and interest rate by census tract income level

File: output/tables/q11_by_tract_income_level.csv

| Percentage of tract median family income compared to MSA/MD median family income [tract_to_msa_income_percentage], level | Census tracts (n) | Decided applications (n) | Approved (n) | Approved (%) | Under 30 rows | Originated loans with a rate (n) | Mean rate | 25th percentile | Median rate | 75th percentile |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| (missing) | 1 | 60 | 9 | 15 |  | 8 | 7.269 | 6.2 | 7.188 | 8.295 |
| 1 Low (under 50%) | 52 | 1920 | 1363 | 71 |  | 1240 | 7.405 | 6.25 | 6.875 | 8.131 |
| 2 Moderate (50% to under 80%) | 165 | 11536 | 8474 | 73.5 |  | 7785 | 7.362 | 6.24 | 6.95 | 8.125 |
| 3 Middle (80% to under 120%) | 260 | 25876 | 19465 | 75.2 |  | 18014 | 7.458 | 6.25 | 6.99 | 8.25 |
| 4 Upper (120% or more) | 249 | 27423 | 20989 | 76.5 |  | 19621 | 7.412 | 6.25 | 6.99 | 8.125 |

Note: Under 30 rows refers to decided applications. Tract counts use the distinct census_tract values in all rows; the census_tract value NA counts as one.

## Q12a. Missing values by variable, decided applications and originated loans

File: output/tables/q12a_missing_by_variable.csv

| Variable | Decided applications (n) | Missing among decided (n) | Missing among decided (%) | Originated loans (n) | Missing among originated (n) | Missing among originated (%) |
| --- | --- | --- | --- | --- | --- | --- |
| The interest rate for the covered loan or application [interest_rate] | 66815 | 16749 | 25.1 | 46847 | 179 | 0.4 |
| The amount of the covered loan, or the amount applied for [loan_amount] | 66815 | 0 | 0 | 46847 | 0 | 0 |
| The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision [debt_to_income_ratio] | 66815 | 6897 | 10.3 | 46847 | 4539 | 9.7 |
| Debt-to-income ratio as a number: exact for 36-49; 15, 25, 33, 55, 65 for the ranges [dti_num] | 66815 | 6897 | 10.3 | 46847 | 4539 | 9.7 |
| Combined loan-to-value ratio: total debt secured by the property as a percent of the property's value [loan_to_value_ratio] | 66815 | 4179 | 6.3 | 46847 | 2317 | 4.9 |
| The gross annual income, in thousands of dollars, relied on in making the credit decision, or if a credit decision was not made, the gross annual income relied on in processing the application [income] | 66815 | 6031 | 9 | 46847 | 4137 | 8.8 |
| The value of the property securing the covered loan or, in the case of an application, proposed to secure the covered loan, relied on in making the credit decision [property_value] | 66815 | 2218 | 3.3 | 46847 | 949 | 2 |
| The number of months after which the legal obligation will mature or terminate, or would have matured or terminated [loan_term] | 66815 | 1439 | 2.2 | 46847 | 798 | 1.7 |
| Percentage of tract median family income compared to MSA/MD median family income [tract_to_msa_income_percentage] | 66815 | 60 | 0.1 | 46847 | 8 | 0 |

## Q12b. Approval rate and interest rate with and without missing or flagged rows

File: output/tables/q12b_results_with_and_without_flagged_rows.csv

| Rows | Decided applications (n) | Approved (%) | Originated loans with a rate (n) | Median rate | Mean rate | Under 30 rows |
| --- | --- | --- | --- | --- | --- | --- |
| All rows | 66815 | 75.3 | 46668 | 6.99 | 7.421 |  |
| Complete case = 1 (all model variables present) | 56042 | 77.5 | 40715 | 6.99 | 7.401 |  |
| Complete case = 0 | 10773 | 63.7 | 5953 | 7.04 | 7.559 |  |
| Debt-to-income present | 59918 | 75.5 | 42228 | 6.99 | 7.435 |  |
| Debt-to-income missing | 6897 | 73.4 | 4440 | 6.75 | 7.293 |  |
| Exempt reporter = 1 | 126 | 93.7 | 17 | 11.25 | 10.699 | FLAG (originated) |
| Exempt reporter = 0 | 66689 | 75.2 | 46651 | 6.99 | 7.42 |  |
| Duplicate row = 1 | 42 | 42.9 | 13 | 11.25 | 10.429 | FLAG (originated) |
| Duplicate row = 0 | 66773 | 75.3 | 46655 | 6.99 | 7.42 |  |
| LTV above 150 in raw file = 1 | 52 | 48.1 | 24 | 8.95 | 8.532 | FLAG (originated) |
| Income at or below 0 in raw file = 1 | 1484 | 48.9 | 646 | 7.875 | 8.414 |  |
| Loan amount above $10,000,000 = 1 | 53 | 90.6 | 44 | 5.985 | 6.396 |  |

Note: complete_case is defined for decided applications only; flags are from the cleaning plan (codebook, 'Variables created or changed by cleaning').

