source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res3_fe_sd <- mclapply(hosp5_convergency_list[[3]][c(133,136,152,153,154,155,157,160,162,163,164,165,168,170,172,175,191,192,193,194,196,199,201,202,203,204,208,209,211,212,213,215,218,221,223,226,232,234,239,240,241,242,243,247,248,250,251,252,254,257)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 53200)
saveRDS(hosp5_res3_fe_sd, file = 'output/0827/hosp5_res3_fe_sd_null_batch2.rds')

