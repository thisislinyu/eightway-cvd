set.seed(1017)
library(here)
source(here("R","seer","seer_decompose.R"))
source(here("R","seer_boot_CI_fe_f.R")) ## load boot_CI_fe_f function



# source("helper.R") # from the server
## 2025-05-22 add fixed effect CI
constr_AZ <- readRDS(file=here("model","constr_AZ.rds"))
big_list <- readRDS(file=here("model","big_list.rds"))
boot_seer_list <- readRDS(here("data","seer data","boot_seer_list.rds"))

X_vars <- c("agecont_scale", "MAR_STAT1","yearcont_scale","income3","stage3","URBAN")


# tictoc::tic()
# test <-  lapply(1:2, function(i) {
#   boot_CI_fe_f(
#     work_dat = boot_seer_list[[i]],
#     constr_AZ = constr_AZ,
#     big_list = big_list
    # effect_type = "rf",
    # rf_besttune = rf_besttune
#   )
# })
# tictoc::toc()
tictoc::tic()
fe_boot300 <-  lapply(1:300, function(i) {
  boot_CI_fe_f(
    work_dat = boot_seer_list[[i]],
    constr_AZ = constr_AZ,
    big_list = big_list
    # effect_type = "rf",
    # rf_besttune = rf_besttune
  )
})
tictoc::toc()


saveRDS(fe_boot300,file=here("data","seer data","0924","fe_boot300.rds"))



tictoc::tic()
fe_boot500 <-  lapply(301:500, function(i) {
  boot_CI_fe_f(
    work_dat = boot_seer_list[[i]],
    constr_AZ = constr_AZ,
    big_list = big_list
    # effect_type = "rf",
    # rf_besttune = rf_besttune
  )
})

tictoc::toc()
saveRDS(fe_boot500,file=here("data","seer data","0924","fe_boot500.rds"))


tictoc::tic()
fe_boot700 <-  lapply(501:700, function(i) {
  boot_CI_fe_f(
    work_dat = boot_seer_list[[i]],
    constr_AZ = constr_AZ,
    big_list = big_list
    # effect_type = "rf",
    # rf_besttune = rf_besttune
  )
})


tictoc::toc()


saveRDS(fe_boot700,file=here("data","seer data","0924","fe_boot700.rds"))


tictoc::tic()
fe_boot1000 <-  lapply(701:1000, function(i) {
  boot_CI_fe_f(
    work_dat = boot_seer_list[[i]],
    constr_AZ = constr_AZ,
    big_list = big_list
    # effect_type = "rf",
    # rf_besttune = rf_besttune
  )
})


tictoc::toc()


saveRDS(fe_boot1000,file=here("data","seer data","0924","fe_boot1000.rds"))