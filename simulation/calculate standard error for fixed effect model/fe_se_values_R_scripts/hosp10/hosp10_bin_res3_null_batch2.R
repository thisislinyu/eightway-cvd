source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(77,79,81,83,85,88,89,90,91,92,94,96,97,98,100,101,103,104,106,107,108,109,111,112,115,116,117,118,119,123,124,126,128,129,132,134,136,137,138,140,142,143,145,146,147,148,150,151,158,160)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch2.rds')

