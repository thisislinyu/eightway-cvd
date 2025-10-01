source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(1,2,3,5,6,8,9,11,12,13,14,15,16,17,18,20,21,23,25,26,27,30,32,33,39,40,41,42,44,45,47,48,50,51,52,53,55,57,58,59,61,63,65,66,69,70,71,73,74,76)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch1.rds')

