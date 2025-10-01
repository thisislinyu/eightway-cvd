## 2025-07-10 update the new boot CI for SEER with indirect/direct effects
# source("helper.R") # from the server
## I source helper R from the server before running
## the following codes
set.seed(1017)
library(here)
source(here("R","libs.R"))
constr_AZ <- readRDS(file=here("model","constr_AZ.rds"))
big_list <- readRDS(file=here("model","big_list.rds"))
boot_seer_list <- readRDS(here("data","seer data","boot_seer_list.rds"))
rf_seer_tune_res <- readRDS(here("model","rf_seer_tune_res.rds"))
rf_besttune <- rf_seer_tune_res[[1]]$bestTune
X_vars <- c("agecont_scale", "MAR_STAT1","yearcont_scale","income3","stage3","URBAN")

source(here("R","seer","boot_CI_re_f.R")) # boot_CI_re_f1
source(here("R","seer","seer_decompose.R"))






# boot_CI_re_res1 <- mclapply(boot_seer_list[c(1:390)], 
#                            boot_CI_re_f,
#                            mc.cores = 39,
#                            constr_AZ = constr_AZ,
#                            big_list = big_list,
#                            rf_besttune=rf_besttune)
# 
# 
# saveRDS(boot_CI_re_res1,file="output/0327/boot_CI_re_res1.rds")



### random forest



# tictoc::tic()
# 
# rf_boot <- boot_CI_re_f1(work_dat = boot_seer_list[c(1:300)],
#                       constr_AZ = constr_AZ,
#                       big_list = big_list,
#                       effect_type = "rf",
#                       rf_besttune = rf_besttune
# )
# 
# tictoc::toc()

source(here("R","seer","boot_CI_re_f.R"))



tictoc::tic()
rf_boot300 <- lapply(1:300, function(i) {
  boot_CI_re_f1(
    work_dat = boot_seer_list[[i]], 
    constr_AZ = constr_AZ,
    big_list = big_list,
    effect_type = "rf",
    rf_besttune = rf_besttune
  )
})

saveRDS(rf_boot300,file=here("data","seer data","0924","rf_boot300.rds"))


rf_boot500 <- lapply(301:500, function(i) {
  boot_CI_re_f1(
    work_dat = boot_seer_list[[i]], 
    constr_AZ = constr_AZ,
    big_list = big_list,
    effect_type = "rf",
    rf_besttune = rf_besttune
  )
})

saveRDS(rf_boot500,file=here("data","seer data","0924","rf_boot500.rds"))


tictoc::tic()
rf_boot550 <- lapply(501:550, function(i) {
  boot_CI_re_f1(
    work_dat = boot_seer_list[[i]], 
    constr_AZ = constr_AZ,
    big_list = big_list,
    effect_type = "rf",
    rf_besttune = rf_besttune
  )
})
tictoc::toc()
saveRDS(rf_boot550,file=here("data","seer data","0924","rf_boot550.rds"))


tictoc::tic()
rf_boot1000 <- lapply(551:1000, function(i) {
  boot_CI_re_f1(
    work_dat = boot_seer_list[[i]], 
    constr_AZ = constr_AZ,
    big_list = big_list,
    effect_type = "rf",
    rf_besttune = rf_besttune
  )
})
tictoc::toc()
saveRDS(rf_boot1000,file=here("data","seer data","0924","rf_boot1000.rds"))
tictoc::toc()

