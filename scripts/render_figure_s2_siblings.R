#!/usr/bin/env Rscript

# Reconstruct the exploratory sibling matching plot from the archived
# sibling-only fit. Fixed sex, age-class and season terms are excluded from
# the bird phenotypes used for pairwise comparisons.

suppressPackageStartupMessages({
  library(brms)
  library(posterior)
  library(ggplot2)
  library(patchwork)
  library(sysfonts)
  library(showtext)
})

model_path <- "out/sex_sibling_all_mod_.rds"
output_dir <- "figs/ornithology_2026-12-08"
stopifnot(file.exists(model_path), file.exists("assets/fonts/Lato-Regular.ttf"))
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

sibling_pairs <- matrix(c(
  "RBWY", "RBYG", "RGGW", "RGGY", "RGOO", "RGOB",
  "RBBY", "RBRB", "RRBR", "RRBY"
), ncol = 2, byrow = TRUE)
bird_ids <- sort(unique(as.vector(sibling_pairs)))
stopifnot(length(bird_ids) == 10L, nrow(sibling_pairs) == 5L)

model_obj <- readRDS(model_path)
fit <- model_obj$fitted_model
dat <- model_obj$data
stopifnot(length(unique(dat$rings_comb)) == 10L,
          nrow(unique(dat[, c("rings_comb", "season")])) == 15L)

post <- posterior::as_draws_df(fit)
random <- brms::ranef(fit, summary = FALSE)
bird_seasons <- unique(dat[, c("rings_comb", "season", "age_class",
                               "date_J_mean_ref", "date_J_sd_ref")])
bird_seasons <- bird_seasons[order(match(bird_seasons$rings_comb, bird_ids),
                                   bird_seasons$season), ]
ndraw <- nrow(post)

baseline_by_season <- matrix(NA_real_, ndraw, nrow(bird_seasons))
midpoint_by_season <- matrix(NA_real_, ndraw, nrow(bird_seasons))
midpoint_original_by_season <- matrix(NA_real_, ndraw, nrow(bird_seasons))
for (j in seq_len(nrow(bird_seasons))) {
  row <- bird_seasons[j, ]
  bird <- as.character(row$rings_comb)
  bird_season <- paste0(bird, "_", row$season)
  baseline_scaled <- post$b_baseline_Intercept +
    random$rings_comb[, bird, "baseline_Intercept"] +
    random$`rings_comb:season`[, bird_season, "baseline_Intercept"]
  midpoint_scaled <- post$b_t0_Intercept +
    random$rings_comb[, bird, "t0_Intercept"] +
    random$`rings_comb:season`[, bird_season, "t0_Intercept"]
  baseline_by_season[, j] <- baseline_scaled
  # Convert a midpoint *difference* to days without restoring the season's
  # centering date. The earlier plot added date_J_mean_ref here, bringing
  # season differences back into an otherwise season-adjusted comparison.
  midpoint_by_season[, j] <- midpoint_scaled * row$date_J_sd_ref
  midpoint_original_by_season[, j] <-
    midpoint_by_season[, j] + row$date_J_mean_ref
}

average_seasons <- function(x) {
  result <- sapply(bird_ids, function(bird) {
    rowMeans(x[, bird_seasons$rings_comb == bird, drop = FALSE])
  })
  colnames(result) <- bird_ids
  result
}
baseline_bird <- average_seasons(baseline_by_season)
midpoint_bird <- average_seasons(midpoint_by_season)
midpoint_original_bird <- average_seasons(midpoint_original_by_season)

pair_key <- function(a, b) paste(pmin(a, b), pmax(a, b), sep = "__")
all_pairs <- t(combn(bird_ids, 2))
pair_keys <- pair_key(all_pairs[, 1], all_pairs[, 2])
observed_keys <- sort(pair_key(sibling_pairs[, 1], sibling_pairs[, 2]))
pair_index <- setNames(seq_along(pair_keys), pair_keys)

matchings <- function(ids) {
  if (!length(ids)) return(list(list()))
  out <- list()
  for (j in 2:length(ids)) {
    remaining <- ids[-c(1, j)]
    for (tail_matching in matchings(remaining)) {
      out[[length(out) + 1L]] <- c(list(c(ids[1], ids[j])), tail_matching)
    }
  }
  out
}
all_matchings <- matchings(bird_ids)
matching_indices <- lapply(all_matchings, function(matching) {
  unname(pair_index[vapply(matching, function(pair) {
    pair_key(pair[1], pair[2])
  }, character(1))])
})
observed_index <- which(vapply(all_matchings, function(matching) {
  identical(sort(vapply(matching, function(pair) pair_key(pair[1], pair[2]),
                        character(1))), observed_keys)
}, logical(1)))
stopifnot(length(all_matchings) == 945L, length(observed_index) == 1L)

pair_distances <- function(phenotypes) {
  sapply(seq_len(nrow(all_pairs)), function(j) {
    abs(phenotypes[, all_pairs[j, 1]] - phenotypes[, all_pairs[j, 2]])
  })
}

