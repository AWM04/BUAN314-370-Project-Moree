# Report text written for sections 5 to 8 and the executive summary

Status: **Drafted by Claude at Austin's request (2026-12-08: "show me drafts on things to fill these areas"); APPROVED by Austin 2026-12-08 as written ("lets go ahead with these i like them. Add and send me another zip file.").** scripts/16_report_tables.R copies each part word for word into report/static/text, so edit the wording here and rerun that script.

Every number below comes from a file in output/tables or from an approved documentation file; the source is named under each part. Every sentence describes an association in 2024 applications. None says that one thing causes another.

## 1. Executive summary (limit 250 words; 243 words)

The credit manager of a San Diego County mortgage lender wants to know how approval rates and interest rates differed across the county's 2024 mortgage applications, and whether both can be estimated when an application is turned in. I used the 2024 Home Mortgage Disclosure Act data for the county: 92,854 application and loan records from 705 lenders.

Three findings stand out. First, 75.3% of decided applications were approved (50,300 of 66,815), and approval fell sharply at high debt-to-income: 63.2% at 50%-60% and 15.2% above 60%. Second, approval differed most by loan purpose, from 87.5% for home purchase to 54.2% for other-purpose loans. Third, the median interest rate was 6.99%, and subordinate-lien loans carried a median of 8.75% against 6.624% for first liens.

The interest-rate model accounts for 51.6% of the variation in rates, with a typical error of 1.13 percentage points. The approval model classifies 82.9% of applications correctly, against 77.5% from always guessing approved, but it calls 8,818 of 12,601 denied applications approved and gives 8.4% of applications a probability above 1. Both models were judged on the rows they were fitted to, and the data have no credit score.

I recommend that the credit manager review the approval guidelines for debt-to-income of 50% and above, review pricing by lien position and loan purpose, use the rate model only as a rough starting quote, and not use the approval model to flag denials until it has been tested on new data.

*Sources: documentation/expected_vs_found.md (Q1, Q2, Q4, Q5, Q8); documentation/data_provenance.md (rows, lenders); documentation/model_interpretation.md (fit, limits).*

## 2. Section 6: Findings and recommendations

**The answer to the descriptive statement.** Approval and interest rates both differed across every driver in the statement, but not equally.

- *Approval.* 75.3% of decided applications were approved (50,300 of 66,815). The largest gap was by loan purpose: 87.5% for home purchase (26,417 applications) against 54.2% for other-purpose loans (9,558). First liens were approved 83.2% of the time (40,924) and subordinate liens 62.7% (25,891). Approval stayed between 83.6% and 88.2% for debt-to-income from 20% up to 49, then fell to 63.2% at 50%-60% (7,203) and 15.2% above 60% (6,183). That drop was not the same in every loan type: above 60%, conventional loans were approved 8.0% of the time (5,208) and VA loans 63.9% (770). Debt-to-income was also the first reason lenders gave for 39.9% of the 16,515 denied applications.
- *Interest rates.* The median rate was 6.99%, and half of originated loans fell between 6.25% and 8.2% (46,668 loans). Lien position went with the largest difference: a median of 8.75% for subordinate liens (14,791) against 6.624% for first liens (31,877). By loan type the medians were 7.25% for conventional, 6.2% for FHA and 5.99% for VA. Smaller loans carried higher rates: the median fell from 8.75% in the smallest fifth of loans to 6.5% in the fourth fifth. Debt-to-income did not move with the rate (correlation -0.035 on 42,228 loans).

**What the models add.** The models put these drivers together and hold the others fixed. In the interest-rate model a subordinate lien goes with a rate 1.38 points higher, an open-end line of credit with 0.70 points higher, and FHA and VA loans with 0.85 and 0.95 points lower than conventional loans. In the approval model each extra point of debt-to-income goes with a 1.14 percentage point lower chance of approval, and every purpose other than home purchase goes with a lower chance, from 10.5 points lower for cash-out refinancing to 24.0 points lower for other-purpose loans. The rate model accounts for 51.6% of the variation in rates. The approval model is weaker: R-squared is 0.174, and it is right 82.9% of the time against 77.5% from always guessing approved.

