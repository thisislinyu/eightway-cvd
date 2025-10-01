source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(641,642,643,644,645,646,648,650,651,653,654,655,656,659,660,661,662,663,665,666,668,669,670,671,673,674,675,676,679,681,683,686,688,690,692,693,694,695,698,699,700,701,703,704,706,709,711,712,713,714)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null_batch9.rds')

