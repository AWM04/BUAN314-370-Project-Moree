# Data audit

Prompt 5.1: what the raw data looked like before cleaning. Made by `scripts/02_audit_raw_data.R`,
which only reads `data/raw/county_06073.csv` and changes nothing. Re-run the script to rebuild this page.

- File: `data/raw/county_06073.csv`, 92,854 rows, 99 columns.
- One row is one mortgage application or loan record. The file has **no identifier column**.
- Every column was read as text so that nothing was converted before being checked.
- A cell counts as **missing** when it is empty or holds the text `NA`. Note that in some columns the publisher uses `NA` as a real code (for example conforming_loan_limit NA = Not Applicable), so the missing share there includes that code.
- Numeric columns: statistics use only cells that read as numbers; text such as Exempt is counted separately in the last column. Special codes (1111, 8888, 9999) are not in numeric columns.
- 'Row' in the examples is the row number in the raw file, counting the first row after the header as 1.

## 1. Profile of every column

| Column | Type | Share missing | Distinct values | Min | Median | Mean | Max | Most common values (count) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| activity_year | categorical / code (text) | 0.00% (0) | 1 | — | — | — | — | 2024 (92,854) |
| lei | categorical / code (text) | 0.00% (0) | 705 | — | — | — | — | 549300HW662MN1WU8550 (9,189); 5493003GQDUH26DNNH17 (5,244); 549300FGXN1K3HLB1R50 (4,572); 6BYL5QZYBDK8S7L73M02 (3,883); B4TYDEB6GKMZO031MB27 (2,876) |
| derived_msa-md | categorical / code (text) | 0.00% (0) | 1 | — | — | — | — | 41740 (92,854) |
| state_code | categorical / code (text) | 0.05% (46) | 2 | — | — | — | — | CA (92,808); NA (46) |
| county_code | categorical / code (text) | 0.00% (0) | 1 | — | — | — | — | 06073 (92,854) |
| census_tract | categorical / code (text) | 0.15% (141) | 727 | — | — | — | — | 06073013317 (1,727); 06073010015 (608); 06073019002 (563); 06073019105 (477); 06073017059 (438) |
| conforming_loan_limit | categorical / code (text) | 0.40% (370) | 3 | — | — | — | — | C (84,141); NC (8,343); NA (370) |
| derived_loan_product_type | categorical / code (text) | 0.00% (0) | 7 | — | — | — | — | Conventional:First Lien (44,291); Conventional:Subordinate Lien (32,159); VA:First Lien (9,584); FHA:First Lien (6,781); FSA/RHS:First Lien (18) |
| derived_dwelling_category | categorical / code (text) | 0.00% (0) | 4 | — | — | — | — | Single Family (1-4 Units):Site-Built (90,013); Single Family (1-4 Units):Manufactured (2,471); Multifamily:Site-Built (364); Multifamily:Manufactured (6) |
| derived_ethnicity | categorical / code (text) | 0.00% (0) | 5 | — | — | — | — | Not Hispanic or Latino (47,815); Ethnicity Not Available (25,744); Hispanic or Latino (15,125); Joint (4,144); Free Form Text Only (26) |
| derived_race | categorical / code (text) | 0.00% (0) | 9 | — | — | — | — | White (45,185); Race Not Available (28,710); Asian (11,325); Joint (3,534); Black or African American (2,714) |
| derived_sex | categorical / code (text) | 0.00% (0) | 4 | — | — | — | — | Joint (32,978); Male (28,455); Female (15,871); Sex Not Available (15,550) |
| action_taken | categorical / code (text) | 0.00% (0) | 8 | — | — | — | — | 1 (46,847); 3 (16,515); 4 (13,709); 6 (7,184); 5 (4,888) |
| purchaser_type | categorical / code (text) | 0.00% (0) | 11 | — | — | — | — | 0 (58,491); 2 (7,101); 71 (6,283); 1 (6,163); 3 (5,723) |
| preapproval | categorical / code (text) | 0.00% (0) | 2 | — | — | — | — | 2 (91,336); 1 (1,518) |
| loan_type | categorical / code (text) | 0.00% (0) | 4 | — | — | — | — | 1 (76,450); 3 (9,584); 2 (6,785); 4 (35) |
| loan_purpose | categorical / code (text) | 0.00% (0) | 6 | — | — | — | — | 1 (39,132); 32 (15,727); 2 (13,266); 4 (12,457); 31 (12,134) |
| lien_status | categorical / code (text) | 0.00% (0) | 2 | — | — | — | — | 1 (60,674); 2 (32,180) |
| reverse_mortgage | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (91,536); 1 (1,136); 1111 (182) |
| open-end_line_of_credit | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (69,911); 1 (22,761); 1111 (182) |
| business_or_commercial_purpose | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (86,668); 1 (6,002); 1111 (184) |
| loan_amount | numeric (stored as text) | 0.00% (0) | 527 | 5,000 | 455,000 | 569,497 | 2,650,000,000 | — |
| loan_to_value_ratio | numeric (stored as text) | 32.04% (29,753) | 32,408 | 0.009 | 69.86 | 751.673 | 43,125,900 | non-number text: Exempt (174) |
| interest_rate | numeric (stored as text) | 37.94% (35,227) | 1,911 | 0 | 6.99 | 7.3899 | 17.125 | non-number text: Exempt (174) |
| rate_spread | numeric (stored as text) | 51.78% (48,078) | 8,711 | -8.22 | 0.301 | 0.703927 | 9.616 | non-number text: Exempt (231) |
| hoepa_status | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (46,504); 3 (46,314); 1 (36) |
| total_loan_costs | numeric (stored as text) | 59.52% (55,266) | 29,929 | 0 | 8,288.65 | 10,949.2 | 239,772 | non-number text: Exempt (182) |
| total_points_and_fees | numeric (stored as text) | 98.31% (91,284) | 846 | 0 | 3,564.59 | 4,608.76 | 89,955.1 | non-number text: Exempt (182) |
| origination_charges | numeric (stored as text) | 58.89% (54,682) | 17,720 | 0 | 2,175.52 | 4,867.11 | 208,790 | non-number text: Exempt (182) |
| discount_points | numeric (stored as text) | 80.88% (75,102) | 13,741 | 0.01 | 4,000 | 6,268.29 | 99,120 | non-number text: Exempt (182) |
| lender_credits | numeric (stored as text) | 84.36% (78,334) | 9,262 | 0.01 | 1,000 | 2,767.46 | 121,514 | non-number text: Exempt (182) |
| loan_term | numeric (stored as text) | 2.01% (1,868) | 194 | 1 | 360 | 332.199 | 671 | non-number text: Exempt (182) |
| prepayment_penalty_term | numeric (stored as text) | 96.44% (89,551) | 9 | 2 | 36 | 34.1336 | 60 | non-number text: Exempt (182) |
| intro_rate_period | numeric (stored as text) | 74.79% (69,447) | 39 | 1 | 1 | 18.1924 | 360 | non-number text: Exempt (182) |
| negative_amortization | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (92,330); 1 (342); 1111 (182) |
| interest_only_payment | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (80,707); 1 (11,965); 1111 (182) |
| balloon_payment | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (90,697); 1 (1,975); 1111 (182) |
| other_nonamortizing_features | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (92,339); 1 (333); 1111 (182) |
| property_value | numeric (stored as text) | 22.43% (20,831) | 732 | 5,000 | 905,000 | 1,220,950 | 2,147,480,000 | non-number text: Exempt (182) |
| construction_method | categorical / code (text) | 0.00% (0) | 2 | — | — | — | — | 1 (90,377); 2 (2,477) |
| occupancy_type | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 1 (83,112); 3 (8,353); 2 (1,389) |
| manufactured_home_secured_property_type | categorical / code (text) | 0.00% (0) | 4 | — | — | — | — | 3 (90,272); 2 (1,681); 1 (719); 1111 (182) |
| manufactured_home_land_property_interest | categorical / code (text) | 0.00% (0) | 6 | — | — | — | — | 5 (90,273); 3 (1,574); 1 (738); 1111 (182); 4 (50) |
| total_units | categorical / code (text) | 0.00% (0) | 9 | — | — | — | — | 1 (89,837); 2 (1,705); 3 (541); 4 (401); 5-24 (269) |
| multifamily_affordable_units | numeric (stored as text) | 99.44% (92,338) | 16 | 0 | 0 | 7.94012 | 100 | non-number text: Exempt (182) |
| income | numeric (stored as text) | 12.80% (11,886) | 1,958 | -5,601 | 168 | 246.795 | 192,431 | — |
| debt_to_income_ratio | categorical / code (text) | 35.02% (32,522) | 21 | — | — | — | — | NA (32,522); 50%-60% (7,230); 30%-<36% (6,590); >60% (6,190); 20%-<30% (5,475) |
| applicant_credit_score_type | categorical / code (text) | 0.00% (0) | 15 | — | — | — | — | 9 (34,900); 1 (17,614); 2 (17,305); 3 (12,351); 11 (5,145) |
| co-applicant_credit_score_type | categorical / code (text) | 0.00% (0) | 16 | — | — | — | — | 9 (42,877); 10 (34,177); 1 (5,196); 2 (4,485); 3 (3,055) |
| applicant_ethnicity-1 | categorical / code (text) | 0.03% (26) | 9 | — | — | — | — | 2 (50,108); 3 (17,800); 1 (15,169); 4 (7,944); 11 (1,165) |
| applicant_ethnicity-2 | categorical / code (text) | 89.49% (83,091) | 7 | — | — | — | — | (blank) (83,091); 11 (7,843); 14 (1,215); 12 (285); 1 (220) |
| applicant_ethnicity-3 | categorical / code (text) | 99.81% (92,676) | 7 | — | — | — | — | (blank) (92,676); 14 (100); 12 (34); 11 (19); 13 (12) |
| applicant_ethnicity-4 | categorical / code (text) | 99.99% (92,849) | 3 | — | — | — | — | (blank) (92,849); 13 (3); 14 (2) |
| applicant_ethnicity-5 | categorical / code (text) | 100.00% (92,854) | 1 | — | — | — | — | (blank) (92,854) |
| co-applicant_ethnicity-1 | categorical / code (text) | 0.01% (7) | 10 | — | — | — | — | 5 (45,423); 2 (23,264); 3 (8,970); 1 (7,459); 4 (6,921) |
| co-applicant_ethnicity-2 | categorical / code (text) | 94.78% (88,006) | 7 | — | — | — | — | (blank) (88,006); 11 (4,078); 14 (477); 12 (110); 1 (95) |
| co-applicant_ethnicity-3 | categorical / code (text) | 99.93% (92,786) | 6 | — | — | — | — | (blank) (92,786); 14 (37); 12 (14); 13 (8); 11 (7) |
| co-applicant_ethnicity-4 | categorical / code (text) | 100.00% (92,851) | 3 | — | — | — | — | (blank) (92,851); 13 (2); 14 (1) |
| co-applicant_ethnicity-5 | categorical / code (text) | 100.00% (92,854) | 1 | — | — | — | — | (blank) (92,854) |
| applicant_ethnicity_observed | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (81,773); 3 (9,746); 1 (1,335) |
| co-applicant_ethnicity_observed | categorical / code (text) | 0.00% (0) | 4 | — | — | — | — | 4 (45,423); 2 (38,993); 3 (7,867); 1 (571) |
| applicant_race-1 | categorical / code (text) | 0.02% (15) | 19 | — | — | — | — | 5 (47,174); 6 (20,761); 2 (10,189); 7 (7,949); 3 (3,108) |
| applicant_race-2 | categorical / code (text) | 89.64% (83,230) | 17 | — | — | — | — | (blank) (83,230); 23 (2,823); 21 (1,460); 22 (1,443); 5 (1,157) |
| applicant_race-3 | categorical / code (text) | 99.07% (91,995) | 16 | — | — | — | — | (blank) (91,995); 23 (251); 24 (109); 5 (101); 27 (80) |
| applicant_race-4 | categorical / code (text) | 99.88% (92,747) | 15 | — | — | — | — | (blank) (92,747); 23 (16); 44 (16); 41 (14); 42 (13) |
| applicant_race-5 | categorical / code (text) | 99.97% (92,830) | 12 | — | — | — | — | (blank) (92,830); 41 (7); 24 (4); 25 (3); 23 (2) |
| co-applicant_race-1 | categorical / code (text) | 0.01% (7) | 20 | — | — | — | — | 8 (45,358); 5 (22,109); 6 (10,711); 7 (6,863); 2 (5,008) |
| co-applicant_race-2 | categorical / code (text) | 95.02% (88,228) | 17 | — | — | — | — | (blank) (88,228); 23 (1,595); 21 (667); 22 (615); 5 (494) |
| co-applicant_race-3 | categorical / code (text) | 99.59% (92,474) | 16 | — | — | — | — | (blank) (92,474); 23 (118); 24 (64); 22 (37); 26 (35) |
| co-applicant_race-4 | categorical / code (text) | 99.97% (92,826) | 13 | — | — | — | — | (blank) (92,826); 23 (4); 24 (4); 25 (4); 26 (4) |
| co-applicant_race-5 | categorical / code (text) | 99.99% (92,849) | 5 | — | — | — | — | (blank) (92,849); 41 (2); 25 (1); 26 (1); 44 (1) |
| applicant_race_observed | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (81,751); 3 (9,768); 1 (1,335) |
| co-applicant_race_observed | categorical / code (text) | 0.00% (0) | 4 | — | — | — | — | 4 (45,358); 2 (39,039); 3 (7,878); 1 (579) |
| applicant_sex | categorical / code (text) | 0.00% (0) | 5 | — | — | — | — | 1 (52,000); 2 (25,225); 4 (7,963); 3 (7,587); 6 (79) |
| co-applicant_sex | categorical / code (text) | 0.00% (0) | 6 | — | — | — | — | 5 (45,416); 2 (25,131); 1 (11,464); 4 (6,969); 3 (3,822) |
| applicant_sex_observed | categorical / code (text) | 0.00% (0) | 3 | — | — | — | — | 2 (81,622); 3 (9,849); 1 (1,383) |
| co-applicant_sex_observed | categorical / code (text) | 0.00% (0) | 4 | — | — | — | — | 4 (45,416); 2 (38,945); 3 (7,915); 1 (578) |
| applicant_age | categorical / code (text) | 0.00% (0) | 8 | — | — | — | — | 35-44 (22,270); 45-54 (18,981); 55-64 (14,668); 25-34 (14,405); 65-74 (8,793) |
| co-applicant_age | categorical / code (text) | 0.00% (0) | 9 | — | — | — | — | 9999 (45,522); 35-44 (11,092); 25-34 (8,565); 45-54 (7,887); 8888 (7,018) |
| applicant_age_above_62 | categorical / code (text) | 8.83% (8,198) | 3 | — | — | — | — | No (67,571); Yes (17,085); NA (8,198) |
| co-applicant_age_above_62 | categorical / code (text) | 56.58% (52,540) | 3 | — | — | — | — | NA (52,540); No (32,905); Yes (7,409) |
| submission_of_application | categorical / code (text) | 0.00% (0) | 4 | — | — | — | — | 1 (56,841); 2 (28,700); 3 (7,130); 1111 (183) |
| initially_payable_to_institution | categorical / code (text) | 0.00% (0) | 4 | — | — | — | — | 1 (75,614); 3 (10,031); 2 (7,026); 1111 (183) |
| aus-1 | categorical / code (text) | 0.00% (0) | 8 | — | — | — | — | 6 (48,907); 1 (24,669); 2 (7,951); 5 (4,767); 7 (4,433) |
| aus-2 | categorical / code (text) | 91.96% (85,391) | 6 | — | — | — | — | (blank) (85,391); 2 (4,409); 1 (2,639); 7 (279); 3 (94) |
| aus-3 | categorical / code (text) | 97.80% (90,815) | 6 | — | — | — | — | (blank) (90,815); 5 (766); 1 (647); 2 (335); 7 (236) |
| aus-4 | categorical / code (text) | 99.05% (91,971) | 4 | — | — | — | — | (blank) (91,971); 2 (430); 1 (420); 3 (33) |
| aus-5 | categorical / code (text) | 99.20% (92,113) | 4 | — | — | — | — | (blank) (92,113); 1 (507); 2 (201); 3 (33) |
| denial_reason-1 | categorical / code (text) | 0.00% (0) | 11 | — | — | — | — | 10 (76,139); 1 (6,591); 7 (2,739); 3 (2,237); 4 (2,057) |
| denial_reason-2 | categorical / code (text) | 96.69% (89,782) | 10 | — | — | — | — | (blank) (89,782); 9 (652); 3 (574); 1 (562); 4 (466) |
| denial_reason-3 | categorical / code (text) | 99.46% (92,356) | 10 | — | — | — | — | (blank) (92,356); 9 (166); 4 (79); 5 (73); 6 (68) |
| denial_reason-4 | categorical / code (text) | 99.92% (92,777) | 9 | — | — | — | — | (blank) (92,777); 9 (55); 5 (5); 6 (5); 3 (4) |
| tract_population | numeric (stored as text) | 0.00% (0) | 675 | 0 | 4,864 | 5,117.89 | 37,892 | — |
| tract_minority_population_percent | numeric (stored as text) | 0.00% (0) | 689 | 0 | 50.23 | 53.9493 | 98.34 | — |
| ffiec_msa_md_median_family_income | numeric (stored as text) | 0.00% (0) | 1 | 119,500 | 119,500 | 119,500 | 119,500 | — |
| tract_to_msa_income_percentage | numeric (stored as text) | 0.00% (0) | 170 | 0 | 108 | 112.916 | 261 | — |
| tract_owner_occupied_units | numeric (stored as text) | 0.00% (0) | 575 | 0 | 1,012 | 1,071.88 | 2,863 | — |
| tract_one_to_four_family_homes | numeric (stored as text) | 0.00% (0) | 605 | 0 | 1,351 | 1,411.98 | 7,708 | — |
| tract_median_age_of_housing_units | numeric (stored as text) | 0.00% (0) | 65 | 0 | 41 | 39.5667 | 78 | — |