**What the credit manager should do or look at next.**

1. Review the approval guidelines for debt-to-income of 50% and above. This is where approval changes most, and it changes differently by loan type.
2. Review pricing by lien position and loan purpose, the two drivers that go with the largest rate differences, and compare the lender's own rates with the county medians reported here.
3. Use the interest-rate model as a rough starting quote only. Its typical error is 1.13 percentage points.
4. Do not use the approval model to flag likely denials yet. It calls 8,818 of the 12,601 denied applications approved.
5. Look at the lender's own files for what the public data lack, starting with credit score.

*Sources: documentation/expected_vs_found.md (Q1, Q2, Q4 to Q9); documentation/figure_notes.md (Figure 7); documentation/model_interpretation.md (sections 1 and 2).*

## 3. Section 5: what the three model figures show

**Predicted against actual rate (interest-rate model).** If the model were exact, every loan would sit on the dashed 45-degree line. The loans form two clouds around the line, first liens at lower predicted rates and subordinate liens at higher ones. The model's predictions stay in a narrow band while actual rates spread much more widely above and below it, so the model does not reach the highest or the lowest rates.

**Prediction errors against predicted rate (interest-rate model).** The errors are centered on zero for both lien positions. They are more spread out for subordinate liens than for first liens, so a quoted rate from the model is less reliable for a second-lien loan. The typical error across all 40,715 loans is 1.13 percentage points.

**Predicted probability of approval (approval model).** Most approved applications receive a high predicted probability, well above the 0.5 cutoff. The denied applications are spread across the whole range, and most of them also sit above 0.5, which is why the model calls 8,818 of the 12,601 denied applications approved. The shaded area holds the 4,709 predictions above 1 (466 denied and 4,243 approved), which are not possible probabilities.

*Sources: output/figures/fig_model_rate_pred_vs_actual, fig_model_rate_residuals, fig_model_approval_pred_prob (the counts 466 and 4,243 are printed on the figure); output/tables/model_fit.csv; model_approval_confusion.csv.*

## 4. Section 7: Limitations (added to the two lists already in the report)

**Who is missing.** The data hold only applications reported by lenders that must report under HMDA, for one county and one year, so they say nothing about other places, other years or lenders outside the law's reach. People who never applied are not in the data. The approval rate leaves out the 26,039 rows with no lender decision, such as withdrawn applications and purchased loans. The models use only complete applications (56,042 of the 66,815 decided applications), and the applications left out were approved less often (63.7% against 77.5%), so the models describe a group that is easier to approve than all applicants. USDA and FSA loans are almost absent (23 applications).

**What description cannot establish.** Every result here is a pattern in 2024 applications. The data cannot show why a lender approved or priced a loan as it did, and a difference between two groups may reflect things the data do not contain, such as credit score. Debt-to-income is published in ranges outside 36 to 49, so the number used in the models is an approximation for those applications.

*Sources: documentation/data_provenance.md (Known limits); documentation/expected_vs_found.md (Q2, Q3, Q12); documentation/wrangling_log.md (steps 15 and 21); documentation/model_plan.md (rows each model uses).*

## 5. Section 8: Next steps for BUAN 381

Both models were judged on the same rows they were fitted to. The first step in BUAN 381 would be to test them on applications they have not seen, by setting part of the data aside before fitting or by using the 2025 HMDA data when it is published. Three improvements could then be tested the same way:

1. A model built for yes-or-no outcomes, so that every predicted probability stays between 0 and 1. The linear probability model gave 4,709 predictions above 1.
2. Relationships that are not straight lines. Approval is flat across most debt-to-income values and then falls sharply above 50%, and rates fall with loan amount and then level off. A straight line fits neither well.
3. A different cutoff than 0.5 for calling an application approved, chosen for the purpose of flagging likely denials, since the current one misses 8,818 of 12,601.

*Sources: documentation/model_interpretation.md (sections 2 and 4); documentation/expected_vs_found.md (Q6, Q8).*

## Austin's decision

- 2026-12-08: "lets go ahead with these i like them. Add and send me another zip file." All five parts approved as written and added to the report.
