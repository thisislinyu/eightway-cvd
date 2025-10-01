# source("helper.R") # from the server
set.seed(1017)
library(here)
source(here("R","libs.R"))
constr_AZ <- readRDS(file=here("model","constr_AZ.rds"))
big_list <- readRDS(file=here("model","big_list.rds"))
boot_seer_list <- readRDS(here("data","seer data","boot_seer_list.rds"))
xgboost_seer_tune_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/seer result/model result/xgboost_seer_tune_res.rds")

xgboost_besttune <- xgboost_seer_tune_res$bestTune
X_vars <- c("agecont_scale", "MAR_STAT1","yearcont_scale","income3","stage3","URBAN")


source(here("R","seer","boot_CI_re_f.R")) # boot_CI_re_f1
source(here("R","seer","seer_decompose.R"))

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
xgboost_boot500 <- lapply(1:500, function(i) {
  boot_CI_re_f1(
    work_dat = boot_seer_list[[i]], 
    constr_AZ = constr_AZ,
    big_list = big_list,
    effect_type = "xgboost",
    xgboost_besttune = xgboost_besttune
  )
})
tictoc::toc()
saveRDS(xgboost_boot500,file=here("data","seer data","0924","xgboost_boot500.rds"))

tictoc::tic()
xgboost_boot1000 <- lapply(501:1000, function(i) {
  boot_CI_re_f1(
    work_dat = boot_seer_list[[i]], 
    constr_AZ = constr_AZ,
    big_list = big_list,
    effect_type = "xgboost",
    xgboost_besttune = xgboost_besttune
  )
})
tictoc::toc()
saveRDS(xgboost_boot1000,file=here("data","seer data","0924","xgboost_boot1000.rds"))




