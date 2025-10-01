###2025-04-10update add xgboost 
boot_CI_re_f1 <- function(work_dat = work_dat,
                          constr_AZ = constr_AZ,
                          big_list = big_list,
                          effect_type=NULL,
                          rf_besttune=NULL, # for random forest hyperparameter
                          xgboost_besttune = NULL
){
  registry_dat_AZ <- work_dat %>% 
    select(A,Z, all_of(X_vars))
  
  levels <- unique(registry_dat_AZ$A)
  reflevel <- levels [1] ## California
  hospnames <- levels(registry_dat_AZ$A)
  
  design_matrix0 <- model.matrix(A~.,data=registry_dat_AZ) 
  
  design_matrix1 <- design_matrix0 %>% data.frame()
  
  design_matrix2 <- design_matrix1[,-1] ## without intercept
  
  hosp_model_dat_AZ <- cbind(registry_dat_AZ %>% select(A),design_matrix2)
  
  ## check the rank of the design matrix
  hosp_assign_unconstr_model <- nnet::multinom(A ~ .,
                                               data = registry_dat_AZ,maxit=1)
  mmm <- model.matrix(hosp_assign_unconstr_model)
  
  m <- length(hospnames)
  n <- nrow(registry_dat_AZ)
  
  idx1 <- model.matrix(agecont_scale~ A, data=registry_dat_AZ)[,-1]
  otherhosp <- hospnames[!(hospnames %in%  reflevel)]
  
  mm <- idx1 ## indicator for registry
  
  for (i in 1:ncol(mmm)) {
    if (i > 1) {
      
      cov_matrix <- matrix(mmm[,i], n, m-1, byrow=FALSE)
      colnames(cov_matrix) <- otherhosp
      
      if(length(big_list[[i]][-1])==m-1 ){ ## if no constraint
        mm_i <-  idx1 * cov_matrix
      }else{ ## if constraint, set covariates in the small registries to be 0
        cov_matrix[, !(colnames(cov_matrix) %in% big_list[[i]][-1])] <- 0 ## constraint set small registries to be zero
        mm_i <-  idx1 * cov_matrix
      }
      
      mm <- cbind(mm,mm_i)
      
    }
  }
  
  non_zero_cols <-which(colSums(abs(mm)) != 0) 
  mm_reduced <- mm[, non_zero_cols]
  mm_reduced_col <-  dim(mm_reduced)[2]
  
  qr_decomp <- qr(mm_reduced)
  
  rank <- qr_decomp$rank
  
  ## treatment model
  hosp_assign_constr_model_AZ <- vglm(A ~ ., family = multinomial(refLevel = reflevel),
                                      data = hosp_model_dat_AZ,constraints =constr_AZ )
  
  
  ## race model
  
  race_dat_AZ <- work_dat %>% 
    select(Z,all_of(X_vars))
  
  
  race_assign_m_AZ <- nnet::multinom(Z ~ .,
                                     data = race_dat_AZ,maxit=1000)
  
  ## outcome model
  seer_sim_dat <- work_dat %>% 
    mutate(
      n_sample = nrow(work_dat),
      n_hosp = work_dat$registry %>% unique() %>% length(),
      n_race =work_dat$race %>% unique() %>% length() ) 
  
  if(effect_type == "re"){
    control_settings <- glmerControl(
      optimizer = "bobyqa",
      optCtrl = list(maxfun = 1e6)  
    )
    
    BRACHY_dat_AZ <- work_dat %>% 
      select(A,
             Z,
             true_Y_bin,
             all_of(X_vars)
      )
    
    re_seer_outcome_m_AZ <- bglmer(
      true_Y_bin ~ agecont_scale + MAR_STAT1 + yearcont_scale + income3 + stage3 +URBAN+ Z + (Z | A),
      family = binomial("logit"),
      data = BRACHY_dat_AZ,
      control = control_settings
    )
    
    seer_decomp_res <- seer_decomp_f(
      sim_dat = seer_sim_dat,
      effect_type = "re",
      outcome_type ="binary",
      outcome_m = re_seer_outcome_m_AZ,
      hosp_assign_m = hosp_assign_constr_model_AZ,
      race_assign_m = race_assign_m_AZ)
  }else if(effect_type == "rf"){
    nonparam_formula <- as.formula( true_Y_bin ~ agecont_scale +MAR_STAT1+ yearcont_scale
                                    +income3 + stage3 +URBAN+A+Z)
    # rf_seer_tune_res <- readRDS(here("model","rf_seer_tune_res.rds"))
    # 
    # rf_besttune <- rf_seer_tune_res[[1]]$bestTune
    
    seer_decomp_res <- seer_decomp_f(sim_dat = seer_sim_dat,
                                     effect_type = "rf",
                                     outcome_type ="binary",
                                     outcome_m = NULL, ## plug in the parametric model
                                     outcome_formula = nonparam_formula, ## or plug in the nonparam formula
                                     hosp_assign_m = hosp_assign_constr_model_AZ,
                                     race_assign_m = race_assign_m_AZ,
                                     min_nodes = rf_besttune$min.node.size,
                                     mtry = rf_besttune$mtry,
                                     splitrule =  rf_besttune$splitrule,# c("extratrees", "hellinger"),#gini "variance"(for cont outcome)
                                     n_trees = 500,
                                     seed = 1017
                                     
    )
  }else if(effect_type == "xgboost"){
    nonparam_formula <- as.formula( true_Y_bin ~ agecont_scale +MAR_STAT1+ yearcont_scale
                                    +income3 + stage3 +URBAN+A+Z)
    
    seer_decomp_res <- seer_decomp_f(
      sim_dat = seer_sim_dat,
      effect_type = "xgboost",
      outcome_type ="binary",
      outcome_m = NULL, ## plug in the parametric model
      outcome_formula = nonparam_formula, ## or plug in the nonparam formula
      covariate_vars = c("agecont_scale" , "MAR_STAT1" , "yearcont_scale" , "income3" , 
                         "stage3" , "URBAN","A" , "Z"),
      hosp_assign_m = hosp_assign_constr_model_AZ,
      race_assign_m = race_assign_m_AZ,
      nrounds = xgboost_besttune$nrounds,
      max_depth =xgboost_besttune$max_depth,
      eta = xgboost_besttune$eta,
      gamma = xgboost_besttune$gamma,
      colsample_bytree = xgboost_besttune$colsample_bytree,
      min_child_weight = xgboost_besttune$min_child_weight,
      subsample = xgboost_besttune$subsample,
      seed = 1017
      
    )
  }
  
  
  
  
  
  
  
  
  
  # re_est <- ranef(re_seer_outcome_m)
  # coef_est <- coef(re_seer_outcome_m)
  
  res <- list(c(seer_decomp_res,mm_reduced_col,rank))
  
  res
}


