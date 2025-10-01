source('helper.R')
hosp5_convergency_list <- readRDS('data/hosp5_dat_list.rds')

hosp5_res3_fe_sd <- mclapply(hosp5_convergency_list[[3]][c(493,495,496,498,500,502,503,504,511,513,514,515,519,525,527,528,529,532,534,535,537,539,541,542,543,550,552,553,554,558,564,566,567,568,571,573,574,576,578,580,581,582,589,591,592,593,597,601,602,603)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = 'fe', outcome_type = 'binary', n_inner = 1000, seed = 53200)
saveRDS(hosp5_res3_fe_sd, file = 'output/0827/hosp5_res3_fe_sd_null_batch5.rds')

