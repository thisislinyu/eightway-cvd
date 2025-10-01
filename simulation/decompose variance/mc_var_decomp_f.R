
#'variance decomposition 
#'
#' @param sim_dat dataframe, input dataset
#' @param effect_type character, specify the type of outcome model, "fe" for fixed-effect model, "re" for random effect, "rf" for random 
#' @param outcome_type character, type of the outcome, "binary" or "cont"
#' @param min_nodes_prop hyperparameter for random forest, the proportion of samples in the end node
#' @param mtry hyperparameter for random forest, mtry
#' @param splitrule hyperparameter for random forest, splitrule
#' @param n_trees hyperparameter for random forest, n_trees
#' @param nrounds hyperparameter for random forest, n_trees
#' @param max_depth hyperparameter for XGBoost
#' @param eta hyperparameter for XGBoost
#' @param gamma hyperparameter for XGBoost
#' @param colsample_bytree  hyperparameter for XGBoost
#' @param min_child_weight  hyperparameter for XGBoost
#' @param subsample hyperparameter for XGBoost
#'
#' @returns
#' @export
#'
#' @examples

## log
## allow parallel computing
### 2024_12_11 update add rf for effect size calculating
### 2025_01_30 update add decomposition for cont outcome
### 2025-02-13 update the treatment model update to calculate the correlation/selection term in the decomposition
### 2025-02-20 update, add xgboost algorithm
### 2025-02-27 update, revise the calculation for residual for continuous variable
### 2025-03-06 update double check variance for covariance and residual 
### 2025-03-13 update allow tuning hyperparam in each dataset
### 2025-06-12 update further decomopose var_race = indirect + direct + 2*cov

