# 09_figure_style.R
# Part 7, Prompt 7.1: one style and one palette for every figure in the project.
# Every figure script loads this file first:  source("scripts/09_figure_style.R")
# It changes no data. When it runs it also
#   - saves the colors for the HTML report:  output/palette.json
#   - checks the colors for color-vision deficiency: output/tables/palette_cvd_check.csv
#   - saves a sample figure with every category in its color: output/figures/fig00_palette.png/.pdf
#
# Colors: the Okabe-Ito palette (loan type, lien position) and Paul Tol's "muted" palette
# (loan purpose), both designed to stay distinguishable for people with color-vision deficiency.
# A category has one color everywhere, in the LaTeX report, the slides and the HTML report.
#
# How to run: open buan314-370-project-moree.Rproj in RStudio, then
#   source("scripts/09_figure_style.R")
# Packages used: data.table, ggplot2, jsonlite. Nothing here is random.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("R is not working in the project folder (it is in ", getwd(), ").\n",
       "Fix: in RStudio choose File > Open Project and open buan314-370-project-moree.Rproj, then run this again.",
       call. = FALSE)
}
library(data.table)
library(ggplot2)
library(jsonlite)

# ---- Palette: one row per category ------------------------------------------------------
# data_label = the category exactly as it is stored in data/processed/hmda_clean.rds
# short      = the name shown in legends and on axes
palette_tbl <- rbindlist(list(
  data.table(variable = "loan_type",
             data_label = c("Conventional (not insured or guaranteed by FHA, VA, RHS, or FSA)",
                            "Federal Housing Administration insured (FHA)",
                            "Veterans Affairs guaranteed (VA)",
                            "USDA Rural Housing Service or Farm Service Agency guaranteed (RHS or FSA)"),
             short = c("Conventional", "FHA", "VA", "USDA/FSA"),
             color = c("#0072B2", "#E69F00", "#009E73", "#CC79A7")),          # Okabe-Ito blue, orange, green, purple
  data.table(variable = "lien_status",
             data_label = c("Secured by a first lien", "Secured by a subordinate lien"),
             short = c("First lien", "Subordinate lien"),
             color = c("#56B4E9", "#D55E00")),                                # Okabe-Ito sky blue, vermillion
  data.table(variable = "loan_purpose",
             data_label = c("Home purchase", "Home improvement", "Refinancing", "Cash-out refinancing",
                            "Other purpose", "Not applicable"),
             short = c("Home purchase", "Home improvement", "Refinancing", "Cash-out refinancing",
                       "Other purpose", "Not applicable"),
             color = c("#332288", "#88CCEE", "#44AA99", "#117733", "#999933", "#AA4499"))  # Tol muted
))
# Colors that are not categories
fixed_colors <- list(
  neutral   = "#4D5A6B",   # single-series marks, such as the histogram bars
  text      = "#222222",
  grid      = "#E6E6E6",
  diverging = list(negative = "#2166AC", zero = "#FFFFFF", positive = "#B2182B", missing = "#D9D9D9"),  # heat map
  # approval outcome in the model figures (added 2026-12-07, Part 8): Paul Tol's blue and rose,
  # not used by any category above, so approved/denied never borrow a loan type or lien color
  outcome   = list(approved = "#4477AA", denied = "#CC6677")
)

# Helpers: named color vectors and ggplot scales
pal <- function(var, by = c("short", "data_label")) {
  by <- match.arg(by); x <- palette_tbl[variable == var]; setNames(x$color, x[[by]])
}
short_name <- function(var, x) {                       # turn stored labels into short names, keeping their order
  m <- palette_tbl[variable == var]; factor(m$short[match(as.character(x), m$data_label)], levels = m$short)
}
scale_colour_project <- function(var, ...) scale_colour_manual(values = pal(var), drop = TRUE, ...)
scale_fill_project   <- function(var, ...) scale_fill_manual(values = pal(var), drop = TRUE, ...)

# ---- Style ------------------------------------------------------------------------------
# Figures are saved 6.5 inches wide (the LaTeX text width); text at this size stays legible on a slide.
fig_width <- 6.5
theme_project <- function(base_size = 11) {
  theme_minimal(base_size = base_size) +
    theme(plot.background  = element_rect(fill = "white", colour = NA),
          panel.background = element_rect(fill = "white", colour = NA),
          panel.grid.major = element_line(colour = fixed_colors$grid, linewidth = 0.35),
          panel.grid.minor = element_blank(),
          text             = element_text(colour = fixed_colors$text),
          axis.text        = element_text(colour = "#444444"),
          plot.title       = element_text(face = "bold", size = rel(1.08), margin = margin(b = 4)),
          plot.title.position = "plot",
          plot.subtitle    = element_text(colour = "#444444", margin = margin(b = 8)),
          plot.caption     = element_text(colour = "#555555", size = rel(0.75), hjust = 0, margin = margin(t = 8)),
          plot.caption.position = "plot",
          legend.position  = "top", legend.justification = "left",
          legend.title     = element_text(size = rel(0.9)),
          strip.text       = element_text(face = "bold", hjust = 0))
}
theme_set(theme_project())
# PNG files are drawn with the ragg package (Part 9, 2026-12-08: named here so the package record lists it;
# ggplot2 was already using ragg for PNG files, so the figures do not change).
save_figure <- function(plot, name, height = 4.5, width = fig_width) {
  ggsave(file.path("output/figures", paste0(name, ".png")), plot, width = width, height = height, dpi = 300, bg = "white",
         device = ragg::agg_png)
  ggsave(file.path("output/figures", paste0(name, ".pdf")), plot, width = width, height = height, bg = "white")
  cat("Saved output/figures/", name, ".png and .pdf\n", sep = "")
}

