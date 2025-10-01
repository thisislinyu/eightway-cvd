source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(41,42,44,45,47,48,50,52,53,54,55,60,62,63,64,66,67,69,70,72)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null2_batch2.rds')

