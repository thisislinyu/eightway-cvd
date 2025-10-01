source("helper.R")
hosp10_convergency_list <- readRDS("data/2024_12_11/hosp10_dat_list.rds")

# tictoc::tic()
# 
# hosp10_res2_fe_sd <- mclapply(hosp10_convergency_list[[2]], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = "fe",outcome_type = "binary",n_inner=1000)
# saveRDS(hosp10_res2_fe_sd,file="output/0820/hosp10_res2_fe_sd.rds")
# 
# 
# hosp10_res3_fe_sd <- mclapply(hosp10_convergency_list[[3]], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = "fe",outcome_type = "binary",n_inner=1000)
# saveRDS(hosp10_res3_fe_sd,file="output/0820/hosp10_res3_fe_sd.rds")
# 
# hosp10_res4_fe_sd <- mclapply(hosp10_convergency_list[[4]], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = "fe",outcome_type = "binary",n_inner=1000)
# saveRDS(hosp10_res4_fe_sd,file="output/0820/hosp10_res4_fe_sd.rds")
# 

hosp10_res1_fe_sd_1000 <- mclapply(hosp10_convergency_list[[1]][c(501:1000)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = "fe",outcome_type = "binary",n_inner=1000,seed = 1011000)
saveRDS(hosp10_res1_fe_sd_1000,file="output/0820/hosp10_res1_fe_sd_1000.rds")

# tictoc::toc()
# 
# hosp10_all_fe_sd <- c(hosp10_res1_fe_sd,hosp10_res2_fe_sd,hosp10_res3_fe_sd,hosp10_res4_fe_sd) 
# 
# 
# 
# saveRDS(hosp10_all_fe_sd,file="output/0820/hosp10_all_fe_sd.rds")