# ---- Colors for the HTML report ---------------------------------------------------------
dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
pal_json <- list(
  note = "Made by scripts/09_figure_style.R. Use these colors in the HTML report so it matches the static figures.",
  categories = lapply(split(palette_tbl, palette_tbl$variable), function(x)
    lapply(seq_len(nrow(x)), function(i) list(data_label = x$data_label[i], short = x$short[i], color = x$color[i]))),
  fixed = fixed_colors)
write_json(pal_json, "output/palette.json", auto_unbox = TRUE, pretty = TRUE)

# ---- Color-vision deficiency check ------------------------------------------------------
# Each color is converted the way it would look with full protanopia, deuteranopia and
# tritanopia (Machado, Oliveira and Fernandes 2009 matrices, severity 1.0, applied in linear RGB).
# Then, within each variable, the smallest color difference between two categories is measured
# as CIE76 Delta E in Lab space. Delta E of about 10 or more is easy to tell apart; under 5 is hard.
machado <- list(
  Protanopia   = matrix(c(0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998), 3, byrow = TRUE),
  Deuteranopia = matrix(c(0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940, 0.968881), 3, byrow = TRUE),
  Tritanopia   = matrix(c(1.255528, -0.076749, -0.178779, -0.078411, 0.930809, 0.147602, 0.004733, 0.691367, 0.303900), 3, byrow = TRUE))
to_lin   <- function(v) ifelse(v <= 0.04045, v / 12.92, ((v + 0.055) / 1.055)^2.4)
from_lin <- function(v) { v <- pmin(pmax(v, 0), 1); ifelse(v <= 0.0031308, 12.92 * v, 1.055 * v^(1 / 2.4) - 0.055) }
simulate <- function(hex, m) {
  rgb01 <- t(col2rgb(hex)) / 255
  out <- from_lin(t(m %*% t(to_lin(rgb01))))
  rgb(out[, 1], out[, 2], out[, 3])
}
lab <- function(hex) convertColor(t(col2rgb(hex)) / 255, from = "sRGB", to = "Lab")
min_delta_e <- function(hex) { L <- lab(hex); dd <- as.matrix(dist(L)); diag(dd) <- Inf; min(dd) }
vision <- c("Normal vision", names(machado))
sim_tbl <- rbindlist(lapply(vision, function(v)
  palette_tbl[, .(variable, short, vision = v,
                  shown = if (v == "Normal vision") color else simulate(color, machado[[v]]))]))
cvd <- sim_tbl[, .(`Categories (n)` = .N, `Smallest Delta E between two categories` = round(min_delta_e(shown), 1)),
               by = .(Variable = variable, Vision = vision)]
cvd[, `Easy to tell apart (Delta E 10 or more)` := ifelse(`Smallest Delta E between two categories` >= 10, "yes", "CHECK")]
fwrite(cvd, "output/tables/palette_cvd_check.csv")

# ---- Sample figure: every category in its color, as seen with each kind of vision ------
sim_tbl[, variable_label := c(loan_type = "Loan type", lien_status = "Lien position", loan_purpose = "Loan purpose")[variable]]
sim_tbl[, row_label := factor(paste0(variable_label, ": ", short), levels = rev(unique(paste0(variable_label, ": ", short))))]
sim_tbl[, vision := factor(as.character(vision), levels = c("Normal vision", names(machado)))]
p_pal <- ggplot(sim_tbl, aes(vision, row_label, fill = shown)) +
  geom_tile(colour = "white", linewidth = 1.2) +
  scale_fill_identity() +
  labs(title = "Project colors: one fixed color for every category",
       subtitle = "As seen with normal vision and three kinds of color-vision deficiency",
       caption = "Simulation: Machado et al. (2009), severity 1.0. Palettes: Okabe-Ito (loan type, lien position), Tol muted (loan purpose).\nSmallest differences between categories: output/tables/palette_cvd_check.csv. Source: scripts/09_figure_style.R.",
       x = NULL, y = NULL) +
  theme_project() + theme(panel.grid = element_blank())
save_figure(p_pal, "fig00_palette", height = 5.2)
cat("\nColor-vision check (smallest Delta E between two categories of the same variable):\n"); print(cvd)
