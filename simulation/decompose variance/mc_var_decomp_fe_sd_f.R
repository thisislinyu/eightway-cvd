
#' calculating the standard error for fixed effect model
#'
#' @param sim_dat dataset input
#' @param effect_type outcome model 
#' @param outcome_type outcome type 
#' @param n_inner number of repetitions in the inner loop 
#' @param seed random seed
#'
#' @returns
#' @export
#'
#' @examples
#' 
#' 
## 2025-01-16 update
## 2025-01-15 mc_var_decomp_fe_sd_f for calcualting the sd of estiamtor
## 500 samples one outer loop takes 48.354 sec elapsed

mc_var_decomp_fe_sd_f <- function(sim_dat,
                                  effect_type = "fe", ## fe, re, rf
                                  outcome_type = "binary", # or cont
                                  n_inner = 1000,
                                  seed = NULL
) {
  #library(nnet)
  #library(dplyr)
  ## outcome model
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
  
  if(outcome_type=="binary"){
    outcome_m <- glm(true_Y_bin ~ X1 + X2 + A * Z, family = binomial("logit"), data = sim_dat)
  }else{
    outcome_m <- glm(true_Y_cont ~ X1 + X2 + A * Z, family = gaussian("identity"), data = sim_dat)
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
  
  if( outcome_type=="binary"){
    pred_Ya <- predict(outcome_m, newdata = long_random_sim_dat, type = "response",allow.new.levels = TRUE)
  }else{
    pred_Ya <- predict(outcome_m, newdata = long_random_sim_dat, type = "response",allow.new.levels = TRUE)
    # pred_sim_dat_Y <- predict(outcome_m, newdata = sim_dat, type = "response",allow.new.levels = TRUE)
    # resid_val <- sim_dat$true_Y_cont - pred_sim_dat_Y 
    # resid_val <- outcome_m$residuals
    # resid_df <- outcome_m$df.residual
    #sum(Y− Y_hat)^2/(n−p)
    resid_val <- sum(outcome_m$residuals^2)/outcome_m$df.residual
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
  
  # hosp_assign_m <-  multinom_reg() %>% 
  #   fit(A ~ X1 +X2 + Z, data = sim_dat)  
  
  hosp_assign_m <- nnet::multinom(A ~ X1 + X2 + Z, data = sim_dat, maxit = 1000)
  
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
      ## 2025-08-17: it's better to name it probA1_Zz1 instead of probA1_Z1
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
    race_assign_m <- nnet::multinom(Z ~ X1 + X2, data = sim_dat, maxit = 1000)
    
    # sim_dat <- sim_dat %>%  
    #   mutate(Z = fct_relevel(Z, sim_dat$Z %>% as.numeric() %>% max() %>% as.character))
    # 
    # race_assign_m <-  multinom_reg() %>% 
    #  fit(Z ~ X1 +X2 , data = sim_dat)  
    
    
    
    
    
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
  
  ### inner part
  
  out_coef_est_vec <- coef(outcome_m)
  out_coef_vcov_vec <- vcov(outcome_m)
  inner_out_coef_sample <- MASS::mvrnorm(n = n_inner, 
                                         mu = out_coef_est_vec, 
                                         Sigma = out_coef_vcov_vec) %>% data.frame() %>% t()
  
  
  ###A and Z are potential outcomes, A_origin & Z_origin are original RVs
  long_design_matrix  <- model.matrix(~ X1 + X2 + A*Z, data = long_random_sim_dat)## use *, A:Z will give baseline level
  
  inner_linear_pred <- long_design_matrix %*% inner_out_coef_sample
  
  ### inner repetition of the prediction (1000 cols correspond to 1000 inner rep)
  inner_pred_Ya_prob <- exp(inner_linear_pred)/(1+exp(inner_linear_pred))
  
  inner_pred_Ya_prob_list <- lapply(1: ncol(inner_pred_Ya_prob), function(x) {
    inner_pred_Ya_prob_i <-  inner_pred_Ya_prob[,x] %>% data.frame()
    colnames(inner_pred_Ya_prob_i) <- "random_Y_prob"
    inner_pred_Ya_prob_i
    
  })
  
  ### a list of inner_wid_random_sim_dat 8-9 seconds
  inner_wide_random_sim_dat_list <- lapply(seq_along(inner_pred_Ya_prob_list), function(i) {
    long_random_sim_dat %>%
      mutate(
        random_Y_prob = inner_pred_Ya_prob_list[[i]][, 1]
      ) %>%
      tidyr::pivot_wider(
        id_cols = c(X1, X2, A_origin, Z_origin),
        names_from = c(Z, A),
        values_from = random_Y_prob,
        names_glue = "EY_Z{Z}_A{A}"
      )
  })
  
  inner_EY_Zz_Aa_list <- lapply(inner_wide_random_sim_dat_list, function(dat) {
    lapply(seq_len(max(sim_dat$n_race)), function(i) {
      dat %>%
        select(starts_with(paste0("EY_Z", i)))
    })
  })
  
  inner_EY_Aa_Zz_list <- lapply(inner_wide_random_sim_dat_list, function(dat) {
    lapply(seq_len(max(sim_dat$n_hosp)), function(i) {
      dat %>%
        select(ends_with(paste0("A", i)))
    })
  })
  
  inner_EY_Aa_Zz_list <- lapply(inner_wide_random_sim_dat_list, function(dat) {
    lapply(seq_len(max(sim_dat$n_hosp)), function(i) {
      dat %>%
        select(ends_with(paste0("A", i)))
    })
  })
  
  resid_df <- outcome_m$df.residual
  
  origin_index <- which(long_random_sim_dat$A_origin == long_random_sim_dat$A & 
                          long_random_sim_dat$Z_origin == long_random_sim_dat$Z )
  
  inner_resid_val_list <- lapply(inner_pred_Ya_prob_list,function(dat){
    sum((dat[origin_index,]-sim_dat$true_Y_cont)^2)/resid_df
  })
  
  
  
  
  resid_design_matrix <- model.matrix(~X1+X2+A*Z,data = sim_dat)
  
  # if(outcome_type=="cont"){
  #   lapply(inner_pred_Ya_prob_list,function(dat){
  #    
  
  # sum(resid_val^2)/resid_df 
  
  #   })
  # }
  
  
  hosp_coef_est_vec <- hosp_assign_m %>% coef() %>% data.frame() %>% t() %>% matrix(ncol  = 1) ### c(1st row, nd row, 3rd row)
  hosp_coef_vcov_vec <- vcov(hosp_assign_m)
  inner_hosp_coef_sample <- MASS::mvrnorm(n = n_inner, 
                                          mu = hosp_coef_est_vec, 
                                          Sigma = hosp_coef_vcov_vec) %>% data.frame() %>% t()
  
  inner_hosp_coef_sample_list <- lapply(1: ncol(inner_hosp_coef_sample), function(x) inner_hosp_coef_sample[,x] %>% as.matrix())
  
  hosp_design_matrix <- model.matrix(~ X1 + X2 + Z, data = long_random_sim_dat)
  
  ## n_variables in hospital model
  n_variables_hosp <- hosp_design_matrix %>% ncol()
  
  inner_pred_probA_Zz_list <- lapply(inner_hosp_coef_sample_list, function(coef_sample) {
    linear_i <- do.call(cbind, lapply(1:(n_hosp - 1), function(i) {
      idx <- ((i * n_variables_hosp) - (n_variables_hosp - 1)):(i * n_variables_hosp)
      hosp_design_matrix %*% coef_sample[idx, ]
      
    }))
    
    exp_dat <- exp(linear_i)
    
    inner_probA_not_ref_val <- t(apply(exp_dat, 1, function(x) x / (1 + sum(x))))
    
    # probability of A of the reference level
    inner_probA_ref <- 1 - rowSums(inner_probA_not_ref_val) 
    
    inner_probA <- cbind(inner_probA_ref, inner_probA_not_ref_val) %>% data.frame()
    colnames(inner_probA) <- paste0("pred_probA", c(1:n_hosp))
    inner_probA$Z <- long_random_sim_dat$Z
    inner_probA$id <- long_random_sim_dat$id
    inner_probA
  })
  
  inner_ProbA_Zz_list <- lapply(inner_pred_probA_Zz_list, function(dat) {
    
    lapply(c(1:max(sim_dat$n_hosp)), function(i){
      dat %>%
        # select(id,Z,starts_with(paste0("probA",i))& ends_with("_Zz")) %>% 
        unique() %>% 
        tidyr::pivot_wider(id_cols = c(id),
                           names_from =  c(Z),
                           values_from = paste0("pred_probA",i), #starts_with(paste0("probA",i))& ends_with("_Zz"),
                           names_glue = paste0("probA",i,"_Z{Z}")) %>% 
        ## 2025-08-17: it's better to name it probA1_Zz1 instead of probA1_Z1
        select(-id)
      
    })
    
  })
  
  
  inner_Zz_ProbA_list <- lapply(inner_pred_probA_Zz_list, function(dat) {
    lapply(c(1:max(sim_dat$n_race)), function(i){
      Zz_ProbA <-  dat %>% 
        # select(id,Z,starts_with(paste0("probA"))& ends_with("_Zz")) %>%
        unique() %>% 
        filter(Z==as.character(i)) %>% 
        select(-id,-Z) %>% 
        data.frame()
      #colnames(Zz_ProbA) = paste0(colnames(Zz_ProbA),i)
      Zz_ProbA
    })
  })
  
  ##
  #########inner probZ model
  
  race_coef_est_vec <- race_assign_m %>% coef() %>% data.frame() %>% t() %>% matrix(ncol  = 1) ### c(1st row, nd row, 3rd row)
  race_coef_vcov_vec <- vcov(race_assign_m)
  inner_race_coef_sample <- MASS::mvrnorm(n = n_inner, 
                                          mu = race_coef_est_vec, 
                                          Sigma = race_coef_vcov_vec) %>% data.frame() %>% t()
  
  inner_race_coef_sample_list <- lapply(1: ncol(inner_race_coef_sample), function(x) inner_race_coef_sample[,x] %>% as.matrix())
  
  race_design_matrix <- model.matrix(~ X1 + X2 , data = sim_dat)
  
  ## n_variables in hospital model
  n_variables_race <- race_design_matrix %>% ncol()
  
  inner_pred_probZ_val <- lapply(inner_race_coef_sample_list, function(coef_sample) {
    linear_i <- do.call(cbind, lapply(1:(n_race - 1), function(i) {
      idx <- ((i * n_variables_race) - (n_variables_race - 1)):(i * n_variables_race)
      race_design_matrix %*% coef_sample[idx, ]
      
    }))
    
    exp_dat <- exp(linear_i)
    
    inner_probZ_not_ref_val <- t(apply(exp_dat, 1, function(x) x / (1 + sum(x))))
    
    # probability of A of the reference level
    inner_probZ_ref <- 1 - rowSums(inner_probZ_not_ref_val) 
    
    inner_probZ <- cbind(inner_probZ_ref, inner_probZ_not_ref_val) %>% data.frame()
    colnames(inner_probZ) <- paste0("pred_probZ", c(1:ncol(pred_probZ_val)))
    inner_probZ
  })
  ###### end of inner Z
  
  
  inner_ProbA_x <- lapply(c(1:length(inner_pred_probA_Zz_list)), function(i) {
    
    do.call(cbind,lapply(c(1:max(sim_dat$n_hosp)), function(j){
      rowSums(inner_pred_probA_Zz_list[[i]][[j]]*inner_pred_probZ_val[[i]])
      
    })
    )
    
  })
  
  
  ## end of inner part
  
  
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
  }else{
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
  
  ## this is actually not a list, but a dataframe
  ## of n_inner rows
  if(outcome_type=="binary"){
    inner_var_decomp_dat_list <- lapply(c(1:n_inner), function(i) {
      var_decomp_f(
        
        EY_Zz_Aa_list = inner_EY_Zz_Aa_list[[i]],
        EY_Aa_Zz_list = inner_EY_Aa_Zz_list[[i]],
        ProbA_Zz_list = inner_ProbA_Zz_list[[i]],
        Zz_ProbA_list = inner_Zz_ProbA_list[[i]],
        ProbA_x = inner_ProbA_x[[i]],
        pred_probZ_val = inner_pred_probZ_val[[i]],
        outcome_type="binary",
        resid_val = NULL
        
        ###
        # EY_Zz_Aa_list = inner_EY_Zz_Aa_list[[i]],
        # EY_Aa_Zz_list = inner_EY_Aa_Zz_list[[i]],
        # pred_probA_val = inner_pred_probA_val[[i]],
        # pred_probZ_val = inner_pred_probZ_val[[i]]
      )
    }) %>% bind_rows()
  }else{
    inner_var_decomp_dat_list <- lapply(c(1:n_inner), function(i) {
      var_decomp_f( 
        EY_Zz_Aa_list = inner_EY_Zz_Aa_list[[i]],
        EY_Aa_Zz_list = inner_EY_Aa_Zz_list[[i]],
        ProbA_Zz_list = inner_ProbA_Zz_list[[i]],
        Zz_ProbA_list = inner_Zz_ProbA_list[[i]],
        ProbA_x = inner_ProbA_x[[i]],
        pred_probZ_val = inner_pred_probZ_val[[i]],
        outcome_type="cont",
        resid_val = inner_resid_val_list[[i]]
      )
    }) %>% bind_rows()
    
  }
  
  inner_var_decomp_dat_list_prop <- inner_var_decomp_dat_list/inner_var_decomp_dat_list$var_margin
  
  names(inner_var_decomp_dat_list_prop) <- paste0(names(inner_var_decomp_dat_list),"_prop")
  
  inner_estimator_vals <- cbind(inner_var_decomp_dat_list,inner_var_decomp_dat_list_prop)
  ## outer loop jth sd, the sd estimate of the jth outer replicate
  estimator_se_j <- apply(inner_estimator_vals,2,sd)
  names(estimator_se_j) <- paste0('se_',names(estimator_se_j))
  #estimator_quantile_j <- lapply(inner_estimator_vals, function(x) quantile(x, c(0.025, 0.975),na.rm = TRUE))
  
  # estimator_quantile_j <- lapply(names(inner_estimator_vals), function(name) {
  #   quantile(inner_estimator_vals[[name]], c(0.025, 0.975),na.rm = TRUE)
  # })
  
  # estimator_mean_j <- apply(inner_estimator_vals,2,mean)
  # names(estimator_mean_j) <- paste0('mean_',names(estimator_mean_j))
  
  # names(estimator_quantile_j) <-  paste0('quantile_',names(inner_estimator_vals))
  # estimator_quantile_j <- estimator_quantile_j %>% unlist()
  
  
  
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
  #res <- c(var_decomp_dat, var_decomp_dat_prop,params_vec)
  
  res <- c(var_decomp_dat, var_decomp_dat_prop,estimator_se_j,
           #estimator_mean_j,estimator_quantile_j,
           params_vec)
  
  
  
  # res_list <- list(res,outcome_m)
  return(res)
}
