source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(553,554,555,557,560,562,563,564,565,566,567,569,570,572,573,574,581,582,585,586,587,588,589,591,592,593,594,596,599,601,604,605,606,608,609,611,613,614,616,617,618,619,620,621,622,623,626,629,632,635)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch8.rds')

