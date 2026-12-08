# run_all.R
# Part 9, Prompt 9.1: the master script. It reruns the whole project, from the raw data to every
# processed file, table, figure and model result, by running the numbered scripts in scripts/ in order.
#
# Each numbered script runs in its own fresh R session (a separate Rscript process), so nothing left
# over from one step or from your own R session can affect the next one. The master script prints a
# line as each step finishes, with the time it took, and stops at the first step that fails.
# Everything a step prints is saved in output/run_logs/NN_name.log (these logs are not on GitHub).
# At the end it prints the total run time and the list of files the run wrote or changed.
#
# How to run: in RStudio choose File > Open Project, open buan314-370-project-moree.Rproj, then
#   source("run_all.R")
# or from a terminal in the project folder:
#   Rscript run_all.R
#
# Step 00 compares data/raw with the publisher's website, so it needs an internet connection.
# If there is no connection, the master script says so and carries on, because data/raw already
# holds the raw files. Every other step works offline.
# Packages used here: none beyond base R. Nothing here is random (seeds are set inside the scripts).

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open buan314-370-project-moree.Rproj, then run this again.",
       call. = FALSE)
}

steps <- data.frame(
  script = c("00_download_raw_files.R", "01_check_raw_files.R", "02_audit_raw_data.R",
             "03_count_cleaning_options.R", "04_build_code_lists.R", "05_clean_data.R",
             "06_build_codebook.R", "07_validate_data.R", "08_explore.R", "09_figure_style.R",
             "10_figures.R", "11_question_figures.R", "12_model_candidates.R",
             "13_build_model_data.R", "14_models.R", "15_race_side_look.R", "16_report_tables.R",
             "17_audit_report_numbers.R", "18_page_data.R", "19_page_checks.R"),
  what = c("Check the raw data against the publisher's website (needs internet)",
           "Read-only check of the raw files",
           "Audit of the raw data",
           "Counts behind the cleaning options",
           "Code lists in the codebook",
           "Clean the data (writes data/processed/hmda_clean.rds)",
           "Variable table of the codebook",
           "Validation tests on the processed data",
           "Exploration tables and correlation matrix",
           "Figure style and palette",
           "Report figures",
           "One figure for every exploration question",
           "Evidence for the model predictors",
           "Slim analysis file for the models (writes data/processed/hmda_model.rds)",
           "Fit the two regression models",
           "Side look at applicant race (not part of the final models)",
           "Tables, approved wording and figure copies for the LaTeX report (writes report/static)",
           "Number audit of the report text (writes documentation/number_audit.md)",
           "Data for the interactive report (writes output/page_data.json and the data block of docs/index.html)",
           "Checks of the interactive report's values against the processed data (writes documentation/page_checks.md)"),
  stringsAsFactors = FALSE)

missing <- steps$script[!file.exists(file.path("scripts", steps$script))]
if (length(missing) > 0) stop("These scripts are missing from scripts/: ", paste(missing, collapse = ", "), call. = FALSE)
if (!file.exists("data/raw/county_06073.csv")) {
  message("data/raw/county_06073.csv is not here, so step 00 will download it from the publisher (internet needed).")
}

rscript  <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")

# ---- Package check (added 2026-12-08 after Austin's own fresh-copy run) ----
# Each step runs in a fresh R session that starts in this folder, so renv switches it to the project's own
# package library (the versions in renv.lock). Before step 00, check in such a session that the library is
# complete; if it is not, run renv::restore() there to install the recorded versions, then check again.
# This covers a reader who ran renv::restore() from an R session where the project was not yet active,
# which installs only part of the library.
needed  <- c("data.table", "digest", "ggplot2", "jsonlite", "ragg", "xml2")   # packages the scripts load
in_child <- function(code) system2(rscript, c("-e", shQuote(code)))   # runs R code in a fresh session in this folder
check_file <- gsub("\\\\", "/", tempfile(fileext = ".txt"))   # forward slashes, also on Windows
check_code <- paste0("m <- c(", paste0("\"", needed, "\"", collapse = ", "), "); ",
                     "writeLines(m[!vapply(m, requireNamespace, logical(1), quietly = TRUE)], \"", check_file, "\")")
