# Figure review (Prompt 7.3)

2026-12-07. Each saved PNG in output/figures was reviewed against the course's figure standards and its four mapping questions. Nothing has been changed yet. Austin picks the fixes, and the old and new versions are then shown side by side.

Numbers come from the figure data tables in output/tables (fig_*_data.csv) and from data/processed/hmda_clean.rds.

Problem codes (H1, D1 and so on) are used to pick fixes.

**Fixes chosen (Austin, 2026-12-07, "your pick"):** H1, H2, D1, R1, L1, B1. Done in the same pass because they came with those: H3 and H4 (the new heat map), R2, R3 and R5 (the Figure 6 labels and axis), R4 as a caption note only (no rows removed), B2 (counts under each loan type). Not changed: D2, D3, D4, L2, B3, B4, P1, P2, P3, H5 (H5 is solved by leaving those variables out of the report heat map). Before images: scratch/fig_before (not in git); side-by-side page: scratch/figures_before_after.html.

---

## Figure 1. Correlation heat map (corr_heatmap.png, scripts/08_explore.R)

**Four questions**

1. **Axes:** the same 31 numeric variables run along both axes. This is correct for a correlation matrix. The order is grouped and meaningful: the two targets, then applicant and loan variables, post-decision variables, census-tract variables and the 0/1 flags.
2. **Color, size and shape:** color carries the correlation on a diverging blue–white–red scale from -1 to 1. Gray means n/a. Size and shape are not used.
3. **Panels or overlay:** a single panel, which is right for a matrix.
4. **Variable types:** correlation is a number from -1 to 1, so a continuous diverging scale fits. The 0/1 flags are numbers here, so including them is valid.

**Problems, most serious first**

| # | Problem | What the reader would misread or miss |
|---|---|---|
| H1 | The text is too small. With 961 cells at 6.5 inches wide, the numbers print at about 4 points in the report and are unreadable on a slide. | The reader cannot read any value and sees only blocks of color. |
| H2 | The title names the variables and states no finding. | The reader is not told what to look for. The strongest pairs that matter for the targets are interest rate with intro rate period (-0.56), interest rate with loan term (-0.29), and approved with debt-to-income ratio (-0.32). |
| H3 | Every value appears twice, once above and once below the diagonal. | This doubles the clutter. Showing one triangle halves the ink without losing any information. |
| H4 | Its style differs from the other five figures: the title is not bold, and the caption lacks the "2024 HMDA loan-level data, San Diego County (FFIEC/CFPB)" source line. | It looks like it comes from a different report, which breaks the "one style" standard. |
| H5 | The strongest red cells are post-decision variables, such as rate spread with interest rate (0.85) and points and fees with origination charges (0.89), and the 0/1 flag block at the bottom right. | The eye goes to pairs that can never be used as predictors. The asterisk explains this, but only in small print. |

**A different chart form?** The course requires a heat map, so it stays. A smaller heat map would make the intended comparison (what moves with the two targets) easier. One option keeps only the 11 applicant and loan variables plus the two targets, and lists the post-decision, tract and flag rows in a table instead. Another option is a two-column heat map of each variable against interest rate and against approved.

---

## Figure 2. Approval by debt-to-income and loan type (fig_q09_approval_by_dti_loan_type.png)

**Four questions**

1. **Axes:** the outcome (approval %) is on the y axis. The ordered debt-to-income categories are on the x axis, in order. This is correct.
2. **Color, size and shape:** color carries loan type, with 3 categories in the project palette. Size and shape are not used. Readable at a glance.
3. **Panels or overlay:** overlay. This is right because the reader must compare the three loan types on the same scale. In the 36–49 range the lines cross and sit on top of each other, but that sameness is part of the finding.
4. **Variable types:** debt-to-income is an ordered category, kept in order. Loan type is unordered and shown as color. Approval % is a number. All are respected.

**Problems, most serious first**

| # | Problem | What the reader would misread or miss |
|---|---|---|
| D1 | The title does not match the figure or the approved notes. Conventional approval already falls at 50–60% (46.6%, n = 4,136), not only above 60%. VA does fall above 60% (63.9%, n = 770), so "but not for VA" overstates it. | The reader takes away the wrong cut-off for conventional loans and thinks VA is unaffected. |
| D2 | The categories have unequal widths but are drawn equally spaced. "<20", "20-29", "50-60" and ">60" are ranges, while 36 to 49 are single values. The connecting lines suggest an even, continuous scale. | The drop looks like a sudden cliff between 49 and 50-60. In fact the 50-60 point covers 10 points of debt-to-income. |
| D3 | Point sizes are not shown. FHA at <20% has 35 applications and FHA at 38 has 39, while conventional at >60% has 5,208. | The small FHA groups make jumpy points, such as 40% at <20% and 71.4% at 39, which look as reliable as the large ones. |
| D4 | The caption phrase "any group under 30 rows (23 rows)" is unclear. | The reader can't tell whether 23 groups or 23 applications were left out. |

**A different chart form?** No. Lines over an ordered category with color for loan type fit this comparison. Small panels (one per loan type) would make the lines easier to separate but harder to compare at the same debt-to-income level.

---

## Figure 3. Rate by loan amount and lien (fig_q10a_rate_by_loan_amount_lien.png)

**Four questions**

1. **Axes:** the outcome (interest rate) is on the y axis. The ordered loan-amount quintiles are on the x axis, small to large. This is correct.
2. **Color, size and shape:** color carries lien position (2 categories). Size and shape are not used.
3. **Panels or overlay:** overlay, as you asked. This is right because the gap between liens on the same scale is the point. The dodge keeps the bars from hiding each other.
4. **Variable types:** loan amount is a number cut into quintiles. The cut points are meaningful (equal-sized groups) and are labeled. Lien position is unordered and shown as color. All are respected.