## 2. Problems found

Summary (details and three example rows for each are below):

| # | Problem | Count |
| --- | --- | --- |
|  1 | No identifier column, and exact duplicate rows | 101 extra copies (189 rows in 88 groups of identical rows) |
|  2 | loan_to_value_ratio above 150 | 52 |
|  3 | income at or below 0 | 1,915 (1,849 equal to 0, 66 below 0) |
|  4 | property_value of 2,147,483,647 | 1 |
|  5 | interest_rate of 0 | 76 (69 of them on originated loans) |
|  6 | Largest values of loan_amount (for you to judge) | max = 2,650,005,000 |
|  7 | Largest values of income (for you to judge) | max = 192,431 |
|  8 | Census tract fields equal to 0 | 141 rows with tract_population = 0 |
|  9 | Text "Exempt" inside numeric columns | 2,399 cells in 13 columns (174 rows have Exempt in interest_rate) |
| 10 | Special codes 1111, 8888 and 9999 | 2,763 cells of 1111, 15,216 of 8888, 45,522 of 9999 |
| 11 | debt_to_income_ratio mixes exact values with ranges | 32,220 exact values (36 to 49), 27,938 ranges, 32,522 NA, 174 Exempt |
| 12 | The same number written more than one way | 8 numeric columns (table below) |
| 13 | Missing written two ways (blank and "NA") in the same column | 2 columns: discount_points, lender_credits |
| 14 | Values spelled differently from, or missing in, the data dictionary | 5 columns (table below) |
| 15 | state_code written as NA | 46 |
| 16 | Dates outside the stated period (2024) | 0 rows |
| 17 | Columns that would be read as the wrong type | 13 numeric columns contain text; plus total_units, census_tract and county_code (see explanation) |
| 18 | Columns the data dictionary does not explain | 2 columns: loan_to_value_ratio, applicant_age |

