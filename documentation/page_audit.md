# Audit of the interactive page (Prompt 11.5)

Done 2026-12-08 on docs/index.html, after the model figures were made interactive. Report only: nothing was changed because of this audit, because nothing failed.

**File size:** 537,908 bytes (about 525 KB), one file.

| # | Check | Result | How it was checked |
| --- | --- | --- | --- |
| 1 | Every figure in the static report has a counterpart in the page, drawn by the page and not an image file | Pass: 24 of 24 | The figure files named in report/static (24) were matched to the page's figures; each page figure carries "report Figure N" for N = 1 to 24, each once. The page has no `<img>`, `<iframe>`, `<object>` or `<embed>`. All 25 page figures (24 plus the explorer) are drawn with SVG or canvas. |
| 2 | Every number in the page's text against its source | Pass: 0 mismatches | The 319 different numbers written in the page's prose were each looked up in the static report's LaTeX files and in output/tables; all were found (whole numbers 0 to 31 were not looked up). Numbers drawn by the page's code come from the data block, checked by scripts/18_page_data.R (25 of 25 match output/tables) and scripts/19_page_checks.R (13 of 13 match values computed straight from the processed data). |
| 3 | The page is one file with nothing loaded from elsewhere | Pass: nothing loaded | No `src=`, `<link>`, `@import`, `url(`, `fetch(`, `XMLHttpRequest` or `import(`. The only outside addresses are 3 link targets (6 links in all), which load only when clicked: the GitHub repository, the report PDF on GitHub, and the FFIEC HMDA data browser. |
| 4 | It still works when copied alone to an empty folder | Pass | docs/index.html was copied alone into an empty folder and opened from there. All 25 figures drew, no errors in the browser console. |
| 5 | Every figure and control works at phone width | Pass | At 375 px wide: no sideways scrolling of the page; no figure, menu or button wider than the screen (the 31-variable heat map scrolls sideways inside its own box, by design); no "NaN" or "undefined" anywhere. Every control was used: the 3 buttons of Figure 8, every option of the 3 denial menus, all 45 heat-map cells, all 84 explorer combinations (the 0-row ones show "No decided applications match this choice"), the 3 lien buttons on Figures 21 to 23, every cutoff step from 0.30 to 1.26 and the reset button on Figure 24, and every option of the application calculator. No errors. |

**Interactive figures:** Figures 8 (switchable rate chart), 15 (denial reasons with filters), 19 (heat map with click-through), 21 to 23 (lien switch), 24 (cutoff slider with its classification table), the explorer, and the "Try an application" calculator. The others have hover or tap for exact counts.

**Lists asked for in the Verify step:** mismatched numbers: none. Things the page loads from outside itself: none.

## Published page (Prompt 11.6)

Checked 2026-12-09 at <https://awm04.github.io/BUAN314-370-Project-Moree/> (GitHub Pages, main branch, /docs folder). Report only.

- **Same version as docs/index.html:** yes. The published file and the project file have the same SHA-256 fingerprint (7d5a34bd...). In a browser all 25 figures draw and the console shows no errors.
- **Links:**

| Link | Result |
| --- | --- |
| https://github.com/AWM04/buan314-370-project-moree (repository) | working (the repository was renamed with capital letters; GitHub forwards the old address) |
| https://github.com/AWM04/buan314-370-project-moree/blob/main/report/Final%20Report.pdf (static report) | working (forwarded the same way) |
| https://ffiec.cfpb.gov/data-browser/ (data source) | working |
| #summary, #problem, #data, #findings, #explorer, #models, #recommend, #limits, #ai, #links (contents) | working: each has its section on the page |
