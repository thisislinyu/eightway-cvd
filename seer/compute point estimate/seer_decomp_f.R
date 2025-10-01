# source(here("R","var_decomp_f.R"))

## 2025-04-10 update, fixed the design matrix in xgboost by adding covariate_vars arguments
seer_decomp_f <- function(sim_dat = NULL,
                          effect_type = NULL,
                          outcome_type ="binary",
                          outcome_m = NULL, ## plug in outcome_m for parametric model
                          bayes_estimation = FALSE, ## random effect bayes estimation
                          n_chunks = 30, ## bayes prediction, split into chunks to get more memory
                          outcome_formula = NULL, ## or provide the formula for nonparam model
                          covariate_vars = c("agecont_scale" , "MAR_STAT1" , "yearcont_scale" , "income3" , 
                                             "stage3" , "A" , "Z"), ## provide the covariate variables to get the design matrix for xgboost
                          hosp_assign_m = NULL,
                          race_assign_m = NULL,
                          min_nodes_prop = c(0.001, 0.02, 0.03),
                          min_nodes = NULL,
                          mtry = c(1,2,3,4),
                          splitrule =  c("gini"),# c("extratrees", "hellinger"),#gini "variance"(for cont outcome)
                          n_trees = 500,
                          nrounds = NULL,
                          max_depth =NULL,
                          eta = NULL,
                          gamma = NULL,
                          colsample_bytree = NULL,
                          min_child_weight = NULL,
                          subsample = NULL,
                          seed = 1017,
                          race_dep_x = TRUE
                          
                          
){
  set.seed(seed)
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
    outcome_m <- outcome_m
  }else if(effect_type=="fe" & outcome_type=="cont"){
    outcome_m <- outcome_m
  }else if(effect_type=="re" & outcome_type=="binary"){
    # outcome_m <- glmer(true_Y_bin ~ X1 + X2 + Z + (1 | A) + (1 | Z:A), family = binomial("logit"), data = sim_dat)
    # outcome_m <- bglmer(
    #   true_Y_bin ~ X1 + X2 + Z + (1 + Z | A),
    #   family = binomial("logit"),
    #   data = sim_dat,
    #   control = control_settings
    # )
    outcome_m <- outcome_m
    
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
    
    
    # min_nodes_prop <- min_nodes_prop
    # min_nodes <- n_sample * min_nodes_prop %>% round(2)
    # if (min_nodes[1] < 1) {
    #   min_nodes[1] <- 1
    # }
    # min_nodes
    
    tune_grid <- expand.grid(
      mtry = mtry,
      splitrule = splitrule, 
      min.node.size = min_nodes
    )
    
    outcome_m <- train(
      outcome_formula,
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
    
    
    # min_nodes_prop <- min_nodes_prop
    # min_nodes <- n_sample * min_nodes_prop %>% round(2)
    # if (min_nodes[1] < 1) {
    #   min_nodes[1] <- 1
    # }
    # min_nodes
    
    tune_grid <- expand.grid(
      mtry = mtry,
      splitrule = splitrule, 
      min.node.size = min_nodes
    )
    
    outcome_m <- train(
      outcome_formula,
      data = sim_dat,
      method = "ranger",
      trControl = control_cv_rf,
      tuneGrid = tune_grid,
      metric = "RMSE",
      num.trees = n_trees
    )
  }else if(effect_type=="xgboost" & outcome_type=="binary"){
    x_xgboost <- model.matrix(~ ., data = sim_dat %>% select(all_of(covariate_vars)))[,-1] ## without intercept 
    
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
    x_xgboost <- model.matrix(~ ., data = sim_dat %>% select(all_of(covariate_vars)))[,-1] ## without intercept 
    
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
    if(bayes_estimation==TRUE){
      n_chunks <- n_chunks
      chunks <- split(long_random_sim_dat, rep(1:n_chunks, length.out = nrow(long_random_sim_dat)))
      
      tictoc::tic()
      all_preds <- lapply(1:n_chunks, function(i) {
        pred_Ya <- posterior_predict(outcome_m, newdata = chunks[[i]], 
                                     type = "response", allow.new.levels = TRUE, 
                                     ndraws = 1000)
        colMeans(pred_Ya)  
      }) 
      tictoc::toc()
      pred_Ya <- all_preds %>%unlist()
    }else{
      pred_Ya <- predict(outcome_m, newdata = long_random_sim_dat, type = "response",allow.new.levels = TRUE)
    }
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
    x_xgboost_long0 <- model.matrix(~ ., data = sim_dat)[,-1] 
    x_xgboost_long <- model.matrix(~ ., data = long_random_sim_dat %>% select(colnames(sim_dat)) %>% select(all_of(covariate_vars)) )[,-1] 
    pred_Ya <- predict(outcome_m, newdata = x_xgboost_long)
  }else if (effect_type == "xgboost" & outcome_type=="cont"){
    x_xgboost_long <- model.matrix(~ ., data = long_random_sim_dat %>%  select(colnames(sim_dat)) %>% select(all_of(covariate_vars)) )[,-1] 
    pred_Ya <- predict(outcome_m, newdata = x_xgboost_long, type = "response",allow.new.levels = TRUE)
    
    x_sim_dat <-  model.matrix(~ ., data = sim_dat %>% select(-n_sample,-n_hosp,-n_race,-true_Y_bin) )[,-1] 
    pred_sim_dat_Y <-  predict(outcome_m, newdata = x_sim_dat, type = "response",allow.new.levels = TRUE)
    resid_val <-  sim_dat$true_Y_cont -pred_sim_dat_Y
    resid_val <- var(resid_val)
  }
  
  long_random_sim_dat_design <-  model.matrix(A~., long_random_sim_dat ) 
  
  long_random_sim_dat_design1 <- long_random_sim_dat_design[,attr(terms(hosp_assign_m), "term.labels")] %>% data.frame()
  probA_val_Zz <- predict(hosp_assign_m, long_random_sim_dat_design1, type = "response") %>% data.frame() %>% 
    rlang::set_names( paste0("probA",c(1:max(sim_dat$n_hosp)),"_Zz"))
  
  long_random_sim_dat <- cbind(long_random_sim_dat,probA_val_Zz)
  
  
  long_random_sim_dat <- long_random_sim_dat %>%
    mutate(
      #random_Y_linear = random_Y_linear,
      random_Y = pred_Ya
    )
  
  wide_random_sim_dat <- long_random_sim_dat %>%
    tidyr::pivot_wider(id_cols = c(id),
                       names_from =  c(Z,A),
                       values_from = random_Y,
                       names_glue = "EY_Z{Z}_A{A}")
  
  # n_sample = sim_dat[1, "n_sample"]
  # n_hosp = sim_dat[1, "n_hosp"]
  # n_race = sim_dat[1, "n_race"]
  n_sample = nrow(sim_dat)
  n_hosp = sim_dat$A %>% unique() %>% length()
  n_race = sim_dat$Z %>% unique() %>% length()
  
  EY_Zz_Aa_list <- lapply(c(1:max(sim_dat$n_race)), function(i){
    wide_random_sim_dat %>%
      select(starts_with(paste0("EY_Z",i)))
  })
  
  hospnames <- levels(sim_dat$A)
  
  EY_Aa_Zz_list <- lapply(c(1:max(sim_dat$n_hosp)), function(i){
    wide_random_sim_dat %>%
      select(ends_with(paste0("A",hospnames[i])))
  })
  
  
  
  ProbA_Zz_list <- lapply(c(1:max(sim_dat$n_hosp)), function(i){
    long_random_sim_dat %>%
      select(id,A,Z,paste0("probA",i,"_Zz")) %>% 
      filter(A==hospnames[i]) %>% 
      select(-A) %>% 
      tidyr::pivot_wider(id_cols = c(id),
                         names_from =  c(Z),
                         values_from = paste0("probA",i,"_Zz"), #starts_with(paste0("probA",i))& ends_with("_Zz"),
                         names_glue = paste0("probA",i,"_Z{Z}")) %>%
      select(-id)
    
  })
  
  
  racenames <- levels(sim_dat$Z)
  Zz_ProbA_list <- lapply(c(1:max(sim_dat$n_race)), function(i){
    Zz_ProbA <-  long_random_sim_dat %>% 
      select(id,Z,starts_with(paste0("probA"))& ends_with("_Zz")) %>% 
      distinct(id, Z, .keep_all = TRUE) %>% 
      filter(Z==racenames[i]) %>% 
      select(-id,-Z) %>% 
      data.frame()
    
    
    colnames(Zz_ProbA) = paste0(colnames(Zz_ProbA),i)
    Zz_ProbA
  })
  
  
  if(race_dep_x==TRUE){
    ## race assignment model: pred_probZ_val
    # race_assign_m <- nnet::multinom(Z ~ X1 + X2, data = sim_dat, maxit = 1000)
    
    # sim_dat <- sim_dat %>%  
    #   mutate(Z = fct_relevel(Z, sim_dat$Z %>% as.numeric() %>% max() %>% as.character))
    # 
    # race_assign_m <-  multinom_reg() %>% 
    #   fit(Z ~ X1 +X2 , data = sim_dat)  
    # 
    
    
    pred_probZ_val <- predict(race_assign_m, sim_dat, type = "prob") %>% data.frame()
    colnames(pred_probZ_val) <- paste0("pred_probZ", c(1:ncol(pred_probZ_val)))
    
  }else{
    Z_proportion <- sim_dat %>%
      group_by(Z) %>%
      summarise(Z_proportion = n() / nrow(.))
    
    # n_race = sim_dat$Z %>% unique() %>% length()
    
    pred_probZ_val <- replicate(n = nrow(sim_dat),
                                Z_proportion$Z_proportion,
                                simplify = TRUE) %>% t() %>% data.frame() %>%
      rlang::set_names( paste0("probZ",c(1:n_race)))
    
    
  }
  
  ## the marginal prob of A
  ProbA_x <- do.call(cbind, lapply(ProbA_Zz_list, function(x) {
    rowSums(x * pred_probZ_val)
  }))
  
  
  if(outcome_type=="binary"){
    var_decomp_dat <- seer_var_decomp_f( 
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
    var_decomp_dat <- seer_var_decomp_f( 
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
    bayes_estimation = bayes_estimation
    # treat_dep_Z = sim_dat[1,"treat_dep_Z"]
  )
  res <- c(var_decomp_dat, var_decomp_dat_prop,params_vec)
  
  return(res)
  
  
}