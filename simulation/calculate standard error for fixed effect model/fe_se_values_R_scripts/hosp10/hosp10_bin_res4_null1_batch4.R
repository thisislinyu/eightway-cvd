source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(291,292,294,298,300,301,303,305,306,311,312,313,314,315,316,317,319,322,326,328,332,334,337,338,339,340,343,345,350,353,354,355,356,357,361,362,368,372,373,374,375,376,377,379,380,381,382,388,392,393)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null1_batch4.rds')