### 1. No identifier column, and exact duplicate rows

**Count:** 101 extra copies (189 rows in 88 groups of identical rows)

The file has no column that identifies an application (the publisher removes it), so 'duplicated identifier' cannot be checked directly. Instead every one of the 99 columns was compared: 189 rows are identical to at least one other row. Keeping one copy of each would remove 101 rows. The examples show two groups, two identical rows each. Without an identifier we cannot tell a true double entry from two different applications that look the same.

Example rows:

| row | lei | census_tract | action_taken | loan_amount | interest_rate | income | property_value |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 67,433 | 213800XR2TCBQJSF1X93 | 06073020110 | 4 | 1005000.0 | NA | NA | NA |
| 67,434 | 213800XR2TCBQJSF1X93 | 06073020110 | 4 | 1005000.0 | NA | NA | NA |
| 71,605 | 254900114YHTRFBALC74 | 06073017702 | 1 | 2375000.0 | 10.000 | NA | 1455000 |
| 71,606 | 254900114YHTRFBALC74 | 06073017702 | 1 | 2375000.0 | 10.000 | NA | 1455000 |

### 2. loan_to_value_ratio above 150

**Count:** 52

A loan-to-value ratio is a percentage; above 150 means the debt is more than 1.5 times the property value.

Example rows:

