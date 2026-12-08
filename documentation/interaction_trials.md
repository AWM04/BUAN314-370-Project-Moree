# Interaction trials (Prompt 7.4)

Run 2026-12-07. Quick plotly versions in R, made by scratch/interaction_trials/trials.R. The trials themselves stay in the scratch folder, which git ignores, because they are not deliverables. They read only the saved figure tables in output/tables, plus the processed file for the histogram bins. The final HTML report will rebuild the chosen views in its own CSS and JavaScript, with no plotly and no libraries loaded from the web.

| Trial | Interaction tried | What it lets a reader learn that the static figure does not | A question from the exploration plan it answers faster | Worth building? |
| --- | --- | --- | --- | --- |
| 1. Figure 2, approval by debt-to-income and loan type | Hover shows the approval % with the counts behind it; clicking a loan type in the legend hides or shows its line | Between 36 and 49 the three lines cross and cover each other. Turning one type off lets the reader follow another line, and hovering shows how many applications each point rests on, for example FHA below 20% rests on 35. | Q9, whether the pattern holds within each loan type: the reader can isolate one type at a time and see its counts. | Yes |
| 2. Figure 6, interest-rate histogram | Drag to zoom into a range; hover for the count in each 0.25-point bar | In the static figure the bars above 12% and the 105 loans at 1.0% look flat next to the 4,000-loan peak. Zooming makes the tail readable bar by bar. | Q1, whether there are unusual values: zooming shows the size of each tail bar directly. | Yes |
| 3. Figure 1, correlation heat map | Hover shows both variable names, the correlation and the rows behind the cell | The number of rows behind each cell (1,291 to 90,804), which the static figure gives only as a range in its caption. | None of the 12 sub-questions; it serves the correlation step (Prompt 6.4). | Maybe. The correlations themselves are already printed in the cells. |
| 4. Figure 3, rate by loan amount and lien | Hover for n and the middle half; click the legend to hide a lien | Little. Since the Prompt 7.3 fixes, the static figure already prints n on every point, and the two lines do not overlap. | Q10a is answered as fast by the static figure. | No. It could be shown as well without interaction. |

## Second round (Austin, 2026-12-07: "i like those lets do it")

Austin found that the first four trials showed little that the static figures did not. Each of them draws only 10 to 60 summary points. So four views were tried that hold more than one static picture can. They are made by scratch/interaction_trials/trials2.R. The sample for trials 7 and 8 uses a fixed seed (314). The numbers in the explorer were spot-checked against the Part 6 tables: all applications 50,300 of 66,815 approved; conventional 73.9% (56,354) with a median rate of 7.25%; VA 85.5% (6,182) with 5.99%. The click and select actions could not be tested here, because no browser could open local files, so Austin is the first to try them.

| Trial | Interaction tried | What it lets a reader learn that the static figures do not | A question from the exploration plan it answers faster | Worth building? |
| --- | --- | --- | --- | --- |
| 5. Explorer | Three menus (loan type, loan purpose, lien position) redraw the approval-by-debt-to-income line and update a table: decided applications, approved, approval rate, originated loans with a rate, median rate. Points under 30 applications are hidden. | Any of the 84 combinations, for example subordinate-lien home-improvement loans, with their counts. Static figures can show only a few of these before they become unreadable. | Q9, and Q4 and Q8 for any chosen group: one menu change replaces a separate table lookup. | Yes. This is the report's explorer: three controls change a chart and a summary table. |
| 6. Switchable rate chart | Buttons split the median-rate-by-loan-amount chart by lien position, loan purpose or loan type. Hover gives n. | The three splits side by side in one view, on the same axis. Today they need Figure 3, Q6 and Q10b, and there is no figure split by loan type. | Q10, whether the pattern holds within each lien position and purpose: one click switches between the two. | Yes |
| 7. Loan-level scatter (5,000 sampled loans) | Drag to zoom; hover shows one loan's type, purpose, lien, amount, rate and debt-to-income; click the legend to hide a lien | The spread of individual loans behind the medians, including the two bands formed by first and subordinate liens. The sample shows 5,000 of 46,668 loans, so single rare loans may be missing. | Q6, how the rate moves with loan amount: the shape and spread show at once. | Yes |
| 8. Heat map with click-through | Clicking a heat-map cell draws the scatter for that pair of variables, using the same 5,000 loans | The shape behind a correlation number, such as whether the pattern is curved or driven by a few loans. A single r value cannot show this. | Q6 and Q7 (rate against loan amount and against debt-to-income): one click each. | Optional. It is the most work to build. |

