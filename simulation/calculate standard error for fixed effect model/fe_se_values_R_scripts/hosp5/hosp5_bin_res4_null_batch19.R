source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res4_fe_sd <- mclapply(hosp5_convergency_list[[4]][c(942,943,944,947,948,949,951,952,954,957,958,961,963,965,966,968,969,970,971,972,974,975,978,979,980,981,982,983,986,987,988,990,991,993,996,997,1000)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 54200)
saveRDS(hosp5_res4_fe_sd, file = 'output/0827/hosp5_res4_fe_sd_null_batch19.rds')

