# Project rules

This is a course project in exploratory data analysis (BUAN 314-370, Dr. Levkoff). I am the analyst and decision-maker. You write and run the code. I am not a programmer, so explain what you did in plain English.

## The project
- Data: 2024 Home Mortgage Disclosure Act (HMDA) loan-level records for San Diego County, file data/raw/county_06073.csv (92,854 rows, 99 columns). One row is one mortgage application or loan record.
- Decision-maker: the credit manager of a San Diego County mortgage lender.
- Regression target: interest_rate (percent), originated loans only (action_taken = 1).
- Classification target: approved, 1 = action_taken 1 or 2, 0 = action_taken 3. Rows with action_taken 4, 5, 6, 7 or 8 have no lender decision and are not used for this target.
- Never use these as predictors, because they are recorded at or after the decision: rate_spread, hoepa_status, purchaser_type, total_loan_costs, total_points_and_fees, origination_charges, discount_points, lender_credits, denial_reason-1 to -4.
- Variable selection rule from my instructor: keep columns whose correlation with a target is above 0.1 in magnitude. Exception approved by the instructor: race (derived_race) may be used although it scores about 0.08; say so wherever it is used.
- Applicant sex and race are used for a course project only. Any table, figure or model that uses them must carry the disclosure in documentation/proposal.md, and no wording may suggest a cause.

## Tools
- Language: R for all data work, analysis, models and figures. Do not switch languages.
- Visualizations are prototyped with any R plotting library. The finished versions are saved by the numbered scripts, and those files are the ones used in the LaTeX report and in the slides. Quick trials go in the scratch folder.
- The HTML report shows the same visualizations, rebuilt in its own CSS and JavaScript. Do not paste image files into it.
- The static report is LaTeX, compiled in Overleaf.
- The interactive report is one hand-written HTML file with its CSS and JavaScript inside it. No page generators, no notebooks exported to HTML, no libraries loaded from the web.
- Use paths relative to the project folder. Set a seed wherever anything is random.

## Data
- Never change, rename or delete anything in data/raw.
- Every change to the data happens in a numbered script in scripts/, never by hand and never in a one-off command.
- Never drop rows, drop columns, fill in missing values or recode categories unless I have approved that specific step. Ask me first, every time.
- Known issues to raise with me, not fix on your own: implausible values (loan_to_value_ratio above 150, income at or below 0, property_value of 2,147,483,647, interest_rate of 0), the value "Exempt" in numeric columns, codes 1111 and 8888 and 9999, debt_to_income_ratio mixing exact values with ranges, and 101 exact duplicate rows with no unique identifier.

## Documentation (do this without being asked)
- After any step that changes rows or columns, add a row to documentation/wrangling_log.md: step number, what changed, why, rows before, rows after, script name.
- Whenever a variable is created, renamed or recoded, update documentation/codebook.md.
- After each prompt, add an entry to documentation/prompt_log.md: date, my prompt as I wrote it, a one-line summary of what you did, the files you changed.
- Take variable definitions from the publisher's data dictionary (Public HMDA LAR Data Fields). If something is undocumented, write UNDOCUMENTED. Do not guess.

## Models
- Models are ordinary linear regressions only, fitted on all rows of the processed data. That includes the classification problem, which uses a linear probability model. Do not use any other kind of model. Do not split the data or choose variables automatically.

## Results
- Report numbers and where you saved them. Give the count behind every average and percentage.
- Do not interpret findings or write conclusions for me unless I ask.

## Git and safety
- Ask before installing software, deleting any file, or creating anything on GitHub.
- No passwords, keys or personal information in any file.
- Before every commit, list any file larger than 50 MB and leave it out.
- When a step is finished and checked, commit with a message that says what changed and why, then push. Never rewrite history.