**Decision (Austin, 2026-12-07):** "i don't like the loan scatte". Trial 7, the loan-level scatter, is dropped and will not be built in the HTML report. Trial 8 uses the same 5,000 sampled loans for its click-through scatter, so it is still open for Austin to keep or drop.

**Decision (Austin, 2026-12-07):** "for the explorer there is no usda/fsa so we should remove it". USDA/FSA is left out of the explorer's loan-type menu. It has 23 decided applications, and every debt-to-income point is under 30. Those 23 applications still count in "All". The menu now offers All, Conventional, FHA and VA, which leaves 4 × 7 × 3 = 84 combinations, each choice counted with "All".

## Replacement for trial 7 (Austin, 2026-12-07: "lets do the denial reasons breakdown")

Austin kept trial 8 (heat map with click-through) and chose the denial reasons breakdown from four options to replace the loan scatter.

| Trial | What the reader can do | What it shows that a still image cannot | Question it helps answer | Worth building in the HTML report? |
| --- | --- | --- | --- | --- |
| 9. Denial reasons breakdown (scratch/interaction_trials/trial9_denial_reasons.html, built by trials3.R) | Pick a loan type (All, Conventional, FHA, VA), a debt-to-income group (All, <20%, 20%-<30%, 30%-<36%, 36%-49%, 50%-60%, >60%, Not reported) and whether to count the first reason or any of the four reasons listed. Hover for the count and share. | The mix of reasons for any of 32 slices of the 16,515 denied applications, with the count and share on every bar. Bars are hidden when a slice has fewer than 30 denied applications. | Q8 and Q9 (why approval falls at high debt-to-income) as a description of the reasons lenders recorded. | Yes (Austin, 2026-12-07: "okAY I LIKE THIS") |

Notes:
- Denied applications are those with approved = 0 (action_taken 3): 16,515. With all choices on "All", first reasons sum to 16,515 (Debt-to-income ratio 6,589, 39.9%).
- Spot check: VA with debt-to-income >60% has 278 denied applications; 204 (73.4%) list debt-to-income among their reasons.
- Denial reasons are recorded at the decision and are never used as a predictor. This view only describes them.
- The 36%-49% group and the "Not reported" group are display groups for the menu only; the data are not changed.
- USDA/FSA (5 denied applications) is left out of the loan-type menu, as in the explorer, and is counted in "All".

**Views chosen for the HTML report (Austin, 2026-12-07):** trial 5 (explorer), trial 6 (switchable rate chart), trial 8 (heat map with click-through) and trial 9 (denial reasons breakdown). Trial 7 (loan scatter) is dropped.

**Counting toward the course rule (Austin, 2026-12-07: "no we can add i already have so many it is fine"):** no static denial-reasons figure is added to the report, because the report already has many figures. The three interactive report figures counted toward the rule are Figure 1 (heat map with click-through, trial 8), Figure 3 (switchable rate chart, trial 6) and Figure 2 (hover for counts and click to hide a loan type, trial 1), plus the explorer (trial 5). The denial reasons view (trial 9) is kept as an extra view in the HTML page.

**Correction (Austin, 2026-12-07: "no i want a new static"):** the note above misread Austin's previous message. A static denial-reasons figure is added to the report: Figure 7, fig_denial_reasons, made by scripts/10_figures.R (16,515 denied applications, each counted under its first reason). The interactive denial reasons view (trial 9) is its HTML version, so it counts as an interactive report figure alongside Figure 1 (trial 8) and Figure 3 (trial 6), plus the explorer (trial 5). Figure 2 can still get hover in the HTML page.

