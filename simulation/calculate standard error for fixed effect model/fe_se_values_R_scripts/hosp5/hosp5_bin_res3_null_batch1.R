source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res3_fe_sd <- mclapply(hosp5_convergency_list[[3]][c(1,4,6,7,8,9,12,14,16,19,35,36,37,38,40,43,45,46,47,48,51,53,55,58,74,75,76,77,79,82,84,85,86,87,90,92,94,97,113,114,115,116,118,121,123,124,125,126,129,131)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 53200)
saveRDS(hosp5_res3_fe_sd, file = 'output/0827/hosp5_res3_fe_sd_null_batch1.rds')

