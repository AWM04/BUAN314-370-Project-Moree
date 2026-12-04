# 00_download_raw_files.R
# Downloads the raw data and the data dictionary from the publisher, checks them
# against the copies in data/raw, and asks the publisher how many rows it has.
#
# It NEVER overwrites anything in data/raw:
#   - Each file is first downloaded to a temporary folder.
#   - If data/raw does not have the file yet (for example, a fresh copy of the
#     repository without the data), the download is copied into data/raw.
#   - If data/raw already has the file, the script only compares the two
#     checksums and reports whether they match. data/raw stays as it is.
#
# How to run: in RStudio choose File > Open Project, open
# buan314-370-project-moree.Rproj, then run
#   source("scripts/00_download_raw_files.R")
# or from a terminal in the project folder:
#   Rscript scripts/00_download_raw_files.R
#
# Packages used: digest, jsonlite (both already installed). Needs internet.

# Stop with a plain message if R is not working in the project folder,
# because every path below starts from the project folder.
if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open ",
       "buan314-370-project-moree.Rproj in the project folder, then run this again.",
       call. = FALSE)
}

library(digest)
library(jsonlite)

options(timeout = 600)  # the data file is about 35 MB

# The address the HMDA Data Browser itself uses for "Download dataset" when you
# choose year 2024 and San Diego County, CA (county code 06073).
data_url  <- "https://ffiec.cfpb.gov/v2/data-browser-api/view/csv?counties=06073&years=2024"
data_file <- "data/raw/county_06073.csv"

# The publisher's data dictionary (Public HMDA - LAR Data Fields).
dict_url  <- "https://ffiec.cfpb.gov/documentation/publications/loan-level-datasets/lar-data-fields/"
dict_file <- "data/raw/hmda_lar_data_fields_saved_2026-12-02.html"

# Checksums recorded in documentation/data_provenance.md.
recorded_data_sha <- "1d3603da915a34464d0cc6ade81b9789828ce2a3a9970393e6a9f393bc2b5c06"

fetch_and_compare <- function(url, raw_path) {
  tmp <- tempfile(fileext = paste0(".", tools::file_ext(raw_path)))
  download.file(url, tmp, mode = "wb", quiet = TRUE)
  sha_new <- digest(tmp, algo = "sha256", file = TRUE)
  cat("Downloaded:", url, "\n")
  cat("  Size in bytes:", file.size(tmp), "\n")
  cat("  SHA-256:", sha_new, "\n")
  if (!file.exists(raw_path)) {
    file.copy(tmp, raw_path)
    cat("  ", raw_path, "did not exist, so the download was saved there.\n")
  } else {
    sha_old <- digest(raw_path, algo = "sha256", file = TRUE)
    cat("  Copy already in data/raw:", raw_path, "\n")
    cat("  SHA-256 of that copy:", sha_old, "\n")
    cat("  Same file?", if (identical(sha_new, sha_old)) "YES" else "NO (data/raw left unchanged)", "\n")
  }
  cat("\n")
  invisible(sha_new)
}

# 1. Data file.
sha_data <- fetch_and_compare(data_url, data_file)
cat("Matches the checksum in data_provenance.md?",
    if (identical(sha_data, recorded_data_sha)) "YES" else "NO", "\n\n")

# 2. Data dictionary. The web page carries site code that can change from day
#    to day, so a different checksum here does not mean the field definitions changed.
invisible(fetch_and_compare(dict_url, dict_file))

# 3. The publisher's own row count, from the Data Browser's summary service:
#    the number of records for each action_taken code, 1 to 8.
agg_url <- paste0("https://ffiec.cfpb.gov/v2/data-browser-api/view/aggregations?",
                  "counties=06073&years=2024&actions_taken=1,2,3,4,5,6,7,8")
agg <- fromJSON(agg_url)$aggregations
agg <- agg[order(agg$actions_taken), c("actions_taken", "count")]
cat("Publisher's record counts by action_taken (San Diego County, 2024):\n")
print(agg, row.names = FALSE)
cat("Publisher's total records:", sum(agg$count), "\n")
