# Codebook

<!-- VARIABLES START -->
## Variables in the processed data

One row per column of `data/processed/hmda_clean.rds` (92,854 rows, 109 columns). Made by `scripts/06_build_codebook.R`; re-run it to rebuild this table.

- **Label:** the publisher's description from the data dictionary saved in `data/raw` (marked "dictionary"), our own definition for variables created in cleaning, or UNDOCUMENTED where no source describes the column. An UNDOCUMENTED label is for Austin to write.
- **Allowed values or range:** what the source or an approved cleaning step says the values can be. **Observed** and **Missing** are computed from the processed file, not copied from the dictionary.
- **From:** the raw column name. **Transformation:** step numbers refer to `documentation/cleaning_plan.md` and `documentation/wrangling_log.md`.

| Name | Label | Type | Units | Allowed values or range | Observed | Missing | From | Transformation | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| activity_year | The calendar year the data submission covers (dictionary) | text | none | 2017 to 2025 (the dictionary's list of years) | 1 distinct values | 0.0% (0) | activity_year | None | one value on every row |
| lei | A financial institution's Legal Entity Identifier (dictionary) | text | none | 20-character Legal Entity Identifier | 705 distinct values | 0.0% (0) | lei | None |  |
| derived_msa_md | The 5 digit derived MSA (metropolitan statistical area) or MD (metropolitan division) code. An MSA/MD is an area that has at least one urbanized area of 50,000 or more population. (dictionary) | text | none | 5-digit MSA/MD code | 1 distinct values | 0.0% (0) | derived_msa-md | None; renamed from derived_msa-md (step 3) | one value on every row |
| state_code | Two-letter state code (dictionary) | text | none | Two-letter state code | 2 distinct values | 0.0% (0) | state_code | None | the text NA appears in 46 rows (kept as written; steps 13-14) |
| county_code | State-county FIPS code (dictionary) | text | none | 5-digit state-county FIPS code | 1 distinct values | 0.0% (0) | county_code | None | one value on every row |
| census_tract | 11 digit census tract number (dictionary) | text | none | 11-digit census tract code, or NA | 727 distinct values | 0.0% (0) | census_tract | None | the text NA appears in 141 rows (kept as written; steps 13-14) |
| conforming_loan_limit | Indicates whether the reported loan amount exceeds the GSE (government sponsored enterprise) conforming loan limit (dictionary) | category | none | Conforming; Nonconforming; Undetermined; Not Applicable | 3 of 4 values occur | 0.0% (0) | conforming_loan_limit | Codes replaced by the publisher's labels (step 17) |  |
| derived_loan_product_type | Derived loan product type from Loan Type and Lien Status fields for easier querying of specific records (dictionary) | category | none | Conventional:First Lien; FHA:First Lien; VA:First Lien; FSA/RHS:First Lien; Conventional:Subordinate Lien; FHA:Subordinate Lien; VA:Subordinate Lien; FSA/RHS:Subordinate Lien | 7 of 8 values occur | 0.0% (0) | derived_loan_product_type | Codes replaced by the publisher's labels (step 17) |  |
| derived_dwelling_category | Derived dwelling type from Construction Method and Total Units fields for easier querying of specific records (dictionary) | category | none | Single Family (1-4 Units):Site-Built; Multifamily:Site-Built (5+ Units); Single Family (1-4 Units):Manufactured; Multifamily:Manufactured (5+ Units); Multifamily:Manufactured; Multifamily:Site-Built | 4 of 6 values occur | 0.0% (0) | derived_dwelling_category | Codes replaced by the publisher's labels (step 17) |  |
| derived_ethnicity | Single aggregated ethnicity categorization derived from applicant/borrower and co-applicant/co-borrower ethnicity fields (dictionary) | category | none | Hispanic or Latino; Not Hispanic or Latino; Joint; Ethnicity Not Available; Free Form Text Only | 5 of 5 values occur | 0.0% (0) | derived_ethnicity | Codes replaced by the publisher's labels (step 17) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| derived_race | Single aggregated race categorization derived from applicant/borrower and co-applicant/co-borrower race fields (dictionary) | category | none | American Indian or Alaska Native; Asian; Black or African American; Native Hawaiian or Other Pacific Islander; White; 2 or more minority races; Joint; Free Form Text Only; Race Not Available | 9 of 9 values occur | 0.0% (0) | derived_race | Codes replaced by the publisher's labels (step 17) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording; used by instructor exception although its correlation (about 0.08) is below the 0.1 cutoff |
| derived_sex | Single aggregated sex categorization derived from applicant/borrower and co-applicant/co-borrower sex fields (dictionary) | category | none | Male; Female; Joint; Sex Not Available | 4 of 4 values occur | 0.0% (0) | derived_sex | Codes replaced by the publisher's labels (step 17) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| action_taken | The action taken on the covered loan or application (dictionary) | category | none | Loan originated; Application approved but not accepted; Application denied; Application withdrawn by applicant; File closed for incompleteness; Purchased loan; Preapproval request denied; Preapproval request approved but not accepted | 8 of 8 values occur | 0.0% (0) | action_taken | Codes replaced by the publisher's labels (step 17) |  |
| purchaser_type | Type of entity purchasing a covered loan from the institution (dictionary) | category | none | Not applicable; Fannie Mae; Ginnie Mae; Freddie Mac; Farmer Mac; Private securitizer; Commercial bank, savings bank, or savings association; Credit union, mortgage company, or finance company; Life insurance company; Affiliate institution; Other type of purchaser | 11 of 11 values occur | 0.0% (0) | purchaser_type | Codes replaced by the publisher's labels (step 17) | not a predictor: recorded at or after the decision |
| preapproval | Whether the covered loan or application involved a request for a preapproval of a home purchase loan under a preapproval program (dictionary) | category | none | Preapproval requested; Preapproval not requested | 2 of 2 values occur | 0.0% (0) | preapproval | Codes replaced by the publisher's labels (step 17) |  |
| loan_type | The type of covered loan or application (dictionary) | category | none | Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA); Federal Housing Administration insured (FHA); Veterans Affairs guaranteed (VA); USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | 4 of 4 values occur | 0.0% (0) | loan_type | Codes replaced by the publisher's labels (step 17) |  |
| loan_purpose | The purpose of covered loan or application (dictionary) | category | none | Home purchase; Home improvement; Refinancing; Cash-out refinancing; Other purpose; Not applicable | 6 of 6 values occur | 0.0% (0) | loan_purpose | Codes replaced by the publisher's labels (step 17) |  |
| lien_status | Lien status of the property securing the covered loan, or in the case of an application, proposed to secure the covered loan (dictionary) | category | none | Secured by a first lien; Secured by a subordinate lien | 2 of 2 values occur | 0.0% (0) | lien_status | Codes replaced by the publisher's labels (step 17) |  |
| reverse_mortgage | Whether the covered loan or application is for a reverse mortgage (dictionary) | category | none | Reverse mortgage; Not a reverse mortgage; Exempt | 3 of 3 values occur | 0.0% (0) | reverse_mortgage | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| open_end_line_of_credit | Whether the covered loan or application is for an open-end line of credit (dictionary) | category | none | Open-end line of credit; Not an open-end line of credit; Exempt | 3 of 3 values occur | 0.0% (0) | open-end_line_of_credit | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6); renamed from open-end_line_of_credit (step 3) |  |
| business_or_commercial_purpose | Whether the covered loan or application is primarily for a business or commercial purpose (dictionary) | category | none | Primarily for a business or commercial purpose; Not primarily for a business or commercial purpose; Exempt | 3 of 3 values occur | 0.0% (0) | business_or_commercial_purpose | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| loan_amount | The amount of the covered loan, or the amount applied for (dictionary) | number | US dollars | above 0 | 5,000 to 2,650,000,000 | 0.0% (0) | loan_amount | Stored as a number; text NA set to missing (step 4) |  |
| loan_to_value_ratio | Combined loan-to-value ratio: total debt secured by the property as a percent of the property's value (assumed to be the dictionary's combined_loan_to_value_ratio; the publisher does not state this) (label chosen by Austin, 2026-12-06) | number | percent | above 0; values above 150 removed in step 8 | 0.009 to 150 | 32.3% (29,979) | loan_to_value_ratio | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5); values above 150 set to missing (step 8) |  |
| interest_rate | The interest rate for the covered loan or application (dictionary) | number | percent | above 0; zeros removed in step 12 | 1 to 17.125 | 38.2% (35,477) | interest_rate | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5); 0 set to missing (step 12) |  |
| rate_spread | The difference between the covered loan's annual percentage rate (APR) and the average prime offer rate (APOR) for a comparable transaction as of the date the interest rate is set (dictionary) | number | percentage points | any number (can be negative) | -8.22 to 9.616 | 52.0% (48,309) | rate_spread | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5) | not a predictor: recorded at or after the decision |
| hoepa_status | Whether the covered loan is a high-cost mortgage (dictionary) | category | none | High-cost mortgage; Not a high-cost mortgage; Not applicable | 3 of 3 values occur | 0.0% (0) | hoepa_status | Codes replaced by the publisher's labels (step 17) | not a predictor: recorded at or after the decision |
| total_loan_costs | The amount, in dollars, of total loan costs (dictionary) | number | US dollars | 0 or more | 0 to 239,772 | 59.7% (55,448) | total_loan_costs | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5) | not a predictor: recorded at or after the decision |
| total_points_and_fees | The total points and fees, in dollars, charged in connection with the covered loan (dictionary) | number | US dollars | 0 or more | 0 to 89,955.1 | 98.5% (91,466) | total_points_and_fees | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5) | not a predictor: recorded at or after the decision |
| origination_charges | The total of all itemized amounts, in dollars, that are designated borrower-paid at or before closing (dictionary) | number | US dollars | 0 or more | 0 to 208,790 | 59.1% (54,864) | origination_charges | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5) | not a predictor: recorded at or after the decision |
| discount_points | The points paid, in dollars, to the creditor to reduce the interest rate (dictionary) | number | US dollars | 0 or more (FIG p. 127: a number greater than 0, blank, Exempt or NA; blank set to 0 in step 7) | 0 to 99,120 | 59.5% (55,243) | discount_points | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5); blank set to 0 (step 7) | not a predictor: recorded at or after the decision |
| lender_credits | The amount, in dollars, of lender credits (dictionary) | number | US dollars | 0 or more (FIG p. 128; blank set to 0 in step 7) | 0 to 121,514 | 59.6% (55,369) | lender_credits | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5); blank set to 0 (step 7) | not a predictor: recorded at or after the decision |
| loan_term | The number of months after which the legal obligation will mature or terminate, or would have matured or terminated (dictionary) | number | months | above 0 | 1 to 671 | 2.2% (2,050) | loan_term | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5) |  |
| prepayment_penalty_term | The term, in months, of any prepayment penalty (dictionary) | number | months | above 0 | 2 to 60 | 96.6% (89,733) | prepayment_penalty_term | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5) |  |
| intro_rate_period | The number of months, or proposed number of months in the case of an application, until the first date the interest rate may change after closing or account opening (dictionary) | number | months | above 0 | 1 to 360 | 75.0% (69,629) | intro_rate_period | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5) |  |
| negative_amortization | Whether the contractual terms include, or would have included, a term that would cause the covered loan to be a negative amortization loan (dictionary) | category | none | Negative amortization; No negative amortization; Exempt | 3 of 3 values occur | 0.0% (0) | negative_amortization | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| interest_only_payment | Whether the contractual terms include, or would have included, interest-only payments (dictionary) | category | none | Interest-only payments; No interest-only payments; Exempt | 3 of 3 values occur | 0.0% (0) | interest_only_payment | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| balloon_payment | Whether the contractual terms include, or would have included, a balloon payment (dictionary) | category | none | Balloon payment; No balloon payment; Exempt | 3 of 3 values occur | 0.0% (0) | balloon_payment | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| other_nonamortizing_features | Whether the contractual terms include, or would have included, any term, other than those described in Paragraphs 1003.4(a)(27)(i), (ii), and (iii) that would allow for payments other than fully amortizing payments during the loan term (dictionary) | category | none | Other non-fully amortizing features; No other non-fully amortizing features; Exempt | 3 of 3 values occur | 0.0% (0) | other_nonamortizing_features | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| property_value | The value of the property securing the covered loan or, in the case of an application, proposed to secure the covered loan, relied on in making the credit decision (dictionary) | number | US dollars (rounded by the publisher to the midpoint of a $10,000 interval) | above 0 | 5,000 to 959,005,000 | 22.6% (21,014) | property_value | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5); 2,147,483,647 set to missing (step 10) |  |
| construction_method | Construction method for the dwelling (dictionary) | category | none | Site-built; Manufactured home | 2 of 2 values occur | 0.0% (0) | construction_method | Codes replaced by the publisher's labels (step 17) |  |
| occupancy_type | Occupancy type for the dwelling (dictionary) | category | none | Principal residence; Second residence; Investment property | 3 of 3 values occur | 0.0% (0) | occupancy_type | Codes replaced by the publisher's labels (step 17) |  |
| manufactured_home_secured_property_type | Whether the covered loan or application is, or would have been, secured by a manufactured home and land, or by a manufactured home and not land (dictionary) | category | none | Manufactured home and land; Manufactured home and not land; Not applicable; Exempt | 4 of 4 values occur | 0.0% (0) | manufactured_home_secured_property_type | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| manufactured_home_land_property_interest | The applicant's or borrower's land property interest in the land on which a manufactured home is, or will be, located (dictionary) | category | none | Direct ownership; Indirect ownership; Paid leasehold; Unpaid leasehold; Not applicable; Exempt | 6 of 6 values occur | 0.0% (0) | manufactured_home_land_property_interest | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| total_units | The number of individual dwelling units related to the property securing the covered loan or, in the case of an application, proposed to secure the covered loan (dictionary) | text | dwelling units (5 and more grouped by the publisher) | 1; 2; 3; 4; 5-24; 25-49; 50-99; 100-149; >149 | 9 distinct values | 0.0% (0) | total_units | None |  |
| multifamily_affordable_units | Reported values as a percentage, rounded to the nearest whole number, of the value reported for Total Units (dictionary) | number | percent of total units | 0 to 100 (a percent of total units) | 0 to 100 | 99.6% (92,520) | multifamily_affordable_units | Stored as a number; text NA set to missing (step 4); Exempt set to missing (step 5) |  |
| income | The gross annual income, in thousands of dollars, relied on in making the credit decision, or if a credit decision was not made, the gross annual income relied on in processing the application (dictionary) | number | thousands of US dollars per year | above 0; zero and negative removed in step 9 | 1 to 192,431 | 14.9% (13,801) | income | Stored as a number; text NA set to missing (step 4); values at or below 0 set to missing (step 9) |  |
| debt_to_income_ratio | The ratio, as a percentage, of the applicant's or borrower's total monthly debt to the total monthly income relied on in making the credit decision (dictionary) | ordered category | none | 19 values; see Code lists below | 19 of 19 values occur | 35.2% (32,696) | debt_to_income_ratio | Ordered category with the publisher's 19 values; NA and Exempt set to missing (steps 5, 15) |  |
| applicant_credit_score_type | The name and version of the credit scoring model used to generate the credit score, or scores, relied on in making the credit decision (dictionary) | category | none | 15 values; see Code lists below | 15 of 15 values occur | 0.0% (0) | applicant_credit_score_type | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) | dictionary omits codes 11-15 for the applicant; they come from FIG p. 76 |
| co_applicant_credit_score_type | The name and version of the credit scoring model used to generate the credit score, or scores, relied on in making the credit decision (dictionary) | category | none | 16 values; see Code lists below | 16 of 16 values occur | 0.0% (0) | co-applicant_credit_score_type | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6); renamed from co-applicant_credit_score_type (step 3) |  |
| applicant_ethnicity_1 | Ethnicity of the applicant or borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; Information not provided by applicant in mail, internet, or telephone application; Not applicable; (blank) | 9 of 9 values occur | 0.0% (0) | applicant_ethnicity-1 | Codes replaced by the publisher's labels (step 17); renamed from applicant_ethnicity-1 (step 3) | '(blank)' in 26 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_ethnicity_2 | Ethnicity of the applicant or borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; (blank) | 7 of 7 values occur | 0.0% (0) | applicant_ethnicity-2 | Codes replaced by the publisher's labels (step 17); renamed from applicant_ethnicity-2 (step 3) | '(blank)' in 83,091 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_ethnicity_3 | Ethnicity of the applicant or borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; (blank) | 7 of 7 values occur | 0.0% (0) | applicant_ethnicity-3 | Codes replaced by the publisher's labels (step 17); renamed from applicant_ethnicity-3 (step 3) | '(blank)' in 92,676 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_ethnicity_4 | Ethnicity of the applicant or borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; (blank) | 3 of 7 values occur | 0.0% (0) | applicant_ethnicity-4 | Codes replaced by the publisher's labels (step 17); renamed from applicant_ethnicity-4 (step 3) | '(blank)' in 92,849 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_ethnicity_5 | Ethnicity of the applicant or borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; (blank) | 1 of 7 values occur | 0.0% (0) | applicant_ethnicity-5 | Codes replaced by the publisher's labels (step 17); renamed from applicant_ethnicity-5 (step 3) | '(blank)' in 92,854 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_ethnicity_1 | Ethnicity of the first co-applicant or co-borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; Information not provided by applicant in mail, internet, or telephone application; Not applicable; No co-applicant; (blank) | 10 of 10 values occur | 0.0% (0) | co-applicant_ethnicity-1 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_ethnicity-1 (step 3) | '(blank)' in 7 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_ethnicity_2 | Ethnicity of the first co-applicant or co-borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; (blank) | 7 of 7 values occur | 0.0% (0) | co-applicant_ethnicity-2 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_ethnicity-2 (step 3) | '(blank)' in 88,006 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_ethnicity_3 | Ethnicity of the first co-applicant or co-borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; (blank) | 6 of 7 values occur | 0.0% (0) | co-applicant_ethnicity-3 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_ethnicity-3 (step 3) | '(blank)' in 92,786 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_ethnicity_4 | Ethnicity of the first co-applicant or co-borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; (blank) | 3 of 7 values occur | 0.0% (0) | co-applicant_ethnicity-4 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_ethnicity-4 (step 3) | '(blank)' in 92,851 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_ethnicity_5 | Ethnicity of the first co-applicant or co-borrower (dictionary) | category | none | Hispanic or Latino; Mexican; Puerto Rican; Cuban; Other Hispanic or Latino; Not Hispanic or Latino; (blank) | 1 of 7 values occur | 0.0% (0) | co-applicant_ethnicity-5 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_ethnicity-5 (step 3) | '(blank)' in 92,854 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_ethnicity_observed | Whether the ethnicity of the applicant or borrower was collected on the basis of visual observation or surname (dictionary) | category | none | Collected on the basis of visual observation or surname; Not collected on the basis of visual observation or surname; Not applicable | 3 of 3 values occur | 0.0% (0) | applicant_ethnicity_observed | Codes replaced by the publisher's labels (step 17) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_ethnicity_observed | Whether the ethnicity of the first co-applicant or co-borrower was collected on the basis of visual observation or surname (dictionary) | category | none | Collected on the basis of visual observation or surname; Not collected on the basis of visual observation or surname; Not applicable; No co-applicant | 4 of 4 values occur | 0.0% (0) | co-applicant_ethnicity_observed | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_ethnicity_observed (step 3) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_race_1 | Race of the applicant or borrower (dictionary) | category | none | 19 values; see Code lists below | 19 of 19 values occur | 0.0% (0) | applicant_race-1 | Codes replaced by the publisher's labels (step 17); renamed from applicant_race-1 (step 3) | '(blank)' in 15 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_race_2 | Race of the applicant or borrower (dictionary) | category | none | 17 values; see Code lists below | 17 of 17 values occur | 0.0% (0) | applicant_race-2 | Codes replaced by the publisher's labels (step 17); renamed from applicant_race-2 (step 3) | '(blank)' in 83,230 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_race_3 | Race of the applicant or borrower (dictionary) | category | none | 17 values; see Code lists below | 16 of 17 values occur | 0.0% (0) | applicant_race-3 | Codes replaced by the publisher's labels (step 17); renamed from applicant_race-3 (step 3) | '(blank)' in 91,995 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_race_4 | Race of the applicant or borrower (dictionary) | category | none | 17 values; see Code lists below | 15 of 17 values occur | 0.0% (0) | applicant_race-4 | Codes replaced by the publisher's labels (step 17); renamed from applicant_race-4 (step 3) | '(blank)' in 92,747 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_race_5 | Race of the applicant or borrower (dictionary) | category | none | 17 values; see Code lists below | 12 of 17 values occur | 0.0% (0) | applicant_race-5 | Codes replaced by the publisher's labels (step 17); renamed from applicant_race-5 (step 3) | '(blank)' in 92,830 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_race_1 | Race of the first co-applicant or co-borrower (dictionary) | category | none | 20 values; see Code lists below | 20 of 20 values occur | 0.0% (0) | co-applicant_race-1 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_race-1 (step 3) | '(blank)' in 7 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_race_2 | Race of the first co-applicant or co-borrower (dictionary) | category | none | 17 values; see Code lists below | 17 of 17 values occur | 0.0% (0) | co-applicant_race-2 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_race-2 (step 3) | '(blank)' in 88,228 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_race_3 | Race of the first co-applicant or co-borrower (dictionary) | category | none | 17 values; see Code lists below | 16 of 17 values occur | 0.0% (0) | co-applicant_race-3 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_race-3 (step 3) | '(blank)' in 92,474 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_race_4 | Race of the first co-applicant or co-borrower (dictionary) | category | none | 17 values; see Code lists below | 13 of 17 values occur | 0.0% (0) | co-applicant_race-4 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_race-4 (step 3) | '(blank)' in 92,826 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_race_5 | Race of the first co-applicant or co-borrower (dictionary) | category | none | 17 values; see Code lists below | 5 of 17 values occur | 0.0% (0) | co-applicant_race-5 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_race-5 (step 3) | '(blank)' in 92,849 rows; sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_race_observed | Whether the race of the applicant or borrower was collected on the basis of visual observation or surname (dictionary) | category | none | Collected on the basis of visual observation or surname; Not collected on the basis of visual observation or surname; Not applicable | 3 of 3 values occur | 0.0% (0) | applicant_race_observed | Codes replaced by the publisher's labels (step 17) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_race_observed | Whether the race of the first co-applicant or co-borrower was collected on the basis of visual observation or surname (dictionary) | category | none | Collected on the basis of visual observation or surname; Not collected on the basis of visual observation or surname; Not applicable; No co-applicant | 4 of 4 values occur | 0.0% (0) | co-applicant_race_observed | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_race_observed (step 3) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_sex | Sex of the applicant or borrower (dictionary) | category | none | Male; Female; Information not provided by applicant in mail, internet, or telephone application; Not applicable; Applicant selected both male and female | 5 of 5 values occur | 0.0% (0) | applicant_sex | Codes replaced by the publisher's labels (step 17) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_sex | Sex of the first co-applicant or co-borrower (dictionary) | category | none | Male; Female; Information not provided by applicant in mail, internet, or telephone application; Not applicable; No co-applicant; Co-applicant selected both male and female | 6 of 6 values occur | 0.0% (0) | co-applicant_sex | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_sex (step 3) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_sex_observed | Whether the sex of the applicant or borrower was collected on the basis of visual observation or surname (dictionary) | category | none | Collected on the basis of visual observation or surname; Not collected on the basis of visual observation or surname; Not applicable | 3 of 3 values occur | 0.0% (0) | applicant_sex_observed | Codes replaced by the publisher's labels (step 17) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| co_applicant_sex_observed | Whether the sex of the first co-applicant or co-borrower was collected on the basis of visual observation or surname (dictionary) | category | none | Collected on the basis of visual observation or surname; Not collected on the basis of visual observation or surname; Not applicable; No co-applicant | 4 of 4 values occur | 0.0% (0) | co-applicant_sex_observed | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_sex_observed (step 3) | sex/race/ethnicity: carries the disclosure in documentation/proposal.md; no causal wording |
| applicant_age | The age of the applicant (dictionary) | category | none | <25; 25-34; 35-44; 45-54; 55-64; 65-74; >74; Not applicable | 8 of 8 values occur | 0.0% (0) | applicant_age | Category; 8888 labelled 'Not applicable' (step 16) | dictionary entry heading reads 'ageapplicant'; match to this column UNCONFIRMED |
| co_applicant_age | The age, in years, of the first co-applicant or co-borrower (dictionary) | category | none | <25; 25-34; 35-44; 45-54; 55-64; 65-74; >74; Not applicable; No co-applicant | 9 of 9 values occur | 0.0% (0) | co-applicant_age | Category; 8888 labelled 'Not applicable', 9999 'No co-applicant' (step 16); renamed from co-applicant_age (step 3) |  |
| applicant_age_above_62 | Whether the applicant or borrower age is 62 or above (dictionary) | category | none | Yes; No; NA | 3 of 3 values occur | 0.0% (0) | applicant_age_above_62 | Codes replaced by the publisher's labels (step 17) | the value NA (8,198 rows) is listed without a meaning (UNDOCUMENTED); it occurs exactly where the matching age is 8888 or 9999 |
| co_applicant_age_above_62 | Whether the co-applicant or co-borrower age is 62 or above (dictionary) | category | none | Yes; No; NA | 3 of 3 values occur | 0.0% (0) | co-applicant_age_above_62 | Codes replaced by the publisher's labels (step 17); renamed from co-applicant_age_above_62 (step 3) | the value NA (52,540 rows) is listed without a meaning (UNDOCUMENTED); it occurs exactly where the matching age is 8888 or 9999 |
| submission_of_application | Whether the applicant or borrower submitted the application directly to the financial institution (dictionary) | category | none | Submitted directly to your institution; Not submitted directly to your institution; Not applicable; Exempt | 4 of 4 values occur | 0.0% (0) | submission_of_application | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| initially_payable_to_institution | Whether the obligation arising from the covered loan was, or, in the case of an application, would have been, initially payable to the financial institution (dictionary) | category | none | Initially payable to your institution; Not initially payable to your institution; Not applicable; Exempt | 4 of 4 values occur | 0.0% (0) | initially_payable_to_institution | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6) |  |
| aus_1 | The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application (dictionary) | category | none | Desktop Underwriter (DU); Loan Prospector (LP) or Loan Product Advisor; Technology Open to Approved Lenders (TOTAL) Scorecard; Guaranteed Underwriting System (GUS); Other; Not applicable; Internal Proprietary System; Exempt | 8 of 8 values occur | 0.0% (0) | aus-1 | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6); renamed from aus-1 (step 3) |  |
| aus_2 | The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application (dictionary) | category | none | Desktop Underwriter (DU); Loan Prospector (LP) or Loan Product Advisor; Technology Open to Approved Lenders (TOTAL) Scorecard; Guaranteed Underwriting System (GUS); Other; Internal Proprietary System; (blank) | 6 of 7 values occur | 0.0% (0) | aus-2 | Codes replaced by the publisher's labels (step 17); renamed from aus-2 (step 3) | '(blank)' in 85,391 rows |
| aus_3 | The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application (dictionary) | category | none | Desktop Underwriter (DU); Loan Prospector (LP) or Loan Product Advisor; Technology Open to Approved Lenders (TOTAL) Scorecard; Guaranteed Underwriting System (GUS); Internal Proprietary System; Other; (blank) | 6 of 7 values occur | 0.0% (0) | aus-3 | Codes replaced by the publisher's labels (step 17); renamed from aus-3 (step 3) | '(blank)' in 90,815 rows; code 5 (Other) comes from FIG p. 89 |
| aus_4 | The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application (dictionary) | category | none | Desktop Underwriter (DU); Loan Prospector (LP) or Loan Product Advisor; Technology Open to Approved Lenders (TOTAL) Scorecard; Guaranteed Underwriting System (GUS); Internal Proprietary System; Other; (blank) | 4 of 7 values occur | 0.0% (0) | aus-4 | Codes replaced by the publisher's labels (step 17); renamed from aus-4 (step 3) | '(blank)' in 91,971 rows; code 5 (Other) comes from FIG p. 89 |
| aus_5 | The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application (dictionary) | category | none | Desktop Underwriter (DU); Loan Prospector (LP) or Loan Product Advisor; Technology Open to Approved Lenders (TOTAL) Scorecard; Guaranteed Underwriting System (GUS); Internal Proprietary System; Other; (blank) | 4 of 7 values occur | 0.0% (0) | aus-5 | Codes replaced by the publisher's labels (step 17); renamed from aus-5 (step 3) | '(blank)' in 92,113 rows; code 5 (Other) comes from FIG p. 89 |
| denial_reason_1 | The principal reason, or reasons, for denial (dictionary) | category | none | Debt-to-income ratio; Employment history; Credit history; Collateral; Insufficient cash (downpayment, closing costs); Unverifiable information; Credit application incomplete; Mortgage insurance denied; Other; Not applicable; Exempt | 11 of 11 values occur | 0.0% (0) | denial_reason-1 | Codes replaced by the publisher's labels (step 17); 1111 labelled Exempt (step 6); renamed from denial_reason-1 (step 3) | not a predictor: recorded at or after the decision; code 1111 (Exempt) comes from FIG p. 78 |
| denial_reason_2 | The principal reason, or reasons, for denial (dictionary) | category | none | Debt-to-income ratio; Employment history; Credit history; Collateral; Insufficient cash (downpayment, closing costs); Unverifiable information; Credit application incomplete; Mortgage insurance denied; Other; (blank) | 10 of 10 values occur | 0.0% (0) | denial_reason-2 | Codes replaced by the publisher's labels (step 17); renamed from denial_reason-2 (step 3) | '(blank)' in 89,782 rows; not a predictor: recorded at or after the decision |
| denial_reason_3 | The principal reason, or reasons, for denial (dictionary) | category | none | Debt-to-income ratio; Employment history; Credit history; Collateral; Insufficient cash (downpayment, closing costs); Unverifiable information; Credit application incomplete; Mortgage insurance denied; Other; (blank) | 10 of 10 values occur | 0.0% (0) | denial_reason-3 | Codes replaced by the publisher's labels (step 17); renamed from denial_reason-3 (step 3) | '(blank)' in 92,356 rows; not a predictor: recorded at or after the decision |
| denial_reason_4 | The principal reason, or reasons, for denial (dictionary) | category | none | Debt-to-income ratio; Employment history; Credit history; Collateral; Insufficient cash (downpayment, closing costs); Unverifiable information; Credit application incomplete; Mortgage insurance denied; Other; (blank) | 9 of 10 values occur | 0.0% (0) | denial_reason-4 | Codes replaced by the publisher's labels (step 17); renamed from denial_reason-4 (step 3) | '(blank)' in 92,777 rows; not a predictor: recorded at or after the decision |
| tract_population | Total population in tract (dictionary) | number | people | 0 or more | 1,008 to 37,892 | 0.2% (141) | tract_population | Stored as a number; text NA set to missing (step 4); set to missing on the 141 rows with census_tract NA (step 13) |  |
| tract_minority_population_percent | Percentage of minority population to total population for tract, rounded to two decimal places (dictionary) | number | percent | 0 to 100 (a percent) | 16.71 to 98.34 | 0.2% (141) | tract_minority_population_percent | Stored as a number; text NA set to missing (step 4); set to missing on the 141 rows with census_tract NA (step 13) |  |
| ffiec_msa_md_median_family_income | FFIEC Median family income in dollars for the MSA/MD in which the tract is located (adjusted annually by FFIEC) (dictionary) | number | US dollars per year | above 0 | 119,500 to 119,500 | 0.0% (0) | ffiec_msa_md_median_family_income | Stored as a number; text NA set to missing (step 4) | one value on every row |
| tract_to_msa_income_percentage | Percentage of tract median family income compared to MSA/MD median family income (dictionary) | number | percent | 0 or more | 0 to 261 | 0.2% (141) | tract_to_msa_income_percentage | Stored as a number; text NA set to missing (step 4); set to missing on the 141 rows with census_tract NA (step 13) | 0 in 216 rows with a known tract (not covered by the cleaning plan; meaning UNDOCUMENTED) |
| tract_owner_occupied_units | Number of dwellings, including individual condominiums, that are lived in by the owner (dictionary) | number | dwelling units | 0 or more | 0 to 2,863 | 0.2% (141) | tract_owner_occupied_units | Stored as a number; text NA set to missing (step 4); set to missing on the 141 rows with census_tract NA (step 13) | 0 in 4 rows with a known tract (not covered by the cleaning plan; meaning UNDOCUMENTED) |
| tract_one_to_four_family_homes | Dwellings that are built to houses with fewer than 5 families (dictionary) | number | homes | 0 or more | 0 to 7,708 | 0.2% (141) | tract_one_to_four_family_homes | Stored as a number; text NA set to missing (step 4); set to missing on the 141 rows with census_tract NA (step 13) | 0 in 134 rows with a known tract (not covered by the cleaning plan; meaning UNDOCUMENTED) |
| tract_median_age_of_housing_units | Tract median age of homes (dictionary) | number | years | 0 or more | 0 to 78 | 0.2% (141) | tract_median_age_of_housing_units | Stored as a number; text NA set to missing (step 4); set to missing on the 141 rows with census_tract NA (step 13) | 0 in 878 rows with a known tract (not covered by the cleaning plan; meaning UNDOCUMENTED) |
| duplicate_row | 1 if the row is an exact copy of an earlier row (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 2) | whole number (0/1) | none | 0 or 1 | 0 to 1 | 0.0% (0) | all 99 raw columns | Created in step 2 |  |
| exempt_reporter | 1 if any numeric column or debt_to_income_ratio said Exempt (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 5) | whole number (0/1) | none | 0 or 1 | 0 to 1 | 0.0% (0) | 22 numeric columns, debt_to_income_ratio | Created in step 5 |  |
| ltv_implausible | 1 if the raw loan_to_value_ratio was above 150 (now missing) (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 8) | whole number (0/1) | none | 0 or 1 | 0 to 1 | 0.0% (0) | loan_to_value_ratio | Created in step 8 |  |
| income_nonpositive | 1 if the raw income was at or below 0 (now missing) (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 9) | whole number (0/1) | none | 0 or 1 | 0 to 1 | 0.0% (0) | income | Created in step 9 |  |
| loan_over_10m | 1 if the loan amount is above $10,000,000 (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 11) | whole number (0/1) | none | 0 or 1 | 0 to 1 | 0.0% (0) | loan_amount | Created in step 11 |  |
| dti_num | Debt-to-income ratio as a number: exact for 36-49; 15, 25, 33, 55, 65 for the ranges (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 15) | number | percent | 15 to 65 (step 15) | 15 to 65 | 35.2% (32,696) | debt_to_income_ratio | Created in step 15 |  |
| approved | Classification target: 1 approved (action taken 1 or 2), 0 denied (3) (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 19) | whole number (0/1) | none | 0 or 1 | 0 to 1 | 28.0% (26,039) | action_taken | Created in step 19 |  |
| originated | 1 if the loan was originated (action taken 1); rows for the interest-rate target (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 19) | whole number (0/1) | none | 0 or 1 | 0 to 1 | 0.0% (0) | action_taken | Created in step 19 |  |
| has_coapplicant | 1 if there is a co-applicant, 0 if not; missing where the co-applicant columns conflict (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 19) | whole number (0/1) | none | 0 or 1 | 0 to 1 | 0.3% (259) | co-applicant_sex, co-applicant_age, co-applicant_ethnicity-1, co-applicant_race-1 | Created in step 19 |  |
| complete_case | 1 for decided applications with loan amount, LTV, dti_num, income, property value and loan term all present; rows used to fit models (created in cleaning; not in the publisher's dictionary; definition in the cleaning plan, step 21) | whole number (0/1) | none | 0 or 1 | 0 to 1 | 0.0% (0) | approved, loan_amount, loan_to_value_ratio, dti_num, income, property_value, loan_term | Created in step 21 |  |

### Checks

- Rows in this table: 109. Columns in the processed file: 109. They match.
- No label reads UNDOCUMENTED.
- No variable has observed values outside its stated range.
<!-- VARIABLES END -->

## Variables created or changed by cleaning (2026-12-05)

Made by `scripts/05_clean_data.R` from the decisions in `documentation/cleaning_plan.md`. The full one-row-per-variable table above is filled in at Prompt 5.4. Counts are rows of `data/processed/hmda_clean.rds` (92,854 rows).

**New variables** (all UNDOCUMENTED in the publisher's dictionary because they are created here; the definition is ours):

| Name | Definition | Values (rows) | From | Plan step |
| --- | --- | --- | --- | --- |
| duplicate_row | 1 if the row is an exact copy of an earlier row (all 99 raw columns identical) | 1 (101), 0 (92,753) | all raw columns | 2 |
| exempt_reporter | 1 if any numeric column or debt_to_income_ratio said "Exempt" in the raw file | 1 (231), 0 (92,623) | 22 numeric columns, debt_to_income_ratio | 5 |
| ltv_implausible | 1 if raw loan_to_value_ratio was above 150 (value now missing) | 1 (52) | loan_to_value_ratio | 8 |
| income_nonpositive | 1 if raw income was at or below 0 (value now missing) | 1 (1,915) | income | 9 |
| loan_over_10m | 1 if loan_amount is above $10,000,000 | 1 (57) | loan_amount | 11 |
| dti_num | Debt-to-income ratio as a number, percent: the exact value for 36 to 49; 15 for <20%, 25 for 20%-<30%, 33 for 30%-<36%, 55 for 50%-60%, 65 for >60% (15 and 65 chosen by Austin) | 15 to 65; missing where the ratio is NA or Exempt (32,696) | debt_to_income_ratio | 15 |
| approved | Classification target: 1 if action_taken is 1 or 2, 0 if 3, missing otherwise | 1 (50,300), 0 (16,515), missing (26,039) | action_taken | 19 |
| originated | 1 if action_taken is 1 (loan originated); marks the rows for the interest-rate target | 1 (46,847), 0 (46,007) | action_taken | 19 |
| has_coapplicant | 0 if co-applicant sex is 5, age 9999, ethnicity-1 5 and race-1 8 (all say no co-applicant); 1 if none of them do; missing if they conflict | 0 (45,319), 1 (47,276), missing (259) | co_applicant_sex, co_applicant_age, co_applicant_ethnicity_1, co_applicant_race_1 | 19 |
| complete_case | 1 if the row is a decided application (approved not missing) and loan_amount, loan_to_value_ratio, dti_num, income, property_value and loan_term are all present; used to fit the models | 1 (56,042), 0 (36,812) | approved and the six columns named | 21 |

**Renamed:** 38 columns, "-" replaced by "_" (for example `open-end_line_of_credit` → `open_end_line_of_credit`, `aus-1` → `aus_1`). Step 3.

**Recoded or changed in the existing columns:**
- 22 amount columns are stored as numbers. The text NA is now missing (step 4), and "Exempt" is now missing (step 5).
- discount_points and lender_credits: blank is now 0 (step 7).
- These values are now missing:
  - loan_to_value_ratio above 150 (52 values, step 8)
  - income at or below 0 (1,915, step 9)
  - property_value of 2,147,483,647 (1, step 10)
  - interest_rate of 0 (76, step 12)
  - the 6 tract_ columns on the 141 rows where census_tract is NA (step 13)
- debt_to_income_ratio is an ordered category with 19 levels: <20%, 20%-<30%, 30%-<36%, 36 to 49, 50%-60%, >60%. NA and Exempt are now missing (step 15).
- 69 coded columns are now categories labelled with the publisher's words, listed under "Code lists" below. Two codes are labelled by meaning rather than as numbers:
  - 1111 is labelled "Exempt" (step 6).
  - Ages 8888 and 9999 are labelled "Not applicable" and "No co-applicant" (step 16).
- Blank cells in coded columns are kept as the level "(blank)".
- total_units, census_tract, county_code, lei and state_code stay as text.

## Variables coded 0 and 1 (recorded 2026-12-07 for Prompt 6.4)

These columns are stored as whole numbers 0 and 1, so they enter the correlation matrix (output/tables/corr_matrix.csv) as numbers. A correlation with one of them compares the rows coded 1 with the rows coded 0. Counts are rows of `data/processed/hmda_clean.rds`.

| Name | 1 means | 0 means | Missing | Rows: 1 / 0 / missing |
| --- | --- | --- | --- | --- |
| approved | Approved: action_taken 1 (loan originated) or 2 (approved but not accepted) | Denied: action_taken 3 | action_taken 4 to 8 (no lender decision) | 50,300 / 16,515 / 26,039 |
| originated | action_taken 1 (loan originated) | any other action_taken | never | 46,847 / 46,007 / 0 |
| has_coapplicant | there is a co-applicant | no co-applicant (co-applicant sex 5, age 9999, ethnicity-1 5 and race-1 8) | the co-applicant columns disagree | 47,276 / 45,319 / 259 |
| complete_case | decided application with loan_amount, loan_to_value_ratio, dti_num, income, property_value and loan_term all present | otherwise | never | 56,042 / 36,812 / 0 |
| duplicate_row | exact copy of an earlier row | not a copy | never | 101 / 92,753 / 0 |
| exempt_reporter | some numeric column or debt_to_income_ratio said "Exempt" in the raw file | none did | never | 231 / 92,623 / 0 |
| ltv_implausible | raw loan_to_value_ratio above 150 (now missing) | not above 150, or missing in the raw file | never | 52 / 92,802 / 0 |
| income_nonpositive | raw income at or below 0 (now missing) | above 0, or missing in the raw file | never | 1,915 / 90,939 / 0 |
| loan_over_10m | loan_amount above $10,000,000 | $10,000,000 or less | never | 57 / 92,797 / 0 |

No other two-category column is coded 0 and 1. Columns such as lien_status or open_end_line_of_credit are stored as categories with the publisher's labels; turning any of them into 0/1 would be a recode and needs Austin's approval first.

**Short labels for figures:** `documentation/plot_labels.csv` gives a short display label for each numeric variable (for example "Interest rate (%)"), used on the heat map because the full labels above do not fit on its axes. It also marks the six variables recorded at or after the lending decision. The full labels in the variable table remain the definitions.

## Model analysis file (data/processed/hmda_model.rds, 2026-12-07)

Built by `scripts/13_build_model_data.R`: all 92,854 rows and 17 columns copied unchanged from `hmda_clean.rds`, so each column's definition is the one in "Variables in the processed data" above. No variable is created, renamed or recoded. Columns: action_taken, originated, approved, complete_case, interest_rate, lien_status, loan_purpose, open_end_line_of_credit, loan_to_value_ratio, loan_type, loan_term, dti_num, has_coapplicant, derived_race, debt_to_income_ratio, duplicate_row, loan_over_10m. Coding of the 0/1 targets: see "Variables coded 0 and 1". derived_race was kept for the optional approval predictor allowed by the instructor's exception (it scores 0.055, below the 0.1 rule); Austin later excluded it from the approval model (2026-12-07), so no model output uses it. Any output that does use it carries the disclosure in documentation/proposal.md.

<!-- CODE LISTS START -->
## Code lists for every coded column

Made by `scripts/04_build_code_lists.R` from the raw file (re-run it to rebuild this section). For each coded column: every code, its meaning and the number of raw-file rows that carry it (out of 92,854).

- **Meaning** comes from the publisher's data dictionary saved in `data/raw/hmda_lar_data_fields_saved_2026-12-02.html`, unless the row says FIG.
- **FIG** is the *Filing Instructions Guide for HMDA data collected in 2024*, `documentation/sources/2024-hmda-fig.pdf`. Page numbers are PDF pages; the printed page number is one lower. "Public file only" means the field is added to the public file by the publisher and does not appear in the FIG.
- A code listed with 0 rows is allowed but does not occur in San Diego County 2024. A value marked **not in the dictionary's list** appears in the file but not in that column's list on the dictionary page.
- Number columns (amounts, rates, terms, census figures) have no code list; their special values (NA, Exempt, blank) are explained in the section "Code meanings in the raw data" below.

### conforming_loan_limit

*Indicates whether the reported loan amount exceeds the GSE (government sponsored enterprise) conforming loan limit*  
FIG: public file only

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| C | Conforming | dictionary | 84,141 |
| NC | Nonconforming | dictionary | 8,343 |
| U | Undetermined | dictionary | 0 |
| NA | Not Applicable | dictionary | 370 |

### derived_loan_product_type

*Derived loan product type from Loan Type and Lien Status fields for easier querying of specific records*  
FIG: public file only (built from loan_type and lien_status)

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| Conventional:First Lien | Conventional:First Lien | dictionary | 44,291 |
| FHA:First Lien | FHA:First Lien | dictionary | 6,781 |
| VA:First Lien | VA:First Lien | dictionary | 9,584 |
| FSA/RHS:First Lien | FSA/RHS:First Lien | dictionary | 18 |
| Conventional:Subordinate Lien | Conventional:Subordinate Lien | dictionary | 32,159 |
| FHA:Subordinate Lien | FHA:Subordinate Lien | dictionary | 4 |
| VA:Subordinate Lien | VA:Subordinate Lien | dictionary | 0 |
| FSA/RHS:Subordinate Lien | FSA/RHS:Subordinate Lien | dictionary | 17 |

### derived_dwelling_category

*Derived dwelling type from Construction Method and Total Units fields for easier querying of specific records*  
FIG: public file only (built from construction_method and total_units)

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| Single Family (1-4 Units):Site-Built | Single Family (1-4 Units):Site-Built | dictionary | 90,013 |
| Multifamily:Site-Built (5+ Units) | Multifamily:Site-Built (5+ Units) | dictionary | 0 |
| Single Family (1-4 Units):Manufactured | Single Family (1-4 Units):Manufactured | dictionary | 2,471 |
| Multifamily:Manufactured (5+ Units) | Multifamily:Manufactured (5+ Units) | dictionary | 0 |
| Multifamily:Manufactured | Same as "Multifamily:Manufactured (5+ Units)" in the dictionary; the file leaves off "(5+ Units)"; the publisher does not say why | dictionary | 6 |
| Multifamily:Site-Built | Same as "Multifamily:Site-Built (5+ Units)" in the dictionary; the file leaves off "(5+ Units)"; the publisher does not say why | dictionary | 364 |

### derived_ethnicity

*Single aggregated ethnicity categorization  derived from applicant/borrower and co-applicant/co-borrower ethnicity fields*  
FIG: public file only (built from the ethnicity fields)

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| Hispanic or Latino | Hispanic or Latino | dictionary | 15,125 |
| Not Hispanic or Latino | Not Hispanic or Latino | dictionary | 47,815 |
| Joint | Joint | dictionary | 4,144 |
| Ethnicity Not Available | Ethnicity Not Available | dictionary | 25,744 |
| Free Form Text Only | Free Form Text Only | dictionary | 26 |

### derived_race

*Single aggregated race categorization derived from applicant/borrower and co-applicant/co-borrower race fields*  
FIG: public file only (built from the race fields)

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| American Indian or Alaska Native | American Indian or Alaska Native | dictionary | 702 |
| Asian | Asian | dictionary | 11,325 |
| Black or African American | Black or African American | dictionary | 2,714 |
| Native Hawaiian or Other Pacific Islander | Native Hawaiian or Other Pacific Islander | dictionary | 398 |
| White | White | dictionary | 45,185 |
| 2 or more minority races | 2 or more minority races | dictionary | 271 |
| Joint | Joint | dictionary | 3,534 |
| Free Form Text Only | Free Form Text Only | dictionary | 15 |
| Race Not Available | Race Not Available | dictionary | 28,710 |

### derived_sex

*Single aggregated sex categorization derived from applicant/borrower and co-applicant/co-borrower sex fields*  
FIG: public file only (built from the sex fields)

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| Male | Male | dictionary | 28,455 |
| Female | Female | dictionary | 15,871 |
| Joint | Joint | dictionary | 32,978 |
| Sex Not Available | Sex Not Available | dictionary | 15,550 |

### action_taken

*The action taken on the covered loan or application*  
FIG: p. 61

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Loan originated | dictionary | 46,847 |
| 2 | Application approved but not accepted | dictionary | 3,453 |
| 3 | Application denied | dictionary | 16,515 |
| 4 | Application withdrawn by applicant | dictionary | 13,709 |
| 5 | File closed for incompleteness | dictionary | 4,888 |
| 6 | Purchased loan | dictionary | 7,184 |
| 7 | Preapproval request denied | dictionary | 71 |
| 8 | Preapproval request approved but not accepted | dictionary | 187 |

### purchaser_type

*Type of entity purchasing a covered loan from the institution*  
FIG: pp. 72-73

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 0 | Not applicable | dictionary | 58,491 |
| 1 | Fannie Mae | dictionary | 6,163 |
| 2 | Ginnie Mae | dictionary | 7,101 |
| 3 | Freddie Mac | dictionary | 5,723 |
| 4 | Farmer Mac | dictionary | 1 |
| 5 | Private securitizer | dictionary | 4,281 |
| 6 | Commercial bank, savings bank, or savings association | dictionary | 2,425 |
| 71 | Credit union, mortgage company, or finance company | dictionary | 6,283 |
| 72 | Life insurance company | dictionary | 322 |
| 8 | Affiliate institution | dictionary | 808 |
| 9 | Other type of purchaser | dictionary | 1,256 |

### preapproval

*Whether the covered loan or application involved a request for a preapproval of a home purchase loan under a preapproval program*  
FIG: p. 60

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Preapproval requested | dictionary | 1,518 |
| 2 | Preapproval not requested | dictionary | 91,336 |

### loan_type

*The type of covered loan or application*  
FIG: p. 59

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA) | dictionary | 76,450 |
| 2 | Federal Housing Administration insured (FHA) | dictionary | 6,785 |
| 3 | Veterans Affairs guaranteed (VA) | dictionary | 9,584 |
| 4 | USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA) | dictionary | 35 |

