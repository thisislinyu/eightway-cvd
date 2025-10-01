source("helper.R")
hosp10_convergency_list <- readRDS("data/2025_02_13/hosp10_sample_dat_list.rds")

tictoc::tic()


hosp10_res2_fe <- mclapply(hosp10_convergency_list[[2]], mc_var_decomp_f, mc.cores = 39, effect_type = "fe",outcome_type = "cont")
saveRDS(hosp10_res2_fe,file="output/0612/hosp10_res2_fe.rds")


hosp10_res3_fe <- mclapply(hosp10_convergency_list[[3]], mc_var_decomp_f, mc.cores = 39, effect_type = "fe",outcome_type = "cont")
saveRDS(hosp10_res3_fe,file="output/0612/hosp10_res3_fe.rds")

hosp10_res4_fe <- mclapply(hosp10_convergency_list[[4]], mc_var_decomp_f, mc.cores = 39, effect_type = "fe",outcome_type = "cont")
saveRDS(hosp10_res4_fe,file="output/0612/hosp10_res4_fe.rds")


tictoc::toc()


hosp10_res1_fe <- mclapply(hosp10_convergency_list[[1]], mc_var_decomp_f, mc.cores = 39, effect_type = "fe",outcome_type = "cont")
saveRDS(hosp10_res1_fe,file="output/0612/hosp10_res1_fe.rds")

hosp10_all_fe_cont <- c(hosp10_res1_fe,hosp10_res2_fe,hosp10_res3_fe,hosp10_res4_fe) 



saveRDS(hosp10_all_fe_cont,file="output/0612/hosp10_all_fe_cont.rds")
