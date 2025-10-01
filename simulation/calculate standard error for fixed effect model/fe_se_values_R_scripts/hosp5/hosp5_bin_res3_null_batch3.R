source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res3_fe_sd <- mclapply(hosp5_convergency_list[[3]][c(260,262,265,271,273,278,279,280,281,282,286,287,289,290,291,293,296,299,301,304,310,312,317,318,319,320,321,325,326,328,329,330,332,335,338,340,343,349,351,356,357,358,359,360,364,365,367,368,369,371)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 53200)
saveRDS(hosp5_res3_fe_sd, file = 'output/0827/hosp5_res3_fe_sd_null_batch3.rds')