### loan_purpose

*The purpose of covered loan or application*  
FIG: pp. 59-60

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Home purchase | dictionary | 39,132 |
| 2 | Home improvement | dictionary | 13,266 |
| 31 | Refinancing | dictionary | 12,134 |
| 32 | Cash-out refinancing | dictionary | 15,727 |
| 4 | Other purpose | dictionary | 12,457 |
| 5 | Not applicable | dictionary | 138 |

### lien_status

*Lien status of the property securing the covered loan, or in the case of an application, proposed to secure the covered loan*  
FIG: p. 74

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Secured by a first lien | dictionary | 60,674 |
| 2 | Secured by a subordinate lien | dictionary | 32,180 |

### reverse_mortgage

*Whether the covered loan or application is for a reverse mortgage*  
FIG: p. 93

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Reverse mortgage | dictionary | 1,136 |
| 2 | Not a reverse mortgage | dictionary | 91,536 |
| 1111 | Exempt | dictionary | 182 |

### open-end_line_of_credit

*Whether the covered loan or application is for an open-end line of credit*  
FIG: pp. 93-94

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Open-end line of credit | dictionary | 22,761 |
| 2 | Not an open-end line of credit | dictionary | 69,911 |
| 1111 | Exempt | dictionary | 182 |

### business_or_commercial_purpose

