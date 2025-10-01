source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res2_fe_sd <- mclapply(hosp10_convergency_list[[2]][c(801,802,803,804,805,806,807,808,809,810,811,812,813,814,815,816,817,818,819,820,821,822,823,824,825,826,827,828,829,830,831,832,833,834,835,836,837,838,839,840,841,842,843,844,845,846,847,848,849,850)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res2_fe_sd, file = 'output/0903/hosp10_res2_fe_sd_batch17.rds')

