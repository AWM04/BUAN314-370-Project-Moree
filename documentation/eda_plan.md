# Exploration plan (Part 6)

Drafted 2026-12-06 for Prompt 6.1. No analysis has been run yet. The last two columns are for you: fill in "What I expect" before Prompt 6.2, and "What I found" after it. The "What I found" sentences were drafted by Claude from the tables in output/tables and approved by Austin on 2026-12-06 ("okay l;ets use"). Austin reviewed them again on 2026-12-09 and kept them as written ("okay i think this is fine just note that i reviewed them").

**Descriptive problem statement (from documentation/proposal.md):** The credit manager of a San Diego County mortgage lender wants to see how approval rates (% of decided applications) and interest rates (percent) differed by loan type, loan purpose, lien position, loan amount, and debt-to-income ratio across the county's 2024 mortgage applications. This is done to learn how loans are priced and which applications get approved, so they can change their pricing and their approval guidelines.

**Data:** data/processed/hmda_clean.rds (92,854 rows, 109 columns).

**Rows each kind of question uses (proposed):**
- Approval questions: decided applications, where `approved` is not missing (action taken 1, 2 or 3).
- Interest-rate questions: originated loans (`originated` = 1) that have an interest rate.
- Each table will state its own row count, because rows missing a variable in that table drop out of that table only. Nothing is removed from the data.

**Groupings that only exist inside the summary tables (nothing is recoded in the data). Approved by Austin on 2026-12-06: "yes teh table groupings should work".**
- Debt-to-income: the publisher's own categories in `debt_to_income_ratio` (<20%, 20%-<30%, 30%-<36%, 36 to 49 one by one, 50%-60%, >60%).
- Loan amount: five equal-sized groups (quintiles) of `loan_amount`.
- Census tract income level: `tract_to_msa_income_percentage` below 50, 50 to under 80, 80 to under 120, and 120 or more (the low, moderate, middle and upper income levels the FFIEC uses for census tracts).

**Not available:** the public file has no application or decision date, so there is no time question. Place is covered through the census tract (Q12).

## Sub-questions

