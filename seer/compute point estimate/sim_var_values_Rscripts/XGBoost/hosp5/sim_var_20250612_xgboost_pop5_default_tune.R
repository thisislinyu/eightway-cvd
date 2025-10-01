source("helper.R")
hosp5_convergency_list <- readRDS("data/2025_02_13/hosp5_sample_dat_list.rds")


default_outcome_xgboost_m_n10000 <- readRDS("data/2025_01_23/default_outcome_xgboost_m_n10000.rds")

pop5_xgboost_default_hp <- default_outcome_xgboost_m_n10000$bestTune
tictoc::tic()


hosp5_res1_xgboost_pop5_default_tune <- mclapply(hosp5_convergency_list[[1]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "xgboost", ## fixed to be random forest
  outcome_type = "binary", # or cont
  nrounds = pop5_xgboost_default_hp$nrounds,
  max_depth = pop5_xgboost_default_hp$max_depth,
  eta = pop5_xgboost_default_hp$eta,
  gamma = pop5_xgboost_default_hp$gamma,
  colsample_bytree = pop5_xgboost_default_hp$colsample_bytree,
  min_child_weight = pop5_xgboost_default_hp$min_child_weight,
  subsample = pop5_xgboost_default_hp$subsample
)
saveRDS(hosp5_res1_xgboost_pop5_default_tune, file = "output/0612/hosp5_res1_xgboost_pop5_default_tune.rds")

hosp5_res2_xgboost_pop5_default_tune <- mclapply(hosp5_convergency_list[[2]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "xgboost", ## fixed to be random forest
  outcome_type = "binary", # or cont
  nrounds = pop5_xgboost_default_hp$nrounds,
  max_depth = pop5_xgboost_default_hp$max_depth,
  eta = pop5_xgboost_default_hp$eta,
  gamma = pop5_xgboost_default_hp$gamma,
  colsample_bytree = pop5_xgboost_default_hp$colsample_bytree,
  min_child_weight = pop5_xgboost_default_hp$min_child_weight,
  subsample = pop5_xgboost_default_hp$subsample
)
saveRDS(hosp5_res2_xgboost_pop5_default_tune,file="output/0612/hosp5_res2_xgboost_pop5_default_tune.rds")

hosp5_res3_xgboost_pop5_default_tune <- mclapply(hosp5_convergency_list[[3]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "xgboost", ## fixed to be random forest
  outcome_type = "binary", # or cont
  nrounds = pop5_xgboost_default_hp$nrounds,
  max_depth = pop5_xgboost_default_hp$max_depth,
  eta = pop5_xgboost_default_hp$eta,
  gamma = pop5_xgboost_default_hp$gamma,
  colsample_bytree = pop5_xgboost_default_hp$colsample_bytree,
  min_child_weight = pop5_xgboost_default_hp$min_child_weight,
  subsample = pop5_xgboost_default_hp$subsample
)
saveRDS(hosp5_res3_xgboost_pop5_default_tune,file="output/0612/hosp5_res3_xgboost_pop5_default_tune.rds")

hosp5_res4_xgboost_pop5_default_tune <- mclapply(hosp5_convergency_list[[4]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "xgboost", ## fixed to be random forest
  outcome_type = "binary", # or cont
  nrounds = pop5_xgboost_default_hp$nrounds,
  max_depth = pop5_xgboost_default_hp$max_depth,
  eta = pop5_xgboost_default_hp$eta,
  gamma = pop5_xgboost_default_hp$gamma,
  colsample_bytree = pop5_xgboost_default_hp$colsample_bytree,
  min_child_weight = pop5_xgboost_default_hp$min_child_weight,
  subsample = pop5_xgboost_default_hp$subsample
)
saveRDS(hosp5_res4_xgboost_pop5_default_tune,file="output/0612/hosp5_res4_xgboost_pop5_default_tune.rds")

tictoc::toc()


hosp5_all_xgboost_pop5_default_tune_bin <- c(hosp5_res1_xgboost_pop5_default_tune, hosp5_res2_xgboost_pop5_default_tune, hosp5_res3_xgboost_pop5_default_tune, hosp5_res4_xgboost_pop5_default_tune)


saveRDS(hosp5_all_xgboost_pop5_default_tune_bin, file = "output/0612/hosp5_all_xgboost_pop5_default_tune_bin.rds")
