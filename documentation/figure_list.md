# Figure list

Recorded 2026-12-07. Austin's decision: "For now lets just mark them and when we use oveerleaf to create the full report i want it to group similar grpahs together and let it choose the best way to do that".

So no figure is placed in the main report or an appendix yet. Each figure is tagged with a topic group below. When the LaTeX report is built in Overleaf, figures in the same group are placed together, and the layout is chosen then (for example side by side, or as one figure with sub-panels). The same decision will set which figures the HTML report must rebuild.

- **Set:**
  - "Report figure" means one of the six figures chosen at the Part 6 checkpoint, with notes in documentation/figure_notes.md.
  - "Question figure" means one of the figures added for the remaining Part 6 questions. Its comparison with Austin's expectation is in documentation/expected_vs_found.md.
- **Files:** every figure is saved in output/figures as PNG and PDF.

| Group | Figure file | Question | Set | Script |
| --- | --- | --- | --- | --- |
| A. The data: who applied and what happened | fig_q02_approval_share | Q2 | Question figure | scripts/11_question_figures.R |
| A. The data: who applied and what happened | fig_q03a_application_mix | Q3 | Question figure | scripts/11_question_figures.R |
| A. The data: who applied and what happened | fig_q03b_loan_amount_distribution | Q3 | Question figure | scripts/11_question_figures.R |
| A. The data: who applied and what happened | fig_q03c_dti_distribution | Q3 | Question figure | scripts/11_question_figures.R |
| B. Interest rates: how loans are priced | fig_q01_interest_rate_distribution (Figure 6) | Q1 | Report figure | scripts/10_figures.R |
| B. Interest rates: how loans are priced | fig_q05_rate_by_loan_type_lien (Figure 4) | Q5 | Report figure | scripts/10_figures.R |
| B. Interest rates: how loans are priced | fig_q06_rate_by_loan_amount | Q6 | Question figure | scripts/11_question_figures.R |
| B. Interest rates: how loans are priced | fig_q10a_rate_by_loan_amount_lien (Figure 3) | Q10 | Report figure | scripts/10_figures.R |
| B. Interest rates: how loans are priced | fig_q10b_rate_by_loan_amount_within_purpose | Q10 | Question figure | scripts/11_question_figures.R |
| B. Interest rates: how loans are priced | fig_q07_rate_by_dti | Q7 | Question figure | scripts/11_question_figures.R |
| C. Approval: which applications get approved | fig_q04_approval_by_purpose (Figure 5) | Q4 | Report figure | scripts/10_figures.R |
| C. Approval: which applications get approved | fig_q08a_approval_by_dti | Q8 | Question figure | scripts/11_question_figures.R |
| C. Approval: which applications get approved | fig_q09_approval_by_dti_loan_type (Figure 2) | Q9 | Report figure | scripts/10_figures.R |
| C. Approval: which applications get approved | fig_q08b_approval_by_loan_amount | Q8 | Question figure | scripts/11_question_figures.R |
| C. Approval: which applications get approved | fig_denial_reasons (Figure 7; added 2026-12-07, Austin: "no i want a new static") | Q8, Q9 | Report figure | scripts/10_figures.R |
| D. Place: census tract income level | fig_q11_by_tract_income | Q11 | Question figure | scripts/11_question_figures.R |
| E. Relationships among the numeric variables | corr_heatmap (Figure 1) | Prompt 6.4 | Report figure | scripts/10_figures.R |
| E. Relationships among the numeric variables | corr_heatmap_all (all 31 variables) | Prompt 6.4 | Full version | scripts/08_explore.R |
| F. Data quality: missing and unusual values | fig_q12a_missing_values | Q12 | Question figure | scripts/11_question_figures.R |
| F. Data quality: missing and unusual values | fig_q12b_results_with_without_missing | Q12 | Question figure | scripts/11_question_figures.R |

fig00_palette shows the project colors. It is a style reference, not a report figure.

## Part 8 model outputs (added 2026-12-07)

| Group | Figure or table file | Course item | Set | Script |
| --- | --- | --- | --- | --- |
| G. Predictive models | fig_model_rate_pred_vs_actual | Prompt 8.2 | Model figure (required) | scripts/14_models.R |
| G. Predictive models | fig_model_rate_residuals | Prompt 8.2 | Model figure (required) | scripts/14_models.R |
| G. Predictive models | fig_model_rate_sample_errors | Prompt 8.2 | Model figure (companion, 200-loan sample) | scripts/14_models.R |
| G. Predictive models | fig_model_approval_pred_prob | Prompt 8.3 | Model figure (required) | scripts/14_models.R |
| G. Predictive models | model_scenarios.csv (table) | Prompt 8.4 | Model table | scripts/14_models.R |
| H. Side look: applicant race | race_side_look.md (tables) | none (Austin's choice) | Side look, with disclosure | scripts/15_race_side_look.R |

Decided 2026-12-07 (Austin: "awesome i would like to include this just as a unique look"): the race side look goes in the report as its own clearly labelled side section, separate from the predictive models, with the race disclosure from documentation/proposal.md and the note that race is not in the final models. No wording may suggest a cause.

