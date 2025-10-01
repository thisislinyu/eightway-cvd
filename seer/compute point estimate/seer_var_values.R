## this is a copy of : R/seer/seer_res_add_indirect_direct

library(here)
source(here("R", "libs.R"))
# source(here("R","seer_decompose.R"))

source(here("R","seer","read_seer_dat.R"))

X_vars <- c("agecont_scale", "MAR_STAT1","yearcont_scale","income3","stage3","URBAN")

Z_var <- "race"

A_var <- "registry"

Y_var <- "BRACHY"

A_dat <- c(A_var,Z_var, X_vars)

Z_dat <- c( Z_var, X_vars)

Y_dat <-  c(Y_var,A_var,Z_var,X_vars)

library(here)
boot_seer_list <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/boot_seer_list.rds")
constr_AZ <- readRDS("~/DLSPH/Thesis/disparity/model/constr_AZ.rds")
big_list <- readRDS("~/DLSPH/Thesis/disparity/model/big_list.rds")
source(here("R","libs.R"))
source(here("R","seer","seer_decompose.R"))
## 2025-09-10 update: I renamed seer_boot_CI_fe_f.R as boot_CI_fe_f.R in egith_cvd
source(here("R","seer_boot_CI_fe_f.R")) ## load boot_CI_fe_f function for fixed effect 
X_vars <- c("agecont_scale", "MAR_STAT1","yearcont_scale","income3","stage3","URBAN")
# remember to source the helper.R on the server

tictoc::tic()
fe_seer_decomp_res <-   boot_CI_fe_f(
  work_dat = work_dat,
  constr_AZ = constr_AZ,
  big_list = big_list
  # effect_type = "rf",
  # rf_besttune = rf_besttune
)
tictoc::toc()

saveRDS(fe_seer_decomp_res,file=here("data","result data","0710","fe_seer_decomp_res.rds"))



tictoc::tic()
re_seer_decomp_res <- boot_CI_re_f2(
  work_dat = work_dat, 
  constr_AZ = constr_AZ,
  big_list = big_list
  # effect_type = "rf",
  # rf_besttune = rf_besttune
)
tictoc::toc()

saveRDS(re_seer_decomp_res,file=here("data","result data","0710","re_seer_decomp_res.rds"))



constr_AZ <- readRDS(file=here("model","constr_AZ.rds"))
big_list <- readRDS(file=here("model","big_list.rds"))
boot_seer_list <- readRDS(here("data","seer data","boot_seer_list.rds"))
rf_seer_tune_res <- readRDS(here("model","rf_seer_tune_res.rds"))
rf_besttune <- rf_seer_tune_res[[1]]$bestTune
X_vars <- c("agecont_scale", "MAR_STAT1","yearcont_scale","income3","stage3","URBAN")



rf_seer_tune_res <- readRDS(here("model","rf_seer_tune_res.rds"))

rf_besttune <- rf_seer_tune_res[[1]]$bestTune

tictoc::tic()
rf_seer_decomp_res <- boot_CI_re_f1(
  work_dat = work_dat, 
  constr_AZ = constr_AZ,
  big_list = big_list,
  effect_type = "rf",
  rf_besttune = rf_besttune
)
tictoc::toc()

saveRDS(rf_seer_decomp_res,file=here("data","result data","0710","rf_seer_decomp_res.rds"))

xgboost_seer_tune_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/seer result/model result/xgboost_seer_tune_res.rds")

xgboost_besttune <- xgboost_seer_tune_res$bestTune

tictoc::tic()
xgboost_seer_decomp_res <- boot_CI_re_f1(
  work_dat = work_dat, 
  constr_AZ = constr_AZ,
  big_list = big_list,
  effect_type = "xgboost",
  xgboost_besttune = xgboost_besttune
)
tictoc::toc()

saveRDS(xgboost_seer_decomp_res,file=here("data","result data","0710","xgboost_seer_decomp_res.rds"))