| # | Sub-question | Variables involved | Summary or comparison that would answer it | Chart form | What I expect | What I found |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | What is the typical interest rate on originated loans, how spread out is it, and are there unusual values? | interest_rate (originated loans) | Count, mean, median, standard deviation, quartiles, min, max; count and share of rates above the 99th percentile | Histogram | I think the rate will range from 4%-12% depending on the type of loan and there will be some unusual values. | The median interest rate was 6.99% and the middle half ran from 6.25% to 8.2% (46,668 originated loans). 98% of rates fell between 4.875% and 12.767%; 409 loans were below that and 467 above, with a minimum of 1% and a maximum of 17.125%. This is close to my expected 4% to 12% range. |
| 2 | What share of decided applications were approved? | approved, action_taken | Count and percent approved vs denied, plus the count for each action-taken code (1 to 8) so the undecided rows are visible | Bar chart | I think that roughly 80% of applicants will be approved. | 75.3% of decided applications were approved (50,300 of 66,815), a little below the 80% I expected. Another 26,039 rows had no lender decision (withdrawn, incomplete, purchased loans or preapprovals). |
| 3 | How are applications spread across loan type, loan purpose and lien position, and how are loan amount and debt-to-income distributed? | loan_type, loan_purpose, lien_status, loan_amount, debt_to_income_ratio, dti_num | Count and percent per category; for loan amount: count, median, quartiles, min, max, count above $10,000,000 | Bar charts (categories); histogram on a log scale (loan amount) | I think conventional loans will be roughly 75% with the others split relatively evenly. I think the primary loan purpose will be for home purchases and the lien position will be first lien. I think loan amount will be right skewed and  debt-to-income will be bunched. | Conventional loans were 84.3% of decided applications (56,354 of 66,815), higher than my 75%; VA was 9.3% (6,182), FHA 6.4% (4,256) and USDA/FSA 23 rows. Home purchase was the largest purpose at 39.5% (26,417) and first liens were 61.2% (40,924). Loan amount was right skewed as expected: median $405,000 vs mean $569,566. Debt-to-income bunched at 49 (4,602, the largest single value) and in the 50%-60% (7,203) and >60% (6,183) ranges; 6,897 were missing. |
| 4 | Do approval rates differ by loan type, loan purpose and lien position? | approved; loan_type, loan_purpose, lien_status | Percent approved and count of decided applications in each group (category by category) | Bar chart of approval rate with the count on each bar | Yes i believe approval rates will differ by loan type, purpose, and position. | Approval rates differed as expected. By loan type: VA 85.5% (6,182), FHA 78.5% (4,256), conventional 73.9% (56,354). By purpose: home purchase 87.5% (26,417) vs other purpose 54.2% (9,558). By lien: first lien 83.2% (40,924) vs subordinate lien 62.7% (25,891). |
| 5 | Do interest rates differ by loan type, loan purpose and lien position? | interest_rate; loan_type, loan_purpose, lien_status | Count, mean, median and quartiles of interest rate in each group (number by category) | Box plot | Yes I believe interest rate will also differ by these factors. | Interest rates differed as expected. Median by loan type: conventional 7.25% (38,538), FHA 6.2% (3,160), VA 5.99% (4,955). By purpose: refinancing 6.25% (6,322) and home purchase 6.625% (21,826) vs other purpose 9.0% (4,557). By lien: first lien 6.624% (31,877) vs subordinate lien 8.75% (14,791). |
| 6 | How does interest rate move with loan amount? | interest_rate, loan_amount | Correlation (with row count); count and median rate in each loan-amount quintile (number by number) | Scatter plot with a smoother, loan amount on a log scale | I think that there will be a u shaped relationship between interest rate and loan amount meaning that loan amounts in the middle get the best rates. | The median rate fell from 8.75% in the smallest fifth of loans (10,553) to 6.5% in the fourth fifth (9,169), then rose slightly to 6.625% in the largest fifth (9,305). This is only a small U shape compared with my expectation; the biggest gap is between small loans and the rest. The correlation was -0.016 with loan amount and -0.487 with its log (46,668 loans). |
| 7 | How does interest rate move with debt-to-income ratio? | interest_rate, dti_num, debt_to_income_ratio | Correlation with dti_num (with row count); count and median rate in each debt-to-income category (number by number) | Box plot by debt-to-income category | I think there will be a slightly positive relationship between debt-to-income and interest rates. | The correlation between interest rate and debt-to-income was -0.035 (42,228 loans), close to zero rather than the slightly positive relationship I expected. Median rates stayed between 6.99% and 7.05% for every value from 36 to 49. |
| 8 | How does the approval rate change across debt-to-income categories and loan-amount quintiles? | approved, debt_to_income_ratio, loan_amount | Percent approved and count in each debt-to-income category and in each loan-amount quintile | Line chart of approval rate across ordered categories | I think that in low debt-to-income categories approval rates are moderately stable but in high debt-to-income categories there will be significant difference in approval rates. | Approval stayed between 83.6% and 88.2% from the 20%-<30% range through 49, then fell to 63.2% at 50%-60% (7,203) and 15.2% above 60% (6,183). This matches my expectation of stable rates at lower debt-to-income and big differences at higher. The <20% range was 67.0% (2,449). By loan amount, approval rose from 61.2% in the smallest fifth (13,728) to 86.3% in the largest (13,159). |
| 9 | Does the pattern between debt-to-income and approval hold within each loan type, or only overall? | approved, debt_to_income_ratio, loan_type | Percent approved and count for each debt-to-income category within each loan type; groups under 30 rows flagged | Line chart, one line per loan type | I believe it will only hold overall. | The drop above 60% debt-to-income appeared in all three main loan types, not only overall: conventional 8.0% (5,208), FHA 13.7% (204), VA 63.9% (770). The drop at 50%-60% appeared only for conventional loans: 46.6% (4,136) vs FHA 81.8% (1,410) and VA 89.0% (1,657). This partly differs from my expectation. USDA/FSA groups all had under 30 rows. |
| 10 | Does the pattern between loan amount and interest rate hold within each lien position and loan purpose, or only overall? | interest_rate, loan_amount, lien_status, loan_purpose | Median rate and count for each loan-amount quintile within each lien position, and within each loan purpose; groups under 30 rows flagged | Small multiples (one panel per lien position or loan purpose) | No the pattern will only hold overall. | The pattern held only in some groups, as I expected. For first liens the median rate fell from 7.5% in the smallest fifth (1,026) to 6.499% in the fourth (9,069); for subordinate liens it stayed between 8.5% and 8.8% in every fifth (9,527 in the smallest, 95 in the largest). Home purchase and refinancing loans followed the overall pattern, and home improvement did not (7.9% to 8.85%). The 4 flagged groups were all "Not applicable" purpose. |
| 11 | Where in the county do approval rates and interest rates differ, by census tract income level? | approved, interest_rate, tract_to_msa_income_percentage, census_tract | Percent approved, median rate and counts for each tract income level; number of tracts in each level | Bar chart by tract income level | I believe in low to moderate income areas the rates will differ the most. | Approval rose from 71.0% in low-income tracts (1,920 applications, 52 tracts) to 76.5% in upper-income tracts (27,423, 249 tracts). Median rates were within 0.12 points: 6.875% low (1,240 loans) to 6.99% middle and upper. The difference was in approval more than in rates, unlike my expectation. |
| 12 | Where are values missing or unusual, and do they change the approval and rate results? | approved, interest_rate, dti_num, loan_amount, loan_to_value_ratio, income, property_value, exempt_reporter, ltv_implausible, income_nonpositive, loan_over_10m, complete_case | Count missing per variable among decided applications and among originated loans; approval rate and median rate with and without the rows that are missing a value or carry an unusual-value flag | Bar chart of missing counts; side-by-side bars of results with and without those rows | Missing and unusual entries—such as 1111 exemption codes, NAs on unoriginated applications, binned DTI ranges, etc —occur systematically rather than at random and will heavily distort both approval rates and average interest rates unless properly cleaned and filtered out before analysis. | Interest rate was missing for only 179 of 46,847 originated loans (0.4%); debt-to-income was missing for 6,897 decided applications (10.3%). Complete rows had 77.5% approval (56,042) vs 63.7% for incomplete rows (10,773), against 75.3% overall, so missing values do move the approval rate a little. The median rate barely moved (6.99% complete vs 7.04% incomplete). Small flagged groups differed more: income at or below 0 had 48.9% approval (1,484), and exempt reporters had a 11.25% median rate (17 loans, under 30 rows). |

