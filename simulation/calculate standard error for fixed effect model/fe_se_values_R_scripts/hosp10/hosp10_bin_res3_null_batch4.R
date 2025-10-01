source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]][c(240,241,242,243,244,245,246,248,250,251,253,254,255,256,259,260,261,262,263,265,266,268,269,270,271,273,274,275,276,279,281,283,286,288,290,292,293,294,295,298,299,300,301,303,304,306,309,311,312,313)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res3_fe_sd, file = 'output/0903/hosp10_res3_fe_sd_null_batch4.rds')