tictoc::toc()
# 
# re_boot50 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/re_boot50.rds")
# re_boot70 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/re_boot70.rds")
# rf_boot300 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/rf_boot300.rds")
# rf_boot500 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/rf_boot500.rds")
# 
# re_boot_res70 <- do.call(rbind, lapply(c(re_boot50,re_boot70), unlist)) %>% 
#   data.frame() %>% 
#   rename(dim_matrix = V25 ,
#          rank = V26)
# 
# rf_boot_res500 <- do.call(rbind, lapply(c(rf_boot300,rf_boot500), unlist)) %>% 
#   data.frame() %>% 
#   rename(dim_matrix = V25 ,
#          rank = V26)
# 
# re_boot_long <- re_boot_res70 %>% 
#   select(ends_with("prop")) %>% 
#   select(-var_margin_prop,-var_explained_unexplained_prop,-var_decomp_sum_prop) %>% 
#   pivot_longer(cols = everything(),
#                names_to = "variance_type",
#                values_to = "variance_val") %>% 
#   mutate(variance_val = as.numeric(variance_val),
#          effect_type = "re")
# 
# rf_boot_long <- rf_boot_res500 %>% 
#   select(ends_with("prop")) %>% 
#   select(-var_margin_prop,-var_explained_unexplained_prop,-var_decomp_sum_prop) %>% 
#   pivot_longer(cols = everything(),
#                names_to = "variance_type",
#                values_to = "variance_val") %>% 
#   mutate(variance_val = as.numeric(variance_val),
#          effect_type = "rf")
# 
# boot_res_all <- rbind(re_boot_long,rf_boot_long)
# 
# boot_res_all$variance_type <- factor(boot_res_all$variance_type,
#                                      # levels = c(
#                                      #   "var_total", "var_decomp", "var_hosp", "var_race", "var_em",
#                                      #   "var_resid"
#                                      # ),
#                                      levels = c(
#                                        # "var_margin_prop",
#                                        "var_hosp_prop", "var_race_prop", "var_em_prop","var_covariate_prop","var_cor_prop" ,
#                                        "var_resid_prop"
#                                      ),
#                                      labels = c(
#                                        # "Total variance",
#                                        #"Variance decomposition",
#                                        "Hospital",
#                                        "Race",
#                                        "Effect modification",
#                                        "Covariates",
#                                        "Correlation",
#                                        "Residual"
#                                      )
# )
# 
# 
# 
# re_boot_long$variance_type <- factor(re_boot_long$variance_type,
#                                      # levels = c(
#                                      #   "var_total", "var_decomp", "var_hosp", "var_race", "var_em",
#                                      #   "var_resid"
#                                      # ),
#                                      levels = c(
#                                        # "var_margin_prop",
#                                        "var_hosp_prop", "var_race_prop", "var_em_prop","var_covariate_prop","var_cor_prop" ,
#                                        "var_resid_prop"
#                                      ),
#                                      labels = c(
#                                        # "Total variance",
#                                        #"Variance decomposition",
#                                        "Hospital",
#                                        "Race",
#                                        "Effect modification",
#                                        "Covariates",
#                                        "Correlation",
#                                        "Residual"
#                                      )
# )
# 
# 
# rf_boot_long$variance_type <- factor(rf_boot_long$variance_type,
#                                      # levels = c(
#                                      #   "var_total", "var_decomp", "var_hosp", "var_race", "var_em",
#                                      #   "var_resid"
#                                      # ),
#                                      levels = c(
#                                       # "var_margin_prop",
#                                        "var_hosp_prop", "var_race_prop", "var_em_prop","var_covariate_prop","var_cor_prop" ,
#                                        "var_resid_prop"
#                                      ),
#                                      labels = c(
#                                       # "Total variance",
#                                        #"Variance decomposition",
#                                        "Hospital",
#                                        "Race",
#                                        "Effect modification",
#                                        "Covariates",
#                                        "Correlation",
#                                        "Residual"
#                                      )
# )
# 
# 
# 
# 
# 
# 
# 
# ggplot(boot_res_all, aes( x = variance_val,fill = effect_type)) +
#   geom_density(alpha =0.5) +
#   ggh4x::facet_wrap2(~variance_type, scales = "free", ncol = 2) +
#   theme_bw()
# 
# 
#   theme_bw() +
#   ylab(" ") +
#   xlab("Number of Samples") +
#   scale_fill_brewer(palette = "Pastel1", name = "Variance Type") +
#   theme(legend.position = "bottom")
#   
#   
#   ggplot(rf_boot_long, aes( x = variance_val)) +
#     geom_density() +
#     ggh4x::facet_wrap2(~variance_type, scales = "free", ncol = 2) 
#   
#   
#   theme_bw() +
#     ylab(" ") +
#     xlab("Number of Samples") +
#     scale_fill_brewer(palette = "Pastel1", name = "Variance Type") +
#     theme(legend.position = "bottom")
#   
#   
#   
#   
# 
# 
# 
# 
# 
# 
# 
# 
# rf_boot_res500 %>% colnames()
# 
# 
# 
# 
# 
# table(rf_boot_res500$dim_matrix ==rf_boot_res500$rank)
# 
# 
# 
# 
# saveRDS(rf_boot300,file=here("data","seer data","rf_boot300.rds"))
# 
# saveRDS(rf_boot500,file=here("data","seer data","rf_boot500.rds"))
# 
# 
# 
# rf_boot <- boot_CI_re_f1(work_dat = boot_seer_list[[2]],
#                       constr_AZ = constr_AZ,
#                       big_list = big_list,
#                       effect_type = "rf",
#                       rf_besttune = rf_besttune
# )
# 
# tictoc::toc()
