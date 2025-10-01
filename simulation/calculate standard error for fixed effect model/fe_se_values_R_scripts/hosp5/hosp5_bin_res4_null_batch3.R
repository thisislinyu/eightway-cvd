source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res4_fe_sd <- mclapply(hosp5_convergency_list[[4]][c(114,115,120,121,125,127,128,129,131,132,133,134,136,138,139,140,142,143,144,145,146,147,148,149,151,152,153,154,159,160,164,166,167,168,170,171,172,173)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 54200)
saveRDS(hosp5_res4_fe_sd, file = 'output/0827/hosp5_res4_fe_sd_null_batch3.rds')

