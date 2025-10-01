source("/Users/yulin/DLSPH/Thesis/disparity/R/generate_pop_data.R")
source("/Users/yulin/DLSPH/Thesis/disparity/R/pop_var_decomp_f1.R")
source("/Users/yulin/DLSPH/Thesis/disparity/R/pop_params_list.R")

## J = 5 and 10 share the same params values 

## when J = 5 ## 
true_pop_hosp5_decomp_binary <-  pop_var_decomp_f1(pop_dat = pop_list[["hosp5"]], ## dataframe, population data
                                                   outcome_coef_vec = pop_params_list[["hosp5"]]$outcome_coef_vec,
                                                   treat_coef_matrix = pop_params_list[["hosp5"]]$treat_coef_matrix,
                                                   outcome_type = "binary"
)


true_pop_hosp5_decomp_cont <-  pop_var_decomp_f1(pop_dat = pop_list[["hosp5"]], ## dataframe, population data
                                                 outcome_coef_vec = pop_params_list[["hosp5"]]$outcome_coef_vec,
                                                 treat_coef_matrix = pop_params_list[["hosp5"]]$treat_coef_matrix,
                                                 outcome_type = "cont"
)


## when J = 10 ## 
true_pop_hosp10_decomp_binary <-  pop_var_decomp_f1(pop_dat = pop_list[["hosp10"]], ## dataframe, population data
                                                    outcome_coef_vec = pop_params_list[["hosp10"]]$outcome_coef_vec,
                                                    treat_coef_matrix = pop_params_list[["hosp10"]]$treat_coef_matrix,
                                                    outcome_type = "binary"
)

true_pop_hosp10_decomp_cont <-  pop_var_decomp_f1(pop_dat = pop_list[["hosp10"]], ## dataframe, population data
                                                  outcome_coef_vec = pop_params_list[["hosp10"]]$outcome_coef_vec,
                                                  treat_coef_matrix = pop_params_list[["hosp10"]]$treat_coef_matrix,
                                                  outcome_type = "cont"
)
