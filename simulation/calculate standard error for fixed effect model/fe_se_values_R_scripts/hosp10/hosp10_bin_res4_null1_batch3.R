source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(203,205,206,207,208,209,210,211,212,213,214,215,220,222,224,225,226,227,229,234,235,238,242,243,244,245,247,248,249,250,251,252,253,254,259,262,263,266,268,269,274,275,276,277,282,283,284,287,289,290)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null1_batch3.rds')

