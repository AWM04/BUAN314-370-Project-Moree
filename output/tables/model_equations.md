# Fitted equations (written by scripts/14_models.R)

Comparison categories: lien_status = Secured by a first lien; loan_purpose = Home purchase; loan_type = Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA); open_end_line_of_credit = Not an open-end line of credit; derived_race = White.

## Interest-rate model (percent)

interest_rate = 6.1645 + 1.3761 x [lien_statusSecured by a subordinate lien] + 0.1544 x [loan_purposeHome improvement] - 0.1648 x [loan_purposeRefinancing] + 0.6455 x [loan_purposeCash-out refinancing] + 0.9334 x [loan_purposeOther purpose] + 1.4234 x [loan_purposeNot applicable] + 0.7017 x [open_end_line_of_creditOpen-end line of credit] - 0.8462 x [loan_typeFederal Housing Administration insured (FHA)] - 0.9472 x [loan_typeVeterans Affairs guaranteed (VA)] - 4.2806 x [loan_typeUSDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA)] - 0.0002 x [loan_term] + 0.0085 x [loan_to_value_ratio]

Rows used: 40715. R-squared 0.5162. RMSE 1.1332 percentage points.

## Approval model (linear probability model; 1 = approved)

approved = 1.3026 - 0.01135 x [dti_num] - 0.18038 x [loan_purposeHome improvement] - 0.12185 x [loan_purposeRefinancing] - 0.10311 x [loan_purposeCash-out refinancing] - 0.23929 x [loan_purposeOther purpose] - 0.39764 x [loan_purposeNot applicable] - 0.01435 x [lien_statusSecured by a subordinate lien] + 0.0128 x [open_end_line_of_creditOpen-end line of credit] + 0.04184 x [has_coapplicant] + 0.00068 x [loan_to_value_ratio] - 0.01642 x [derived_raceAmerican Indian or Alaska Native] + 0.001 x [derived_raceAsian] - 0.00855 x [derived_raceBlack or African American] + 0.0008 x [derived_raceNative Hawaiian or Other Pacific Islander] - 0.05567 x [derived_race2 or more minority races] + 0.00894 x [derived_raceJoint] - 0.2018 x [derived_raceFree Form Text Only] - 0.02518 x [derived_raceRace Not Available]

Rows used: 55919. R-squared 0.1751.

Disclosure: this model includes applicant race (derived_race) under an instructor-approved exception (it scores 0.055 here, below the 0.1 rule) to describe patterns in public data for a course project. It is not a lending tool. U.S. fair-lending law prohibits lenders from using race in credit decisions, and any differences shown are associations that may reflect variables the data do not contain, such as credit score.
