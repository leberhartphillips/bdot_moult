# Shared calendar-date definitions for the manuscript analyses.
# No model is fitted or written by sourcing this file.
# July 1 = day 1, using the actual dates and each austral season's start year.
# Constants preserve the audited B/C parameterization. They are FIXED references,
# not recalculated within a season or a model subset.
photo_date_center <- 137.841318170484
photo_date_scale <- 56.0822667760343
common_model_dir <- 'out/common_calendar_2026-11-27'

calendar_day <- function(date, season) {
  as.numeric(as.Date(date, origin = '1970-01-01') -
               as.Date(paste0(as.character(season), '-07-01'))) + 1
}

common_calendar_priors <- function() {
  c(brms::prior(normal(5.5, 1), nlpar='baseline', class='b', coef='Intercept'),
    brms::prior(normal(0, 1), nlpar='baseline', class='b'),
    brms::prior(normal(0, .5), nlpar='t0', class='b', coef='Intercept'),
    brms::prior(normal(0, .5), nlpar='t0', class='b'),
    brms::prior(normal(1, .5), nlpar='k', lb=0),
    brms::prior(exponential(2), nlpar='baseline', class='sd', group='rings_comb'),
    brms::prior(exponential(2), nlpar='baseline', class='sd', group='rings_comb:season'),
    brms::prior(exponential(2), nlpar='t0', class='sd', group='rings_comb'),
    brms::prior(exponential(2), nlpar='t0', class='sd', group='rings_comb:season'))
}

photo_calendar_lookup <- function(raw) {
  lookup <- unique(data.frame(season=as.character(raw$season), date_J=raw$date_J,
                              photo_day=calendar_day(raw$date, raw$season)))
  lookup <- lookup[complete.cases(lookup), ]
  stopifnot(!anyDuplicated(lookup[c('season','date_J')]))
  lookup
}

add_common_photo_scale <- function(data, lookup) {
  index <- match(paste(data$season, data$date_J), paste(lookup$season, lookup$date_J))
  stopifnot(!anyNA(index))
  data$photo_day <- lookup$photo_day[index]
  data$date_J_scaled <- (data$photo_day - photo_date_center) / photo_date_scale
  # These compatibility columns now describe the common CALENDAR reference.
  data$date_J_mean_ref <- photo_date_center
  data$date_J_sd_ref <- photo_date_scale
  data
}

breeding_predictors <- data.frame(
  key=c('first','nest','last'),
  label=c('First observed breeding date','Last nest date','Last observed breeding date'),
  legacy=c('first_breeding_date_J_snum','last_nest_first_obs_J_snum','last_breeding_date_J_snum'),
  date=c('first_date_breeding_final','last_nest_first_obs','last_date_breeding_final'),
  # A single overall reference shift, matching the audited B/C fits. This
  # changes only the intercept reference and removes NO annual variation.
  reference=c(94.3127853576,121.1999631920,148.3261279852),
  stringsAsFactors=FALSE)

absolute_breeding_records <- function(raw, retained, key) {
  spec <- breeding_predictors[match(key, breeding_predictors$key), ]
  stopifnot(nrow(spec)==1L, !is.na(spec$key))
  # Match the complete-case retained scored records, not all raw records of
  # an individual that happens to occur in the analysis sample.
  columns <- c('rings_comb','sex','season','score','date_J',breeding_predictors$legacy)
  keys <- function(d) do.call(paste, c(lapply(d[columns], as.character), sep='|'))
  keep <- keys(raw) %in% keys(retained)
  dates <- unique(raw[keep,c('rings_comb','season',spec$date,spec$legacy)])
  stopifnot(!anyDuplicated(dates[c('rings_comb','season')]))
  dates$absolute_breeding_day <- calendar_day(dates[[spec$date]],dates$season)
  stopifnot(!anyNA(dates$absolute_breeding_day))
  # Derive the EXACT full-precision original reference from the retained data.
  # It aligns intercept references with the prior audited B/C fits.
  reference <- mean(dates$absolute_breeding_day - dates[[spec$legacy]])
  stopifnot(abs(reference-spec$reference)<1e-8)
  dates$absolute_mean_i <- ave(dates$absolute_breeding_day, dates$rings_comb, FUN=mean)
  dates$breeding_mean_i <- dates$absolute_mean_i-reference
  dates$breeding_dev_is <- dates$absolute_breeding_day-dates$absolute_mean_i
  dates$n_phenology_seasons <- ave(dates$absolute_breeding_day, dates$rings_comb, FUN=length)
  dates$breeding_reference_day <- reference
  stopifnot(max(abs(tapply(dates$breeding_dev_is,dates$rings_comb,mean)))<1e-10)
  dates
}

attach_absolute_breeding <- function(data, dates) {
  index <- match(paste(data$rings_comb,data$season),paste(dates$rings_comb,dates$season))
  stopifnot(!anyNA(index))
  for(nm in c('breeding_mean_i','breeding_dev_is','absolute_breeding_day',
              'absolute_mean_i','n_phenology_seasons','breeding_reference_day'))
    data[[nm]] <- dates[[nm]][index]
  data
}

common_fit_path <- function(name) file.path(common_model_dir,'models',paste0(name,'.rds'))