matching_summary <- function(phenotypes) {
  distances <- pair_distances(phenotypes)
  observed <- rowMeans(distances[, matching_indices[[observed_index]],
                                 drop = FALSE])
  # Each of the 45 possible pairs occurs equally often across the 945
  # perfect matchings. This is the exact posterior average of the other 944.
  alternative <- (945 * rowMeans(distances) - observed) / 944
  grey_medians <- vapply(seq_along(matching_indices), function(j) {
    median(rowMeans(distances[, matching_indices[[j]], drop = FALSE]))
  }, numeric(1))
  list(observed = observed, alternative = alternative,
       grey_medians = grey_medians[-observed_index],
       probability = mean(observed < alternative))
}

baseline <- matching_summary(baseline_bird)
midpoint <- matching_summary(midpoint_bird)
midpoint_old <- matching_summary(midpoint_original_bird)
cat(sprintf("Baseline probability: %.4f\n", baseline$probability))
cat(sprintf("Midpoint probability, corrected season centering: %.4f\n",
            midpoint$probability))
cat(sprintf("Midpoint probability, earlier plotting calculation: %.4f\n",
            midpoint_old$probability))

font_add("Lato", regular = "assets/fonts/Lato-Regular.ttf",
         italic = "assets/fonts/Lato-Italic.ttf")
showtext_opts(dpi = 600)
showtext_auto()

build_panel <- function(x, y_label, probability, label, adjustment) {
  density_data <- data.frame(
    comparison = factor(rep(c("Alternative matchings", "Observed siblings"),
                            each = ndraw),
                        levels = c("Alternative matchings", "Observed siblings")),
    distance = c(x$alternative, x$observed)
  )
  interval_data <- data.frame(
    comparison = factor(c("Alternative matchings", "Observed siblings"),
                        levels = levels(density_data$comparison)),
    median = c(median(x$alternative), median(x$observed)),
    lo = c(unname(quantile(x$alternative, .025)),
           unname(quantile(x$observed, .025))),
    hi = c(unname(quantile(x$alternative, .975)),
           unname(quantile(x$observed, .975)))
  )
  dots <- data.frame(comparison = factor("Alternative matchings",
                                         levels = levels(density_data$comparison)),
                     distance = x$grey_medians)
  ggplot(density_data, aes(comparison, distance, fill = comparison)) +
    geom_violin(width = .55, trim = FALSE, alpha = .35, colour = NA) +
    geom_jitter(data = dots, aes(comparison, distance), inherit.aes = FALSE,
                width = .11, height = 0, size = .65,
                alpha = .23, colour = "grey50") +
    geom_linerange(data = interval_data,
                   aes(x = comparison, ymin = lo, ymax = hi,
                       colour = comparison),
                   linewidth = .65, show.legend = FALSE,
                   inherit.aes = FALSE) +
    geom_point(data = interval_data,
               aes(x = comparison, y = median, colour = comparison),
               shape = 18, size = 3.2, show.legend = FALSE,
               inherit.aes = FALSE) +
    scale_fill_manual(values = c("Alternative matchings" = "#777777",
                                 "Observed siblings" = "#B24745"), guide = "none") +
    scale_colour_manual(values = c("Alternative matchings" = "#3C3C3C",
                                   "Observed siblings" = "#A83D3C"), guide = "none") +
    labs(x = NULL, y = y_label, title = label,
         subtitle = sprintf("%s\nPr(siblings closer than alternatives) = %.2f",
                            adjustment, probability)) +
    theme_bw(base_family = "Lato", base_size = 12) +
    theme(
      plot.title = element_text(face = "bold", size = 12),
      plot.subtitle = element_text(size = 10.5, colour = "grey25"),
      axis.title.y = element_text(size = 11),
      axis.text.x = element_text(size = 10.5),
      panel.grid.major.x = element_blank(),
      panel.grid.minor = element_blank(),
      plot.margin = margin(12, 12, 12, 12)
    )
}

plot <- build_panel(baseline,
                    "Mean pairwise difference in model-adjusted baseline score",
                    baseline$probability, "Ornament expression",
                    "Adjusted for sex and age class") +
  build_panel(midpoint,
              "Mean pairwise difference in model-adjusted molt timing (days)",
              midpoint$probability, "Molt midpoint",
              "Adjusted for sex, age class, and season") +
  plot_layout(ncol = 2)

png_path <- file.path(output_dir, "FigureS2_sibling_comparison.png")
pdf_path <- file.path(output_dir, "FigureS2_sibling_comparison.pdf")
ggsave(png_path, plot, width = 8, height = 6, dpi = 600,
       device = ragg::agg_png, bg = "white")
ggsave(pdf_path, plot, width = 8, height = 6, device = cairo_pdf,
       bg = "white")
showtext_auto(FALSE)

write.csv(data.frame(
  phenotype = c("baseline_score", "molt_midpoint_days"),
  probability_observed_closer = c(baseline$probability, midpoint$probability),
  observed_median = c(median(baseline$observed), median(midpoint$observed)),
  alternative_median = c(median(baseline$alternative), median(midpoint$alternative))
), file.path(output_dir, "FigureS2_sibling_comparison_summary.csv"),
row.names = FALSE)
cat(png_path, "\n", pdf_path, "\n")
