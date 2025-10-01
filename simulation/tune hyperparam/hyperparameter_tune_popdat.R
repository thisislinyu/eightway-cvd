## random forest

## explore the effect of sample size on hyperparameters of RF 
## （for one dataset, and only output the AUC)

library(here)
# source(here("R","helper.R"))
source(here("R","libs.R"))
source(here("R","generate_pop_data.R"))
source(here("R","rf_hyper_pop_f.R"))
source(here("R","xgboost_hyper_pop_f.R"))


max_mtry_hosp5 <- ncol(model.matrix(true_Y_linear ~ X1+ X2+A+Z,data = pop_list[[1]]) ) -1
max_mtry_hosp10 <- ncol(model.matrix(true_Y_linear ~ X1+ X2+A+Z,data = pop_list[[2]]) ) -1

## When J = 5

tictoc::tic()
rf_hosp5_tune_binary <- rf_hyper_pop_f(pop_dat = pop_list[[1]],
                                       min_nodes_prop =  c(0,0.001, 0.02, 0.03, 0.4, 0.5, 0.7),
                                       mtry = c(1:max_mtry_hosp5),
                                       outcome_type = "binary",
                                       n_trees = 500,
                                       splitrule = "gini",
                                       seed = 1017
)
tictoc::toc()

tictoc::tic()
rf_hosp5_tune_cont <- rf_hyper_pop_f(pop_dat = pop_list[[1]],
                                     min_nodes_prop =  c(0,0.001, 0.02, 0.03, 0.4, 0.5, 0.7),
                                     mtry = c(1:max_mtry_hosp5),
                                     outcome_type = "cont",
                                     n_trees = 500,
                                     splitrule = "gini",
                                     seed = 1017
)
tictoc::toc()


saveRDS(rf_hosp5_tune_binary,file = "data/Result data/hyperparams0306/rf_hosp5_tune_binary.rds")

# rf_hosp5_tune_binary[[1]]$bestTune
# mtry splitrule min.node.size
#   3      gini             0

saveRDS(rf_hosp5_tune_cont,file = "data/Result data/hyperparams0306/rf_hosp5_tune_cont.rds")

# rf_hosp5_tune_cont[[1]]$bestTune
# mtry splitrule min.node.size
#   6  variance             0

## XGboost------

## when any of the hyperparameters is NULL, the grid is the default 
## default_outcome_xgboost_m_n10000 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/xgboost_hyperparams/0306/default_outcome_xgboost_m_n10000.rds")

tictoc::tic()
xgboost_hosp5_tune_binary <- xgboost_hyper_pop_f(pop_dat = pop_list[[1]],
                                                 outcome_type ="binary",
                                                 nrounds = NULL,
                                                 max_depth = c(3),
                                                 eta = 0.4,
                                                 gamma = 0.6,
                                                 colsample_bytree = 0.6,
                                                 min_child_weight = 1,
                                                 subsample = 0.7,
                                                 seed = 1017
)
tictoc::toc()

tictoc::tic()
xgboost_hosp5_tune_cont <- xgboost_hyper_pop_f(pop_dat = pop_list[[1]],
                                               outcome_type ="binary",
                                               nrounds = NULL,
                                               max_depth = c(3),
                                               eta = 0.4,
                                               gamma = 0.6,
                                               colsample_bytree = 0.6,
                                               min_child_weight = 1,
                                               subsample = 0.7,
                                               seed = 1017
)
tictoc::toc()



saveRDS(xgboost_hosp5_tune_binary,file = "data/Result data/hyperparams0306/xgboost_hosp5_tune_binary.rds")

saveRDS(xgboost_hosp5_tune_cont,file = "data/Result data/hyperparams0306/xgboost_hosp5_tune_cont.rds")


## When J = 10



tictoc::tic()
rf_hosp10_tune_binary <- rf_hyper_pop_f(pop_dat = pop_list[[2]],
                                      min_nodes_prop =  c(0,0.001, 0.02, 0.03, 0.4, 0.5, 0.7),
                                      mtry = c(1:max_mtry_hosp10),
                                      outcome_type = "binary",
                                      n_trees = 500,
                                      splitrule = "gini",
                                      seed = 1017
)
tictoc::toc()

tictoc::tic()
rf_hosp10_tune_cont <- rf_hyper_pop_f(pop_dat = pop_list[[2]],
                      min_nodes_prop =  c(0,0.001, 0.02, 0.03, 0.4, 0.5, 0.7),
                      mtry = c(1:max_mtry_hosp10),
                      outcome_type = "cont",
                      n_trees = 500,
                      splitrule = "gini",
                      seed = 1017
)
tictoc::toc()


saveRDS(rf_hosp10_tune_binary,file = "data/Result data/hyperparams0306/rf_hosp10_tune_binary.rds")

# rf_hosp10_tune_binary[[1]]$bestTune
# mtry splitrule min.node.size
#   3      gini             0

saveRDS(rf_hosp10_tune_cont,file = "data/Result data/hyperparams0306/rf_hosp10_tune_cont.rds")

# rf_hosp10_tune_cont[[1]]$bestTune
# mtry splitrule min.node.size
#   6  variance             0

## XGboost------


tictoc::tic()
xgboost_hosp10_tune_binary <- xgboost_hyper_pop_f(pop_dat = pop_list[[2]],
                                                  outcome_type ="binary",
                                                  nrounds = NULL,
                                                  max_depth = c(3),
                                                  eta = 0.4,
                                                  gamma = 0.6,
                                                  colsample_bytree = 0.6,
                                                  min_child_weight = 1,
                                                  subsample = 0.7,
                                                  seed = 1017
)
tictoc::toc()

tictoc::tic()
xgboost_hosp10_tune_cont <- xgboost_hyper_pop_f(pop_dat = pop_list[[2]],
                           outcome_type ="binary",
                           nrounds = NULL,
                           max_depth = c(3),
                           eta = 0.4,
                           gamma = 0.6,
                           colsample_bytree = 0.6,
                           min_child_weight = 1,
                           subsample = 0.7,
                           seed = 1017
)
tictoc::toc()



saveRDS(xgboost_hosp10_tune_binary,file = "data/Result data/hyperparams0306/xgboost_hosp10_tune_binary.rds")

saveRDS(xgboost_hosp10_tune_cont,file = "data/Result data/hyperparams0306/xgboost_hosp10_tune_cont.rds")


