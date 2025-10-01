source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(872,875,876,879,880,883,887,888,890,891,892,893,894,895,898,899,900,901,902,903,907,909,910,911,912,913,915,917,918,919,920,924,926,927,928,929,931,933,936,937,938,940,941,942,946,948,949,950,951,954)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null_batch12.rds')