| row | loan_to_value_ratio | loan_amount | property_value | action_taken |
| --- | --- | --- | --- | --- |
| 6,598 | 277.80200 | 35000.0 | 55000 | 3 |
| 6,753 | 200.00000 | 105000.0 | 55000 | 3 |
| 6,984 | 892.85700 | 255000.0 | 25000 | 3 |

### 3. income at or below 0

**Count:** 1,915 (1,849 equal to 0, 66 below 0)

Income is in thousands of dollars per year. Zero or negative income is implausible for a mortgage applicant.

Example rows:

| row | income | loan_amount | action_taken | debt_to_income_ratio |
| --- | --- | --- | --- | --- |
| 640 | 0 | 665000.0 | 3 | NA |
| 4,050 | -39 | 605000.0 | 3 | <20% |
| 6,257 | -95 | 265000.0 | 3 | <20% |

### 4. property_value of 2,147,483,647

**Count:** 1

2,147,483,647 is the largest number many computer systems can store, so it looks like a placeholder, not a real value.

Example rows:

| row | property_value | loan_amount | loan_to_value_ratio | action_taken |
| --- | --- | --- | --- | --- |
| 11,212 | 2147483647 | 2.650005E9 | 66.3 | 1 |

### 5. interest_rate of 0

**Count:** 76 (69 of them on originated loans)

