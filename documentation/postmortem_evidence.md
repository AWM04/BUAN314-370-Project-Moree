# Postmortem evidence (Prompt 13.1)

Counts taken from the record only, for Austin to use when he writes `documentation/postmortem.md`. This file gives no ratings and drafts no part of the postmortem.

**Sources.** `documentation/prompt_log.md` (149 Claude Code entries from 2026-12-02 to 2026-12-09, and 46 chat-assistant prompts from 2026-11-16 to 2026-12-04 under "Earlier chat-assistant work"), the "Loops back from Part 2" table in the same file, `documentation/wrangling_log.md`, and the commit history (155 commits, 2026-12-02 to 2026-12-08 in git's own dates).

**How the counts were made.**

- Each prompt-log entry is counted under one task only. Merge requests count under "Version control and GitHub", unless the same entry also changed something else; then it counts under that task. Section C lists every entry that fits none of the fifteen tasks.
- "Asked again or corrected" counts entries where Austin repeated a request, pointed out something missing or wrong, or asked for a change to work the assistant had already shown. Each one is quoted in Section B so it can be checked, and a short note says what the log records about it.
- "Checkpoints failed on the first try" counts course checkpoints or checks the log records as failing at their first run.
- "Errors of the assistant I caught" counts only entries where Austin's own message led to the problem being found. Problems the assistant or its scripts found are listed apart, in Section D, and are not in that count.
- "Sent back to an earlier part" counts entries where the work of one part changed a file or decision from an earlier part.

**Limits of the record.**

- The chat-assistant section (Parts 1 and 2) gives Austin's prompts word for word but only a one-line summary of what the assistant did. It records no corrections of the assistant either way, so for those tasks the error counts read "no record".
- Three Claude Code entries dated 2026-12-07 ("Question about the number of columns", "Agree to wait on a slimmer analysis file", "Readiness for Part 6") sit in the log between entries dated 2026-12-06. They are counted under the dates written on them.
- Part 12 (the presentation): not required: my professor dropped this part on 2026-12-09, so "Preparing the presentation" has no record.

**Austin's check (2026-12-09).** Austin checked three counts against the prompt log and found the entries behind each: task 5 "asked again" = 2, task 9 "errors of the assistant I caught" = 5, task 14 "checkpoints failed on the first try" = 1. In his words: "they look good i found these in the prompt log".

## A. Summary table

| # | Task | Prompts | Asked again or corrected | Checkpoints failed on the first try | Errors of the assistant I caught | Sent back to an earlier part | Dates of the entries behind the counts |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Brainstorming research questions | 5 (chat) | 3 | no record | no record | no record | All 2026-11-16 |
| 2 | Refining the problem statements | 14 (chat) | 0 corrections of the assistant; 5 revision rounds of my own statements | no record | no record | no record | 2026-11-16 (1), 2026-11-30 (13) |
| 3 | Searching for data | 4 (chat) | 1 | 2 data screens failed (not course checkpoints) | no record | 1 (back to Part 1), plus 4 sources dropped in the Loops back table | All 2026-11-16 |
| 4 | Checking data viability | 4 (chat) | 0 | 0 (viability scored "go") | no record | no record | 2026-11-16 (2), 2026-11-30 (2) |
| 5 | Collecting data and recording provenance | 9 | 2 | 1 | 1 | no record | 2026-12-02 (3), 2026-12-04 (6) |
| 6 | Cleaning and preprocessing | 13 | 1 | 1 | no record | no record | 2026-12-05 (11), 2026-12-06 (2) |
| 7 | Building the codebook | 6 (+1 chat) | 2 | 1 (the same validation test as row 6) | no record | 1 | 2026-11-30 (chat), 2026-12-05 (4), 2026-12-06 (2); sent back 2026-12-08 |
| 8 | Exploratory analysis | 24 | 3 | 0 | 1 | no record | 2026-12-06 (18), 2026-12-07 (6) |
| 9 | Prototyping the visualizations | 27 | 7 | 0 | 5 | 2 | All 2026-12-07 |
| 10 | The interactive HTML report | 8 | 2 | 0 | no record | 1 | 2026-12-07 (3), 2026-12-08 (4), 2026-12-09 (1) |
| 11 | Regression models | 17 | 2 | 0 | no record | no record | All 2026-12-07 |
| 12 | Version control and GitHub | 17 (+8 chat) | 1 | 0 | no record | no record | Chat 2026-11-30 (4), 2026-12-02 (4); Claude Code 2026-12-02 (3), 2026-12-04 (1), 2026-12-05 (1), 2026-12-06 (5), 2026-12-07 (2), 2026-12-08 (4), 2026-12-09 (1) |
| 13 | The replication package | 14 | 3 | 1 | 1 | 1 | 2026-12-05 (3), 2026-12-06 (4), 2026-12-07 (1), 2026-12-08 (6) |
| 14 | The static report in LaTeX | 11 | 3 | 1 | 1 | 1 | All 2026-12-08 |
| 15 | Preparing the presentation | 0 | no record | no record | no record | no record | no record |

Totals: 149 Claude Code entries (146 in the table, 3 in Section C) and 46 chat prompts (36 in the table, 10 in Section C).

## B. The entries behind each count

Quotes are copied from `documentation/prompt_log.md` exactly, typing included. "Log says" gives the log's own account of what happened.

### 1. Brainstorming research questions

- **Prompts (5, chat):** #1, #2, #5, #9, #10, all 2026-11-16.
- **Asked again or redirected (3):**
  - 2026-11-16, #2: "im looking to lean away from this topic. What else could you recommend?" Log says: suggested four topics.
  - 2026-11-16, #5: "I don't like the combine one. I think we should lean away from sports it does not seem to be panning out" Log says: compared three non-sports options; recommended HMDA mortgage data.
  - 2026-11-16, #10: "no please make this a quick 10 bullet points i can show him." Log says: cut the write-up to 10 numbered points.
- **Checkpoints failed, errors caught, sent back:** no record.

### 2. Refining the problem statements

- **Prompts (14, chat):** #12 (2026-11-16); #14, #15, #16, #17, #19, #20, #21, #23, #24, #25, #26, #27, #31 (2026-11-30).
- **Corrections of the assistant:** none recorded.
- **Revision rounds of my own statements (5):** the assistant listed problems with each draft and I revised.
  - Descriptive: #17 (8 problems listed), then #19 (3 problems), then 2026-11-30, #20: "lets add to mine that they would use this data to change their pricing and fix the achieve" (0 problems).
  - Predictive: #23 (4 problems), then #24 (3 problems), then 2026-11-30, #25: "please fix these" (0 problems).
  - Prescriptive: #26 (7 problems), then 2026-11-30, #27: "can you fix these. Answer to its question: i like number 1 but do you think 50% is the correct amount?" Log says: asked me to choose the risk definition; kept the 50% line, set a 10% cap by default; 0 problems.
- **Inputs that came from me or my instructor:** 2026-11-30, #15: "my professor says that I could use sex and race as predictive but to discose that I am not using this in a professional setting"; 2026-11-30, #31: "we can use race just make sure to note that it doesnt meet the cutoff".
- **Checkpoints failed:** no record. #16 pasted the five Part 1 checkpoints; the log does not record a pass or fail.
- **Errors caught, sent back:** no record.

### 3. Searching for data

- **Prompts (4, chat):** #3, #4, #6, #7, all 2026-11-16.
- **Asked again or redirected (1):** 2026-11-16, #4: "if we are failing to find correlations I think I should pivot to a different direction"
- **Data screens that failed (2):** 2026-11-16, #3: NFL play-by-play, "yards gained failed the 0.2 correlation bar"; 2026-11-16, #4: NFL Combine, "correlations passed only within positions". These are screens of candidate data, not course checkpoints.
- **Sent back to an earlier part (1):** the next prompt, #5 (2026-11-16), is tagged Part 1.1 (choosing a topic again).
- **Loops back from Part 2 table:** 4 sources tried and dropped, all 2026-11-16: NBA 2K ratings, NFL fourth-down attempts, NFL Combine, San Diego Airbnb.
- **Errors caught:** no record.

### 4. Checking data viability

- **Prompts (4, chat):** #8 and #11 (2026-11-16), #28 and #29 (2026-11-30).
- **Asked again or corrected:** none recorded.
- **Input that came from my instructor:** 2026-11-16, #11: "okay he said this is a good start. He recommended that you build out a correlation matrix looking at these variables and I should only keep columns that return correlations greater than a magnitude of .1. ..."
- **Checkpoints:** 2026-11-30, #28: log says "Scored all 11 criteria and quoted the publisher's pages for license and provenance; recommended go". No fail recorded.
- **What the record shows about the screen:** 2026-11-16, #8: log says "Read-only screen in Python: 92,854 rows, 99 columns; both targets passed the correlation check". A later check in R, 2026-12-07 (Prompt 6.4), compared the correlations with this screen: "only loan amount and applicant age changed by more than 0.05".
- **Errors caught, sent back:** no record.

### 5. Collecting data and recording provenance

- **Prompts (9):** 2026-12-02 (3): "okay now i believe I should work on the province part"; "I downloaded it November 18th, 2026 and one year"; "where do i see the code you ran? ...". 2026-12-04 (6): the two below under "asked again", "yes lets dot those things ...", "have we completed step 4 already?", "yes (to: write the download script and look up the publisher's row count)", and the run error below.
- **Asked again (2):**
  - 2026-12-04: "i see that you never added the date I access the data and how it was one year can you9 add these now?" Log says: "The date and edition were already in the provenance record ...; made them easier to find".
  - 2026-12-04: "what is this? / yes (confirming the One-Year Dataset)" Log says: "The [ASK AUSTIN] placeholder in the screenshot was from the first version of the file and was already replaced on 2026-12-02".
- **Checkpoints failed on the first try (1):** 2026-12-04, "have we completed step 4 already?" Log says: "still missing a download script (or numbered click steps) and the publisher's own row count to compare against".
- **Errors of the assistant I caught (1):** 2026-12-04: "i tried to run it and got this code why (screenshot: Error: The file does not exist: data/raw/county_06073.csv)". Log says: "RStudio was working in a different folder, so the script's project-relative paths pointed nowhere. Added an RStudio project file ... and a check at the top of both scripts".
- **Other correction in this task:** the download date. 2026-12-02 I gave November 18; 2026-12-04, "yes lets dot those things", changed it to November 16. The log records this as my date, not an error of the assistant.
- **Sent back:** no record.

### 6. Cleaning and preprocessing

- **Prompts (13):** 2026-12-05 (11): Prompt 5.1 audit; "okay then lets move to 5.2 ..."; the decision list "1A, 2A, 3A, ..."; "I am leaning toward C ..."; "okay lets do A with the complete case flag"; "lets do your recomendation but again i will need reasons ..."; "okay lets do A"; "lets go with your recomendation for 19 ..."; "okay lets say no to age"; "yes that is good"; "yes, merge, how will people be able to see my cleaned data? ...". 2026-12-06 (2): "lets do 5.5 and return everything ..."; "yes fix and return the full check again".
- **Asked again (1):** 2026-12-05: "lets do your recomendation but again i will need reasons for each decsion we made logged" (the earlier request, same day: "okay then lets move to 5.2 and I want to persoanlly give the okay about each decsion we make."). Log says: added a Decision log with the reason for every decision.
- **Where the assistant argued against my choice:** 2026-12-05: "I am leaning toward C, espcially since the % change is so low what do you think about that?" Log says: "Showed that option C drops rows unevenly (VA 33.6%, refinancing 38.4%, business purpose 49.8%) ...; suggested A with a complete_case flag". Next prompt: "okay lets do A with the complete case flag".
- **Checkpoints failed on the first try (1):** 2026-12-06, Prompt 5.5: "14 pass, 1 fails (test 5, the codebook row count). The failure is an error in the test itself". After my "yes fix and return the full check again": 15 of 15 pass.
- **Errors of the assistant I caught:** no record. The corrections in this task were found by the assistant (Section D).
- **Rows and columns (wrangling log):** 92,854 rows in, 0 removed, 92,854 out; 99 → 109 columns (2026-12-05).
- **Sent back:** no record.

### 7. Building the codebook

- **Prompts (6, plus 1 chat):** chat #18, 2026-11-30: "when will you start creating the codebook?". 2026-12-05 (4): "can you pull the required material to decipher the codes we have encountered?"; "okay we will need to document all numbers like this, such as action take, loan purpose, occupancy type, etc"; "okay lets move to the next" (Prompt 5.4); "did we not already have this?". 2026-12-06 (2): "there is nothing in the codebook that reads undocumented correct?"; "use yours".
- **Asked again or checked (2):**
  - 2026-12-05: "did we not already have this?" Log says: explained that 5.4 added the one-row-per-column table to the existing code lists.
  - 2026-12-06: "there is nothing in the codebook that reads undocumented correct?" Log says: "one label (loan_to_value_ratio) was still UNDOCUMENTED". (The 5.4 entry the day before had said: "1 label left UNDOCUMENTED for me (loan_to_value_ratio)".)
- **How that label was filled:** 2026-12-06: "use yours". Log says: "Set the loan_to_value_ratio label to the suggested wording (assumed to be the combined loan-to-value ratio)". On 2026-12-05 the same column had been marked UNDOCUMENTED because the publisher's sources do not confirm the match.
- **Checkpoints failed on the first try (1):** the same validation test 5 as task 6 (2026-12-06), which checks the codebook row count; the test, not the codebook, was wrong.
- **Errors of the assistant I caught:** no record.
- **Sent back to an earlier part (1):** 2026-12-08, Part 9.1: "the codebook's 'Model analysis file' section sat inside the part that scripts/04 rebuilds, so a rerun deleted it; it was moved just outside that part."

### 8. Exploratory analysis

- **Prompts (24):** 2026-12-06 (18) and 2026-12-07 (6), from "are we good to start part 6?" (dated 2026-12-07) and "Start Part 6 (Prompt 6.1)" through "R code to make the heat map". Includes the twelve expectations, the Prompt 6.2 tables and check, the drafted "What I found" sentences, Prompt 6.3 questions and Prompt 6.4.
- **Asked again or corrected (3):**
  - 2026-12-06: "no lets change it then because we will not be able to check it" Log says: removed "for those who have extreme credit" from my expectation 1, "because the public file has no credit scores to check it against". (A change to my own text.)
  - 2026-12-06: "please show me the tables page and questions again so i can repsond" Log says: re-sent the plan and the tables page.
  - 2026-12-07: "i do not see the added what I found lines did we add those?" Log says: "all 12 findings are in documentation/eda_plan.md on my computer and on GitHub (commit c1b36d3). The copy sent earlier predated them; re-sent the current file."
- **Checkpoints failed on the first try:** 0. 2026-12-06: "no i mean i got the same output as you" Log says my R recomputation matched both cells (Q2b: 50,300 of 66,815 = 75.3%; Q9 Conventional >60%: 417 of 5,208 = 8.0%).
- **Errors of the assistant I caught (1):** the 2026-12-07 entry above: the copy sent earlier predated the findings.
- **Who wrote the findings:** 2026-12-06: "can you answer these questions detailing what we have here or do anything to miniimize my writing. It is a lot to write". Log says: drafted one sentence per sub-question; then "okay l;ets use".
- **Step not done:** 2026-12-07, "lets merge and move to section 7". Log says: "Prompt 6.3 was not done; I chose to move on."
- **Sent back:** no record.

### 9. Prototyping the visualizations

- **Prompts (27):** all 2026-12-07, from "do the first 6 have my stongest data?" through "approve" (expected vs found). Includes Prompts 7.1 to 7.4, Figure 7 and its note, and the expected-vs-found table.
- **Asked again or corrected (7):**
  - 2026-12-07: "for the first lien and subordinate lien can we merge them onto the same loan amount" Log says: changed fig_q10a from two panels to one.
  - 2026-12-07: "why did you chose these figures i feel they do not show much in the inetractice view" Log says: "Explained that they were picked because they were existing report figures, agreed they hold too few points to gain much, and proposed four views that hold more".
  - 2026-12-07: "for the explorer there is no usda/fsa so we should remove it" Log says: "23 decided applications, all points under 30".
  - 2026-12-07: "for the rate split the title is covered lets fix it" Log says: moved the buttons below the title.
  - 2026-12-07: "for the trial explorer we need an x axis name" Log says: added the name; "While checking, found the chart had been showing only the 36-49 groups because plotly read the group names as numbers; fixed it so all 19 groups show".
  - 2026-12-07: "i don't like the loan scatte" Log says: trial 7 dropped.
  - 2026-12-07: "no i want a new static" Log says: added Figure 7; "corrected the earlier note that said no static figure would be added". The earlier entry, on "no we can add i already have so many it is fine", says: "Read this as 'don't add a static denial-reasons figure'".
- **Checkpoints failed on the first try:** 0. 2026-12-07, "okay whats next": log says "confirmed the Part 7 checkpoint items are met".
- **Errors of the assistant I caught (5):** the entries above on the interactive picks ("why did you chose these figures ..."), USDA/FSA in the explorer menu, the covered title, the missing x-axis name (which led to the 36-49 problem), and the misread "no we can add ..." message. The lien overlay and the dropped scatter are recorded as my preferences, not errors.
- **Sent back to an earlier part (2):**
  - 2026-12-07: "i like but i also want to make sure i have visualizations for the questions I addressed in an earlier part. ..." Log says: 12 figures for the Part 6 questions not yet drawn.
  - 2026-12-07, "your pick" (Prompt 7.3 fixes): changed scripts/08_explore.R, the Part 6 script, to make a new report heat map.

### 10. The interactive HTML report

- **Prompts (8):** 2026-12-07 (3): "we have enough interactive figures correct"; "go" (Prompt 7.5); "i approve the html as long as it fits in the instruction parameters". 2026-12-08 (4): Part 11 start; "i believe the models need to be interactice"; "what are we waiting on?"; "okay i want you to finish 11". 2026-12-09 (1): GitHub Pages and Prompt 11.6.
- **Asked again or corrected (2):**
  - 2026-12-07: "i approve the html as long as it fits in the instruction parameters" Log says: checked the plan against Prompt 7.5, the Part 7 checkpoint and the rubric, and added a requirement-by-requirement check.
  - 2026-12-08: "i believe the models need to be interactice" Log says: added a lien-position switch, a cutoff slider and a "Try an application" calculator. The Part 11 start entry the same day says the Part 7 plan did not cover the 4 model figures.
- **What the record shows on the number of interactive figures:** 2026-12-07, "we have enough interactive figures correct". Log says: "four interactive views look sufficient (no required number found in the project files; the course PDFs could not be read here)".
- **Checkpoints failed on the first try:** 0. 2026-12-08, Prompt 11.5: "all pass: 24 of 24 figures, 0 of 319 numbers mismatched, ...". 2026-12-09, Prompt 11.6: page live, all 25 figures draw with no errors.
- **Errors of the assistant I caught:** no record.
- **Sent back to an earlier part (1):** 2026-12-08, "i believe the models need to be interactice": changed documentation/interactive_plan.md (the Part 7 plan).

### 11. Regression models

- **Prompts (17):** all 2026-12-07, from "i worry a bit about having so many columns ..." through "i approve these look good, lets merge and be done for today".
- **Asked again or corrected (2):**
  - 2026-12-07: "i feel that these could be better displayed with better color graphics lets try again" Log says: redrew the three model figures in color; model numbers unchanged.
  - 2026-12-07: "okay then maybe we exclude race and then do A, C, E" Log says: refitted the approval model without race. Race had gone in at my request earlier that day ("lets use race but keep a disclosure and i agree to use logic"). This is a change to my own choice.
- **Checkpoints failed on the first try:** 0. 2026-12-07: "a three-row hand check per model (matches lm)"; the three cases: "a check that every value lies inside the data (all three do)".
- **Who wrote the model readings:** 2026-12-07: "give me some breakdowns that I can approve and then we will be done for today". Log says: drafted documentation/model_interpretation.md; approved the same day.
- **Errors of the assistant I caught:** no record. Five counts in model_interpretation.md were found wrong the next day by the number audit (Section D).
- **Sent back:** no record.

### 12. Version control and GitHub

- **Prompts (17, plus 8 chat):** chat #32, #33, #34, #35 (2026-11-30), #41, #42, #43, #44 (2026-12-02). Claude Code: setup and rename (2026-12-02, 3), the Part 3 check (2026-12-04), merges on 2026-12-05, 2026-12-06 (5 entries, including the .Rproj question), 2026-12-07 (2), 2026-12-08 (4) and 2026-12-09 (1).
- **Asked again (1):** 2026-12-06: "I want everything merged right now and yes we can add prompt log and proposal notes". The entry before it ("i think i want to break here for now. Can you make sure to merge everything into the github for me and save all progress") is followed by "what snamll change?", about an uncommitted .Rproj change left out of that merge.
- **Checkpoints failed on the first try:** 0. 2026-12-04, "is this happening correctly?": "all four Checkpoint items pass; repo is public and the first commit (made on GitHub) shows a personal email address".
- **Input that came from me:** 2026-12-02: "It takes one minute to fix: 1. On GitHub, open the repository, go to Settings, change Repository name ... I changed the name but i havent changed the things in the code tab can you do that?" (chat #44 had flagged the repository name).
- **Errors of the assistant I caught:** no record.
- **Sent back:** no record.

### 13. The replication package

- **Prompts (14):** 2026-12-05 (3): "so anyone who goes to my github will be able to load this updated 109 column version?"; "do i have a small preview csv?"; "yes lets add that". 2026-12-06 (4): "okay say i was doing this from a clean r script ..."; "would i not need to get raw data from github?"; "so someone gets my cleaned data even though it is not in the github?"; "when i click on the raw link i am seeing this". 2026-12-07 (1): "i want to make sure the heat map can be replicated in R and is stored in my github". 2026-12-08 (6): Part 9 start; "i used claude ai and yes we can install the tool"; Prompt 9.3; "lets merge and use the ai statement you have"; "this is what i got / i got this"; "lets delete temporary test folders and i did the readme we are good there".
- **Asked again (3):**
  - 2026-12-06: "would i not need to get raw data from github?" (after the answer to "okay say i was doing this from a clean r script ...").
  - 2026-12-06: "so someone gets my cleaned data even though it is not in the github?"
  - 2026-12-05: "so anyone who goes to my github will be able to load this updated 109 column version?" (follow-up to "yes, merge, how will people be able to see my cleaned data?").
- **Checkpoints failed on the first try (1):** 2026-12-08, "this is what i got / i got this (screenshots of renv::restore() and run_all.R)". Log says: "renv::restore() was run from an R session that had not switched to the project's library, so only 2 packages were installed and step 01 could not find data.table". The assistant's own fresh-copy test the same day had passed ("Nothing failed, so nothing needed fixing").
- **Errors of the assistant I caught (1):** the same 2026-12-08 entry. Log says: "Made run_all.R check the project library first and run renv::restore() itself if anything is missing, ... and told README readers to open the .Rproj".
- **Not an assistant error:** 2026-12-06: "when i click on the raw link i am seeing this" (load() error). Log says: "double-clicking an .rds file makes R use load(), which only reads .RData files; the file is fine".
- **Sent back to an earlier part (1):** 2026-12-08, Part 9.1: the codebook section deleted by a rerun (see task 7).

### 14. The static report in LaTeX

- **Prompts (11):** all 2026-12-08, from "okay lets go with part 10" through "here is the new pdf check it over".
- **Asked again or corrected (3):**
  - 2026-12-08: "okay lets make those changes and give e a new zip file. ..." (shortening the body). Log says the first test compile had "26 [pages] before the appendices (the course aims for 10 to 14)"; after the change the body is 22 pages.
  - 2026-12-08: "i do not see a heading for the appendix" Log says: added an "Appendices" heading and "Appendix A:" titles.
  - 2026-12-08: "sure lets remove it just make sure all others match the same style" (the doubled "Prescriptive" label). The log does not say who first noticed the doubled label.
- **Checkpoints failed on the first try (1):** 2026-12-08, "lets run the audit" (Prompt 10.2): "5 that do not match their source, and 23 saved in no table". After "fix both": "600 numbers, 0 that do not match, 0 with no source".
- **Errors of the assistant I caught (1):** 2026-12-08, "i do not see a heading for the appendix".
- **Who wrote the report text:** 2026-12-08: "show me drafts on things to fill these areas". Log says: drafted the executive summary, section 6, the model-figure notes, and additions to sections 7 and 8; then "lets go ahead with these i like them. ...".
- **Sent back to an earlier part (1):** 2026-12-08, "fix both": corrected five counts in documentation/model_interpretation.md (Part 8): "7,474 to 7,456; 20,813 to 20,776; 18.0% to 17.9%; 16,543 to 16,542; 15,209 to 15,208".

### 15. Preparing the presentation

No record. Part 12: not required: my professor dropped this part on 2026-12-09.

## C. Entries not matched to one of the fifteen tasks

| Date | Entry | Why not matched |
| --- | --- | --- |
| 2026-11-30 | Chat #13 "okay what should i start doing now" | Status question |
| 2026-11-30 | Chat #22 "Can you start creating the proposal notes for me ..." | Notes document |
| 2026-11-30 | Chat #30 "please note everything required for milestone 1 ..." | Notes document |
| 2026-12-02 | Chat #36 to #40 (installing R, RStudio, Git, Command Line Tools) | Software setup (Part 0) |
| 2026-12-04 | Chat #45, #46 (PDF of the proposal notes and of my prompts) | Prompt log and notes |
| 2026-12-04 | "this should answer everything you need. PLease add the information where required (with my Proposal Notes PDF)" | Filled the prompt log and proposal from the notes |
| 2026-12-04 | "here are the prompts and please continue to keep a log as we go on ..." | Prompt log |
| 2026-12-07 | "okay whats next" | Status question (also records the Part 7 checkpoint, see task 9) |

## D. Corrections in the record found by the assistant or its scripts

Not counted as "errors I caught". Listed so that every correction in the record appears somewhere.

| Date | Task | What the record says | Where |
| --- | --- | --- | --- |
| 2026-12-05 | 6 | Cleaning-plan step 21 count was wrong: interest rate was counted as a key column although it is blank on every denial (23,123 rows recounted as 9,978) | Commit 8b7996a (no prompt-log entry) |
| 2026-12-05 | 6 | Cleaning-plan step 13 said 7 census columns are 0; it is 6 | Prompt log, "yes that is good"; cleaning_plan.md correction note |
| 2026-12-06 | 6, 7 | Validation test 5 subtracted a header row that was never counted | Prompt log, "lets do 5.5 ..." |
| 2026-12-06 | 6 | A misplaced parenthesis stopped the History note from being written in validation_results.md | Commit 198fa3a (no prompt-log entry) |
| 2026-12-06 | 12 | A "Files changed" line was lost when two versions of the prompt log were combined in a merge | Commit 005dcdb (no prompt-log entry) |
| 2026-12-07 | 9 | Prompt 7.3 review: the approved Figure 2 title did not match the figure or the approved notes (problem D1) | documentation/figure_review.md |
| 2026-12-07 | 9 | Explorer showed only the 36-49 debt-to-income groups (plotly read the names as numbers); found while adding the axis name I asked for | Prompt log, "for the trial explorer we need an x axis name" |
| 2026-12-08 | 7, 13 | A rerun deleted the codebook's "Model analysis file" section | Prompt log, Part 9 start |
| 2026-12-08 | 11, 14 | Number audit: five counts in model_interpretation.md (drafted by the assistant, approved 2026-12-07) were counted on 56,042 rows, not the model's 55,919 | Prompt log, "lets run the audit" and "fix both" |
| 2026-12-08 | 10 | A stopped rerun of run_all.R had rewritten about 50 figure PDFs and validation_results.md with only a new date; put back | Prompt log, "okay i want you to finish 11" |
