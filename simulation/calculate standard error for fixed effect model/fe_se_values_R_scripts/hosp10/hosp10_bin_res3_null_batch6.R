source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(398,400,401,403,405,406,408,409,410,411,412,414,415,417,418,419,422,423,426,427,429,430,431,432,433,436,438,440,442,444,445,447,448,449,450,451,452,453,454,455,456,459,460,461,463,465,467,468,469,470)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch6.rds')

