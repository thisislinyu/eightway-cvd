source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(314,316,317,319,320,325,326,327,328,329,330,331,332,336,337,338,340,342,343,345,348,350,354,356,357,358,359,361,362,363,364,366,368,369,371,372,373,375,376,377,379,380,381,383,388,389,393,395,396,397)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch5.rds')

