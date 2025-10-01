source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(81,82,85,86,87,88,89,91,92,93,94,96,99,101,103,104,105,109,110,111,112,113,117,118,119,121,123,124,126,127,129,132,133,134,135,138,139,140,142,143,144,148,149,150,151,153,154,155,156,157)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null_batch2.rds')

