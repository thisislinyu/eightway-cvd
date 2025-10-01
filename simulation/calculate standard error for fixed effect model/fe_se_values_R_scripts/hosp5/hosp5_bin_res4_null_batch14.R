source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res4_fe_sd <- mclapply(hosp5_convergency_list[[4]][c(646,648,649,650,652,653,654,655,656,657,658,659,660,661,663,665,668,671,672,674,675,676,679,682,684,685,687,688,689,691,692,693,694,695,696,697,698,699)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 54200)
saveRDS(hosp5_res4_fe_sd, file = 'output/0827/hosp5_res4_fe_sd_null_batch14.rds')

