source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res4_fe_sd <- mclapply(hosp5_convergency_list[[4]][c(824,825,826,827,830,831,832,834,835,837,840,841,844,846,848,849,851,852,853,854,855,857,858,861,862,863,864,865,866,869,870,871,873,874,876,879,880,883)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 54200)
saveRDS(hosp5_res4_fe_sd, file = 'output/0827/hosp5_res4_fe_sd_null_batch17.rds')

