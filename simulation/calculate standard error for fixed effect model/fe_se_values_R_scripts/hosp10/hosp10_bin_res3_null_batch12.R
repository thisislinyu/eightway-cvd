source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(868,869,870,872,876,878,882,883,884,887,888,889,890,892,893,894,895,900,903,904,905,906,907,911,912,916,918,919,922,923,924,925,926,927,928,929,930,931,932,936,938,939,942,943,944,945,946,950,952,954)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch12.rds')