*Whether the covered loan or application is primarily for a business or commercial purpose*  
FIG: p. 94

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Primarily for a business or commercial purpose | dictionary | 6,002 |
| 2 | Not primarily for a business or commercial purpose | dictionary | 86,668 |
| 1111 | Exempt | dictionary | 184 |

### hoepa_status

*Whether the covered loan is a high-cost mortgage*  
FIG: p. 74

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | High-cost mortgage | dictionary | 36 |
| 2 | Not a high-cost mortgage | dictionary | 46,504 |
| 3 | Not applicable | dictionary | 46,314 |

### negative_amortization

*Whether the contractual terms include, or would have included, a term that would cause the covered loan to be a negative amortization loan*  
FIG: p. 84

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Negative amortization | dictionary | 342 |
| 2 | No negative amortization | dictionary | 92,330 |
| 1111 | Exempt | dictionary | 182 |

### interest_only_payment

*Whether the contractual terms include, or would have included, interest-only payments*  
FIG: p. 84

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Interest-only payments | dictionary | 11,965 |
| 2 | No interest-only payments | dictionary | 80,707 |
| 1111 | Exempt | dictionary | 182 |

### balloon_payment

*Whether the contractual terms include, or would have included, a balloon payment*  
FIG: p. 84

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Balloon payment | dictionary | 1,975 |
| 2 | No balloon payment | dictionary | 90,697 |
| 1111 | Exempt | dictionary | 182 |

