source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res4_fe_sd <- mclapply(hosp5_convergency_list[[4]][c(335,336,337,338,339,340,341,342,343,344,345,346,347,348,349,350,351,352,353,354,355,356,357,358,359,360,361,362,363,364,365,366,367,368,369,370,371,372)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 54200)
saveRDS(hosp5_res4_fe_sd, file = 'output/0827/hosp5_res4_fe_sd_null_batch8.rds')

