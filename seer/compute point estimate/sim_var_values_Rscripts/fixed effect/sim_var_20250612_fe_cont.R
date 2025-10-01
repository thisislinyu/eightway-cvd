source("helper.R")
hosp5_convergency_list <- readRDS("data/2025_02_13/hosp5_sample_dat_list.rds")

tictoc::tic()


hosp5_res2_fe <- mclapply(hosp5_convergency_list[[2]], mc_var_decomp_f, mc.cores = 39, effect_type = "fe",outcome_type = "cont")
saveRDS(hosp5_res2_fe,file="output/0612/hosp5_res2_fe.rds")


hosp5_res3_fe <- mclapply(hosp5_convergency_list[[3]], mc_var_decomp_f, mc.cores = 39, effect_type = "fe",outcome_type = "cont")
saveRDS(hosp5_res3_fe,file="output/0612/hosp5_res3_fe.rds")

hosp5_res4_fe <- mclapply(hosp5_convergency_list[[4]], mc_var_decomp_f, mc.cores = 39, effect_type = "fe",outcome_type = "cont")
saveRDS(hosp5_res4_fe,file="output/0612/hosp5_res4_fe.rds")


tictoc::toc()


hosp5_res1_fe <- mclapply(hosp5_convergency_list[[1]], mc_var_decomp_f, mc.cores = 39, effect_type = "fe",outcome_type = "cont")
saveRDS(hosp5_res1_fe,file="output/0612/hosp5_res1_fe.rds")

hosp5_all_fe_cont <- c(hosp5_res1_fe,hosp5_res2_fe,hosp5_res3_fe,hosp5_res4_fe) 



saveRDS(hosp5_all_fe_cont,file="output/0612/hosp5_all_fe_cont.rds")
