# Figure notes: what each figure shows

Approved by Austin on 2026-12-07; file paths and "look first at" lines for Figures 1 and 4 updated after the Prompt 7.3 fixes, takeaways unchanged. Written by Claude at Austin's request ("I want to make sure that descriptions of what we learn from these images go along with them"). These notes go beside the figures in the LaTeX report, the slides and the HTML report.

Each note has the one-sentence takeaway (the Part 7 checkpoint asks for one per figure), the numbers behind it with their counts, the comparison the eye should make first, and what the figure cannot show. The numbers come from the tables named in each note. No note says why a pattern exists: these figures describe 2024 applications and cannot show cause.

## Figure 1. Correlation heat map

- **File:** output/figures/corr_heatmap.png / .pdf (scripts/10_figures.R; report version with the two targets and the 8 applicant and loan variables, one triangle). Table: output/tables/fig_corr_heatmap_data.csv. All 31 numeric variables: output/figures/corr_heatmap_all.png (scripts/08_explore.R), table output/tables/corr_matrix.csv.
- **Takeaway:** Among the numeric variables available when an application is turned in, none moves closely with interest rate or approval; the strongest are intro rate period with interest rate (−0.559) and debt-to-income with approval (−0.319).
- **Numbers:** interest rate with intro rate period −0.559 (12,051 originated loans), with loan term −0.291 (45,965), with loan-to-value −0.176 (44,447). Approved with debt-to-income −0.319 (59,918 decided applications), with has co-applicant 0.120 (66,672; in the appendix version only). Rate spread correlates 0.851 with interest rate (41,377) but is recorded after the decision and is never used as a predictor.
- **Look first at:** the first two columns (interest rate and approved) down the rows.
- **Cannot show:** relationships with categories such as lien position or loan purpose (not numeric, so not in the matrix; see Figures 3 to 5), curved relationships, or cause.

## Figure 2 (Q9). Approval by debt-to-income within loan type

- **File:** output/figures/fig_q09_approval_by_dti_loan_type.png / .pdf (scripts/10_figures.R). Table: output/tables/fig_q09_data.csv.
- **Takeaway:** For debt-to-income from 30% through 49%, approval stays between 84.9% and 88.2% for conventional loans and between 85.1% and 93.9% for VA loans (FHA varies more, 71.4% to 90.2%); it then drops sharply above 50% for conventional loans and above 60% for FHA loans, while VA loans stay at 63.9% even above 60%.
- **Numbers:** above 60% debt-to-income: conventional 8.0% approved (5,208 decided applications), FHA 13.7% (204), VA 63.9% (770). At 50%-60%: conventional 46.6% (4,136), FHA 81.8% (1,410), VA 89.0% (1,657). At 49: conventional 88.2% (4,292).
- **Look first at:** the right end of the chart, where the three lines separate.
- **Cannot show:** credit score or other parts of the application that the public data do not contain; the FHA point above 60% rests on 204 applications.

## Figure 3 (Q10a). Interest rate by loan amount, first vs subordinate liens

- **File:** output/figures/fig_q10a_rate_by_loan_amount_lien.png / .pdf. Table: output/tables/fig_q10a_data.csv.
- **Takeaway:** For first liens the median rate is highest for the smallest loans and levels off above $375K; for subordinate liens it stays between 8.5% and 8.8% at every loan size, so the gap between the two widens as loans get larger.
- **Numbers:** first lien median 7.5% for $15K-$155K (1,026 loans) to 6.499% for $605K-$815K (9,069). Subordinate lien 8.775% for $15K-$155K (9,527) to 8.5% over $815K (95). Gap about 1.3 points for the smallest loans, about 2.3 points at $605K-$815K.
- **Look first at:** the vertical distance between the two lines at each loan size.
- **Cannot show:** why rates differ; subordinate liens above $605K are few (100 and 95 loans).

## Figure 4 (Q5). Interest rate by loan type and lien position

- **Title (after the Prompt 7.3 review):** "VA and FHA loans carry lower rates than conventional loans".

