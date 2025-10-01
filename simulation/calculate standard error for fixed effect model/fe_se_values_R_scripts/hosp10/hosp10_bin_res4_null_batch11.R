source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(800,801,803,805,806,808,809,810,811,812,814,815,817,818,819,822,823,826,827,829,830,831,832,833,836,838,840,842,844,845,847,848,849,850,851,852,853,854,855,856,859,860,861,863,865,867,868,869,870,871)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null_batch11.rds')

