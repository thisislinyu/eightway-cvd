source("helper.R")
hosp5_convergency_list <- readRDS("data/hosp5_dat_list.rds")
# 
# tictoc::tic()
# 
# hosp5_res2_fe_sd <- mclapply(hosp5_convergency_list[[2]], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = "fe",outcome_type = "binary",n_inner=1000)
# saveRDS(hosp5_res2_fe_sd,file="output/0820/hosp5_res2_fe_sd.rds")
# 
# 
# hosp5_res3_fe_sd <- mclapply(hosp5_convergency_list[[3]], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = "fe",outcome_type = "binary",n_inner=1000)
# saveRDS(hosp5_res3_fe_sd,file="output/0820/hosp5_res3_fe_sd.rds")

hosp5_res4_fe_sd_1000 <- mclapply(hosp5_convergency_list[[4]][c(801:1000)], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = "fe",outcome_type = "binary",n_inner=1000,seed= 541000)
saveRDS(hosp5_res4_fe_sd_1000,file="output/0820/hosp5_res4_fe_sd_1000.rds")

# 
# hosp5_res1_fe_sd <- mclapply(hosp5_convergency_list[[1]], mc_var_decomp_fe_sd_f, mc.cores = 39, effect_type = "fe",outcome_type = "binary",n_inner=1000)
# saveRDS(hosp5_res1_fe_sd,file="output/0820/hosp5_res1_fe_sd.rds")
# 
# tictoc::toc()
# 
# hosp5_all_fe_sd <- c(hosp5_res1_fe_sd,hosp5_res2_fe_sd,hosp5_res3_fe_sd,hosp5_res4_fe_sd) 
# 
# 
# 
# saveRDS(hosp5_all_fe_sd,file="output/0820/hosp5_all_fe_sd.rds")