A 0% mortgage rate is implausible for nearly all loans.

Example rows:

| row | interest_rate | action_taken | loan_type | loan_purpose | loan_amount |
| --- | --- | --- | --- | --- | --- |
| 1,219 | 0 | 1 | 1 | 1 | 5000.0 |
| 1,722 | 0 | 1 | 1 | 1 | 155000.0 |
| 1,846 | 0 | 1 | 1 | 1 | 155000.0 |

### 6. Largest values of loan_amount (for you to judge)

**Count:** max = 2,650,005,000

No rule says these are wrong; they are shown so you can decide. The file writes some large amounts in scientific notation (2.650005E9 = 2,650,005,000).

Example rows:

| row | loan_amount | income | property_value | total_units | action_taken |
| --- | --- | --- | --- | --- | --- |
| 11,212 | 2.650005E9 | NA | 2147483647 | >149 | 1 |
| 41,272 | 9.0005E7 | NA | NA | >149 | 3 |
| 67,814 | 1.18745E8 | NA | 185605000 | >149 | 1 |

### 7. Largest values of income (for you to judge)

**Count:** max = 192,431

No rule says these are wrong; they are shown so you can decide. Income is in thousands, so the maximum means a yearly income of about $192,431,000.

Example rows:

| row | income | loan_amount | property_value | total_units | action_taken |
| --- | --- | --- | --- | --- | --- |
| 7,458 | 192431 | 45000.0 | NA | 1 | 5 |
| 56,548 | 157500 | 5515000.0 | 12005000 | 1 | 1 |
| 60,833 | 90030 | 55000.0 | 1105000 | 1 | 3 |

