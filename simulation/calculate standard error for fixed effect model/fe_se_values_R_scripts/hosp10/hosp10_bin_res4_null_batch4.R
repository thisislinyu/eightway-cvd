source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(242,243,244,245,246,247,248,249,250,251,252,253,254,255,259,261,262,263,265,266,268,269,271,272,273,274,275,276,277,282,283,284,287,289,290,291,292,293,294,298,300,301,303,304,305,306,311,312,313,314)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null_batch4.rds')

