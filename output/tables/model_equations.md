# Fitted equations (written by scripts/14_models.R)

Comparison categories: lien_status = Secured by a first lien; loan_purpose = Home purchase; loan_type = Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA); open_end_line_of_credit = Not an open-end line of credit; derived_race = White.

## Interest-rate model (percent)

interest_rate = 6.1645 + 1.3761 x [lien_statusSecured by a subordinate lien] + 0.1544 x [loan_purposeHome improvement] - 0.1648 x [loan_purposeRefinancing] + 0.6455 x [loan_purposeCash-out refinancing] + 0.9334 x [loan_purposeOther purpose] + 1.4234 x [loan_purposeNot applicable] + 0.7017 x [open_end_line_of_creditOpen-end line of credit] - 0.8462 x [loan_typeFederal Housing Administration insured (FHA)] - 0.9472 x [loan_typeVeterans Affairs guaranteed (VA)] - 4.2806 x [loan_typeUSDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA)] - 0.0002 x [loan_term] + 0.0085 x [loan_to_value_ratio]

Rows used: 40715. R-squared 0.5162. RMSE 1.1332 percentage points.

## Approval model (linear probability model; 1 = approved)

approved = 1.29905 - 0.01136 x [dti_num] - 0.18051 x [loan_purposeHome improvement] - 0.12225 x [loan_purposeRefinancing] - 0.10511 x [loan_purposeCash-out refinancing] - 0.23993 x [loan_purposeOther purpose] - 0.40335 x [loan_purposeNot applicable] - 0.01408 x [lien_statusSecured by a subordinate lien] + 0.01277 x [open_end_line_of_creditOpen-end line of credit] + 0.04339 x [has_coapplicant] + 0.00065 x [loan_to_value_ratio]

Rows used: 55919. R-squared 0.1744.
