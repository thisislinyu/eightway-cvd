source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(716,717,719,720,725,726,727,728,729,730,731,732,736,737,738,740,742,743,745,748,750,754,756,757,758,759,761,762,763,764,766,768,769,771,772,773,775,776,777,779,780,781,783,788,789,793,795,796,797,798)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null_batch10.rds')

