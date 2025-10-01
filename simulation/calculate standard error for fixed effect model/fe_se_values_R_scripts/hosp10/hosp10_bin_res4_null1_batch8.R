source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(693,694,698,699,701,703,706,711,712,713,714,716,719,720,725,726,728,729,730,731,732,736,737,738,740,742,743,745,748,750,756,758,759,761,762,763,764,768,769,771,773,775,776,779,781,783,788,789,795,796)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null1_batch8.rds')