### other_nonamortizing_features

*Whether the contractual terms include, or would have included, any term, other than those described in Paragraphs 1003.4(a)(27)(i), (ii), and (iii) that would allow for payments other than fully amortizing payments during the loan term*  
FIG: p. 85

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Other non-fully amortizing features | dictionary | 333 |
| 2 | No other non-fully amortizing features | dictionary | 92,339 |
| 1111 | Exempt | dictionary | 182 |

### construction_method

*Construction method for the dwelling*  
FIG: p. 60

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Site-built | dictionary | 90,377 |
| 2 | Manufactured home | dictionary | 2,477 |

### occupancy_type

*Occupancy type for the dwelling*  
FIG: pp. 60-61

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Principal residence | dictionary | 83,112 |
| 2 | Second residence | dictionary | 1,389 |
| 3 | Investment property | dictionary | 8,353 |

### manufactured_home_secured_property_type

*Whether the covered loan or application is, or would have been, secured by a manufactured home and land, or by a manufactured home and not land*  
FIG: p. 86

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Manufactured home and land | dictionary | 719 |
| 2 | Manufactured home and not land | dictionary | 1,681 |
| 3 | Not applicable | dictionary | 90,272 |
| 1111 | Exempt | dictionary | 182 |

### manufactured_home_land_property_interest

