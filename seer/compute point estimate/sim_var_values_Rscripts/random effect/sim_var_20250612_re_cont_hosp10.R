source("helper.R")
hosp10_convergency_list <- readRDS("data/2025_02_13/hosp10_sample_dat_list.rds")

tictoc::tic()

hosp10_res2_re <- mclapply(hosp10_convergency_list[[2]], mc_var_decomp_f, mc.cores = 39, effect_type = "re",outcome_type = "cont")
saveRDS(hosp10_res2_re,file="output/0612/hosp10_res2_re.rds")


hosp10_res3_re <- mclapply(hosp10_convergency_list[[3]], mc_var_decomp_f, mc.cores = 39, effect_type = "re",outcome_type = "cont")
saveRDS(hosp10_res3_re,file="output/0612/hosp10_res3_re.rds")

hosp10_res4_re <- mclapply(hosp10_convergency_list[[4]], mc_var_decomp_f, mc.cores = 39, effect_type = "re",outcome_type = "cont")
saveRDS(hosp10_res4_re,file="output/0612/hosp10_res4_re.rds")


hosp10_res1_re <- mclapply(hosp10_convergency_list[[1]], mc_var_decomp_f, mc.cores = 39, effect_type = "re",outcome_type = "cont")
saveRDS(hosp10_res1_re,file="output/0612/hosp10_res1_re.rds")
tictoc::toc()

hosp10_all_re_cont <- c(hosp10_res1_re,hosp10_res2_re,hosp10_res3_re,hosp10_res4_re) 

saveRDS(hosp10_all_re_cont,file="output/0612/hosp10_all_re_cont.rds")



