# Validation results (Prompt 5.5)

Made by `scripts/07_validate_data.R` on 2026-12-07. The script only checks the processed data in `data/processed/hmda_clean.rds`; it changes nothing. 15 tests: 15 pass, 0 fail.

| # | Test | Result | Detail |
| --- | --- | --- | --- |
| 1 | Raw file unchanged (SHA-256 matches the provenance record) | PASS | 1d3603da915a3446 |
| 2 | Identifier unique: no identifier exists. Instead: every exact duplicate is flagged in duplicate_row, and nothing else is | PASS | 101 duplicates in raw, 101 flagged |
| 3 | No exact duplicates among rows not flagged as duplicates | PASS | 0 found |
| 4 | Row count equals 92,854 | PASS | 92,854 rows |
| 5 | Column count equals 109 (and the codebook table has one row per column) | PASS | 109 columns; 109 codebook rows |
| 6 | Every numeric variable (32) lies inside its codebook range | PASS | 0 values outside |
| 7 | Every numeric variable has a range in the codebook | PASS | all covered |
| 8 | Every categorical variable (70) takes only its codebook values | PASS | no other values |
| 9 | No category column has a value that failed to match a label (would show as missing) | PASS | none |
| 10 | Wrangling log accounting: raw rows minus rows removed equals processed rows | PASS | 92,854 - 0 = 92,854; processed 92,854; 21 steps logged |
| 11 | Wrangling log covers all 21 plan steps | PASS | 21 distinct steps |
| 12 | approved = 1 for action 1-2, 0 for action 3, missing otherwise | PASS | 1: 50,300, 0: 16,515, missing: 26,039 |
| 13 | originated = 1 exactly for action 1 | PASS | 46,847 originated |
| 14 | complete_case matches its definition | PASS | 56,042 rows flagged |
| 15 | Interest rate is present only where a rate can exist (no rate on denied applications) | PASS | 0 denied rows with a rate |

## History

- First run: 14 pass, 1 fail. Test 5 failed because the test itself subtracted 1 for a header row that its pattern never matched, so it counted 108 codebook rows instead of 109. The data and the codebook were not at fault.
- Austin approved correcting the test (removing the "- 1"). Nothing else in any test was changed. Second run: results above.