### 8. Census tract fields equal to 0

**Count:** 141 rows with tract_population = 0

On these rows census_tract is NA (141 of 141), and the census columns hold 0 instead of being blank, so the 0s are not real counts.

Example rows:

| row | census_tract | state_code | tract_population | tract_to_msa_income_percentage | tract_median_age_of_housing_units |
| --- | --- | --- | --- | --- | --- |
| 16,284 | NA | CA | 0 | 0 | 0 |
| 16,286 | NA | CA | 0 | 0 | 0 |
| 16,295 | NA | CA | 0 | 0 | 0 |

### 9. Text "Exempt" inside numeric columns

**Count:** 2,399 cells in 13 columns (174 rows have Exempt in interest_rate)

Small lenders are exempt from reporting some fields, so the word Exempt appears where a number should be. Per-column counts are in the table below.

Example rows:

| row | lei | interest_rate | rate_spread | loan_to_value_ratio | property_value | action_taken |
| --- | --- | --- | --- | --- | --- | --- |
| 4,142 | 5493005JF6BKCN6OY689 | Exempt | Exempt | Exempt | Exempt | 1 |
| 4,177 | 549300PG87MHQ7H4CO08 | Exempt | Exempt | Exempt | Exempt | 4 |
| 4,178 | 549300PG87MHQ7H4CO08 | Exempt | Exempt | Exempt | Exempt | 1 |

Per-column counts of non-number text in numeric columns:

