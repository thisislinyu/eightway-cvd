source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res3_fe_sd <- mclapply(hosp5_convergency_list[[3]][c(772,773,774,775,776,777,779,780,781,782,783,784,785,787,788,789,790,791,792,793,794,795,796,797,798,804,805,806,807,811,812,816,820,823,824,829,830,832,836,837,838,843,844,845,846,850,851,855,859,862)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 53200)
saveRDS(hosp5_res3_fe_sd, file = 'output/0827/hosp5_res3_fe_sd_null_batch9.rds')

