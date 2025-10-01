source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res3_fe_sd <- mclapply(hosp5_convergency_list[[3]][c(863,868,869,871,875,876,877,882,883,884,885,889,890,894,898,901,902,907,908,910,914,915,916,921,922,923,924,928,929,933,937,940,941,946,947,949,953,954,955,960,961,962,963,967,968,972,976,979,980,985)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 53200)
saveRDS(hosp5_res3_fe_sd, file = 'output/0827/hosp5_res3_fe_sd_null_batch10.rds')