| Column | Exempt | Text NA | Blank |
| --- | --- | --- | --- |
| loan_to_value_ratio | 174 | 29753 |     0 |
| interest_rate | 174 | 35227 |     0 |
| rate_spread | 231 | 48078 |     0 |
| total_loan_costs | 182 | 55266 |     0 |
| total_points_and_fees | 182 | 91284 |     0 |
| origination_charges | 182 | 54682 |     0 |
| discount_points | 182 | 55061 | 20041 |
| lender_credits | 182 | 55187 | 23147 |
| loan_term | 182 |  1868 |     0 |
| prepayment_penalty_term | 182 | 89551 |     0 |
| intro_rate_period | 182 | 69447 |     0 |
| property_value | 182 | 20831 |     0 |
| multifamily_affordable_units | 182 | 92338 |     0 |
| income |   0 | 11886 |     0 |

### 10. Special codes 1111, 8888 and 9999

**Count:** 2,763 cells of 1111, 15,216 of 8888, 45,522 of 9999

The dictionary labels 1111 as Exempt. It lists 8888 and 9999 as allowed age values but does not say what they mean (UNDOCUMENTED on the saved page). If these columns are ever treated as numbers, these codes would be read as real values. Per-column counts are in the table below. In income and tract_one_to_four_family_homes the number 1111 is probably a real amount, not a code, because the dictionary lists no codes for those columns.

Example rows:

| row | reverse_mortgage | applicant_age | co-applicant_age | applicant_credit_score_type |
| --- | --- | --- | --- | --- |
| 1 | 2 | 25-34 | 9999 | 9 |
| 2 | 2 | 8888 | 8888 | 9 |
| 4,142 | 1111 | 35-44 | 35-44 | 1111 |

Per-column counts:

| Column | 1111 | 8888 | 9999 |
| --- | --- | --- | --- |
| reverse_mortgage | 182 |    0 |     0 |
| open-end_line_of_credit | 182 |    0 |     0 |
| business_or_commercial_purpose | 184 |    0 |     0 |
| negative_amortization | 182 |    0 |     0 |
| interest_only_payment | 182 |    0 |     0 |
| balloon_payment | 182 |    0 |     0 |
| other_nonamortizing_features | 182 |    0 |     0 |
| manufactured_home_secured_property_type | 182 |    0 |     0 |
| manufactured_home_land_property_interest | 182 |    0 |     0 |
| income |   2 |    0 |     0 |
| applicant_credit_score_type | 174 |    0 |     0 |
| co-applicant_credit_score_type | 174 |    0 |     0 |
| applicant_age |   0 | 8198 |     0 |
| co-applicant_age |   0 | 7018 | 45522 |
| submission_of_application | 183 |    0 |     0 |
| initially_payable_to_institution | 183 |    0 |     0 |
| aus-1 | 185 |    0 |     0 |
| denial_reason-1 | 137 |    0 |     0 |
| tract_one_to_four_family_homes |  85 |    0 |     0 |

### 11. debt_to_income_ratio mixes exact values with ranges

**Count:** 32,220 exact values (36 to 49), 27,938 ranges, 32,522 NA, 174 Exempt

The publisher reports 36 to 49 as exact whole numbers and everything else as a range, so the column cannot be used as a number without a decision.

Example rows:

| row | debt_to_income_ratio | income | loan_amount | action_taken |
| --- | --- | --- | --- | --- |
| 6 | 49 | 126 | 755000.0 | 3 |
| 77 | >60% | 44 | 335000.0 | 3 |
| 125 | <20% | 422 | 675000.0 | 1 |

### 12. The same number written more than one way

**Count:** 8 numeric columns (table below)

For example 80 and 80.00000 in loan_to_value_ratio. As text these look like different categories; as numbers they are the same. This disappears once the column is stored as a number.

Example rows:

| row | loan_to_value_ratio | loan_amount | interest_rate |
| --- | --- | --- | --- |
| 150 | 80.00000 | 505000.0 | 6.250 |
| 716 | 80.00000 | 475000.0 | 7.000 |
| 1,271 | 80 | 1265000.0 | 7 |

| Column | Numbers written more than one way | Rows involved |
| --- | --- | --- |
| loan_to_value_ratio | 5012 | 37408 |
| interest_rate |  389 | 51015 |
| rate_spread |  989 | 15862 |
| total_loan_costs |  674 |  4961 |
| total_points_and_fees |    3 |   275 |
| origination_charges | 1310 | 19277 |
| discount_points |  739 |  2689 |
| lender_credits |  630 |  4472 |

