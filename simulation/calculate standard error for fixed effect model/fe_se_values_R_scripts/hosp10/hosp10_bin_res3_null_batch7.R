source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(471,472,475,476,479,480,483,487,488,490,491,492,493,494,495,498,499,500,501,502,503,507,509,510,511,512,513,515,517,518,519,520,524,526,527,528,529,531,533,536,537,538,540,541,542,546,548,549,550,552)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch7.rds')

