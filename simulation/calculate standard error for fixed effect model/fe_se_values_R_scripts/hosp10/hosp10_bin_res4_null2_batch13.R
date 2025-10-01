source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(474,476,477,479,481,485,488,489,491,492,496,497,498,500,501,504,506,507,508,509)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null2_batch13.rds')