### 13. Missing written two ways (blank and "NA") in the same column

**Count:** 2 columns: discount_points, lender_credits

Some missing cells are empty and some hold the text NA. The dictionary does not say whether the two mean different things (UNDOCUMENTED).

Example rows:

| row | discount_points | lender_credits | action_taken |
| --- | --- | --- | --- |
| 1 | NA | NA | 5 |
| 3 | (blank) | 2651.45 | 6 |
| 10 | (blank) | 16114.99 | 6 |

### 14. Values spelled differently from, or missing in, the data dictionary

**Count:** 5 columns (table below)

Checked every coded column against the saved dictionary. Some are spelling differences (the file writes 'Multifamily:Site-Built' where the dictionary writes 'Multifamily:Site-Built (5+ Units)'); some are codes the dictionary lists only for a different column (codes 10 to 15 in applicant_credit_score_type are listed only under co-applicant).

Example rows:

| row | derived_dwelling_category | applicant_credit_score_type | co-applicant_age |
| --- | --- | --- | --- |
| 355 | Single Family (1-4 Units):Site-Built | 9 | <25 |
| 903 | Multifamily:Site-Built | 9 | 9999 |
| 1,760 | Single Family (1-4 Units):Site-Built | 11 | 9999 |

| Column | Values not in the dictionary (count) | Rows |
| --- | --- | --- |
| derived_dwelling_category | Multifamily:Manufactured (6); Multifamily:Site-Built (364) |  370 |
| applicant_credit_score_type | 11 (5,145); 12 (1,033); 13 (1); 14 (252); 15 (86) | 6517 |
| co-applicant_age | <25 (743); >74 (1,659) | 2402 |
| aus-3 | 5 (766) |  766 |
| denial_reason-1 | 1111 (137) |  137 |

### 15. state_code written as NA

**Count:** 46

The county_code is 06073 (San Diego, California) on every row, but state_code says NA on these rows.

Example rows:

| row | state_code | county_code | census_tract | tract_population |
| --- | --- | --- | --- | --- |
| 6,307 | NA | 06073 | 06073020207 | 5183 |
| 41,480 | NA | 06073 | 06073017810 | 5067 |
| 41,481 | NA | 06073 | 06073014300 | 3957 |

### 16. Dates outside the stated period (2024)

**Count:** 0 rows

activity_year is the only date in the file and it is 2024 on every row. No problem found.

### 17. Columns that would be read as the wrong type

**Count:** 13 numeric columns contain text; plus total_units, census_tract and county_code (see explanation)

Numeric columns that contain text such as Exempt would be read by R as text: loan_to_value_ratio, interest_rate, rate_spread, total_loan_costs, total_points_and_fees, origination_charges, discount_points, lender_credits, loan_term, prepayment_penalty_term, intro_rate_period, property_value, multifamily_affordable_units. total_units mixes counts (1 to 4) with ranges (5-24 and up). census_tract and county_code look like numbers but are codes with a leading zero (06073...) and must stay text, or the zero is lost. Coded columns such as action_taken are numbers that stand for categories.

Example rows:

| row | interest_rate | total_units | census_tract | county_code |
| --- | --- | --- | --- | --- |
| 1 | NA | 1 | 06073009305 | 06073 |
| 2,375 | NA | 5-24 | 06073004102 | 06073 |
| 4,142 | Exempt | 1 | 06073020044 | 06073 |

### 18. Columns the data dictionary does not explain

**Count:** 2 columns: loan_to_value_ratio, applicant_age

loan_to_value_ratio has no entry under that name; the dictionary has an entry called combined_loan_to_value_ratio, and no file column has that name. Whether the two are the same field is not stated on the saved page (UNCONFIRMED). applicant_age has no entry with that name; the page shows an entry headed 'ageapplicant' with the description 'The age of the applicant', which appears to be the same field with a broken heading (UNCONFIRMED). Also: ffiec_msa_md_median_family_income takes one value (119,500) on every row, and derived_msa-md and county_code also take one value, so these columns cannot separate one application from another.

Example rows:

| row | loan_to_value_ratio | applicant_age | ffiec_msa_md_median_family_income | derived_msa-md |
| --- | --- | --- | --- | --- |
| 1 | NA | 25-34 | 119500 | 41740 |
| 2 | NA | 8888 | 119500 | 41740 |
| 3 | NA | 8888 | 119500 | 41740 |

