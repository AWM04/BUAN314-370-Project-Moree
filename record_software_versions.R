# record_software_versions.R
# Part 9, Prompt 9.2: writes documentation/software_versions.txt, a plain-text copy of the software record
# in renv.lock (the R version and the exact version of every package the project uses), and checks that every
# package the scripts load is in that record. It changes no data and is not part of run_all.R.
#
# renv.lock itself is written by renv: after a package is added or updated, run  renv::snapshot()  and then
# this script, so the two records stay the same.
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then  source("record_software_versions.R")
# Packages used: jsonlite. Nothing here is random.

if (!file.exists("CLAUDE.md") || !file.exists("renv.lock")) {
  stop("R is not working in the project folder, or renv.lock is missing (R is in ", getwd(), ").", call. = FALSE)
}

lock <- jsonlite::fromJSON("renv.lock", simplifyVector = FALSE)
pk   <- lock$Packages
tab  <- data.frame(package = names(pk),
                   version = vapply(pk, function(p) p$Version, ""),
                   source  = vapply(pk, function(p) if (is.null(p$Repository)) p$Source else p$Repository, ""),
                   stringsAsFactors = FALSE)
tab  <- tab[order(tolower(tab$package)), ]

# Packages the project's own scripts load, read from the scripts themselves: library(x) and x::
files  <- c("run_all.R", list.files("scripts", pattern = "\\.R$", full.names = TRUE))
code   <- unlist(lapply(files, readLines, warn = FALSE))
code   <- sub("#.*$", "", code)                                        # ignore comments
loaded <- c(unlist(regmatches(code, gregexpr("(?<=library\\()[A-Za-z0-9.]+(?=\\))", code, perl = TRUE))),
            unlist(regmatches(code, gregexpr("[A-Za-z][A-Za-z0-9.]*(?=::)", code, perl = TRUE))))
base_pk <- rownames(installed.packages(priority = "base"))
loaded  <- sort(unique(setdiff(loaded, base_pk)))
missing <- setdiff(loaded, tab$package)

out <- c(
  "Software record for the project (Prompt 9.2)",
  paste0("Written by record_software_versions.R from renv.lock on ", format(Sys.Date()), "."),
  "",
  paste0("R version: ", lock$R$Version),
  paste0("Package repository: ", paste(vapply(lock$R$Repositories, function(r) r$URL, ""), collapse = ", ")),
  paste0("Computer it was recorded on: ", R.version$platform),
  "",
  "How to restore these versions: open buan314-370-project-moree.Rproj in RStudio, run install.packages(\"renv\")",
  "and then renv::restore(). renv reads renv.lock and installs exactly these versions into a library that",
  "belongs to this project only, so the reader's other R projects are not changed.",
  "",
  paste0("Packages the scripts load directly (", length(loaded), "): ", paste(loaded, collapse = ", ")),
  paste0("Of those, missing from the record: ", if (length(missing)) paste(missing, collapse = ", ") else "none"),
  "",
  paste0("All packages in the record (", nrow(tab), "; the ones above plus the packages they depend on):"),
  sprintf("  %-14s %-10s %s", tab$package, tab$version, tab$source))
writeLines(out, "documentation/software_versions.txt")
cat(out, sep = "\n")
