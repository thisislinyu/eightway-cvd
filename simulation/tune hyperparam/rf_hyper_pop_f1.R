## 2025-03-06 update add outcome_fourmula to allow tune other formula
rf_hyper_pop_f1 <- function(pop_dat =NULL, 
                           min_nodes_prop = c(0.001, 0.02, 0.03, 0.4, 0.5, 0.7),
                           mtry = c(4),
                           outcome_type = "binary",
                           n_trees = 500,
                           splitrule = c("gini", "extratrees", "hellinger"), ## for binary
                           outcome_formula = NULL,
                           seed = 1017,
                           verboseIter=FALSE ) {
  
  set.seed(seed)
  
  n_sample <- nrow(pop_dat)
  
  min_nodes_prop <- min_nodes_prop
  min_nodes <- n_sample * min_nodes_prop %>% round(2)
  if (min_nodes[1] < 1) {
    min_nodes[1] <- 1
  }
  
  if(outcome_type =="binary"){
    pop_dat$true_Y_bin <- factor(pop_dat$true_Y_bin,
                                 levels = c(0, 1),
                                 labels = c("Class0", "Class1")
    )
    
    
    control_cv_rf <- trainControl(
      method = "cv",
      number = 5,
      summaryFunction = twoClassSummary, # AUC as metric
      classProbs = TRUE, # required for AUC
      verboseIter = verboseIter, # track progress
    )
    
    
    # min_nodes
    
    tune_grid <- expand.grid(
      mtry = mtry,
      splitrule = splitrule, 
      min.node.size = min_nodes
    )
    
    tictoc::tic()
    outcome_m <- train(
     #  true_Y_bin ~ X1 + X2 + A + Z,
      # true_Y_bin ~ agecont +MAR_STAT1+ YEARCAT
      # +income+ stage3 +A+Z,
      outcome_formula,
      data = pop_dat,
      method = "ranger",
      trControl = control_cv_rf,
      tuneGrid = tune_grid,
      metric = "ROC",
      num.trees = n_trees,
      importance = "impurity"
    )
    tictoc::toc()
  }else if(outcome_type=="cont"){
    
    control_cv_rf <- trainControl(
      method = "cv",
      number = 5,
      verboseIter = verboseIter # track progress
    )
    
    outcome_m <- train(
      true_Y_cont ~ X1 + X2 + A + Z,
      data = pop_dat,
      method = "ranger",
      trControl = control_cv_rf,
      tuneGrid = expand.grid(mtry = mtry,
                             splitrule = "variance", 
                             min.node.size = min_nodes),
      metric = "RMSE",
      num.trees = n_trees
    )
  }
  
  res <- list(outcome_m,outcome_type)
  return(res)
  
}
