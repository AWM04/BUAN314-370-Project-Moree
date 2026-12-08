# Side look at applicant race (scripts/15_race_side_look.R)

*Disclosure: this side look uses applicant race (derived_race) under an instructor-approved exception (it scores below the 0.1 rule) to describe patterns in public data for a course project. It is not a lending tool. U.S. fair-lending law prohibits lenders from using race in credit decisions, and any differences shown are associations that may reflect variables the data do not contain, such as credit score.*

Not part of the final models: Austin excluded race from the approval model on 2026-12-07. Rows are the model rows (complete_case = 1).

## 1. Each group as it is (nothing held fixed)

| Race group | Decided applications | Approved | % approved | Originated loans | Mean interest rate (%) |
| --- | --- | --- | --- | --- | --- |
| White | 30,791 | 24,023 | 78.0 | 22,681 | 7.446 |
| Race Not Available | 12,679 | 9,618 | 75.9 | 8,918 | 7.424 |
| Asian | 7,399 | 5,790 | 78.3 | 5,461 | 7.201 |
| Joint | 2,532 | 2,123 | 83.8 | 2,027 | 7.174 |
| Black or African American | 1,637 | 1,149 | 70.2 | 1,062 | 7.522 |
| American Indian or Alaska Native | 445 | 317 | 71.2 | 294 | 7.805 |
| Native Hawaiian or Other Pacific Islander | 238 | 171 | 71.8 | 155 | 7.655 |
| 2 or more minority races | 189 | 123 | 65.1 | 113 | 7.753 |
| Free Form Text Only | 9 | 4 | 44.4 | 4 | 7.851 |

## 2. Race added to each final model (other predictors held fixed; compared with White)

Rate model: R-squared 0.5162 without race, 0.5174 with race (40,715 loans). Approval model: R-squared 0.1744 without race, 0.1751 with race (55,919 applications).

| Race group | Rows in group (rate / approval) | Rate slope (percentage points) | p-value | Approval slope (percentage points) | p-value |
| --- | --- | --- | --- | --- | --- |
| American Indian or Alaska Native | 294 / 445 | +0.157 | 0.0181 | -1.64 | 0.366 |
| Asian | 5,461 / 7,399 | -0.062 | 0.000321 | +0.10 | 0.839 |
| Black or African American | 1,062 / 1,637 | +0.112 | 0.00176 | -0.85 | 0.378 |
| Native Hawaiian or Other Pacific Islander | 155 / 238 | -0.054 | 0.552 | +0.08 | 0.974 |
| 2 or more minority races | 113 / 189 | +0.220 | 0.0397 | -5.57 | 0.0446 |
| Joint | 2,027 / 2,532 | -0.095 | 0.000291 | +0.89 | 0.266 |
| Free Form Text Only | 4 / 9 | -0.632 | 0.264 | -20.18 | 0.111 |
| Race Not Available | 8,918 / 12,679 | +0.091 | 1.48e-10 | -2.52 | 3.85e-10 |

A slope is the difference from the White group in the fitted model, holding the other predictors fixed. It is an association, not a cause.
