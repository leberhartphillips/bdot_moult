#!/usr/bin/env Rscript
# Refit the six current AFY breeding-date models using absolute dates and a
# pooled bird-season mean reference for each predictor. Old fits are untouched.
# This script can be resumed: completed model files are verified and skipped.
# Usage: Rscript scripts/refit_afy_pooled_centering.R [first|nest|last] [output_dir]

legacy_library <- '/Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/library'
if (!requireNamespace('cmdstanr', quietly = TRUE) && dir.exists(legacy_library))
  .libPaths(c(.libPaths(), legacy_library))
suppressPackageStartupMessages({
  library(brms)
  library(cmdstanr)
})
script <- sub('^--file=', '', grep('^--file=', commandArgs(), value = TRUE))
root <- normalizePath(file.path(dirname(script), '..'))
setwd(root)
source('R/common_calendar_models.R')
source('R/pooled_afy_breeding.R')
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) <= 2L)
selected_keys <- character()
output_dir <- 'out/pooled_afy_2026-12-09/models'
if (length(args) && args[1] %in% breeding_predictors$key) {
  selected_keys <- args[1]
  if (length(args) == 2L) output_dir <- args[2]
} else if (length(args) == 1L) {
  output_dir <- args[1]
} else if (length(args) == 2L) {
  stop('With two arguments, the first must be first, nest or last')
}
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
raw <- readRDS('data/moult_breeding_KK_data.rds')
raw$rings_comb <- raw$rings_comb_simp
sample <- pooled_afy_sample(raw, photo_calendar_lookup(raw))
centering_audit <- do.call(rbind, lapply(breeding_predictors$key, function(key) {
  dates <- pooled_breeding_records(sample, key)
  annual <- aggregate(dates$absolute_breeding_day,
                      by = list(season = dates$season), FUN = mean)
  data.frame(predictor = key, season = annual$season,
             n_bird_seasons = as.integer(table(dates$season)[as.character(annual$season)]),
             annual_mean_day = annual$x,
             pooled_reference_day = unique(dates$breeding_reference_day))
}))
write.csv(centering_audit,
          file.path(dirname(output_dir), 'centering_audit.csv'),
          row.names = FALSE)

formulas <- list(
  with_season = bf(
    score ~ 1 + (baseline - 1) * (1 - 1 / (1 + exp(-k * (date_J_scaled - t0)))),
    baseline ~ sex + (1 | i | rings_comb) + (1 | rings_comb:season),
    t0 ~ sex + season + breeding_mean_i + breeding_dev_is +
      (1 | i | rings_comb) + (1 | rings_comb:season),
    k ~ 1, nl = TRUE),
  without_season = bf(
    score ~ 1 + (baseline - 1) * (1 - 1 / (1 + exp(-k * (date_J_scaled - t0)))),
    baseline ~ sex + (1 | i | rings_comb) + (1 | rings_comb:season),
    t0 ~ sex + breeding_mean_i + breeding_dev_is +
      (1 | i | rings_comb) + (1 | rings_comb:season),
    k ~ 1, nl = TRUE))

for (index in seq_len(nrow(breeding_predictors))) {
  spec <- breeding_predictors[index, ]
  if (length(selected_keys) && spec$key != selected_keys) next
  data <- attach_absolute_breeding(sample,
                                   pooled_breeding_records(sample, spec$key))
  stopifnot(!any(breeding_predictors$legacy %in% names(data)))
  design_data <- unique(data[c('rings_comb', 'season', 'sex',
                               'breeding_mean_i', 'breeding_dev_is')])
  design <- model.matrix(~ sex + season + breeding_mean_i + breeding_dev_is,
                         data = design_data)
  stopifnot(qr(design)$rank == ncol(design))
  for (no_season in c(FALSE, TRUE)) {
    name <- paste0('afy_', spec$key,
                   if (no_season) '_no_season' else '')
    path <- file.path(output_dir, paste0(name, '.rds'))
    if (file.exists(path)) {
      saved <- readRDS(path)
      stopifnot(identical(saved$data, data),
                identical(saved$predictor, spec$key),
                identical(saved$centering_method, 'pooled_absolute_bird_seasons'))
      message('Verified existing fit: ', name)
      next
    }
    message('Fitting ', name, ' | reference day ',
            signif(unique(data$breeding_reference_day), 8))
    seed <- 202612090L + index + if (no_season) 10L else 0L
    stan_output <- file.path(output_dir, paste0(name, '_cmdstan'))
    dir.create(stan_output, showWarnings = FALSE)
    fit <- brm(
      formula = formulas[[if (no_season) 'without_season' else 'with_season']],
      data = data, family = gaussian(), prior = common_calendar_priors(),
      backend = 'cmdstanr', chains = 4, cores = 4,
      iter = 10000, warmup = 5000, seed = seed,
      control = list(adapt_delta = 0.999, max_treedepth = 15),
      output_dir = stan_output, refresh = 1000)
    result <- list(
      fitted_model = fit, data = data, seed = seed, predictor = spec$key,
      centering_method = 'pooled_absolute_bird_seasons',
      breeding_reference_day = unique(data$breeding_reference_day),
      common_photo_mean = photo_date_center,
      midpoint_days_conversion = photo_date_scale,
      date_scaling_reference = data.frame(
        origin = 'July 1 = day 1', center = photo_date_center,
        scale = photo_date_scale),
      session_info = sessionInfo())
    saveRDS(result, path)
    message('Saved ', path)
  }
}
