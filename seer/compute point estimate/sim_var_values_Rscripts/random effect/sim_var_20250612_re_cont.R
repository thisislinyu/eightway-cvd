source("helper.R")
hosp5_convergency_list <- readRDS("data/2025_02_13/hosp5_sample_dat_list.rds")

tictoc::tic()

hosp5_res2_re <- mclapply(hosp5_convergency_list[[2]], mc_var_decomp_f, mc.cores = 39, effect_type = "re",outcome_type = "cont")
saveRDS(hosp5_res2_re,file="output/0612/hosp5_res2_re.rds")


hosp5_res3_re <- mclapply(hosp5_convergency_list[[3]], mc_var_decomp_f, mc.cores = 39, effect_type = "re",outcome_type = "cont")
saveRDS(hosp5_res3_re,file="output/0612/hosp5_res3_re.rds")

hosp5_res4_re <- mclapply(hosp5_convergency_list[[4]], mc_var_decomp_f, mc.cores = 39, effect_type = "re",outcome_type = "cont")
saveRDS(hosp5_res4_re,file="output/0612/hosp5_res4_re.rds")


hosp5_res1_re <- mclapply(hosp5_convergency_list[[1]], mc_var_decomp_f, mc.cores = 39, effect_type = "re",outcome_type = "cont")
saveRDS(hosp5_res1_re,file="output/0612/hosp5_res1_re.rds")
tictoc::toc()

hosp5_all_re_cont <- c(hosp5_res1_re,hosp5_res2_re,hosp5_res3_re,hosp5_res4_re) 

saveRDS(hosp5_all_re_cont,file="output/0612/hosp5_all_re_cont.rds")



