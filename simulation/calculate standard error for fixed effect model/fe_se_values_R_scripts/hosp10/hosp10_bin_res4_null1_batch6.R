source('helper.R')
hosp10_convergency_list <- readRDS('data/2024_12_11/hosp10_dat_list.rds')

hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]][c(496,497,498,500,501,504,506,507,508,509,511,512,516,517,519,523,524,526,528,529,532,534,537,538,540,542,543,546,547,548,551,558,561,563,565,566,567,570,571,573,576,578,579,580,581,582,585,586,597,599)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 103200)
saveRDS(hosp10_res4_fe_sd, file = 'output/0903/hosp10_res4_fe_sd_null1_batch6.rds')

