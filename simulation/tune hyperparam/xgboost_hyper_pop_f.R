
library(caret)

xgboost_hyper_pop_f <- function(pop_dat = pop_list[[2]],
                                outcome_type ="binary",
                                nrounds = NULL,
                                max_depth = NULL,
                                eta = NULL,
                                gamma = NULL,
                                colsample_bytree = NULL,
                                min_child_weight = NULL,
                                subsample = NULL,
                                seed = 1017,
                                verboseIter =FALSE
                                ){
  
  set.seed(seed)
  param_list <- list(nrounds,max_depth,eta,
                     gamma,colsample_bytree,
                     min_child_weight,subsample)
  
 
  
  if( any(sapply(param_list, is.null))){
    
    if(outcome_type=="binary"){
      
      train_control <- trainControl(
        method = "cv",       
        number = 5,            
        summaryFunction = twoClassSummary, 
        classProbs = TRUE,
        verboseIter = verboseIter     
      )
      
      pop_dat$true_Y_bin <- factor(pop_dat$true_Y_bin,
                                   levels = c(0, 1),
                                   labels = c("Class0", "Class1"))
      
      xgb_tune <- train(
        true_Y_bin ~ X1 + X2 + A + Z ,   
        data = pop_dat,                
        method = "xgbTree",            
        trControl = train_control,  
        metric = "ROC"
      #  tuneGrid = tune_grid           
      )
    }else if(outcome_type=="cont"){
      train_control <- trainControl(
        method = "cv",   
        number = 5, 
        search = "grid"   
      )
      
      xgb_tune <- train(
        true_Y_cont ~ X1 + X2 + A + Z ,   
        data = pop_dat,         
        method = "xgbTree", 
        trControl = train_control,
       # tuneGrid = tune_grid,
        metric = "RMSE",    
        verbose = TRUE
      )
      
    }
    
  }else{
    tune_grid <- expand.grid(
      nrounds = nrounds,  
      max_depth = max_depth,
      eta = eta,
      gamma = gamma,
      colsample_bytree = colsample_bytree,
      min_child_weight = min_child_weight,
      subsample = subsample
    )
    
    if(outcome_type=="binary"){
      
      train_control <- trainControl(
        method = "cv",       
        number = 5,            
        summaryFunction = twoClassSummary, 
        classProbs = TRUE,
        verboseIter = verboseIter     
      )
      
      pop_dat$true_Y_bin <- factor(pop_dat$true_Y_bin,
                                   levels = c(0, 1),
                                   labels = c("Class0", "Class1"))
      
      xgb_tune <- train(
        true_Y_bin ~ X1 + X2 + A + Z ,   
        data = pop_dat,                
        method = "xgbTree",            
        trControl = train_control,  
        metric = "ROC",  
        tuneGrid = tune_grid           
      )
    }else if(outcome_type=="cont"){
      train_control <- trainControl(
        method = "cv",   
        number = 5, 
        search = "grid"   
      )
      
      xgb_tune <- train(
        true_Y_cont ~ X1 + X2 + A + Z ,   
        data = pop_dat,         
        method = "xgbTree", 
        trControl = train_control,
        tuneGrid = tune_grid,
        metric = "RMSE",    
        verbose = TRUE
      )
      
    }
  }
  
 
}

# 
# default_outcome_xgboost_m_n10000 <- xgboost_hyper_pop_f(pop_dat = pop_list[[2]],
#                                 outcome_type ="binary",
#                                 nrounds = NULL,
#                                 max_depth = NULL,
#                                 eta = NULL,
#                                 gamma = NULL,
#                                 colsample_bytree = NULL,
#                                 min_child_weight = NULL,
#                                 subsample = NULL,
#                                 seed = 1017
# )

    
    
    
    
 