**Problems, most serious first**

| # | Problem | What the reader would misread or miss |
|---|---|---|
| L1 | The quintiles are equal-sized only overall, not within each lien. Subordinate liens have 9,527 loans in the smallest group but only 100 and 95 in the top two. First liens have only 1,026 in the smallest group. The axis title says "five equal-sized groups". | The reader assumes every point rests on about 9,000 loans. The subordinate points at the right rest on fewer than 100 each. |
| L2 | The y axis starts at 6%, not 0. This is acceptable for rates, but it makes the first-lien drop (7.5% to 6.5%) look large. | Minor. The reader could overstate the size of the first-lien drop. |

**A different chart form?** No. Points with ranges over an ordered category suit this comparison.

---

## Figure 4. Rate by loan type and lien (fig_q05_rate_by_loan_type_lien.png)

**Four questions**

1. **Axes:** the outcome (interest rate) is on the y axis. Loan type is on the x axis. Loan type is unordered and is in the palette's order (Conventional, FHA, VA), not sorted by rate.
2. **Color, size and shape:** fill carries lien position. Size and shape are not used.
3. **Panels or overlay:** the liens are side by side within each loan type. This works, but only conventional loans have both liens.
4. **Variable types:** both categories are shown as categories, and rate is a number shown as boxes. Respected.

**Problems, most serious first**

| # | Problem | What the reader would misread or miss |
|---|---|---|
| B1 | The title is about liens, but the lien comparison exists only for conventional loans (first 6.75%, n = 23,757; subordinate 8.75%, n = 14,781). The rest of the figure shows a different finding, the loan-type differences (FHA 6.20%, n = 3,160; VA 5.99%, n = 4,955). That finding is also not in the title. Figure 3 already shows the lien gap. | The reader sees two findings with only one named. Figures 3 and 4 repeat the lien message, and the loan-type gap goes unremarked. |
| B2 | No group sizes are shown. | The reader cannot tell that FHA and VA rest on far fewer loans than conventional. |
| B3 | Hidden outliers and a y axis that stops at 14%. The highest rates, up to 17.125%, are not drawn. This is stated in the caption only. | The reader may think no loan is above 13%. |
| B4 | The FHA and VA boxes stand alone in a gap meant for two boxes. | The reader may think subordinate data for FHA and VA were dropped. The subtitle explains this, but the eye sees a gap. |

**A different chart form?** Yes, possibly. One option is four boxes in one row, labeled "Conventional, first lien", "Conventional, subordinate", "FHA (first lien)" and "VA (first lien)", sorted by median rate. That shows both findings with no empty gaps. The other option keeps the form and retitles it around loan type, for example "VA and FHA loans carry lower rates than conventional loans; conventional subordinate liens are highest". Either way, Figures 3 and 4 would not repeat the same message.

---

## Figure 5. Approval by loan purpose (fig_q04_approval_by_purpose.png)

**Four questions**

1. **Axes:** the outcome (approval %) is on the horizontal axis and the categories on the vertical axis. Horizontal bars suit long category names. The bars are sorted by approval %, which is a meaningful order for an unordered category. The bars start at 0.
2. **Color, size and shape:** color repeats the loan-purpose axis. It adds no new variable, but it keeps each purpose's color the same as in the HTML report.
3. **Panels or overlay:** one panel, which is right.
4. **Variable types:** respected.

**Problems, most serious first**

| # | Problem | What the reader would misread or miss |
|---|---|---|
| P1 | "Not applicable" rests on only 58 applications but sits second, at full visual weight. | The reader treats it as a real purpose with a reliable rate. Option: move it to the bottom and draw it in gray, or drop it from the figure and say so in the caption. |
| P2 | There is no reference line for the overall approval rate (75.3%, 50,300 of 66,815). | The reader cannot see at a glance which purposes are above or below the norm. |
| P3 | Six colors carry no information beyond the axis labels, and the standard says "color carries meaning". | Minor. The colors may look like decoration. Option: use one neutral color here and keep the purpose colors for figures where purpose is the color variable. |

**A different chart form?** No. Sorted bars are the clearest form for this comparison.

---

## Figure 6. Interest-rate distribution (fig_q01_interest_rate_distribution.png)

**Four questions**

1. **Axes:** interest rate (a continuous number) is on the x axis and the count of loans on the y axis. This is right for a histogram.
2. **Color, size and shape:** one neutral color. The lines mark the quartiles. Nothing extra is used.
3. **Panels or overlay:** one panel, which is right.
4. **Variable types:** rate is continuous and drawn with 0.25-point bins. Respected.

**Problems, most serious first**

| # | Problem | What the reader would misread or miss |
|---|---|---|
| R1 | The title says "Most" loans are between 6.25% and 8.2%. That range is the middle half, exactly 50%. | The reader thinks more than half of loans fall there. Suggested title: "The middle half of originated loans carry rates between 6.25% and 8.2%". |
| R2 | The "Median 6.99%" label runs across the dashed 75th-percentile line, and the "25th pct" label box covers the top of the bar at 6.25%. | The labels look tangled, and part of a bar is hidden. |
| R3 | The "18%" label at the right end of the x axis is cut off, and the axis runs past the maximum (17.125%) into empty space. | It looks unfinished. |
| R4 | The spike at 1% is unexplained. It is 105 loans at exactly 1.0%, against none between 1.5% and 2%. | The reader may think it is a drawing error or a real group of cheap loans. Option: a short caption note saying 105 loans report exactly 1.0%. Removing them would need your approval as a data step. |
| R5 | The abbreviation "pct" is used. | Minor. It should be written as "percentile". |

**A different chart form?** No. A histogram is the right form for one distribution.
