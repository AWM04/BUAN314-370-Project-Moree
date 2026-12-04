# 01_check_raw_files.R
# Read-only check of the raw files, for documentation/data_provenance.md.
# It reads data/raw and prints facts. It does not change, write or delete any file.
#
# How to run: in RStudio choose File > Open Project, open
# buan314-370-project-moree.Rproj, then run
#   source("scripts/01_check_raw_files.R")
# or from a terminal in the project folder:
#   Rscript scripts/01_check_raw_files.R
#
# Packages used: data.table, digest, xml2 (all already installed).

# Stop with a plain message if R is not working in the project folder,
# because every path below starts from the project folder.
if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open ",
       "buan314-370-project-moree.Rproj in the project folder, then run this again.",
       call. = FALSE)
}

library(data.table)
library(digest)
library(xml2)

data_file <- "data/raw/county_06073.csv"
dict_file <- "data/raw/hmda_lar_data_fields_saved_2026-12-02.html"

# 1. File size and fingerprint (SHA-256 checksum).
#    If the file ever changes, even by one character, the checksum changes.
cat("Data file:", data_file, "\n")
cat("  Size in bytes:", file.size(data_file), "\n")
cat("  SHA-256:", digest(data_file, algo = "sha256", file = TRUE), "\n")
cat("Dictionary copy:", dict_file, "\n")
cat("  Size in bytes:", file.size(dict_file), "\n")
cat("  SHA-256:", digest(dict_file, algo = "sha256", file = TRUE), "\n\n")

# 2. Rows and columns. Every column is read as text so nothing is converted.
hmda <- fread(data_file, colClasses = "character")
cat("Rows (not counting the header):", nrow(hmda), "\n")
cat("Columns:", ncol(hmda), "\n\n")

# 3. What the file covers.
cat("Rows by activity_year:\n");  print(table(hmda$activity_year))
cat("\nRows by county_code:\n");  print(table(hmda$county_code))
cat("\nDistinct lenders (lei):", uniqueN(hmda$lei), "\n\n")

# 4. Column names in the file that are not headings in the saved data dictionary.
page <- read_html(dict_file)
dict_names <- xml_attr(xml_find_all(page, "//*[@id]"), "id")
missing <- setdiff(names(hmda), dict_names)
cat("File columns not found in the data dictionary:\n")
print(missing)