## Which words of the problem statement each sub-question serves

| # | Kind | Serves these words |
| --- | --- | --- |
| 1 | one variable | "interest rates (percent)"; "how loans are priced" |
| 2 | one variable | "approval rates (% of decided applications)"; "which applications get approved" |
| 3 | one variable | "loan type, loan purpose, lien position, loan amount, and debt-to-income ratio"; "the county's 2024 mortgage applications" |
| 4 | two variables, category by category | "approval rates ... differed by loan type, loan purpose, lien position" |
| 5 | two variables, number by category | "interest rates ... differed by loan type, loan purpose, lien position"; "how loans are priced" |
| 6 | two variables, number by number | "interest rates ... differed by ... loan amount" |
| 7 | two variables, number by number | "interest rates ... differed by ... debt-to-income ratio" |
| 8 | two variables, category by category | "approval rates ... differed by ... loan amount, and debt-to-income ratio"; "approval guidelines" |
| 9 | three variables | "approval rates ... differed by loan type ... and debt-to-income ratio"; "approval guidelines" |
| 10 | three variables | "interest rates ... differed by ... lien position ... loan amount"; "change their pricing" |
| 11 | place | "across the county's 2024 mortgage applications" |
| 12 | missing and unusual values | "approval rates (% of decided applications)" and "interest rates", which both depend on which rows have values |

The correlation matrix (Prompt 6.4) is a separate step and is not one of these sub-questions.

## Check of the answer tables (Prompt 6.2, Verify)

On 2026-12-06 Austin recomputed one cell from each of two tables of his choosing by filtering the processed data in R (readRDS, subset, nrow, mean), outside the exploration script. Both matched:

| Table | Cell | Table value | Austin's recomputation |
| --- | --- | --- | --- |
| output/tables/q02b_approval_share.csv | Approved = 1 | 50,300 of 66,815 decided applications, 75.3% | 50,300 of 66,815, 75.3% |
| output/tables/q09_approval_by_dti_within_loan_type.csv | Conventional, debt-to-income >60% | 417 of 5,208 approved, 8.0% | 417 of 5,208, 8.0% |

## Findings chosen for the figures (Part 6 checkpoint, for Part 7)

Chosen by Austin on 2026-12-07: "use the 6 i think it is important to show a variety of figures and graphs".

| Figure | Sub-question | Finding (numbers from output/tables) | Planned chart form | Variables shown |
| --- | --- | --- | --- | --- |
| 1 | Correlation matrix (Prompt 6.4) | Interest rate with intro rate period −0.56; approval with debt-to-income −0.32 | Heat map (report version: 10 variables, one triangle, after the Prompt 7.3 review; all 31 in corr_heatmap_all) | 10 (31 in the appendix version) |
| 2 | Q9 | Approval above 60% debt-to-income: conventional 8.0% (5,208), FHA 13.7% (204), VA 63.9% (770) | Line chart, one line per loan type | 3 (approved, debt-to-income, loan type) |
| 3 | Q10a | Median rate by loan-amount quintile: first liens 7.5% to 6.499%, subordinate liens 8.5% to 8.8% | Two panels, one per lien position | 3 (interest rate, loan amount, lien position) |
| 4 | Q5 | Median rate: first lien 6.624% (31,877) vs subordinate lien 8.75% (14,791); by loan type 5.99% to 7.25% | Box plot | 2 or 3 (interest rate, lien position, loan type) |
| 5 | Q4 | Approval: home purchase 87.5% (26,417) vs other purpose 54.2% (9,558) | Bar chart | 2 (approved, loan purpose) |
| 6 | Q1 | Median rate 6.99%, middle half 6.25% to 8.2% (46,668 loans) | Histogram | 1 (interest rate) |

