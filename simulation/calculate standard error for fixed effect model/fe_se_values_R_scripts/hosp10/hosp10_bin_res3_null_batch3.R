source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(161,162,163,165,166,167,168,170,171,172,173,175,176,178,179,180,181,182,185,186,188,190,197,199,200,201,202,203,204,205,206,207,209,211,213,214,215,216,217,219,220,222,224,227,228,231,232,233,237,238)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch3.rds')