*The applicant’s or borrower’s land property interest in the land on which a manufactured home is, or will be, located*  
FIG: p. 86

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Direct ownership | dictionary | 738 |
| 2 | Indirect ownership | dictionary | 37 |
| 3 | Paid leasehold | dictionary | 1,574 |
| 4 | Unpaid leasehold | dictionary | 50 |
| 5 | Not applicable | dictionary | 90,273 |
| 1111 | Exempt | dictionary | 182 |

### total_units

*The number of individual dwelling units related to the property securing the covered loan or, in the case of an application, proposed to secure the covered loan*  
FIG: p. 87 (lenders report the number; the public file groups 5 and more into ranges)

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Number of units: 1 | dictionary | 89,837 |
| 2 | Number of units: 2 | dictionary | 1,705 |
| 3 | Number of units: 3 | dictionary | 541 |
| 4 | Number of units: 4 | dictionary | 401 |
| 5-24 | Number of units: 5-24 | dictionary | 269 |
| 25-49 | Number of units: 25-49 | dictionary | 35 |
| 50-99 | Number of units: 50-99 | dictionary | 29 |
| 100-149 | Number of units: 100-149 | dictionary | 15 |
| >149 | Number of units: >149 | dictionary | 22 |

### debt_to_income_ratio

*The ratio, as a percentage, of the applicant’s or borrower’s total monthly debt to the total monthly income relied on in making the credit decision*  
FIG: p. 82 (lenders report the number; the public file groups most values into ranges)

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| <20% | Ratio in the range <20% | dictionary | 2,453 |
| 20%-<30% | Ratio in the range 20%-<30% | dictionary | 5,475 |
| 30%-<36% | Ratio in the range 30%-<36% | dictionary | 6,590 |
| 36% | Exact ratio of 36% (written "36" in the file) | dictionary | 1,452 |
| 37% | Exact ratio of 37% (written "37" in the file) | dictionary | 1,585 |
| 38% | Exact ratio of 38% (written "38" in the file) | dictionary | 1,599 |
| 39% | Exact ratio of 39% (written "39" in the file) | dictionary | 1,821 |
| 40% | Exact ratio of 40% (written "40" in the file) | dictionary | 1,946 |
| 41% | Exact ratio of 41% (written "41" in the file) | dictionary | 2,102 |
| 42% | Exact ratio of 42% (written "42" in the file) | dictionary | 2,473 |
| 43% | Exact ratio of 43% (written "43" in the file) | dictionary | 2,234 |
| 44% | Exact ratio of 44% (written "44" in the file) | dictionary | 2,928 |
| 45% | Exact ratio of 45% (written "45" in the file) | dictionary | 2,271 |
| 46% | Exact ratio of 46% (written "46" in the file) | dictionary | 2,220 |
| 47% | Exact ratio of 47% (written "47" in the file) | dictionary | 2,302 |
| 48% | Exact ratio of 48% (written "48" in the file) | dictionary | 2,658 |
| 49% | Exact ratio of 49% (written "49" in the file) | dictionary | 4,629 |
| 50%-60% | Ratio in the range 50%-60% | dictionary | 7,230 |
| >60% | Ratio in the range >60% | dictionary | 6,190 |
| NA | Not applicable: the requirement to report does not apply (FIG p. 82, note a) | dictionary | 32,522 |
| Exempt | Exempt: lender not reporting under the 2018 HMDA Rule (FIG p. 82, note b) | dictionary | 174 |

### applicant_credit_score_type

*The name and version of the credit scoring model used to generate the credit score, or scores, relied on in making the credit decision*  
FIG: pp. 75-77

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Equifax Beacon 5.0 | dictionary | 17,614 |
| 2 | Experian Fair Isaac | dictionary | 17,305 |
| 3 | FICO Risk Score Classic 04 | dictionary | 12,351 |
| 4 | FICO Risk Score Classic 98 | dictionary | 102 |
| 5 | VantageScore 2.0 | dictionary | 1 |
| 6 | VantageScore 3.0 | dictionary | 20 |
| 7 | More than one credit scoring model | dictionary | 947 |
| 8 | Other credit scoring model | dictionary | 2,923 |
| 9 | Not applicable | dictionary | 34,900 |
| 1111 | Exempt | dictionary | 174 |
| 11 | FICO Score 9 (FIG p. 76; edit p. 120) | FIG | 5,145 |
| 12 | FICO Score 8 (FIG p. 76; edit p. 120) | FIG | 1,033 |
| 13 | FICO Score 10 (FIG p. 76; edit p. 120) | FIG | 1 |
| 14 | FICO Score 10T (FIG p. 76; edit p. 120) | FIG | 252 |
| 15 | VantageScore 4.0 (FIG p. 76; edit p. 120) | FIG | 86 |

### co-applicant_credit_score_type