- **File:** output/figures/fig_q05_rate_by_loan_type_lien.png / .pdf. Table: output/tables/fig_q05_data.csv.
- **Takeaway:** Conventional subordinate-lien loans have a median rate of 8.75%, about 2 points above conventional first liens (6.75%), and FHA and VA first liens are lower still (6.2% and 5.99%).
- **Numbers:** medians: conventional first lien 6.75% (23,757 loans), conventional subordinate lien 8.75% (14,781), FHA first lien 6.2% (3,160), VA first lien 5.99% (4,955). FHA and VA have no subordinate-lien loans in the data.
- **Look first at:** the medians of the first-lien boxes from left to right (conventional, FHA, VA), then the conventional subordinate box beside its first-lien box.
- **Cannot show:** differences in borrowers between loan types; USDA/FSA (15 loans) is not drawn.

## Figure 5 (Q4). Approval rate by loan purpose

- **File:** output/figures/fig_q04_approval_by_purpose.png / .pdf. Table: output/tables/fig_q04_data.csv.
- **Takeaway:** Home purchase applications have the highest approval rate (87.5%) and other-purpose applications the lowest (54.2%), a gap of 33 points.
- **Numbers:** home purchase 87.5% (26,417 decided applications), refinancing 78.4% (8,793), cash-out refinancing 71.7% (11,266), home improvement 65.1% (10,723), other purpose 54.2% (9,558). "Not applicable" 82.8% rests on only 58 applications.
- **Look first at:** the top bar against the bottom bar.
- **Cannot show:** whether the gap remains for applications with the same debt-to-income or lien position.

## Figure 6 (Q1). Distribution of interest rates

- **File:** output/figures/fig_q01_interest_rate_distribution.png / .pdf. Table: output/tables/fig_q01_data.csv.
- **Takeaway:** Half of originated loans carry rates between 6.25% and 8.2% around a median of 6.99%, with a long tail of higher rates reaching 17.125%.
- **Numbers:** 46,668 originated loans with a rate; 25th percentile 6.25%, median 6.99%, 75th percentile 8.2%; minimum 1%, maximum 17.125%; 45,671 loans (97.9%) between 4% and 12%.
- **Look first at:** the tall cluster between 5.5% and 8% and the smaller hump near 9% to 10%.
- **Cannot show:** which loans sit in the tail (see Figures 3 and 4 for lien position and loan type).

## Figure 7 (Q8, Q9). Reasons given for denied applications

*Added 2026-12-07 at Austin's request ("lets add one so it is all the same"); approved by Austin on 2026-12-07 ("i approve").*

- **File:** output/figures/fig_denial_reasons.png / .pdf (scripts/10_figures.R). Table: output/tables/fig_denial_reasons_data.csv. Interactive version: the denial reasons view in the HTML report (trial 9).
- **Takeaway:** Debt-to-income is the first reason lenders gave for 39.9% of denied applications, more than twice as often as the next reason, an incomplete application (16.3%).
- **Numbers:** 16,515 denied applications. First reason: debt-to-income 6,589 (39.9%), credit application incomplete 2,691 (16.3%), credit history 2,228 (13.5%), collateral 2,052 (12.4%), other 1,813 (11.0%), unverifiable information 559 (3.4%), insufficient cash 471 (2.9%), employment history 100 (0.6%), Exempt 8, mortgage insurance denied 4. Counting any of the four reasons listed: debt-to-income 7,183 (43.5%), credit application incomplete 2,898 (17.5%), credit history 2,835 (17.2%), collateral 2,598 (15.7%). 3,069 denied applications (18.6%) list more than one reason. Of the 5,246 denied applications with debt-to-income above 60%, 3,856 (73.5%) give debt-to-income as the first reason.
- **Look first at:** the top bar against the second bar.
- **Cannot show:** why an application was denied beyond the code the lender reported. Denial reasons are recorded at the decision, so they are described here and are never used as predictors. Approved applications have no reason, so this figure says nothing about them.

