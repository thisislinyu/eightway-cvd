source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(715,716,718,719,720,723,726,727,729,730,731,732,733,736,738,740,742,743,744,745,746,750,753,754,755,756,757,758,759,760,761,762,763,764,765,770,772,774,775,776,777,778,779,780,784,785,788,792,793,794)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch10.rds')

