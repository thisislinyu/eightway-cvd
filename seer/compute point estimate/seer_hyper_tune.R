## 2025-03-06 update add outcome_fourmula to allow tune other formula
rf_seer_tune_res <- rf_hyper_pop_f1(pop_dat = pop_dat,
                                    # min_nodes_prop = c(0.001, 0.02, 0.03, 0.4, 0.5, 0.7),
                                    min_nodes_prop = c(0.001, 0.02, 0.03, 0.4, 0.5, 0.7),
                                    mtry = c(1:max_mtry_seer),
                                    outcome_type = "binary",
                                    n_trees = 500,
                                    splitrule = "gini",
                                    outcome_formula = nonparam_formula,
                                    verboseIter = TRUE
)

# 413.003 sec elapsed

saveRDS(rf_seer_tune_res,file="data/result data/seer result/model result/rf_seer_tune_res.rds")

xgboost_seer_tune_res <- xgboost_hyper_pop_f1(pop_dat = pop_dat,
                                              outcome_type ="binary",
                                              nrounds = NULL,
                                              max_depth = NULL,
                                              eta = NULL,
                                              gamma = NULL,
                                              colsample_bytree = NULL,
                                              min_child_weight = NULL,
                                              subsample = NULL,
                                              outcome_formula = nonparam_formula,
                                              seed = 1017
)

saveRDS(xgboost_seer_tune_res,file = "data/result data/seer result/model result/xgboost_seer_tune_res.rds")
