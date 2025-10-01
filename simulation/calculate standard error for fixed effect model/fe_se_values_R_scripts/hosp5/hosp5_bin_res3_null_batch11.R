source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res3_fe_sd <- mclapply(hosp5_convergency_list[[3]][c(986,988,992,993,994,999,1000)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 53200)
saveRDS(hosp5_res3_fe_sd, file = 'output/0827/hosp5_res3_fe_sd_null_batch11.rds')