check_lacking <- function() { unlink(check_file); in_child(check_code)
  if (file.exists(check_file)) readLines(check_file) else needed }
lacking <- check_lacking()
if (length(lacking) > 0) {
  cat("The project's package library is missing: ", paste(lacking, collapse = ", "), ".\n",
      "Installing the recorded package versions with renv::restore() (a few minutes the first time) ...\n\n", sep = "")
  in_child("renv::restore(prompt = FALSE)")
  lacking <- check_lacking()
  if (length(lacking) > 0) {
    stop("These packages are still missing after renv::restore(): ", paste(lacking, collapse = ", "), ".\n",
         "Fix: in RStudio choose Session > Restart R, check that the Console shows this project folder, ",
         "run renv::restore() and answer y, then run source(\"run_all.R\") again.", call. = FALSE)
  }
  cat("\nPackages installed. Starting the run.\n\n")
}
log_dir  <- "output/run_logs"
dir.create(log_dir, showWarnings = FALSE, recursive = TRUE)
watched  <- c("data/processed", "output", "documentation", "report/static")      # folders whose new or changed files are listed at the end
snapshot <- function() {
  f <- list.files(watched, recursive = TRUE, full.names = TRUE)
  f <- f[!startsWith(f, log_dir)]
  setNames(as.numeric(file.mtime(f)), f)
}
before   <- snapshot()
t_start  <- Sys.time()

cat("Running ", nrow(steps), " steps with ", R.version.string, "\n\n", sep = "")
for (i in seq_len(nrow(steps))) {
  s   <- steps$script[i]
  log <- file.path(log_dir, sub("\\.R$", ".log", s))
  t0  <- Sys.time()
  status <- system2(rscript, file.path("scripts", s), stdout = log, stderr = log)
  secs <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  if (status != 0) {
    tail_lines <- tail(readLines(log, warn = FALSE), 15)
    # Step 00 is allowed to fail only when the publisher's website cannot be reached (it is a check, and
    # data/raw already has the files). Any other error in it stops the run like any other step.
    net_error <- any(grepl("cannot open URL|Could not resolve|resolve host|Timeout|timed out|cannot open the connection|HTTP status|internet",
                           tail_lines, ignore.case = TRUE))
    if (s == "00_download_raw_files.R" && net_error && file.exists("data/raw/county_06073.csv")) {
      cat(sprintf("Step %2d of %d  %-30s could not reach the publisher's website, so the raw file was not compared with it.\n", i, nrow(steps), s))
      cat("    data/raw already has the raw files, so the run carries on. Reason given: ", tail(tail_lines, 1), "\n", sep = "")
      next
    }
    cat(sprintf("Step %2d of %d  %-30s FAILED after %s s. Last lines of %s:\n", i, nrow(steps), s, secs, log))
    cat(paste0("    ", tail_lines), sep = "\n")
    stop("The run stopped at ", s, ". Nothing after it was run.", call. = FALSE)
  }
  cat(sprintf("Step %2d of %d  %-30s done in %6.1f s   %s\n", i, nrow(steps), s, secs, steps$what[i]))
}

total <- as.numeric(difftime(Sys.time(), t_start, units = "secs"))
after <- snapshot()
written <- names(after)[is.na(before[names(after)]) | after > before[names(after)]]
cat(sprintf("\nAll %d steps finished in %.1f minutes (%.0f seconds).\n", nrow(steps), total / 60, total))
cat("\nFiles written or rewritten by this run (", length(written), "):\n", sep = "")
cat(paste0("  ", sort(written)), sep = "\n")
cat("\nThe log of each step is in ", log_dir, "/.\n", sep = "")
