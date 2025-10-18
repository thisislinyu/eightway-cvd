# generate pop data---2025-02-02
# library(here)
# source(here("R", "libs.R"))
# source(here("R", "pop_params_list.R"))
# source(here("R", "disparity_sim_f1.R"))
## hosp = 5, race = 3-----------------

pop_list <- mclapply(pop_params_list, function(param) {
  disparity_sim_f1(
    n_sample = param$n_sample,
    n_hosp = param$n_hosp,
    n_race = param$n_race,
    # dat_X = dat_X,
    treat_coef_matrix = param$treat_coef_matrix,
    treat_dep_Z = TRUE,
    # probZ = probZ,
    race_coef_matrix = param$race_coef_matrix,
    outcome_coef_vec = param$outcome_coef_vec,
    outcome_type = "binary",
    a = param$a,
    b = param$b,
    p = param$p,
    seed = 1017
  )
}, mc.cores = ifelse(length(pop_params_list) <= 8, length(pop_params_list), 8))


names(pop_list) <- c("hosp5", "hosp10")