mc_var_decomp_f <- function(sim_dat,
                            effect_type = "fe", ## fe, re, rf
                            outcome_type = "binary", # or cont
                            min_nodes_prop = c(0.001, 0.02, 0.03),
                            mtry = c(1,2,3,4),
                            splitrule = c("gini"),#gini "variance"(for cont outcome) #"extratrees", "hellinger"
                            n_trees = 500,
                            nrounds = NULL,
                            max_depth =NULL,
                            eta = NULL,
                            gamma = NULL,
                            colsample_bytree = NULL,
                            min_child_weight = NULL,
                            subsample = NULL
) {
  #library(nnet)
  #library(dplyr)
  ## outcome model
  sim_dat$id <- c(1:nrow(sim_dat))
  control_settings <- glmerControl(
    optimizer = "bobyqa",
    optCtrl = list(maxfun = 1e6)  
  )
  
  control_settings_lm <- lmerControl(
    optimizer = "optimx",
    optCtrl = list(method='nlminb')  
  )
  
  if(effect_type=="fe" & outcome_type=="binary"){
    outcome_m <- glm(true_Y_bin ~ X1 + X2 + A * Z, family = binomial("logit"), data = sim_dat)
  }else if(effect_type=="fe" & outcome_type=="cont"){
    outcome_m <- glm(true_Y_cont ~ X1 + X2 + A * Z, family = gaussian("identity"), data = sim_dat)
  }else if(effect_type=="re" & outcome_type=="binary"){
    # outcome_m <- glmer(true_Y_bin ~ X1 + X2 + Z + (1 | A) + (1 | Z:A), family = binomial("logit"), data = sim_dat)
    outcome_m <- bglmer(
      true_Y_bin ~ X1 + X2 + Z + (1 + Z | A),
      family = binomial("logit"),
      data = sim_dat,
      control = control_settings
    )
    
  }else if(effect_type=="re" & outcome_type=="cont"){
    # outcome_m <- lmer(true_Y_cont ~ X1 + X2 + Z + (1 | A) + (1 | Z:A),data = sim_dat)
    # outcome_m <- lmer(true_Y_cont ~ X1 + X2 + Z + (1 + Z| A) ,data = sim_dat)
    outcome_m <- blmer(
      true_Y_cont ~ X1 + X2 + Z + (1 + Z | A),
      data = sim_dat,
      REML = FALSE, 
      control = control_settings_lm
    )
  }else if(effect_type=="rf" & outcome_type=="binary"){
    
    sim_dat$true_Y_bin <- factor(sim_dat$true_Y_bin,
                                 levels = c(0, 1),
                                 labels = c("Class0", "Class1")
    )
    n_sample = sim_dat[1, "n_sample"]
    
    control_cv_rf <- trainControl(
      method = "cv",
      number = 5,
      summaryFunction = twoClassSummary, # AUC as metric
      classProbs = TRUE, # required for AUC
      verboseIter = FALSE, # track progress
    )
    
    
    min_nodes_prop <- min_nodes_prop
    min_nodes <- n_sample * min_nodes_prop %>% round(2)
    if (min_nodes[1] < 1) {
      min_nodes[1] <- 1
    }
    # min_nodes
    
    tune_grid <- expand.grid(
      mtry = mtry,
      splitrule = splitrule, 
      min.node.size = min_nodes
    )
    
    outcome_m <- train(
      true_Y_bin ~ X1 + X2 + A + Z,
      data = sim_dat,
      method = "ranger",
      trControl = control_cv_rf,
      tuneGrid = tune_grid,
      metric = "ROC",
      num.trees = n_trees
    )
  }else if(effect_type=="rf" & outcome_type=="cont"){
    
    n_sample = sim_dat[1, "n_sample"]
    splitrule = "variance"
    
    control_cv_rf <- trainControl(
      method = "cv",
      number = 5,
      summaryFunction = defaultSummary, # AUC as metric
      verboseIter = FALSE, # track progress
    )
    
    
    min_nodes_prop <- min_nodes_prop
    min_nodes <- n_sample * min_nodes_prop %>% round(2)
    if (min_nodes[1] < 1) {
      min_nodes[1] <- 1
    }
    # min_nodes
    
    tune_grid <- expand.grid(
      mtry = mtry,
      splitrule = splitrule, 
      min.node.size = min_nodes
    )
    
    outcome_m <- train(
      true_Y_cont ~ X1 + X2 + A + Z,
      data = sim_dat,
      method = "ranger",
      trControl = control_cv_rf,
      tuneGrid = tune_grid,
      metric = "RMSE",
      num.trees = n_trees
    )
  }else if(effect_type=="xgboost" & outcome_type=="binary"){
    x_xgboost <- model.matrix(~ ., data = sim_dat %>% select(X1,X2,A,Z))[,-1] ## without intercept 
    
    y_xgboost <- as.numeric(sim_dat$true_Y_bin)-1
    
    
    dtrain <- xgb.DMatrix(data = x_xgboost, label = y_xgboost)
    
    params_list <- list(
      objective = "binary:logistic",
      max_depth = max_depth,
      eta = eta,
      gamma = gamma,
      colsample_bytree = colsample_bytree,
      min_child_weight = min_child_weight,
      subsample = subsample,
      nthread = 1
    )
    
    outcome_m <- xgb.train(
      params = params_list,
      data = dtrain,
      nrounds = nrounds
    )
    
  }else if(effect_type=="xgboost" & outcome_type=="cont"){
    x_xgboost <- model.matrix(~ ., data = sim_dat %>% select(X1,X2,A,Z))[,-1] ## without intercept 
    
    y_xgboost <- sim_dat$true_Y_cont
    
    
    dtrain <- xgb.DMatrix(data = x_xgboost, label = y_xgboost)
    
    params_list <- list(
      objective = "reg:squarederror",
      max_depth = max_depth,
      eta = eta,
      gamma = gamma,
      colsample_bytree = colsample_bytree,
      min_child_weight = min_child_weight,
      subsample = subsample,
      nthread = 1
    )
    
    outcome_m <- xgb.train(
      params = params_list,
      data = dtrain,
      nrounds = nrounds
    )
    
  }
  
  Z_A_combinations <- tidyr::crossing(Z = as.factor(sim_dat$Z),
                                      A = as.factor(sim_dat$A))
  
  ## since Z and A are random variables, we should assign all possible values of Z and A to every patient
  long_random_sim_dat  <- replicate(n = nrow(Z_A_combinations),
                                    sim_dat,
                                    simplify = FALSE ## return a list
  ) %>%
    bind_rows() %>%
    rename(Z_origin = Z,
           A_origin = A)
  
  
  ## here, we generated Z= z, and A = a different combinations
  random_Z_A_dat <- Z_A_combinations%>%
    replicate(n = nrow(sim_dat),
              simplify = FALSE
    ) %>%
    bind_rows() %>%
    # rename(Zz = Z,
    #        Aa = A) %>%
    arrange(Z,A)
  
  ## the pop_dat that contains the potential outcome
  long_random_sim_dat <- cbind(long_random_sim_dat,random_Z_A_dat)
  
  if(effect_type=="fe" & outcome_type=="binary"){
    pred_Ya <- predict(outcome_m, newdata = long_random_sim_dat, type = "response",allow.new.levels = TRUE)
  }else if(effect_type=="fe" & outcome_type=="cont"){
    pred_Ya <- predict(outcome_m, newdata = long_random_sim_dat, type = "response",allow.new.levels = TRUE)
    # pred_sim_dat_Y <- predict(outcome_m, newdata = sim_dat, type = "response",allow.new.levels = TRUE)
    # resid_val <- sim_dat$true_Y_cont - pred_sim_dat_Y 
    # resid_val <- outcome_m$residuals
    # resid_df <- outcome_m$df.residual
    #sum(Y− Y_hat)^2/(n−p)
    resid_val <- sum(outcome_m$residuals^2)/outcome_m$df.residual
  }else if(effect_type=="re" & outcome_type=="binary"){
    pred_Ya <- predict(outcome_m, newdata = long_random_sim_dat, type = "response",allow.new.levels = TRUE)
  }else if(effect_type=="re" & outcome_type=="cont"){
    pred_Ya <- predict(outcome_m, newdata = long_random_sim_dat, type = "response",allow.new.levels = TRUE)
    #  pred_sim_dat_Y <- predict(outcome_m, newdata = sim_dat, type = "response",allow.new.levels = TRUE)
    # resid_val <-sim_dat$true_Y_cont - pred_sim_dat_Y 
    varcov_re <- VarCorr(outcome_m)
    resid_val <- attr(varcov_re, "sc")^2 ## extract stand error of residual 
    
  }else if(effect_type=="rf" & outcome_type=="binary"){
    pred_Ya <- predict(outcome_m, newdata = long_random_sim_dat, type = "prob",allow.new.levels = TRUE)
    pred_Ya <- pred_Ya[,2]
  }else if(effect_type=="rf" & outcome_type=="cont"){
    pred_Ya <- predict(outcome_m, newdata = long_random_sim_dat, type = "raw",allow.new.levels = TRUE)
    pred_sim_dat_Y <- predict(outcome_m, newdata = sim_dat, type = "raw",allow.new.levels = TRUE)
    resid_val <-  sim_dat$true_Y_cont -pred_sim_dat_Y
    resid_val <- var(resid_val)
    
  }else if(effect_type=="xgboost" & outcome_type=="binary"){
    x_xgboost_long <- model.matrix(~ ., data = long_random_sim_dat %>% select(X1,X2,A,Z) )[,-1] 
    pred_Ya <- predict(outcome_m, newdata = x_xgboost_long)
  }else if (effect_type == "xgboost" & outcome_type=="cont"){
    x_xgboost_long <- model.matrix(~ ., data = long_random_sim_dat %>% select(X1,X2,A,Z) )[,-1] 
    pred_Ya <- predict(outcome_m, newdata = x_xgboost_long, type = "response",allow.new.levels = TRUE)
    
    x_sim_dat <-  model.matrix(~ ., data = sim_dat %>% select(X1,X2,A,Z) )[,-1] 
    pred_sim_dat_Y <-  predict(outcome_m, newdata = x_sim_dat, type = "response",allow.new.levels = TRUE)
    resid_val <-  sim_dat$true_Y_cont -pred_sim_dat_Y
    resid_val <- var(resid_val)
  }
  
  # if(effect_type=="rf"){
  #   pred_Ya_prob <- predict(outcome_m, newdata = long_random_sim_dat, type = "prob",allow.new.levels = TRUE)
  #   pred_Ya_prob <- pred_Ya_prob[,2]
  # }else{
  #   pred_Ya_prob <- predict(outcome_m, newdata = long_random_sim_dat, type = "response",allow.new.levels = TRUE)
  # }
  # if(effect_type=="fe"){
  # pred_Ya_prob <- predict(outcome_m, newdata = long_random_sim_dat, type = "response",allow.new.levels = TRUE)
  # }else if(effect_type=="re"){
  #   pred_Ya_prob <- predict(outcome_m, newdata = long_random_sim_dat, type = "response", new)
  # }
  ## treatment model: pred_probA_val
  ## set the reference level to be the last hospital
  # sim_dat <- sim_dat %>%  
  #   mutate(A = fct_relevel(A, sim_dat$A %>% as.numeric() %>% max() %>% as.character))
  # 
  # hosp_assign_m <- nnet::multinom(A ~ X1 + X2 + Z , data = sim_dat, maxit = 1000)
  
  hosp_assign_m <-  multinom_reg() %>% 
    fit(A ~ X1 +X2 + Z, data = sim_dat)  
  
  probA_val_Zz <- predict(hosp_assign_m, long_random_sim_dat, type = "prob") %>% data.frame() %>% 
    rlang::set_names( paste0("probA",c(1:max(sim_dat$n_hosp)),"_Zz"))
  
  long_random_sim_dat <- cbind(long_random_sim_dat,probA_val_Zz)
  # alternatively use:
  # predict(hosp_assign_m,sim_dat, type="probs")
  
  # colnames(pred_probA_val) <- paste0("pred_probA", c(1:ncol(pred_probA_val)))
  
  long_random_sim_dat <- long_random_sim_dat %>%
    mutate(
      #random_Y_linear = random_Y_linear,
      random_Y = pred_Ya
    )
  
  wide_random_sim_dat <- long_random_sim_dat %>%
    tidyr::pivot_wider(id_cols = c(X1,X2,A_origin,Z_origin),
                       names_from =  c(Z,A),
                       values_from = random_Y,
                       names_glue = "EY_Z{Z}_A{A}")
  
  n_sample = sim_dat[1, "n_sample"]
  n_hosp = sim_dat[1, "n_hosp"]
  n_race = sim_dat[1, "n_race"]
  
  EY_Zz_Aa_list <- lapply(c(1:max(sim_dat$n_race)), function(i){
    wide_random_sim_dat %>%
      select(starts_with(paste0("EY_Z",i)))
  })
  
  EY_Aa_Zz_list <- lapply(c(1:max(sim_dat$n_hosp)), function(i){
    wide_random_sim_dat %>%
      select(ends_with(paste0("A",i)))
  })
  
  ProbA_Zz_list <- lapply(c(1:max(sim_dat$n_hosp)), function(i){
    long_random_sim_dat %>%
      select(id,Z,starts_with(paste0("probA",i))& ends_with("_Zz")) %>% 
      unique() %>% 
      tidyr::pivot_wider(id_cols = c(id),
                         names_from =  c(Z),
                         values_from = paste0("probA",i,"_Zz"), #starts_with(paste0("probA",i))& ends_with("_Zz"),
                         names_glue = paste0("probA",i,"_Z{Z}")) %>%
      select(-id)
    
  })
  
  Zz_ProbA_list <- lapply(c(1:max(sim_dat$n_race)), function(i){
    Zz_ProbA <-  long_random_sim_dat %>% 
      select(id,Z,starts_with(paste0("probA"))& ends_with("_Zz")) %>%
      unique() %>% 
      filter(Z==as.character(i)) %>% 
      select(-id,-Z) %>% 
      data.frame()
    colnames(Zz_ProbA) = paste0(colnames(Zz_ProbA),i)
    Zz_ProbA
  })
  
  probZ_dat <- sim_dat %>% select(starts_with("probZ")) %>% unique()
  
  if(nrow(probZ_dat)!=1){
    ## race assignment model: pred_probZ_val
    # race_assign_m <- nnet::multinom(Z ~ X1 + X2, data = sim_dat, maxit = 1000)
    
    # sim_dat <- sim_dat %>%  
    #   mutate(Z = fct_relevel(Z, sim_dat$Z %>% as.numeric() %>% max() %>% as.character))
    # 
    race_assign_m <-  multinom_reg() %>% 
      fit(Z ~ X1 +X2 , data = sim_dat)  
    
    
    
    pred_probZ_val <- predict(race_assign_m, sim_dat, type = "prob") %>% data.frame()
    colnames(pred_probZ_val) <- paste0("pred_probZ", c(1:ncol(pred_probZ_val)))
    
  }else{
    Z_proportion <- sim_dat %>%
      group_by(Z) %>%
      summarise(Z_proportion = n() / nrow(.))
    
    pred_probZ_val <- replicate(n = nrow(sim_dat),
                                Z_proportion$Z_proportion,
                                simplify = TRUE) %>% t() %>% data.frame() %>%
      rlang::set_names( paste0("probZ",c(1:n_race)))
  }
  
  
  
  ## the marginal prob of A
  ProbA_x <- do.call(cbind, lapply(ProbA_Zz_list, function(x) {
    rowSums(x * pred_probZ_val)
  }))
  
  # var_decomp_dat <- var_decomp_f(
  #   EY_Zz_Aa_list = EY_Zz_Aa_list,
  #   EY_Aa_Zz_list = EY_Aa_Zz_list,
  #   pred_probA_val = pred_probA_val,
  #   pred_probZ_val = pred_probZ_val
  # )
  
  if(outcome_type=="binary"){
    var_decomp_dat <- var_decomp_f( 
      EY_Zz_Aa_list = EY_Zz_Aa_list,
      EY_Aa_Zz_list = EY_Aa_Zz_list,
      ProbA_Zz_list = ProbA_Zz_list,
      Zz_ProbA_list = Zz_ProbA_list,
      ProbA_x = ProbA_x,
      pred_probZ_val = pred_probZ_val,
      outcome_type="binary",
      resid_val = NULL
    )
  }else if(outcome_type=="cont"){
    var_decomp_dat <- var_decomp_f( 
      EY_Zz_Aa_list = EY_Zz_Aa_list,
      EY_Aa_Zz_list = EY_Aa_Zz_list,
      ProbA_Zz_list = ProbA_Zz_list,
      Zz_ProbA_list = Zz_ProbA_list,
      ProbA_x = ProbA_x,
      pred_probZ_val = pred_probZ_val,
      outcome_type="cont",
      resid_val = resid_val
    )
  }
  
  var_decomp_dat_prop =var_decomp_dat/var_decomp_dat["var_margin"]
  names(var_decomp_dat_prop) = paste0(names(var_decomp_dat),"_prop")
  
  params_vec <- c(
    n_sample = n_sample,
    n_hosp = n_hosp,
    n_race = n_race,
    effect_type = effect_type,
    outcome_type = outcome_type,
    treat_dep_Z = sim_dat[1,"treat_dep_Z"]
  )
  res <- c(var_decomp_dat, var_decomp_dat_prop,params_vec)
  
  # return(res)
  
  if(effect_type=="rf" | effect_type =="xgboost"){
    best_tune_res <- outcome_m$bestTune %>% as.vector()
    res <- c(res,best_tune_res)
  }
  # res_list <- list(res,outcome_m)
  return(res)
}