*The name and version of the credit scoring model used to generate the credit score, or scores, relied on in making the credit decision*  
FIG: pp. 75-77

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Equifax Beacon 5.0 | dictionary | 5,196 |
| 2 | Experian Fair Isaac | dictionary | 4,485 |
| 3 | FICO Risk Score Classic 04 | dictionary | 3,055 |
| 4 | FICO Risk Score Classic 98 | dictionary | 39 |
| 5 | VantageScore 2.0 | dictionary | 1 |
| 6 | VantageScore 3.0 | dictionary | 3 |
| 7 | More than one credit scoring model | dictionary | 348 |
| 8 | Other credit scoring model | dictionary | 718 |
| 9 | Not applicable | dictionary | 42,877 |
| 10 | No co-applicant | dictionary | 34,177 |
| 11 | FICO Score 9 | dictionary | 1,265 |
| 12 | FICO Score 8 | dictionary | 377 |
| 13 | FICO Score 10 | dictionary | 1 |
| 14 | FICO Score 10T | dictionary | 114 |
| 15 | VantageScore 4.0 | dictionary | 24 |
| 1111 | Exempt | dictionary | 174 |

### applicant_ethnicity-1

*Ethnicity of the applicant or borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 15,169 |
| 11 | Mexican | dictionary | 1,165 |
| 12 | Puerto Rican | dictionary | 63 |
| 13 | Cuban | dictionary | 13 |
| 14 | Other Hispanic or Latino | dictionary | 566 |
| 2 | Not Hispanic or Latino | dictionary | 50,108 |
| 3 | Information not provided by applicant in mail, internet, or telephone application | dictionary | 17,800 |
| 4 | Not applicable | dictionary | 7,944 |
| (blank) | Blank (meaning UNDOCUMENTED) | - | 26 |

### applicant_ethnicity-2

*Ethnicity of the applicant or borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 220 |
| 11 | Mexican | dictionary | 7,843 |
| 12 | Puerto Rican | dictionary | 285 |
| 13 | Cuban | dictionary | 113 |
| 14 | Other Hispanic or Latino | dictionary | 1,215 |
| 2 | Not Hispanic or Latino | dictionary | 87 |
| (blank) | Left blank: no further ethnicity given (FIG p. 65, note e) | FIG | 83,091 |

### applicant_ethnicity-3

*Ethnicity of the applicant or borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 1 |
| 11 | Mexican | dictionary | 19 |
| 12 | Puerto Rican | dictionary | 34 |
| 13 | Cuban | dictionary | 12 |
| 14 | Other Hispanic or Latino | dictionary | 100 |
| 2 | Not Hispanic or Latino | dictionary | 12 |
| (blank) | Left blank: no further ethnicity given (FIG p. 65, note e) | FIG | 92,676 |

### applicant_ethnicity-4

*Ethnicity of the applicant or borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 0 |
| 11 | Mexican | dictionary | 0 |
| 12 | Puerto Rican | dictionary | 0 |
| 13 | Cuban | dictionary | 3 |
| 14 | Other Hispanic or Latino | dictionary | 2 |
| 2 | Not Hispanic or Latino | dictionary | 0 |
| (blank) | Left blank: no further ethnicity given (FIG p. 65, note e) | FIG | 92,849 |

### applicant_ethnicity-5

*Ethnicity of the applicant or borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 0 |
| 11 | Mexican | dictionary | 0 |
| 12 | Puerto Rican | dictionary | 0 |
| 13 | Cuban | dictionary | 0 |
| 14 | Other Hispanic or Latino | dictionary | 0 |
| 2 | Not Hispanic or Latino | dictionary | 0 |
| (blank) | Left blank: no further ethnicity given (FIG p. 65, note e) | FIG | 92,854 |

### co-applicant_ethnicity-1

*Ethnicity of the first co-applicant or co-borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 7,459 |
| 11 | Mexican | dictionary | 562 |
| 12 | Puerto Rican | dictionary | 28 |
| 13 | Cuban | dictionary | 10 |
| 14 | Other Hispanic or Latino | dictionary | 210 |
| 2 | Not Hispanic or Latino | dictionary | 23,264 |
| 3 | Information not provided by applicant in mail, internet, or telephone application | dictionary | 8,970 |
| 4 | Not applicable | dictionary | 6,921 |
| 5 | No co-applicant | dictionary | 45,423 |
| (blank) | Blank (meaning UNDOCUMENTED) | - | 7 |

### co-applicant_ethnicity-2

*Ethnicity of the first co-applicant or co-borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 95 |
| 11 | Mexican | dictionary | 4,078 |
| 12 | Puerto Rican | dictionary | 110 |
| 13 | Cuban | dictionary | 47 |
| 14 | Other Hispanic or Latino | dictionary | 477 |
| 2 | Not Hispanic or Latino | dictionary | 41 |
| (blank) | Left blank: no further ethnicity given (FIG p. 65, note e) | FIG | 88,006 |

### co-applicant_ethnicity-3

*Ethnicity of the first co-applicant or co-borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 0 |
| 11 | Mexican | dictionary | 7 |
| 12 | Puerto Rican | dictionary | 14 |
| 13 | Cuban | dictionary | 8 |
| 14 | Other Hispanic or Latino | dictionary | 37 |
| 2 | Not Hispanic or Latino | dictionary | 2 |
| (blank) | Left blank: no further ethnicity given (FIG p. 65, note e) | FIG | 92,786 |

### co-applicant_ethnicity-4

*Ethnicity of the first co-applicant or co-borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 0 |
| 11 | Mexican | dictionary | 0 |
| 12 | Puerto Rican | dictionary | 0 |
| 13 | Cuban | dictionary | 2 |
| 14 | Other Hispanic or Latino | dictionary | 1 |
| 2 | Not Hispanic or Latino | dictionary | 0 |
| (blank) | Left blank: no further ethnicity given (FIG p. 65, note e) | FIG | 92,851 |

### co-applicant_ethnicity-5

*Ethnicity of the first co-applicant or co-borrower*  
FIG: pp. 64-65

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Hispanic or Latino | dictionary | 0 |
| 11 | Mexican | dictionary | 0 |
| 12 | Puerto Rican | dictionary | 0 |
| 13 | Cuban | dictionary | 0 |
| 14 | Other Hispanic or Latino | dictionary | 0 |
| 2 | Not Hispanic or Latino | dictionary | 0 |
| (blank) | Left blank: no further ethnicity given (FIG p. 65, note e) | FIG | 92,854 |

### applicant_ethnicity_observed

*Whether the ethnicity of the applicant or borrower was collected on the basis of visual observation or surname*  
FIG: p. 66

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Collected on the basis of visual observation or surname | dictionary | 1,335 |
| 2 | Not collected on the basis of visual observation or surname | dictionary | 81,773 |
| 3 | Not applicable | dictionary | 9,746 |

### co-applicant_ethnicity_observed

*Whether the ethnicity of the first co-applicant or co-borrower was collected on the basis of visual observation or surname*  
FIG: p. 66

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Collected on the basis of visual observation or surname | dictionary | 571 |
| 2 | Not collected on the basis of visual observation or surname | dictionary | 38,993 |
| 3 | Not applicable | dictionary | 7,867 |
| 4 | No co-applicant | dictionary | 45,423 |

### applicant_race-1

*Race of the applicant or borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 989 |
| 2 | Asian | dictionary | 10,189 |
| 21 | Asian Indian | dictionary | 588 |
| 22 | Chinese | dictionary | 219 |
| 23 | Filipino | dictionary | 815 |
| 24 | Japanese | dictionary | 52 |
| 25 | Korean | dictionary | 94 |
| 26 | Vietnamese | dictionary | 184 |
| 27 | Other Asian | dictionary | 232 |
| 3 | Black or African American | dictionary | 3,108 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 396 |
| 41 | Native Hawaiian | dictionary | 9 |
| 42 | Guamanian or Chamorro | dictionary | 27 |
| 43 | Samoan | dictionary | 17 |
| 44 | Other Pacific Islander | dictionary | 36 |
| 5 | White | dictionary | 47,174 |
| 6 | Information not provided by applicant in mail, internet, or telephone application | dictionary | 20,761 |
| 7 | Not applicable | dictionary | 7,949 |
| (blank) | Blank (meaning UNDOCUMENTED) | - | 15 |

### applicant_race-2

*Race of the applicant or borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 7 |
| 2 | Asian | dictionary | 60 |
| 21 | Asian Indian | dictionary | 1,460 |
| 22 | Chinese | dictionary | 1,443 |
| 23 | Filipino | dictionary | 2,823 |
| 24 | Japanese | dictionary | 220 |
| 25 | Korean | dictionary | 457 |
| 26 | Vietnamese | dictionary | 956 |
| 27 | Other Asian | dictionary | 578 |
| 3 | Black or African American | dictionary | 90 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 78 |
| 41 | Native Hawaiian | dictionary | 47 |
| 42 | Guamanian or Chamorro | dictionary | 78 |
| 43 | Samoan | dictionary | 38 |
| 44 | Other Pacific Islander | dictionary | 132 |
| 5 | White | dictionary | 1,157 |
| (blank) | Left blank: no further race given (FIG p. 68, note e) | FIG | 83,230 |

### applicant_race-3

*Race of the applicant or borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 0 |
| 2 | Asian | dictionary | 1 |
| 21 | Asian Indian | dictionary | 28 |
| 22 | Chinese | dictionary | 71 |
| 23 | Filipino | dictionary | 251 |
| 24 | Japanese | dictionary | 109 |
| 25 | Korean | dictionary | 49 |
| 26 | Vietnamese | dictionary | 73 |
| 27 | Other Asian | dictionary | 80 |
| 3 | Black or African American | dictionary | 9 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 14 |
| 41 | Native Hawaiian | dictionary | 21 |
| 42 | Guamanian or Chamorro | dictionary | 17 |
| 43 | Samoan | dictionary | 11 |
| 44 | Other Pacific Islander | dictionary | 24 |
| 5 | White | dictionary | 101 |
| (blank) | Left blank: no further race given (FIG p. 68, note e) | FIG | 91,995 |

### applicant_race-4

*Race of the applicant or borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 0 |
| 2 | Asian | dictionary | 0 |
| 21 | Asian Indian | dictionary | 2 |
| 22 | Chinese | dictionary | 6 |
| 23 | Filipino | dictionary | 16 |
| 24 | Japanese | dictionary | 11 |
| 25 | Korean | dictionary | 5 |
| 26 | Vietnamese | dictionary | 5 |
| 27 | Other Asian | dictionary | 6 |
| 3 | Black or African American | dictionary | 1 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 3 |
| 41 | Native Hawaiian | dictionary | 14 |
| 42 | Guamanian or Chamorro | dictionary | 13 |
| 43 | Samoan | dictionary | 2 |
| 44 | Other Pacific Islander | dictionary | 16 |
| 5 | White | dictionary | 7 |
| (blank) | Left blank: no further race given (FIG p. 68, note e) | FIG | 92,747 |

### applicant_race-5

*Race of the applicant or borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 0 |
| 2 | Asian | dictionary | 0 |
| 21 | Asian Indian | dictionary | 0 |
| 22 | Chinese | dictionary | 1 |
| 23 | Filipino | dictionary | 2 |
| 24 | Japanese | dictionary | 4 |
| 25 | Korean | dictionary | 3 |
| 26 | Vietnamese | dictionary | 0 |
| 27 | Other Asian | dictionary | 1 |
| 3 | Black or African American | dictionary | 0 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 1 |
| 41 | Native Hawaiian | dictionary | 7 |
| 42 | Guamanian or Chamorro | dictionary | 1 |
| 43 | Samoan | dictionary | 1 |
| 44 | Other Pacific Islander | dictionary | 2 |
| 5 | White | dictionary | 1 |
| (blank) | Left blank: no further race given (FIG p. 68, note e) | FIG | 92,830 |

### co-applicant_race-1

