source("helper.R")
hosp5_convergency_list <- readRDS("data/2025_02_13/hosp5_sample_dat_list.rds")
tictoc::tic()


hosp5_res1_rf_mtry3 <- mclapply(hosp5_convergency_list[[1]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "rf", ## fixed to be random forest
  outcome_type = "cont", # or cont
  min_nodes_prop = c(0), # c(0.001, 0.02, 0.03),
  mtry = c(3),
  splitrule = c("variance"), # "extratrees", "hellinger"
  n_trees = 500
)
saveRDS(hosp5_res1_rf_mtry3, file = "output/0612/hosp5_res1_rf_mtry3.rds")

hosp5_res2_rf_mtry3 <- mclapply(hosp5_convergency_list[[2]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "rf", ## fixed to be random forest
  outcome_type = "cont", # or cont
  min_nodes_prop = c(0), # c(0.001, 0.02, 0.03),
  mtry = c(3),
  splitrule = c("variance"), # "extratrees", "hellinger"
  n_trees = 500
)
saveRDS(hosp5_res2_rf_mtry3,file="output/0612/hosp5_res2_rf_mtry3.rds")

hosp5_res3_rf_mtry3 <- mclapply(hosp5_convergency_list[[3]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "rf", ## fixed to be random forest
  outcome_type = "cont", # or cont
  min_nodes_prop = c(0), # c(0.001, 0.02, 0.03),
  mtry = c(3),
  splitrule = c("variance"), # "extratrees", "hellinger"
  n_trees = 500
)
saveRDS(hosp5_res3_rf_mtry3,file="output/0612/hosp5_res3_rf_mtry3.rds")

hosp5_res4_rf_mtry3 <- mclapply(hosp5_convergency_list[[4]],
  mc_var_decomp_f,
  mc.cores = 39,
  effect_type = "rf", ## fixed to be random forest
  outcome_type = "cont", # or cont
  min_nodes_prop = c(0), # c(0.001, 0.02, 0.03),
  mtry = c(3),
  splitrule = c("variance"), # "extratrees", "hellinger"
  n_trees = 500
)
saveRDS(hosp5_res4_rf_mtry3,file="output/0612/hosp5_res4_rf_mtry3.rds")

tictoc::toc()

#osp5_all_rf_mtry3 <- c(hosp5_res1_rf_mtry3,hosp5_res2_rf_mtry3,hosp5_res3_rf_mtry3,hosp5_res4_rf_mtry3)


hosp5_all_rf_mtry3_cont <- c(hosp5_res1_rf_mtry3, hosp5_res2_rf_mtry3, hosp5_res3_rf_mtry3, hosp5_res4_rf_mtry3)


saveRDS(hosp5_all_rf_mtry3_cont, file = "output/0612/hosp5_all_rf_mtry3_cont.rds")
