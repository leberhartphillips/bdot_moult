# Observations plotted in Figures 1b and S1 use the same distinct-record
# definition as the sex-specific model. Raw data and model fits are unchanged.
distinct_scored_observations <- function(raw) {
  keys <- c("score", "date_J", "rings_comb", "sex", "season")
  required <- c(keys, "date", "migratory_status")
  stopifnot(all(required %in% names(raw)))
  observations <- raw[complete.cases(raw[keys]), required, drop = FALSE]
  observations <- unique(observations)
  # A model observation must map to one calendar date and migration status.
  # Refuse an ambiguous join rather than silently choosing metadata.
  stopifnot(!anyDuplicated(observations[keys]), !anyNA(observations$date))
  observations
}