*Race of the first co-applicant or co-borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 363 |
| 2 | Asian | dictionary | 5,008 |
| 21 | Asian Indian | dictionary | 277 |
| 22 | Chinese | dictionary | 107 |
| 23 | Filipino | dictionary | 486 |
| 24 | Japanese | dictionary | 29 |
| 25 | Korean | dictionary | 40 |
| 26 | Vietnamese | dictionary | 111 |
| 27 | Other Asian | dictionary | 111 |
| 3 | Black or African American | dictionary | 1,040 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 192 |
| 41 | Native Hawaiian | dictionary | 4 |
| 42 | Guamanian or Chamorro | dictionary | 7 |
| 43 | Samoan | dictionary | 5 |
| 44 | Other Pacific Islander | dictionary | 26 |
| 5 | White | dictionary | 22,109 |
| 6 | Information not provided by applicant in mail, internet, or telephone application | dictionary | 10,711 |
| 7 | Not applicable | dictionary | 6,863 |
| 8 | No co-applicant | dictionary | 45,358 |
| (blank) | Blank (meaning UNDOCUMENTED) | - | 7 |

### co-applicant_race-2

*Race of the first co-applicant or co-borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 1 |
| 2 | Asian | dictionary | 73 |
| 21 | Asian Indian | dictionary | 667 |
| 22 | Chinese | dictionary | 615 |
| 23 | Filipino | dictionary | 1,595 |
| 24 | Japanese | dictionary | 134 |
| 25 | Korean | dictionary | 202 |
| 26 | Vietnamese | dictionary | 403 |
| 27 | Other Asian | dictionary | 225 |
| 3 | Black or African American | dictionary | 36 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 31 |
| 41 | Native Hawaiian | dictionary | 25 |
| 42 | Guamanian or Chamorro | dictionary | 41 |
| 43 | Samoan | dictionary | 27 |
| 44 | Other Pacific Islander | dictionary | 57 |
| 5 | White | dictionary | 494 |
| (blank) | Left blank: no further race given (FIG p. 68, note e) | FIG | 88,228 |

### co-applicant_race-3

*Race of the first co-applicant or co-borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 0 |
| 2 | Asian | dictionary | 10 |
| 21 | Asian Indian | dictionary | 11 |
| 22 | Chinese | dictionary | 37 |
| 23 | Filipino | dictionary | 118 |
| 24 | Japanese | dictionary | 64 |
| 25 | Korean | dictionary | 22 |
| 26 | Vietnamese | dictionary | 35 |
| 27 | Other Asian | dictionary | 21 |
| 3 | Black or African American | dictionary | 1 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 1 |
| 41 | Native Hawaiian | dictionary | 6 |
| 42 | Guamanian or Chamorro | dictionary | 6 |
| 43 | Samoan | dictionary | 6 |
| 44 | Other Pacific Islander | dictionary | 13 |
| 5 | White | dictionary | 29 |
| (blank) | Left blank: no further race given (FIG p. 68, note e) | FIG | 92,474 |

### co-applicant_race-4

*Race of the first co-applicant or co-borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 0 |
| 2 | Asian | dictionary | 1 |
| 21 | Asian Indian | dictionary | 0 |
| 22 | Chinese | dictionary | 1 |
| 23 | Filipino | dictionary | 4 |
| 24 | Japanese | dictionary | 4 |
| 25 | Korean | dictionary | 4 |
| 26 | Vietnamese | dictionary | 4 |
| 27 | Other Asian | dictionary | 2 |
| 3 | Black or African American | dictionary | 0 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 0 |
| 41 | Native Hawaiian | dictionary | 2 |
| 42 | Guamanian or Chamorro | dictionary | 1 |
| 43 | Samoan | dictionary | 1 |
| 44 | Other Pacific Islander | dictionary | 1 |
| 5 | White | dictionary | 3 |
| (blank) | Left blank: no further race given (FIG p. 68, note e) | FIG | 92,826 |

### co-applicant_race-5

*Race of the first co-applicant or co-borrower*  
FIG: pp. 66-68

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | American Indian or Alaska Native | dictionary | 0 |
| 2 | Asian | dictionary | 0 |
| 21 | Asian Indian | dictionary | 0 |
| 22 | Chinese | dictionary | 0 |
| 23 | Filipino | dictionary | 0 |
| 24 | Japanese | dictionary | 0 |
| 25 | Korean | dictionary | 1 |
| 26 | Vietnamese | dictionary | 1 |
| 27 | Other Asian | dictionary | 0 |
| 3 | Black or African American | dictionary | 0 |
| 4 | Native Hawaiian or Other Pacific Islander | dictionary | 0 |
| 41 | Native Hawaiian | dictionary | 2 |
| 42 | Guamanian or Chamorro | dictionary | 0 |
| 43 | Samoan | dictionary | 0 |
| 44 | Other Pacific Islander | dictionary | 1 |
| 5 | White | dictionary | 0 |
| (blank) | Left blank: no further race given (FIG p. 68, note e) | FIG | 92,849 |

### applicant_race_observed

*Whether the race of the applicant or borrower was collected on the basis of visual observation or surname*  
FIG: p. 69

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Collected on the basis of visual observation or surname | dictionary | 1,335 |
| 2 | Not collected on the basis of visual observation or surname | dictionary | 81,751 |
| 3 | Not applicable | dictionary | 9,768 |

### co-applicant_race_observed

*Whether the race of the first co-applicant or co-borrower was collected on the basis of visual observation or surname*  
FIG: p. 69

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Collected on the basis of visual observation or surname | dictionary | 579 |
| 2 | Not collected on the basis of visual observation or surname | dictionary | 39,039 |
| 3 | Not applicable | dictionary | 7,878 |
| 4 | No co-applicant | dictionary | 45,358 |

### applicant_sex

*Sex of the applicant or borrower*  
FIG: pp. 70-71

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Male | dictionary | 52,000 |
| 2 | Female | dictionary | 25,225 |
| 3 | Information not provided by applicant in mail, internet, or telephone application | dictionary | 7,587 |
| 4 | Not applicable | dictionary | 7,963 |
| 6 | Applicant selected both male and female | dictionary | 79 |

### co-applicant_sex

*Sex of the first co-applicant or co-borrower*  
FIG: pp. 70-71

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Male | dictionary | 11,464 |
| 2 | Female | dictionary | 25,131 |
| 3 | Information not provided by applicant in mail, internet, or telephone application | dictionary | 3,822 |
| 4 | Not applicable | dictionary | 6,969 |
| 5 | No co-applicant | dictionary | 45,416 |
| 6 | Co-applicant selected both male and female | dictionary | 52 |

### applicant_sex_observed

*Whether the sex of the applicant or borrower was collected on the basis of visual observation or surname*  
FIG: p. 70

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Collected on the basis of visual observation or surname | dictionary | 1,383 |
| 2 | Not collected on the basis of visual observation or surname | dictionary | 81,622 |
| 3 | Not applicable | dictionary | 9,849 |

### co-applicant_sex_observed

*Whether the sex of the first co-applicant or co-borrower was collected on the basis of visual observation or surname*  
FIG: p. 70

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Collected on the basis of visual observation or surname | dictionary | 578 |
| 2 | Not collected on the basis of visual observation or surname | dictionary | 38,945 |
| 3 | Not applicable | dictionary | 7,915 |
| 4 | No co-applicant | dictionary | 45,416 |

### applicant_age

*The age of the applicant*  
FIG: p. 71 (lenders report age in years; the public file groups it into bands)

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| <25 | Age band, in years: <25 | dictionary | 1,035 |
| 25-34 | Age band, in years: 25-34 | dictionary | 14,405 |
| 35-44 | Age band, in years: 35-44 | dictionary | 22,270 |
| 45-54 | Age band, in years: 45-54 | dictionary | 18,981 |
| 55-64 | Age band, in years: 55-64 | dictionary | 14,668 |
| 65-74 | Age band, in years: 65-74 | dictionary | 8,793 |
| >74 | Age band, in years: >74 | dictionary | 4,504 |
| 8888 | Not applicable (FIG p. 71) | dictionary | 8,198 |

### co-applicant_age

*The age, in years, of the first co-applicant or co-borrower*  
FIG: p. 71 (lenders report age in years; the public file groups it into bands)

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| < 25 | Age band, in years: < 25 (written "<25" in the file) | dictionary | 743 |
| 25-34 | Age band, in years: 25-34 | dictionary | 8,565 |
| 35-44 | Age band, in years: 35-44 | dictionary | 11,092 |
| 45-54 | Age band, in years: 45-54 | dictionary | 7,887 |
| 55-64 | Age band, in years: 55-64 | dictionary | 6,303 |
| 65-74 | Age band, in years: 65-74 | dictionary | 4,065 |
| > 74 | Age band, in years: > 74 (written ">74" in the file) | dictionary | 1,659 |
| 8888 | Not applicable (FIG p. 71) | dictionary | 7,018 |
| 9999 | No co-applicant (FIG p. 71) | dictionary | 45,522 |

### applicant_age_above_62

*Whether the applicant or borrower age is 62 or above*  
FIG: public file only

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| Yes | Yes | dictionary | 17,085 |
| No | No | dictionary | 67,571 |
| NA | NA: listed without a meaning (UNDOCUMENTED). In this file it occurs on exactly the rows where the matching age is 8888 or 9999 | dictionary | 8,198 |

### co-applicant_age_above_62

*Whether the co-applicant or co-borrower age is 62 or above*  
FIG: public file only

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| Yes | Yes | dictionary | 7,409 |
| No | No | dictionary | 32,905 |
| NA | NA: listed without a meaning (UNDOCUMENTED). In this file it occurs on exactly the rows where the matching age is 8888 or 9999 | dictionary | 52,540 |

### submission_of_application

*Whether the applicant or borrower submitted the application directly to the financial institution*  
FIG: pp. 87-88

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Submitted directly to your institution | dictionary | 56,841 |
| 2 | Not submitted directly to your institution | dictionary | 28,700 |
| 3 | Not applicable | dictionary | 7,130 |
| 1111 | Exempt | dictionary | 183 |

### initially_payable_to_institution

*Whether the obligation arising from the covered loan was, or, in the case of an application, would have been, initially payable to the financial institution*  
FIG: p. 88

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Initially payable to your institution | dictionary | 75,614 |
| 2 | Not initially payable to your institution | dictionary | 7,026 |
| 3 | Not applicable | dictionary | 10,031 |
| 1111 | Exempt | dictionary | 183 |

### aus-1

*The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application*  
FIG: pp. 89-90

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Desktop Underwriter (DU) | dictionary | 24,669 |
| 2 | Loan Prospector (LP) or Loan Product Advisor | dictionary | 7,951 |
| 3 | Technology Open to Approved Lenders (TOTAL) Scorecard | dictionary | 1,930 |
| 4 | Guaranteed Underwriting System (GUS) | dictionary | 12 |
| 5 | Other | dictionary | 4,767 |
| 6 | Not applicable | dictionary | 48,907 |
| 7 | Internal Proprietary System | dictionary | 4,433 |
| 1111 | Exempt | dictionary | 185 |

### aus-2

*The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application*  
FIG: pp. 89-90

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Desktop Underwriter (DU) | dictionary | 2,639 |
| 2 | Loan Prospector (LP) or Loan Product Advisor | dictionary | 4,409 |
| 3 | Technology Open to Approved Lenders (TOTAL) Scorecard | dictionary | 94 |
| 4 | Guaranteed Underwriting System (GUS) | dictionary | 0 |
| 5 | Other | dictionary | 42 |
| 7 | Internal Proprietary System | dictionary | 279 |
| (blank) | Left blank: no further underwriting system used (FIG p. 89, note a) | FIG | 85,391 |

### aus-3

