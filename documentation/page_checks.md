# Page checks (Prompts 11.3 and 11.4, Verify)

Written by scripts/19_page_checks.R. Each "Should be" value is computed directly from data/processed/hmda_clean.rds,
without using scripts/18_page_data.R. "Page data" is the same number read from the data block inside docs/index.html.
Read the value off the page (hover over or tap the point or bar, or read the explorer table) and compare.

| View | Setting on the page | Value | Should be (processed data) | Page data | Match |
| --- | --- | --- | --- | --- | --- |
| Figure 8, split by lien | First lien, $15K-$155K | median rate (%), loans | 7.5, 1,026 | 7.5, 1,026 | yes |
| Figure 8, split by loan type | FHA, $375K-$605K | median rate (%), loans | 6.25, 1,046 | 6.25, 1,046 | yes |
| Figure 8, split by loan purpose | Refinancing, over $815K | 25th / 75th percentile (%), loans | 5.749 / 6.875, 1,586 | 5.749 / 6.875, 1,586 | yes |
| Figure 15, first reason | FHA, debt-to-income >60% | denied applications; first reason debt-to-income | 176; 144 | 176; 144 | yes |
| Figure 15, any reason | VA, all debt-to-income | denied applications; any reason debt-to-income | 897; 276 | 897; 276 | yes |
| Figure 15, first reason | All loan types, debt-to-income not reported | denied applications; first reason credit application incomplete | 1,837; 895 | 1,837; 895 | yes |
| Figure 19, heat-map cell | Intro rate period with interest rate | r, rows | -0.559, 12,051 | -0.559, 12,051 | yes |
| Figure 19, heat-map cell | Loan-to-value with loan amount | r, rows | 0.013, 62,875 | 0.013, 62,875 | yes |
| Figure 19, click-through bars | Approved with debt-to-income, groups at 55 and above | decided applications; approved (%) | 13,386; 41.0 | 13,386; 41.0 | yes |
| Explorer | VA, Cash-out refinancing, All | decided; approved; approval rate; originated with a rate; median rate | 1,086; 704; 64.8%; 661; 6.124% | 1,086; 704; 64.8%; 661; 6.124% | yes |
| Explorer | Conventional, Home purchase, First lien | decided; approved; approval rate; originated with a rate; median rate | 19,893; 17,507; 88.0%; 16,472; 6.75% | 19,893; 17,507; 88.0%; 16,472; 6.75% | yes |
| Explorer | FHA, Home improvement, Subordinate lien | decided; approved; approval rate; originated with a rate; median rate | 0; 0; n/a; 0; n/a (message: no decided applications) | 0; 0; n/a; 0; n/a (message: no decided applications) | yes |
| Explorer, one point on the line | Conventional, Home purchase, First lien; debt-to-income 50%-60% | approved (%) of decided applications | 36.9% of 640 | 36.9% of 640 | yes |

13 of 13 values match.
