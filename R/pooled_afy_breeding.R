# Build the current AFY breeding predictors from absolute calendar dates.
# Source R/common_calendar_models.R first for calendar_day(), the shared
# photograph-date scale, and breeding_predictors.

pooled_afy_sample <- function(raw, photo_lookup) {
  date_columns <- breeding_predictors$date
  columns <- c('score', 'date_J', 'rings_comb', 'sex', 'season',
               'age_class', 'age_class_source', date_columns)
  stopifnot(all(columns %in% names(raw)))
  sample <- unique(raw[!is.na(raw$age_class) & raw$age_class == 'AFY', columns])
  required <- c('score', 'date_J', 'rings_comb', 'sex', 'season', date_columns)
  sample <- sample[stats::complete.cases(sample[required]), ]
  for (column in c('rings_comb', 'sex', 'season', 'age_class', 'age_class_source')) {
    sample[[column]] <- if (is.factor(sample[[column]]))
      droplevels(sample[[column]]) else factor(sample[[column]])
  }
  sample <- add_common_photo_scale(sample, photo_lookup)
  stopifnot(nrow(sample) == 1045L,
            length(unique(sample$rings_comb)) == 47L,
            nrow(unique(sample[c('rings_comb', 'season')])) == 86L)
  sample
}

pooled_breeding_records <- function(sample, key) {
  spec <- breeding_predictors[match(key, breeding_predictors$key), ]
  stopifnot(nrow(spec) == 1L, !is.na(spec$key))
  dates <- unique(sample[c('rings_comb', 'season', spec$date)])
  stopifnot(nrow(dates) == 86L,
            !anyDuplicated(dates[c('rings_comb', 'season')]))
  dates$absolute_breeding_day <- calendar_day(dates[[spec$date]], dates$season)
  stopifnot(!anyNA(dates$absolute_breeding_day))
  # One bird-season contributes one date to the pooled calendar reference.
  reference <- mean(dates$absolute_breeding_day)
  dates$absolute_mean_i <- ave(dates$absolute_breeding_day,
                               dates$rings_comb, FUN = mean)
  dates$breeding_mean_i <- dates$absolute_mean_i - reference
  dates$breeding_dev_is <- dates$absolute_breeding_day - dates$absolute_mean_i
  dates$n_phenology_seasons <- ave(dates$absolute_breeding_day,
                                   dates$rings_comb, FUN = length)
  dates$breeding_reference_day <- reference
  stopifnot(max(abs(tapply(dates$breeding_dev_is,
                           dates$rings_comb, mean))) < 1e-10,
            max(abs(dates$absolute_breeding_day -
                      (dates$breeding_mean_i + dates$breeding_dev_is +
                         reference))) < 1e-10)
  dates
}
