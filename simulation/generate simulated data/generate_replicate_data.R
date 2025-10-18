## hosp = 5, race = 3-----------------
# source("R/generate_pop_data.R")
# source("R/pop_params_list.R")
# source("R/disparity_sim_f1.R")
# source("R/replicate_sim_f.R")
#### hosp5, race = 3 replicates

n_replicate <- 1000

n_sample_vec <- c(500, 1000, 2500, 5000)


hosp5_sample_param_list <- lapply(n_sample_vec, function(x) {
  current_set <- pop_params_list[["hosp5"]]
  current_set$n_sample <- x
  current_set
})

hosp10_sample_param_list <- lapply(n_sample_vec, function(x) {
  current_set <- pop_params_list[["hosp10"]]
  current_set$n_sample <- x
  current_set
})
tictoc::tic()

hosp5_sample_dat_list <- lapply(hosp5_sample_param_list, replicate_sim_f, n_replicate = n_replicate, treat_dep_Z = TRUE, n_core = 8)
tictoc::toc()

## 287 seconds

tictoc::tic()

hosp10_sample_dat_list <- lapply(hosp10_sample_param_list, replicate_sim_f, n_replicate = n_replicate, treat_dep_Z = TRUE, n_core = 8)
tictoc::toc()

## 894.652 sec elapsed

saveRDS(hosp5_sample_dat_list, file = "data/sample data/2025_02_13/hosp5_sample_dat_list.rds")

saveRDS(hosp10_sample_dat_list, file = "data/sample data/2025_02_20/hosp10_sample_dat_list.rds")


## next, I double check the udpated dataset is aligned with 2024_12_11 data
hosp5_dat_list <- readRDS("~/DLSPH/Thesis/disparity/data/sample data/2024_12_11/hosp5_dat_list.rds")
hosp5_dat_list[[4]][[5]] %>% head()
##
hosp5_sample_dat_list[[4]][[5]] %>% head()


hosp10_sample_dat_list <- readRDS("~/DLSPH/Thesis/disparity/data/sample data/2025_02_20/hosp10_sample_dat_list.rds")

hosp10_dat_list <- readRDS("~/DLSPH/Thesis/disparity/data/sample data/2024_12_11/hosp10_dat_list.rds")


hosp10_dat_list[[4]][[5]] %>% head()
##
hosp10_sample_dat_list[[4]][[5]] %>% head()
