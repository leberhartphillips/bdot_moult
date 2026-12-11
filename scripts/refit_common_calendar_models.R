#!/usr/bin/env Rscript
# Refit the published formulations directly from the supplied analysis data.
# This script needs brms, cmdstanr and CmdStan, but no historical/exploratory fits.
# Usage: Rscript scripts/refit_common_calendar_models.R /absolute/new/output_dir
# The output directory must be new. Models run sequentially with four parallel
# chains each. Rendering the QMD never calls this script.
script<-sub('^--file=','',grep('^--file=',commandArgs(),value=TRUE))
root<-normalizePath(file.path(dirname(script),'..'));setwd(root)
suppressPackageStartupMessages({library(brms);library(cmdstanr);library(dplyr)})
source('R/common_calendar_models.R')
args<-commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==1L,!dir.exists(args[1]))
destination<-args[1];dir.create(destination,recursive=TRUE)
raw<-readRDS('data/moult_breeding_KK_data.rds');raw$rings_comb<-raw$rings_comb_simp
lookup<-photo_calendar_lookup(raw)
prepare<-function(extra=character(),afy=FALSE) {
  data<-raw
  if(afy) data<-filter(data,age_class=='AFY')
  data<-data %>% select(all_of(c('score','date_J','rings_comb','sex','season',extra))) %>%
    distinct() %>% filter(if_all(everything(),~!is.na(.x))) %>% as.data.frame()
  if(afy) for(nm in c('rings_comb','sex','season','age_class','age_class_source'))
    data[[nm]]<-if(is.factor(data[[nm]]))droplevels(data[[nm]]) else factor(data[[nm]])
  add_common_photo_scale(data,lookup)
}
sex<-prepare();age<-prepare('age_class');migration<-prepare('migratory_status')
afy<-prepare(c('age_class','age_class_source',breeding_predictors$legacy),TRUE)
stopifnot(nrow(sex)==1646L,nrow(age)==1411L,nrow(migration)==882L,nrow(afy)==1045L)
formulas<-list(
  sex=bf(score~1+(baseline-1)*(1-1/(1+exp(-k*(date_J_scaled-t0)))),
    baseline~sex+(1|i|rings_comb)+(1|rings_comb:season),
    t0~sex+season+(1|i|rings_comb)+(1|rings_comb:season),k~1,nl=TRUE),
  age=bf(score~1+(baseline-1)*(1-1/(1+exp(-k*(date_J_scaled-t0)))),
    baseline~sex+age_class+(1|i|rings_comb)+(1|rings_comb:season),
    t0~sex+season+age_class+(1|i|rings_comb)+(1|rings_comb:season),k~1,nl=TRUE),
  migration=bf(score~1+(baseline-1)*(1-1/(1+exp(-k*(date_J_scaled-t0)))),
    baseline~sex+migratory_status+(1|i|rings_comb)+(1|rings_comb:season),
    t0~sex+season+migratory_status+(1|i|rings_comb)+(1|rings_comb:season),k~1,nl=TRUE),
  afy=bf(score~1+(baseline-1)*(1-1/(1+exp(-k*(date_J_scaled-t0)))),
    baseline~sex+(1|i|rings_comb)+(1|rings_comb:season),
    t0~sex+season+breeding_mean_i+breeding_dev_is+(1|i|rings_comb)+(1|rings_comb:season),k~1,nl=TRUE),
  afy_no_season=bf(score~1+(baseline-1)*(1-1/(1+exp(-k*(date_J_scaled-t0)))),
    baseline~sex+(1|i|rings_comb)+(1|rings_comb:season),
    t0~sex+breeding_mean_i+breeding_dev_is+(1|i|rings_comb)+(1|rings_comb:season),k~1,nl=TRUE),
  afy_sex_interaction=bf(score~1+(baseline-1)*(1-1/(1+exp(-k*(date_J_scaled-t0)))),
    baseline~sex+(1|i|rings_comb)+(1|rings_comb:season),
    t0~sex*(breeding_mean_i+breeding_dev_is)+season+(1|i|rings_comb)+(1|rings_comb:season),k~1,nl=TRUE),
  migration_interaction=bf(score~1+(baseline-1)*(1-1/(1+exp(-k*(date_J_scaled-t0)))),
    baseline~sex+migratory_status+(1|i|rings_comb)+(1|rings_comb:season),
    t0~sex*migratory_status+season+(1|i|rings_comb)+(1|rings_comb:season),k~1,nl=TRUE))
jobs<-list(sex=list(data=sex,formula=formulas$sex,seed=123L),
  age=list(data=age,formula=formulas$age,seed=123L),
  migration=list(data=migration,formula=formulas$migration,seed=123L),
  migration_interaction=list(data=migration,formula=formulas$migration_interaction,seed=242L))
for(j in seq_len(nrow(breeding_predictors))) {
  spec<-breeding_predictors[j,]
  data<-attach_absolute_breeding(afy,absolute_breeding_records(raw,afy,spec$key))
  for(no_season in c(FALSE,TRUE)) {
    name<-paste0('afy_',spec$key,if(no_season)'_no_season' else '')
    jobs[[name]]<-list(data=data,formula=if(no_season)formulas$afy_no_season else formulas$afy,
      seed=202611260L+j+if(no_season)10L else 0L,predictor=spec$legacy)
  }
  if(spec$key=='last') jobs$afy_sex_interaction<-list(data=data,
    formula=formulas$afy_sex_interaction,seed=264L,predictor=spec$legacy)
}
for(name in names(jobs)) {
  job<-jobs[[name]];message('Fitting ',name)
  work<-file.path(destination,paste0(name,'_cmdstan'));dir.create(work)
  fit<-brm(formula=job$formula,data=job$data,prior=common_calendar_priors(),family=gaussian(),
    backend='cmdstanr',chains=4,cores=4,iter=10000,warmup=5000,seed=job$seed,
    control=list(adapt_delta=.999,max_treedepth=15),output_dir=work,refresh=1000)
  result<-list(fitted_model=fit,data=job$data,seed=job$seed,predictor=job$predictor,
    common_photo_mean=photo_date_center,midpoint_days_conversion=photo_date_scale,
    date_scaling_reference=data.frame(origin='July 1 = day 1',center=photo_date_center,scale=photo_date_scale),
    session_info=sessionInfo())
  saveRDS(result,file.path(destination,paste0(name,'.rds')))
}
message('All refits saved to ',normalizePath(destination))
