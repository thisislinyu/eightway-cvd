source("helper.R")
hosp10_convergency_list <- readRDS("data/2025_02_13/hosp10_sample_dat_list.rds")


default_outcome_xgboost_m_n10000 <- readRDS("data/2025_03_06/default_outcome_xgboost_m_n10000.rds")

pop10_xgboost_default_hp <- default_outcome_xgboost_m_n10000$bestTune
tictoc::tic()

eta <- 0.7

hosp10_res1_xgboost_pop10_eta07 <- mclapply(hosp10_convergency_list[[1]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "xgboost", ## fixed to be random forest
  outcome_type = "binary", # or cont
  nrounds = pop10_xgboost_default_hp$nrounds,
  max_depth = pop10_xgboost_default_hp$max_depth,
  eta = eta,
  gamma = pop10_xgboost_default_hp$gamma,
  colsample_bytree = pop10_xgboost_default_hp$colsample_bytree,
  min_child_weight = pop10_xgboost_default_hp$min_child_weight,
  subsample = pop10_xgboost_default_hp$subsample
)
saveRDS(hosp10_res1_xgboost_pop10_eta07, file = "output/0612/hosp10_res1_xgboost_pop10_eta07.rds")

hosp10_res2_xgboost_pop10_eta07 <- mclapply(hosp10_convergency_list[[2]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "xgboost", ## fixed to be random forest
  outcome_type = "binary", # or cont
  nrounds = pop10_xgboost_default_hp$nrounds,
  max_depth = pop10_xgboost_default_hp$max_depth,
  eta = eta,
  gamma = pop10_xgboost_default_hp$gamma,
  colsample_bytree = pop10_xgboost_default_hp$colsample_bytree,
  min_child_weight = pop10_xgboost_default_hp$min_child_weight,
  subsample = pop10_xgboost_default_hp$subsample
)
saveRDS(hosp10_res2_xgboost_pop10_eta07,file="output/0612/hosp10_res2_xgboost_pop10_eta07.rds")

hosp10_res3_xgboost_pop10_eta07 <- mclapply(hosp10_convergency_list[[3]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "xgboost", ## fixed to be random forest
  outcome_type = "binary", # or cont
  nrounds = pop10_xgboost_default_hp$nrounds,
  max_depth = pop10_xgboost_default_hp$max_depth,
  eta = eta,
  gamma = pop10_xgboost_default_hp$gamma,
  colsample_bytree = pop10_xgboost_default_hp$colsample_bytree,
  min_child_weight = pop10_xgboost_default_hp$min_child_weight,
  subsample = pop10_xgboost_default_hp$subsample
)
saveRDS(hosp10_res3_xgboost_pop10_eta07,file="output/0612/hosp10_res3_xgboost_pop10_eta07.rds")

hosp10_res4_xgboost_pop10_eta07 <- mclapply(hosp10_convergency_list[[4]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "xgboost", ## fixed to be random forest
  outcome_type = "binary", # or cont
  nrounds = pop10_xgboost_default_hp$nrounds,
  max_depth = pop10_xgboost_default_hp$max_depth,
  eta = eta,
  gamma = pop10_xgboost_default_hp$gamma,
  colsample_bytree = pop10_xgboost_default_hp$colsample_bytree,
  min_child_weight = pop10_xgboost_default_hp$min_child_weight,
  subsample = pop10_xgboost_default_hp$subsample
)
saveRDS(hosp10_res4_xgboost_pop10_eta07,file="output/0612/hosp10_res4_xgboost_pop10_eta07.rds")

tictoc::toc()


hosp10_all_xgboost_pop10_eta07_bin <- c(hosp10_res1_xgboost_pop10_eta07, hosp10_res2_xgboost_pop10_eta07, hosp10_res3_xgboost_pop10_eta07, hosp10_res4_xgboost_pop10_eta07)


saveRDS(hosp10_all_xgboost_pop10_eta07_bin, file = "output/0612/hosp10_all_xgboost_pop10_eta07_bin.rds")
