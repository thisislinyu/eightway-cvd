## 2025-07-10 udpate treatment model multinomial link function error
boot_CI_re_f2 <- function(work_dat = work_dat,
                          constr_AZ = constr_AZ,
                          big_list = big_list){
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
  # hosp_assign_constr_model_AZ <- vglm(A ~ ., family = multinomial(refLevel = reflevel),
  #                                     data = hosp_model_dat_AZ,constraints =constr_AZ )
  # 
  ## treatment model
  # 2025-07-10 update
  # Error in multinomial(refLevel = reflevel) : 
  #   unused argument (refLevel = reflevel)
  ## treatment model
  hosp_assign_constr_model_AZ <- vglm(A ~ ., family = VGAM::multinomial(),
                                      data = hosp_model_dat_AZ,constraints =constr_AZ )
  
  
  ## race model
  
  race_dat_AZ <- work_dat %>% 
    select(Z,all_of(X_vars))
  
  
  race_assign_m_AZ <- nnet::multinom(Z ~ .,
                                     data = race_dat_AZ,maxit=1000)
  
  ## outcome model
  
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
    true_Y_bin ~ agecont_scale + MAR_STAT1 + yearcont_scale + income3 + stage3 + URBAN+Z + (Z | A),
    family = binomial("logit"),
    data = BRACHY_dat_AZ,
    control = control_settings
  )
  
  
  seer_sim_dat <- work_dat %>% 
    mutate(
      n_sample = nrow(work_dat),
      n_hosp = work_dat$registry %>% unique() %>% length(),
      n_race =work_dat$race %>% unique() %>% length() ) 
  
  
  re_seer_decomp_res <- seer_decomp_f(
    sim_dat = seer_sim_dat,
    effect_type = "re",
    outcome_type ="binary",
    outcome_m = re_seer_outcome_m_AZ,
    hosp_assign_m = hosp_assign_constr_model_AZ,
    race_assign_m = race_assign_m_AZ)
  
  # re_est <- ranef(re_seer_outcome_m)
  # coef_est <- coef(re_seer_outcome_m)
  
  res <- list(c(re_seer_decomp_res,mm_reduced_col,rank))
  
  res
}