*The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application*  
FIG: pp. 89-90

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Desktop Underwriter (DU) | dictionary | 647 |
| 2 | Loan Prospector (LP) or Loan Product Advisor | dictionary | 335 |
| 3 | Technology Open to Approved Lenders (TOTAL) Scorecard | dictionary | 55 |
| 4 | Guaranteed Underwriting System (GUS) | dictionary | 0 |
| 7 | Internal Proprietary System | dictionary | 236 |
| 5 | Other (FIG p. 89; edit p. 135) | FIG | 766 |
| (blank) | Left blank: no further underwriting system used (FIG p. 89, note a) | FIG | 90,815 |

### aus-4

*The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application*  
FIG: pp. 89-90

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Desktop Underwriter (DU) | dictionary | 420 |
| 2 | Loan Prospector (LP) or Loan Product Advisor | dictionary | 430 |
| 3 | Technology Open to Approved Lenders (TOTAL) Scorecard | dictionary | 33 |
| 4 | Guaranteed Underwriting System (GUS) | dictionary | 0 |
| 7 | Internal Proprietary System | dictionary | 0 |
| 5 | Other (FIG p. 89; edit p. 135) | FIG | 0 |
| (blank) | Left blank: no further underwriting system used (FIG p. 89, note a) | FIG | 91,971 |

### aus-5

*The automated underwriting system(s) (AUS) used by the financial institution to evaluate the application*  
FIG: pp. 89-90

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Desktop Underwriter (DU) | dictionary | 507 |
| 2 | Loan Prospector (LP) or Loan Product Advisor | dictionary | 201 |
| 3 | Technology Open to Approved Lenders (TOTAL) Scorecard | dictionary | 33 |
| 4 | Guaranteed Underwriting System (GUS) | dictionary | 0 |
| 7 | Internal Proprietary System | dictionary | 0 |
| 5 | Other (FIG p. 89; edit p. 135) | FIG | 0 |
| (blank) | Left blank: no further underwriting system used (FIG p. 89, note a) | FIG | 92,113 |

### denial_reason-1

*The principal reason, or reasons, for denial*  
FIG: pp. 77-78

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Debt-to-income ratio | dictionary | 6,591 |
| 2 | Employment history | dictionary | 100 |
| 3 | Credit history | dictionary | 2,237 |
| 4 | Collateral | dictionary | 2,057 |
| 5 | Insufficient cash (downpayment, closing costs) | dictionary | 473 |
| 6 | Unverifiable information | dictionary | 560 |
| 7 | Credit application incomplete | dictionary | 2,739 |
| 8 | Mortgage insurance denied | dictionary | 4 |
| 9 | Other | dictionary | 1,817 |
| 10 | Not applicable | dictionary | 76,139 |
| 1111 | Exempt (FIG p. 78) | FIG | 137 |

### denial_reason-2

*The principal reason, or reasons, for denial*  
FIG: pp. 77-78

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Debt-to-income ratio | dictionary | 562 |
| 2 | Employment history | dictionary | 105 |
| 3 | Credit history | dictionary | 574 |
| 4 | Collateral | dictionary | 466 |
| 5 | Insufficient cash (downpayment, closing costs) | dictionary | 252 |
| 6 | Unverifiable information | dictionary | 291 |
| 7 | Credit application incomplete | dictionary | 168 |
| 8 | Mortgage insurance denied | dictionary | 2 |
| 9 | Other | dictionary | 652 |
| (blank) | Left blank: fewer reasons, or not applicable / exempt in reason 1 (FIG p. 78, notes b-d) | FIG | 89,782 |

### denial_reason-3

*The principal reason, or reasons, for denial*  
FIG: pp. 77-78

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Debt-to-income ratio | dictionary | 31 |
| 2 | Employment history | dictionary | 13 |
| 3 | Credit history | dictionary | 29 |
| 4 | Collateral | dictionary | 79 |
| 5 | Insufficient cash (downpayment, closing costs) | dictionary | 73 |
| 6 | Unverifiable information | dictionary | 68 |
| 7 | Credit application incomplete | dictionary | 36 |
| 8 | Mortgage insurance denied | dictionary | 3 |
| 9 | Other | dictionary | 166 |
| (blank) | Left blank: fewer reasons, or not applicable / exempt in reason 1 (FIG p. 78, notes b-d) | FIG | 92,356 |

### denial_reason-4

*The principal reason, or reasons, for denial*  
FIG: pp. 77-78

| Code | Meaning | Source | Rows |
| --- | --- | --- | --- |
| 1 | Debt-to-income ratio | dictionary | 2 |
| 2 | Employment history | dictionary | 1 |
| 3 | Credit history | dictionary | 4 |
| 4 | Collateral | dictionary | 2 |
| 5 | Insufficient cash (downpayment, closing costs) | dictionary | 5 |
| 6 | Unverifiable information | dictionary | 5 |
| 7 | Credit application incomplete | dictionary | 3 |
| 8 | Mortgage insurance denied | dictionary | 0 |
| 9 | Other | dictionary | 55 |
| (blank) | Left blank: fewer reasons, or not applicable / exempt in reason 1 (FIG p. 78, notes b-d) | FIG | 92,777 |

### Check

71 coded columns listed. In every one, the row counts add up to 92,854. 6 columns have values whose meaning is UNDOCUMENTED: applicant_ethnicity-1 (26 rows), co-applicant_ethnicity-1 (7 rows), applicant_race-1 (15 rows), co-applicant_race-1 (7 rows), applicant_age_above_62 (8,198 rows), co-applicant_age_above_62 (52,540 rows).
<!-- CODE LISTS END -->

## Code meanings in the raw data (checked 2026-12-05)

These are the special codes and unlisted values found in the Prompt 5.1 audit (problems 9, 10, 13, 14 and 18 in `documentation/data_audit.md`), looked up column by column. The variable rows above will be filled in at Prompt 5.4, from the processed file.

Sources:
- **FIG** = *Filing Instructions Guide for HMDA data collected in 2024* (CFPB, version 1.2, November 2023), saved as `documentation/sources/2024-hmda-fig.pdf`. Page numbers are PDF page numbers; the number printed at the foot of each page is one lower. The FIG is written for lenders reporting the full record, so its field names differ from the public file (for example "Age of Applicant or Borrower" for applicant_age).
- **Public dictionary** = *Public HMDA LAR Data Fields*, saved as `data/raw/hmda_lar_data_fields_saved_2026-12-02.html` (rechecked against the live page on 2026-12-05: same entries).

| Column(s) | Value | Meaning | Source |
| --- | --- | --- | --- |
| reverse_mortgage, open-end_line_of_credit, business_or_commercial_purpose, negative_amortization, interest_only_payment, balloon_payment, other_nonamortizing_features, manufactured_home_secured_property_type, manufactured_home_land_property_interest, submission_of_application, initially_payable_to_institution, aus-1, applicant_credit_score_type, co-applicant_credit_score_type | 1111 | Exempt: the lender is not required to report this field under the 2018 HMDA Rule | Public dictionary (each column's list); FIG pp. 76 (credit score models), 84–86 (loan features, manufactured home), 88 (submission, payable to), 89 (AUS), 93–94 (reverse mortgage, open-end, business purpose) |
| denial_reason-1 | 1111 | Exempt: the lender is not reporting Reason for Denial under the 2018 HMDA Rule; the other denial-reason fields are then left blank. The public dictionary leaves this code out of its list | FIG p. 78 (Code 1111—Exempt, note c) |
| loan_to_value_ratio, interest_rate, rate_spread, total_loan_costs, total_points_and_fees, origination_charges, discount_points, lender_credits, loan_term, prepayment_penalty_term, intro_rate_period, property_value, multifamily_affordable_units, debt_to_income_ratio | Exempt (text) | Exempt: the lender is not reporting this field under the 2018 HMDA Rule | FIG, each field's note b (for example pp. 80, 81, 82, 83) |
| same numeric columns, plus income | NA (text) | The requirement to report the field does not apply to this loan or application (for example, pricing fields on an application that was denied) | FIG, each field's note a (for example income p. 72, discount points p. 80, debt-to-income p. 82, combined loan-to-value p. 83) |
| discount_points, lender_credits | blank | **None were paid / none were provided.** The FIG says to leave the field blank when no points were paid or no lender credits were given, and to enter NA only when the field does not apply. So blank and NA mean different things here | FIG p. 80 (discount points), p. 81 (lender credits); edits on pp. 127–128 ("a number greater than 0, blank, Exempt, or NA") |
| applicant_age, co-applicant_age | 8888 | Not applicable: the requirement to report age does not apply (the FIG's own edit uses it when the applicant is not a natural person, such as a company or trust) | FIG p. 71 (Code 8888—Not applicable, note a); p. 118 (edit) |
| co-applicant_age | 9999 | No co-applicant | FIG p. 71 (Code 9999—No co-applicant, note b) |
| co-applicant_age | <25, >74 | Same age bands as "< 25" and "> 74" in the public dictionary, which writes them with a space; the file writes them without one, the same way the dictionary writes them for applicant_age. A spelling difference, not a different value | Public dictionary (applicant_age and co-applicant_age lists) |
| applicant_credit_score_type | 11, 12, 13, 14, 15 | 11 = FICO Score 9; 12 = FICO Score 8; 13 = FICO Score 10; 14 = FICO Score 10T; 15 = VantageScore 4.0. Valid for the applicant as well as the co-applicant in 2024; the public dictionary lists them only under co-applicant. (Note k on FIG p. 77 has a typo, "Use Code 15 for FICO Score 10T"; the code list on p. 76 gives 15 = VantageScore 4.0) | FIG p. 76 (code list), p. 77 (notes g–k), p. 120 (edit: applicant model "must equal 1111, 1, 2, … 9, 11, 12, 13, 14 or 15") |
| aus-3 (also allowed in aus-2, aus-4, aus-5) | 5 | Other: an automated underwriting system that is not listed and is not the lender's own internal system. Allowed in all five AUS fields; the public dictionary leaves it out of the aus-3 to aus-5 lists | FIG p. 89 (Code 5—Other), p. 90 (note c), p. 135 (edit: AUS 2–5 "must equal 1, 2, 3, 4, 5, 7 or be left blank") |
| derived_dwelling_category | Multifamily:Site-Built, Multifamily:Manufactured | The dictionary writes these as "Multifamily:Site-Built (5+ Units)" and "Multifamily:Manufactured (5+ Units)". The file leaves off "(5+ Units)". Neither source says why. Each label is defined as built from Construction Method and Total Units | Public dictionary (derived_dwelling_category) — reason for the shorter label UNDOCUMENTED |
| income | 1111 (2 rows) | Not a code. The FIG lists no special codes for income; it is a whole number in thousands of dollars, and the guide says negative numbers are accepted. 1111 means $1,111,000 | FIG p. 72 (Income), p. 118 (edit: "a positive or negative integer … or NA") |
| tract_one_to_four_family_homes | 1111 (85 rows) | Not a code. Census fields list only "Varying values" and no codes, so 1111 is a count of homes | Public dictionary (Census fields section) |
| loan_to_value_ratio | (column name) | **UNDOCUMENTED.** Neither source defines a field with this name. The public dictionary has combined_loan_to_value_ratio ("the ratio of the total amount of debt secured by the property to the value of the property relied on in making the credit decision"), and the FIG has only one loan-to-value field, Combined Loan-to-Value Ratio (pp. 82–83). Neither says that loan_to_value_ratio is that field | Public dictionary; FIG pp. 82–83 |
| applicant_age | (column name) | The public dictionary has no entry headed applicant_age. Its entry headed "ageapplicant" reads "The age of the applicant", with the same bands seen in the file. That heading is broken on the publisher's page, so the link to this column is UNCONFIRMED. The FIG's matching field is Age of Applicant or Borrower | Public dictionary; FIG p. 71 |
| 8888 and 9999 in the public dictionary | — | The public dictionary lists 8888 and 9999 as allowed age values but does not explain them; their meanings above come from the FIG | — |
