source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(600,601,602,603,604,605,606,607,609,611,614,615,616,617,622,624,627,628,632,633,638,641,643,644,646,650,651,653,654,656,659,660,661,662,663,665,669,670,671,673,674,675,676,679,681,683,686,688,690,692)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null1_batch7.rds')

