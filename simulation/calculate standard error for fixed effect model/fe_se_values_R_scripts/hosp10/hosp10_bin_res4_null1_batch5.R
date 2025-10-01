source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(394,395,400,402,404,406,409,410,411,412,413,414,415,416,418,420,421,424,429,430,431,432,435,437,441,443,445,446,448,449,451,455,459,461,463,465,466,470,471,473,474,476,477,479,481,485,488,489,491,492)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null1_batch5.rds')

