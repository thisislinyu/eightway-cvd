source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(637,638,639,640,643,644,645,647,648,650,651,653,654,655,659,660,661,662,663,667,668,669,671,673,674,676,677,679,682,683,684,685,688,689,690,692,693,694,698,699,700,701,703,704,705,706,707,711,713,714)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch9.rds')

