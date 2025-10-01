source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(315,316,317,318,319,320,322,326,328,332,333,334,337,338,339,340,342,343,344,345,350,353,354,355,356,357,361,362,366,368,369,372,373,374,375,376,377,378,379,380,381,382,386,388,389,392,393,394,395,396)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null_batch5.rds')

