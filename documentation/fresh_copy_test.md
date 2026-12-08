# Fresh-copy test (Prompt 9.3, 2026-12-08)

**What was done.** A fresh copy of the repository was downloaded from GitHub as a ZIP (branch `claude/project-thread-n8gwpu`, commit pushed 2026-12-08) into a new temporary folder outside the project. Nothing was copied from the working folder. Following only the README, `renv::restore()` installed the 26 recorded packages into the copy's own library (on this computer renv took them from its local cache instead of downloading them), and `run_all.R` was run.

**Result.** All 16 steps ran with no edits, in 41 seconds. The run wrote 120 files. Each was compared byte for byte with the same file in the project folder: 94 are identical, 25 PDF figures differ only in the date stamp written inside every PDF, and 1 file (validation_results.md) differs only in the run date on one line. No file is missing and no output differs in content. 18 other files in the compared folders (documentation the run does not write) are also identical.


**Austin's own run (2026-12-08).** Austin downloaded the ZIP from GitHub's main branch, opened RStudio without the project file, used `setwd()`, ran `renv::restore()` and chose to activate the project. Because that R session was not yet using the project's library, renv installed only the 2 packages whose versions differed from his own (systemfonts, textshaping), and `run_all.R` stopped at step 01 with "there is no package called 'data.table'". Step 00 had reported that it "could not reach the publisher", but the real cause was the same missing package (digest). After Session > Restart R, `renv::restore()` and `source("run_all.R")`, all 16 steps ran in 42 seconds and wrote 120 files. Fixes made: `run_all.R` now checks the project library first and runs `renv::restore()` itself if anything is missing (tested by repeating Austin's steps on a copy, which then ran all 16 steps with every output matching); step 00 is now skipped only when the error really is a network error; and the README asks readers to open the `.Rproj` file, or to restart R if they used `setwd()`.
| Output file | Fresh copy matches? |
| --- | --- |
| data/processed/hmda_clean_preview.csv | Identical |
| data/processed/hmda_clean.csv | Identical |
| data/processed/hmda_clean.rds | Identical |
| data/processed/hmda_model.rds | Identical |
| documentation/cleaning_report.csv | Identical |
| documentation/code_labels.csv | Identical |
| documentation/codebook_ranges.csv | Identical |
| documentation/codebook.md | Identical |
| documentation/data_audit.md | Identical |
| documentation/validation_results.md | Same except the run date (1 line) |
| output/figures/corr_heatmap_all.pdf | Same except the date stamp inside the PDF |
| output/figures/corr_heatmap_all.png | Identical |
| output/figures/corr_heatmap.pdf | Same except the date stamp inside the PDF |
| output/figures/corr_heatmap.png | Identical |
| output/figures/fig_denial_reasons.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_denial_reasons.png | Identical |
| output/figures/fig_model_approval_pred_prob.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_model_approval_pred_prob.png | Identical |
| output/figures/fig_model_rate_pred_vs_actual.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_model_rate_pred_vs_actual.png | Identical |
| output/figures/fig_model_rate_residuals.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_model_rate_residuals.png | Identical |
| output/figures/fig_model_rate_sample_errors.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_model_rate_sample_errors.png | Identical |
| output/figures/fig_q01_interest_rate_distribution.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q01_interest_rate_distribution.png | Identical |
| output/figures/fig_q02_approval_share.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q02_approval_share.png | Identical |
| output/figures/fig_q03a_application_mix.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q03a_application_mix.png | Identical |
| output/figures/fig_q03b_loan_amount_distribution.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q03b_loan_amount_distribution.png | Identical |
| output/figures/fig_q03c_dti_distribution.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q03c_dti_distribution.png | Identical |
| output/figures/fig_q04_approval_by_purpose.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q04_approval_by_purpose.png | Identical |
| output/figures/fig_q05_rate_by_loan_type_lien.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q05_rate_by_loan_type_lien.png | Identical |
| output/figures/fig_q06_rate_by_loan_amount.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q06_rate_by_loan_amount.png | Identical |
| output/figures/fig_q07_rate_by_dti.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q07_rate_by_dti.png | Identical |
| output/figures/fig_q08a_approval_by_dti.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q08a_approval_by_dti.png | Identical |
| output/figures/fig_q08b_approval_by_loan_amount.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q08b_approval_by_loan_amount.png | Identical |
| output/figures/fig_q09_approval_by_dti_loan_type.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q09_approval_by_dti_loan_type.png | Identical |
| output/figures/fig_q10a_rate_by_loan_amount_lien.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q10a_rate_by_loan_amount_lien.png | Identical |
| output/figures/fig_q10b_rate_by_loan_amount_within_purpose.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q10b_rate_by_loan_amount_within_purpose.png | Identical |
| output/figures/fig_q11_by_tract_income.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q11_by_tract_income.png | Identical |
| output/figures/fig_q12a_missing_values.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q12a_missing_values.png | Identical |
| output/figures/fig_q12b_results_with_without_missing.pdf | Same except the date stamp inside the PDF |
| output/figures/fig_q12b_results_with_without_missing.png | Identical |
| output/figures/fig00_palette.pdf | Same except the date stamp inside the PDF |
| output/figures/fig00_palette.png | Identical |
| output/palette.json | Identical |
| output/tables/corr_compare_part2.csv | Identical |
| output/tables/corr_matrix.csv | Identical |
| output/tables/corr_pair_counts.csv | Identical |
| output/tables/corr_pairs_02.csv | Identical |
| output/tables/eda_tables.md | Identical |
| output/tables/fig_corr_heatmap_data.csv | Identical |
| output/tables/fig_denial_reasons_data.csv | Identical |
| output/tables/fig_mappings.csv | Identical |
| output/tables/fig_q01_data.csv | Identical |
| output/tables/fig_q02_data.csv | Identical |
| output/tables/fig_q03a_data.csv | Identical |
| output/tables/fig_q03b_data.csv | Identical |
| output/tables/fig_q03c_data.csv | Identical |
| output/tables/fig_q04_data.csv | Identical |
| output/tables/fig_q05_data.csv | Identical |
| output/tables/fig_q06_data.csv | Identical |
| output/tables/fig_q07_data.csv | Identical |
| output/tables/fig_q08a_data.csv | Identical |
| output/tables/fig_q08b_data.csv | Identical |
| output/tables/fig_q09_data.csv | Identical |
| output/tables/fig_q10a_data.csv | Identical |
| output/tables/fig_q10b_data.csv | Identical |
| output/tables/fig_q11_data.csv | Identical |
| output/tables/fig_q12a_data.csv | Identical |
| output/tables/fig_q12b_data.csv | Identical |
| output/tables/model_approval_confusion.csv | Identical |
| output/tables/model_approval_estimates.csv | Identical |
| output/tables/model_candidates_evidence.csv | Identical |
| output/tables/model_candidates_groups.csv | Identical |
| output/tables/model_candidates_pairs.csv | Identical |
| output/tables/model_check_rows.csv | Identical |
| output/tables/model_equations.md | Identical |
| output/tables/model_fit.csv | Identical |
| output/tables/model_rate_estimates.csv | Identical |
| output/tables/model_scenario_case_A_arithmetic.csv | Identical |
| output/tables/model_scenarios.csv | Identical |
| output/tables/palette_cvd_check.csv | Identical |
| output/tables/q01_interest_rate_distribution.csv | Identical |
| output/tables/q02a_action_taken.csv | Identical |
| output/tables/q02b_approval_share.csv | Identical |
| output/tables/q03a_driver_categories.csv | Identical |
| output/tables/q03b_loan_amount_and_dti.csv | Identical |
| output/tables/q04_approval_by_type_purpose_lien.csv | Identical |
| output/tables/q05_rate_by_type_purpose_lien.csv | Identical |
| output/tables/q06a_rate_loan_amount_correlation.csv | Identical |
| output/tables/q06b_rate_by_loan_amount_quintile.csv | Identical |
| output/tables/q07a_rate_dti_correlation.csv | Identical |
| output/tables/q07b_rate_by_dti_category.csv | Identical |
| output/tables/q08a_approval_by_dti_category.csv | Identical |
| output/tables/q08b_approval_by_loan_amount_quintile.csv | Identical |
| output/tables/q09_approval_by_dti_within_loan_type.csv | Identical |
| output/tables/q10a_rate_by_loan_amount_within_lien.csv | Identical |
| output/tables/q10b_rate_by_loan_amount_within_purpose.csv | Identical |
| output/tables/q11_by_tract_income_level.csv | Identical |
| output/tables/q12a_missing_by_variable.csv | Identical |
| output/tables/q12b_results_with_and_without_flagged_rows.csv | Identical |
| output/tables/race_side_look_groups.csv | Identical |
| output/tables/race_side_look_slopes.csv | Identical |
| output/tables/race_side_look.md | Identical |

**Cleanup (2026-12-08).** The temporary test copies were deleted at Austin's request.
