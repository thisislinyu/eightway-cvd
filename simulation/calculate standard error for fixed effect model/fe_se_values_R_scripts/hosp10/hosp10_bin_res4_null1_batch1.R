source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(1,2,3,6,8,9,11,12,13,15,16,17,20,21,23,27,30,33,39,40,41,42,44,45,47,48,50,52,53,54,55,60,62,63,64,66,67,69,70,72,73,81,82,85,86,87,88,89,91,93)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null1_batch1.rds')

