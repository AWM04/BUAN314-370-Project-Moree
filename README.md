# Mortgage Approvals and Pricing in San Diego County

Austin Moree · BUAN 314-370 (Dr. Levkoff) · University of San Diego · Fall 2026

**Interactive report:** <https://awm04.github.io/BUAN314-370-Project-Moree/>

This repository is the replication package for the project: the raw data, every script, the documentation, and every table, figure and model result. Anyone with R and RStudio can rebuild all of them from the raw data with one command (see [How to run everything](#how-to-run-everything)).

| Deliverable | Link |
| --- | --- |
| Static report (PDF) | [report/Final Report.pdf](report/Final%20Report.pdf) |
| Interactive report | <https://awm04.github.io/BUAN314-370-Project-Moree/> |
| Recorded presentation | [TO ADD in Part 12] |
| Slides (PDF) | [TO ADD in Part 12, in presentation/] |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |

## Problem statements

The decision-maker is the credit manager of a San Diego County mortgage lender.

**Descriptive.** The credit manager of a San Diego County mortgage lender wants to see how approval rates (% of decided applications) and interest rates (percent) differed by loan type, loan purpose, lien position, loan amount, and debt-to-income ratio across the county's 2024 mortgage applications. This is done to learn how loans are priced and which applications get approved, so they can change their pricing and their approval guidelines.

**Predictive.** Based on the San Diego County mortgage applications using 2024 data, when an application is turned in, the credit manager wants two estimates from what the application states: 1. the interest rate the loan would carry if approved, in percent, 2. whether the application will be approved (yes or no). They would use this to quote rates up front or flag applications likely to be denied.

**Prescriptive.** Given those predictions, what maximum debt-to-income and loan-to-value ratios should the credit manager accept on San Diego County mortgage applications, to maximize expected interest income (in dollars) from approved loans while keeping the share of high-risk approvals (those the model gives under a 50% chance of approval) under 10% of all approvals?

The project answers the descriptive statement in full and makes a first pass at the predictive statement with two ordinary linear regressions (a linear probability model for approval). The prescriptive statement stays a proposal, because public HMDA data have no default or loss outcome. Source: [documentation/proposal.md](documentation/proposal.md).

## Data

| Item | Value |
| --- | --- |
| Data | Home Mortgage Disclosure Act (HMDA) Modified Loan/Application Register, activity year 2024, San Diego County, CA (county code 06073), one-year dataset |
| Publisher | Consumer Financial Protection Bureau (CFPB), for the FFIEC member agencies, through the FFIEC HMDA Platform |
| File | `data/raw/county_06073.csv`: 92,854 rows (one row = one mortgage application or loan record), 99 columns, about 35 MB, SHA-256 `1d3603da…b5c06` |
| Data dictionary | Public HMDA LAR Data Fields, saved as `data/raw/hmda_lar_data_fields_saved_2026-12-02.html` |
| License | Public dataset; no license is stated by the publisher (Data.gov lists its access level as "public") |
| Date obtained | November 16, 2026 |
| Personal data | None; the publisher modifies the public file to protect privacy |

**How to obtain the data.** The raw file is already in this repository in `data/raw`, so nothing has to be downloaded. To get it from the publisher yourself, open https://ffiec.cfpb.gov/data-browser/data/ and choose year 2024, California, San Diego County, all public fields, CSV. Or run `scripts/00_download_raw_files.R`: it downloads the same file to a temporary folder and checks that it is byte-for-byte the same as the copy in `data/raw` (it never overwrites `data/raw`). Full record: [documentation/data_provenance.md](documentation/data_provenance.md).

**Citation (draft).** Consumer Financial Protection Bureau. (2025). *HMDA Modified LAR data, 2024, San Diego County, CA* [Data set]. FFIEC HMDA Platform. https://ffiec.cfpb.gov/data-browser/data/

**Applicant sex and race.** These are used for a course project only. Any table, figure or model that uses them carries the disclosure in [documentation/proposal.md](documentation/proposal.md). Race is used under an exception approved by the instructor, although it scores below the project's 0.1 correlation rule. Neither final model uses sex or race.

## Software needed

- R 4.6.1 (https://cran.r-project.org) and RStudio (https://posit.co/download/rstudio-desktop/). Git is not needed to run the project.
- R packages: data.table 1.18.6.1, digest 0.6.39, ggplot2 4.0.3, jsonlite 2.0.0, ragg 1.5.2 (used by ggplot2 to save the PNG figures), xml2 1.6.0, and the packages they depend on. The full record, with every version, is in [documentation/software_versions.txt](documentation/software_versions.txt).
- An internet connection only for the first step of the run (checking the raw file against the publisher's website) and for installing packages. Every other step works offline.

## How to run everything

1. **Download the project.** On this repository's GitHub page, click the green **Code** button, then **Download ZIP**, and unzip it anywhere on your computer.
2. **Open it in RStudio.** Double-click `buan314-370-project-moree.Rproj` in the unzipped folder (or in RStudio choose File > Open Project). This sets R to work in the project folder, which every script needs, and switches on the project's own package library. Please open the project this way rather than typing `setwd()`; if you already used `setwd()`, choose Session > Restart R before step 3.
3. **Install the same package versions.** In the RStudio Console, run `renv::restore()` and answer `y` when asked. This installs the exact versions listed in `renv.lock`. If R says renv is not installed, run `install.packages("renv")` first. If R shows a menu asking whether to activate the project, type `1` and press Enter.
4. **Run the master script.** In the Console, run `source("run_all.R")`. It first checks that the project's package library is complete and, if not, runs `renv::restore()` itself. Then it runs the 18 numbered scripts in order, each in a fresh R session, prints a line as each one finishes, and stops with a message if one fails.
5. **Check the results.** When it ends it prints the total time and the list of files it wrote. The processed data are in `data/processed`, the tables in `output/tables`, the figures in `output/figures`, and what each step printed in `output/run_logs`.

**Expected run time:** about 35 to 45 seconds for `run_all.R` on a 2026 Mac laptop, plus a few minutes the first time for `renv::restore()` to install packages.

**What the run should reproduce.** The processed data files, every table and every PNG figure come out byte-for-byte identical to the ones in this repository. The PDF figures match in content but carry the date they were made, and `documentation/validation_results.md` carries the date of the run.

## Folder map

| Folder or file | Holds |
| --- | --- |
| `run_all.R` | The master script: reruns every numbered script in order |
| `renv.lock`, `renv/`, `.Rprofile` | The R version and the exact package versions, for `renv::restore()`; renv loads them when the project opens |
| `record_software_versions.R` | Writes the plain-text copy of the package record, `documentation/software_versions.txt` |
| `data/raw` | The raw data and the saved data dictionary, exactly as downloaded; never edited |
| `data/processed` | Analysis-ready files written by the scripts (`hmda_clean.rds`, `hmda_model.rds`, a 300-row preview CSV). The full CSV copy, `hmda_clean.csv` (139 MB), is too big for GitHub and is rebuilt by `scripts/05_clean_data.R` |
| `scripts` | The 18 numbered R scripts, run in order by `run_all.R` |
| `output/tables` | Summary tables (CSV and Markdown) and model results |
| `output/figures` | Every figure, as PNG and PDF |
| `output/run_logs` | What each step printed during the last run (made by `run_all.R`; not on GitHub) |
| `documentation` | Proposal, provenance, audit, cleaning plan, codebook, wrangling log, validation results, exploration plan, figure and model notes, prompt log, software versions, postmortem |
| `documentation/sources` | The 2024 HMDA Filing Instructions Guide (the publisher's rulebook used to explain codes) |
| `report/static` | LaTeX source for Overleaf (Part 10): `main.tex`, one file per section in `sections`, the bibliography, and the `tables`, `text` and `figures` folders written by `scripts/16_report_tables.R`. `report/overleaf_upload.zip` is the same project packed for upload to Overleaf |
| `docs` | `index.html`, the interactive report, served by GitHub Pages (Part 11) |
| `presentation` | Slides and the link to the recording (Part 12) |
| `scratch` | Quick trials; not on GitHub |

## Script table

Every script reads only files inside this folder and changes nothing in `data/raw`. Scripts marked "read-only" print results and write nothing. Nothing is random except where a seed is set (seed 314 in `scripts/14_models.R`).

| Order | Script | What it does | Reads | Writes | Packages |
| --- | --- | --- | --- | --- | --- |
| 0 | `00_download_raw_files.R` | Downloads the raw file and the data dictionary to a temporary folder, compares checksums with `data/raw`, and prints the publisher's own row count. Copies a file into `data/raw` only if it is missing there. Needs internet | Publisher's website; `data/raw/` | Nothing (or the missing raw file) | digest, jsonlite |
| 1 | `01_check_raw_files.R` | Read-only check of the raw files: size, checksum, rows, columns, column names against the dictionary | `data/raw/county_06073.csv`, `data/raw/hmda_lar_data_fields_saved_2026-12-02.html` | Nothing | data.table, digest, xml2 |
| 2 | `02_audit_raw_data.R` | Audit of the raw data before cleaning: profiles every column and lists the problems found, with counts and example rows | `data/raw/county_06073.csv` | `documentation/data_audit.md` | data.table |
| 3 | `03_count_cleaning_options.R` | Read-only: counts the rows behind each option in the cleaning plan | `data/raw/county_06073.csv` | Nothing | data.table |
| 4 | `04_build_code_lists.R` | Builds the code list of every coded column (code, meaning, rows) in the codebook, and the label file the cleaning uses | `data/raw/county_06073.csv`, the saved dictionary | `documentation/codebook.md` (code lists section), `documentation/code_labels.csv` | data.table, xml2 |
| 5 | `05_clean_data.R` | Carries out the 21 cleaning steps Austin approved, checking the row count after every step (92,854 rows in and out; 99 → 109 columns) | `data/raw/county_06073.csv`, `documentation/code_labels.csv` | `data/processed/hmda_clean.rds`, `hmda_clean.csv`, `hmda_clean_preview.csv`, `documentation/cleaning_report.csv` | data.table |
| 6 | `06_build_codebook.R` | Builds the codebook's variable table, one row per processed column | `data/processed/hmda_clean.rds`, the saved dictionary | `documentation/codebook.md` (variables section), `documentation/codebook_ranges.csv` | data.table, xml2 |
| 7 | `07_validate_data.R` | 15 tests on the processed data; stops if any fails | `data/processed/hmda_clean.rds`, the raw file, `documentation/code_labels.csv`, `codebook.md`, `codebook_ranges.csv`, `wrangling_log.md` | `documentation/validation_results.md` | data.table, digest |
| 8 | `08_explore.R` | One summary table per exploration question, the correlation matrix of 31 numeric variables and its full heat map | `data/processed/hmda_clean.rds`, the raw file, `documentation/codebook.md`, `documentation/plot_labels.csv` | `output/tables/q*.csv`, `corr_*.csv`, `eda_tables.md`; `output/figures/corr_heatmap_all` | data.table, ggplot2 |
| 9 | `09_figure_style.R` | Sets one style and one color-blind-safe palette for every figure; loaded by scripts 10, 11 and 14 | Nothing | `output/palette.json`, `output/tables/palette_cvd_check.csv`, `output/figures/fig00_palette` | data.table, ggplot2, jsonlite |
| 10 | `10_figures.R` | The report figures: correlation heat map, Q1, Q4, Q5, Q9, Q10a, denial reasons | `data/processed/hmda_clean.rds`, `documentation/plot_labels.csv` | `output/figures/corr_heatmap`, `fig_q01`, `fig_q04`, `fig_q05`, `fig_q09`, `fig_q10a`, `fig_denial_reasons`; the table behind each (`output/tables/fig_*_data.csv`), `fig_mappings.csv` | data.table, ggplot2, jsonlite (through script 09) |
| 11 | `11_question_figures.R` | One figure for each other exploration question (Q2, Q3a–c, Q6, Q7, Q8a–b, Q10b, Q11, Q12a–b), with Austin's expectation marked | `data/processed/hmda_clean.rds` | `output/figures/fig_q02` … `fig_q12b`; `output/tables/fig_q*_data.csv` | data.table, ggplot2, jsonlite (through script 09) |
| 12 | `12_model_candidates.R` | Evidence for the candidate predictors (correlation or correlation ratio with each target) and a check of pairs above 0.8. Fits no model | `data/processed/hmda_clean.rds` | `output/tables/model_candidates_evidence.csv`, `_groups.csv`, `_pairs.csv` | data.table |
| 13 | `13_build_model_data.R` | Saves the slimmer analysis file for the models: all 92,854 rows, 17 columns, values unchanged | `data/processed/hmda_clean.rds` | `data/processed/hmda_model.rds` | data.table |
| 14 | `14_models.R` | Fits the two ordinary linear regressions: interest rate, and approval (linear probability model); fit, classification table, predictions for cases A, C and E, model figures | `data/processed/hmda_model.rds` | `output/tables/model_*.csv` (including `model_approval_above_one.csv`), `model_equations.md`; `output/figures/fig_model_*` | data.table, ggplot2 (through script 09) |
| 15 | `15_race_side_look.R` | Side look at applicant race, with the disclosure. Not part of the final models | `data/processed/hmda_model.rds` | `output/tables/race_side_look_groups.csv`, `race_side_look_slopes.csv`, `race_side_look.md` | data.table |
| 16 | `16_report_tables.R` | Builds the pieces of the LaTeX report from the project's own files, so no number is typed by hand: tables, Austin's approved wording copied from the documentation, and copies of the figures | `output/tables/*.csv`, `race_side_look.md`, `output/figures`, `documentation/proposal.md`, `figure_notes.md`, `expected_vs_found.md`, `eda_plan.md`, `model_interpretation.md`, `wrangling_log.md`, `codebook.md`, `data_provenance.md`, `README.md` | `report/static/tables/*.tex`, `report/static/text/*.tex`, `report/static/figures/*`; `output/tables/report_text_numbers.csv` (numbers quoted in the report text that no other table holds, counted from the two processed `.rds` files) | none (base R) |
| 17 | `17_audit_report_numbers.R` | Number audit of the report (Prompt 10.2): finds every number in the report text and the table cell it comes from; lists numbers that do not match or have no source. Changes nothing in the report or data | `report/static/sections`, `report/static/text`, `output/tables/*.csv`, `documentation/wrangling_log.md` and other documentation | `documentation/number_audit.md`, `documentation/number_audit.csv` | none (base R) |
| 18 | `18_page_data.R` | Data for the interactive report (Prompt 11.1): reruns the figure code of scripts 08, 10, 11 and 14 with file writing switched off to take each figure's titles and plotted data, builds the extra summaries the page needs (explorer, switchable rate chart, denial-reason filters, heat-map click-through sample of 5,000 rows with seed 314, model-plot sample of 5,000 loans), checks one number per view against `output/tables`, and writes it all into the page | `data/processed/hmda_clean.rds`, `data/processed/hmda_model.rds`, `output/tables/*.csv`, `documentation/plot_labels.csv` | `output/page_data.json`, the data block of `docs/index.html` | data.table, ggplot2, jsonlite |
| 19 | `19_page_checks.R` | Checks of the interactive report (Prompts 11.3 and 11.4): computes values to read off the interactive figures and the explorer straight from the processed data and compares them with the page's data | `data/processed/hmda_clean.rds`, `docs/index.html` | `documentation/page_checks.md` | data.table, jsonlite |
| — | `run_all.R` (top folder) | Runs scripts 00 to 17 in this order, each in a fresh R session; reports each step, the total time and the files written | The scripts | `output/run_logs/*.log` | none (base R) |
| — | `record_software_versions.R` (top folder, not part of the run) | Writes a plain-text copy of `renv.lock` and checks that every package the scripts load is in it | `renv.lock`, the scripts | `documentation/software_versions.txt` | jsonlite |

Figures are saved as `.png` and `.pdf`. All PNG figures are saved through ggplot2, which uses the ragg package for them.

## Documentation

| File | What it is |
| --- | --- |
| [data_provenance.md](documentation/data_provenance.md) | Where the data come from, when and how they were obtained, checksums, license |
| [data_audit.md](documentation/data_audit.md) | Problems found in the raw data before cleaning |
| [cleaning_plan.md](documentation/cleaning_plan.md) | Every cleaning decision, with the options, counts and Austin's reasons |
| [wrangling_log.md](documentation/wrangling_log.md) | Every step that changed rows or columns, with row counts |
| [codebook.md](documentation/codebook.md) | Every variable: definition, type, range, missing share, codes |
| [validation_results.md](documentation/validation_results.md) | Results of the 15 data tests |
| [eda_plan.md](documentation/eda_plan.md) | Exploration questions, expectations and findings |
| [model_plan.md](documentation/model_plan.md), [model_interpretation.md](documentation/model_interpretation.md) | Choice of predictors and the reading of both models |
| [prompt_log.md](documentation/prompt_log.md) | Every prompt sent to the AI assistants and what they did |
| [software_versions.txt](documentation/software_versions.txt) | R and package versions |
| [number_audit.md](documentation/number_audit.md) | Every number in the static report traced to its source (Prompt 10.2) |
| [fresh_copy_test.md](documentation/fresh_copy_test.md) | Proof that a fresh copy from GitHub rebuilds every output (Prompt 9.3) |
| [postmortem.md](documentation/postmortem.md) | Assessment of the AI assistant as a partner (Part 13) |

## AI use

I used two AI assistants. In Parts 1 and 2 I used a chat assistant, Claude.ai (Anthropic), to brainstorm research questions, refine my three problem statements, search for data and check its viability. From Part 3 on I used Claude Code (Anthropic), working in this project folder, to write and run all of the R code, keep the documentation and logs, and run Git. I made every decision on the data, the cleaning, the predictors and the wording of the findings. I checked the assistants' work against the publisher's data dictionary and filing guide, by rerunning the scripts, and by recomputing selected numbers myself in R. Every prompt is listed in [documentation/prompt_log.md](documentation/prompt_log.md).
