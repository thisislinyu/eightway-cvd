source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res3_fe_sd <- mclapply(hosp5_convergency_list[[3]][c(374,377,379,382,388,390,395,396,397,398,399,402,408,410,411,412,415,417,418,420,422,424,425,426,433,435,436,437,441,447,449,450,451,454,456,457,459,461,463,464,465,472,474,475,476,480,486,488,489,490)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 53200)
saveRDS(hosp5_res3_fe_sd, file = 'output/0827/hosp5_res3_fe_sd_null_batch4.rds')

