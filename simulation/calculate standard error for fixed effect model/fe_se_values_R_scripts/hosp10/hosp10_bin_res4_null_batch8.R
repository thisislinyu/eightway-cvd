source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(562,563,565,566,567,568,570,571,572,573,575,576,578,579,580,581,582,585,586,588,590,597,599,600,601,602,603,604,605,606,607,609,611,613,614,615,616,617,619,620,622,624,627,628,631,632,633,637,638,640)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null_batch8.rds')

