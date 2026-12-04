# Prompt log

| Date | My prompt, as I wrote it | What the assistant did | Files changed |
| --- | --- | --- | --- |
| 2026-12-02 | It should live in the folder i have connected | Looked through the project folder read-only and reported data, docs, scripts, git and R status | none |
| 2026-12-02 | https://github.com/AWM04/BAUN-314-Final-Project | Set up git in the project folder, linked it to the GitHub repository, made the first commit and pushed | documentation/prompt_log.md, README.md (replaces the one-line GitHub placeholder) |
| 2026-12-02 | It takes one minute to fix: 1. On GitHub, open the repository, go to Settings, change Repository name to `buan314-370-project-moree`, and click Rename. 2. In the Code tab, paste: "I renamed my GitHub repository to buan314-370-project-moree. Update this folder's link to it, push, and confirm GitHub has my latest commit." Also replace `[LAST NAME]` with Moree in `README.md` and `documentation/proposal.md`. I changed the name but i havent changed the things in the code tab can you do that? | Pointed the folder at the renamed GitHub repository, replaced [LAST NAME] with Moree, committed and pushed | README.md, documentation/proposal.md, documentation/prompt_log.md |
| 2026-12-02 | okay now i believe I should work on the province part | Filled in the data provenance record from the proposal and the publisher's pages, checked the quoted sentences, counted rows/columns and took checksums, and saved a copy of the publisher's data dictionary in data/raw | documentation/data_provenance.md, data/raw/hmda_lar_data_fields_saved_2026-12-02.html (new), documentation/prompt_log.md |
| 2026-12-02 | I downloaded it November 18th, 2026 and one year | Filled in the download date and dataset edition in the provenance record | documentation/data_provenance.md, documentation/prompt_log.md |
| 2026-12-02 | where do i see the code you ran? I would like to run it so i ccan see as well and please also update the data.gov quote | Saved the provenance checks (size, checksum, rows, columns, coverage, column names vs. dictionary) as a read-only R script, ran it to confirm the same numbers, and updated the Data.gov quote to match the current page | scripts/01_check_raw_files.R (new), documentation/proposal.md, documentation/data_provenance.md, documentation/prompt_log.md |
| 2026-12-04 | i see that you never added the date I access the data and how it was one year can you9 add these now? | The date and edition were already in the provenance record (rows Address and date, Version); made them easier to find by adding them to the top of the provenance file, its How obtained row, and the proposal's Data source table | documentation/data_provenance.md, documentation/proposal.md, documentation/prompt_log.md |
| 2026-12-04 | what is this? / yes (confirming the One-Year Dataset) | The [ASK AUSTIN] placeholder in the screenshot was from the first version of the file and was already replaced on 2026-12-02; checked that no placeholders remain, named the edition "One-Year Dataset" and removed the leftover note about UNKNOWN items | documentation/data_provenance.md, documentation/prompt_log.md |
| 2026-12-04 | is this happening correctly? (with screenshots of the Part 3 Checkpoint and Gotchas) | Checked the repo read-only: all four Checkpoint items pass; repo is public and the first commit (made on GitHub) shows a personal email address; nothing over 50 MiB | none at the time |
| 2026-12-04 | this should answer everything you need. PLease add the information where required (with my Proposal Notes PDF) | Filled the Parts 1 and 2 section of the prompt log from the PDF (exact prompt wording is UNDOCUMENTED there) and added the PDF's remaining details to the proposal: target counts, excluded variables, prescriptive assumptions, Room to grow data plan, and instructor items | documentation/prompt_log.md, documentation/proposal.md |

## Loops back from Part 2

| Date | Tried | Why it failed | What I changed |
| --- | --- | --- | --- |
| 2026-11-16 | NBA 2K player ratings vs. real performance | 2K does not publish ratings as a dataset; available files are fan-site scrapes that fail provenance | Moved away from the topic |
| 2026-11-16 | NFL fourth-down attempts (nflverse, 2021-24) | Numeric target (yards gained) correlated at most 0.13 with anything known before the play | Tried other sports data |
| 2026-11-16 | NFL Combine (nflverse, 2010 on) | Correlations passed only within positions; data republished from Pro-Football-Reference; topic did not appeal | Left sports entirely |
| 2026-11-16 | San Diego Airbnb (Inside Airbnb) | Not screened; data scraped from Airbnb, a provenance concern | Chose federal data instead |
| 2026-11-16 | HMDA mortgage applications, San Diego County 2024 | Passed size, variable mix and correlation | Current topic |

## Earlier chat-assistant work (Parts 1 and 2)

Source: my Proposal Notes (PDF, dated Nov 30, 2026). The notes record what each course prompt produced and when, but not the exact words I typed, so the prompt text is UNDOCUMENTED.

| Date | Course prompt | My prompt, as I wrote it | What came out of it |
| --- | --- | --- | --- |
| 2026-11-16 | Part 2 topic loops | UNDOCUMENTED | Tried five topics (see Loops back from Part 2); chose HMDA mortgage applications, San Diego County 2024 |
| 2026-11-16 | Instructor check-in | Not a chat prompt | Dr. Levkoff: mortgage idea is a good start; keep columns with correlation above 0.1 in magnitude. I chose one year of data (2024) |
| UNDOCUMENTED (on or before 2026-11-30) | Prompt 1.4, descriptive statement | UNDOCUMENTED | Checked my wording: 8 problems, then 3, then 0 |
| UNDOCUMENTED (on or before 2026-11-30) | Prompt 1.4, predictive statement | UNDOCUMENTED | Checked my wording: 4 problems, then 3, then 0 |
| UNDOCUMENTED (on or before 2026-11-30) | Prompt 1.4, prescriptive statement | UNDOCUMENTED | Checked my wording with chosen definitions: 7 problems, then 0 |
| UNDOCUMENTED (on or before 2026-11-30) | Prompt 2.4, viability scorecard | UNDOCUMENTED | No fails, two concerns (granularity, room to grow) with resolutions. Recommendation: go |
| UNDOCUMENTED (on or before 2026-11-30) | Correlation screen | UNDOCUMENTED | Read-only screen of both targets, run in Python; results in the proposal's predictors table |
| UNDOCUMENTED (on or before 2026-11-30) | Publisher pages | Not a chat prompt | I opened the three quoted pages myself: CFPB 2024 release, CFPB Beginner's Guide, Data.gov entry |
| 2026-11-30 | Instructor check-in | Not a chat prompt | Dr. Levkoff: sex and race may be used with a disclosure; race may be used below the 0.1 cutoff, noted wherever used |
