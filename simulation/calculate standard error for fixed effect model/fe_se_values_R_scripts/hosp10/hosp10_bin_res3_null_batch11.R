source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(795,796,797,798,799,800,801,802,803,804,805,809,811,812,813,815,816,818,819,821,822,823,824,825,826,827,832,833,834,837,839,840,841,842,843,844,848,850,851,853,854,855,856,861,862,863,864,865,866,867)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch11.rds')

