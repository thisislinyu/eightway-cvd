source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(161,163,164,165,166,168,169,170,173,176,177,179,180,181,182,183,186,188,190,192,193,194,195,196,200,203,204,205,206,207,208,209,210,211,212,213,214,215,220,222,224,225,226,227,228,229,230,234,235,238)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null_batch3.rds')

