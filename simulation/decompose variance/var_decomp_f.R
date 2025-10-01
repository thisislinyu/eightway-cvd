## variance decomposition function (when outcome, assignment probs are known)
### 2024_12_11 update, added the variance component due to X
### 2025_01_30 update, add Y_Zz_Aa_list argument for cont outcome decomposition
### 2025_02_06 update, add Y_Zz_Aa_list argument for cont outcome decomposition
### 2025-02-13 update, the treatment model update, calculate the correlation/selection term in the decomposition
### 2025-02-27 update, revise the covariates variance
### 2025-06-12 update, further decompose the var_race into indirect+ direct +2*Cov

#' variance decomposition
#'
#' @param EY_Zz_Aa_list potential outcome values, a list of length Z
#' @param EY_Aa_Zz_list potential outcome values, a list of length A
#' @param ProbA_Zz_list potential outcome of treatment prob
#' @param Zz_ProbA_list potential outcome of treatment prob
#' @param ProbA_x marginal probability of A
#' @param pred_probZ_val the probability of Z
#' @param outcome_type 
#' @param resid_val variance of residual for continuous outcome
#'
#' @returns
#' @export
#'
#' @examples
var_decomp_f <- function( EY_Zz_Aa_list,
                          EY_Aa_Zz_list,
                          ProbA_Zz_list,
                          Zz_ProbA_list,
                          ProbA_x,
                          pred_probZ_val,
                          outcome_type="binary",
                          resid_val = NULL ## variance of residual for continuous outcome
){
  #library(nnet)
  # library(dplyr)
  ## var race
  
  
  mu_Z_x <- do.call(cbind, lapply(c(1:length(EY_Zz_Aa_list)), function(i) {
    rowSums(EY_Zz_Aa_list[[i]] * Zz_ProbA_list[[i]])
  }))
  
  
  E_mu_Z_x <- rowSums(mu_Z_x*pred_probZ_val)
  
  var_race <- rowSums(((mu_Z_x - E_mu_Z_x)^2)*pred_probZ_val)
  
  ### indirect effect
  E_mustar_Z_x_matrix <- NULL
  for(first_z in c(1:length(EY_Zz_Aa_list))){
    
    index_EY_Zz_Aa_list_rep <- rep(EY_Zz_Aa_list[first_z],length(EY_Zz_Aa_list)-1) ## index outcome model
    
    ref_Zz_ProbA_list <- Zz_ProbA_list[-first_z]
    
    index_Zz_ProbA_list <- Zz_ProbA_list[[first_z]]
    index_EY_Zz_Aa_list <- EY_Zz_Aa_list[[first_z]]
    
    index_mu_Z_x <- rowSums(index_EY_Zz_Aa_list*index_Zz_ProbA_list)
    
    index_probZ_matrix <- pred_probZ_val[,first_z]
    
    ## index mu*prob
    index_mu_times_probZ <- index_mu_Z_x*index_probZ_matrix
    
    ref_probZ_matrix <- pred_probZ_val[,-first_z]
    
    mustar_Z_x <- do.call(cbind, lapply(c(1:length(index_EY_Zz_Aa_list_rep)), function(i) {
      rowSums(index_EY_Zz_Aa_list_rep[[i]] * ref_Zz_ProbA_list[[i]])
    }))
    
    ## ref mu*prob
    E_mustar_Z_x <- rowSums(mustar_Z_x*ref_probZ_matrix)
    
    E_mustar_Z_x <- E_mustar_Z_x + index_mu_times_probZ
    
    E_mustar_Z_x_matrix <- cbind(E_mustar_Z_x_matrix,E_mustar_Z_x)
  }
  
  
  mu_diff_first <- mu_Z_x - E_mustar_Z_x_matrix
  
  var_indirect <- rowSums(mu_diff_first^2*pred_probZ_val)
  
  ### direct effect
  
  E_mustarstar_Z_x_matrix <- rowSums(mu_Z_x*pred_probZ_val)
  
  mu_diff_second <- E_mustar_Z_x_matrix - E_mustarstar_Z_x_matrix
  
  
  var_direct <- rowSums(mu_diff_second^2*pred_probZ_val)
  
  
  ### 2cov(indrect*direct)
  
  var_Z_cov <- rowSums(2*mu_diff_first*mu_diff_second*pred_probZ_val)
  
  
  
  rhs_Z_sum <- var_indirect + var_direct + var_Z_cov
  
  
  
  ## var em
  
  ## outer list length of n_hosp;
  ## within each list, inner list length of n_race
  
  
  ## (EY(a)|Z,x) - mu(Z,x)
  ## (E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x))
  em_inner_first <- lapply(EY_Aa_Zz_list, function(x){
    x-mu_Z_x
  })
  
  # \sum_z (E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x) )P(Z=z)
  em_inner_second <- do.call(cbind,lapply(em_inner_first, function(x){
    rowSums(x*pred_probZ_val)
  })) %>% data.frame
  
  ## [(E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x))  - \sum_z (E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x) )P(Z=z)]
  em_inner <- lapply(1:length(EY_Aa_Zz_list), function(i){
    em_inner_second_i <- replicate(n= length(EY_Aa_Zz_list), em_inner_second[,i],simplify = TRUE)
    em_inner_first[[i]] - em_inner_second_i
  })
  
  ## V_{Z\mid \boldsymbol x} \left[E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x) \right]
  em_condit_var <- do.call(cbind,lapply(em_inner, function(x)
    rowSums(x^2*pred_probZ_val)
  ) )
  ## so I used do.call 
  
  var_em <- rowSums(em_condit_var*ProbA_x)
  
  
  ## var hosp
  ## already calculated the inner term in effect modification variance
  hosp_inner <- (em_inner_second)^2
  
  
  var_hosp <- rowSums(hosp_inner*ProbA_x)
  
  ## var cor
  
  ##4. the selection
  
  ## sum over Z P(A|Z,x) = ProbA_x
  
  
  cor_inner_product <- lapply(c(1:length(em_inner_first)),function(i){
    em_inner_first[[i]]^2*ProbA_Zz_list[[i]]
  })
  
  expect_cor_inner_product <- lapply(cor_inner_product,function(i){
    rowSums(i*pred_probZ_val)
  })
  
  expect_cor_inner_product <- do.call(cbind, lapply(cor_inner_product, function(x) {
    rowSums(x * pred_probZ_val)
  }))
  
  cor_first_term <- rowSums(expect_cor_inner_product)## not sure
  
  ## covariance second term
  
  cor_E_part1 <- do.call(cbind, lapply(em_inner_first, function(x) {
    rowSums(x^2*pred_probZ_val) 
  }))
  
  
  cor_E_part2 <- ProbA_x
  cor_second_inner <- cor_E_part1 *cor_E_part2
  
  cor_second_term <- rowSums(cor_second_inner)## not sure
  
  var_cor <- cor_first_term - cor_second_term
  
  
  
  ## var resid
  
  ## 5. residual
  if(outcome_type == "binary"){
    
    resid_inner <- do.call(cbind, lapply(c(1:length(EY_Zz_Aa_list)), function(i){
      rowSums(EY_Zz_Aa_list[[i]]*(1-EY_Zz_Aa_list[[i]])*Zz_ProbA_list[[i]])
    })) 
    
    var_resid <- rowSums(resid_inner*pred_probZ_val)
    
  }else if(outcome_type =="cont"){
    
    # var_resid <- mean((resid_val - mean(resid_val))^2)
    # var_resid <- resid_val %>% var()
    var_resid <- resid_val  ## 2025-02-27 update, resid_val refers to variance of residual
    
    
  }
  
  ## var total |x
  
  ### tot here refer to the explained variance (V_{(A,Z)\mid \boldsymbol x}[E(Y(A)\mid A, Z,\boldsymbol x)])
  #### \sum_z[E(Y(A)\mid A, Z,\boldsymbol x)]P(Z = z \mid \boldsymbol x)
  
  tot_inner_second <- 
    do.call(cbind, lapply(c(1:length(EY_Zz_Aa_list)),function(i){
      rowSums( EY_Zz_Aa_list[[i]]*Zz_ProbA_list[[i]])
    }) )
  
  
  
  ## take average over A
  #### \sum_a \sum_z[E(Y(A)\mid A, Z,\boldsymbol x)]P(Z = z \mid \boldsymbol x)P(A=a\mid \boldsymbol{x})
  
  tot_inner_second_avg <- rowSums(tot_inner_second*pred_probZ_val)
  
  
  ### \sum_z \left\{E(Y(A)\mid A, Z,\boldsymbol x) - \sum_a \sum_z[E(Y(A)\mid A, Z,\boldsymbol x)]P(Z = z \mid \boldsymbol x)P(A=a\mid \boldsymbol{x})\right\}^2 P(Z = z \mid \boldsymbol x)
  
  tot_outer_z <- 
    do.call(cbind, lapply(c(1:length(EY_Zz_Aa_list)),function(i){
      rowSums(
        (EY_Zz_Aa_list[[i]]- tot_inner_second_avg)^2*Zz_ProbA_list[[i]]
      )
    }) )
  
  var_explained <- rowSums(tot_outer_z *pred_probZ_val)
  
  var_total <- var_explained + var_resid
  
  
  var_decomp <- var_race + var_em + var_hosp + var_cor + var_resid
  
  true_var_decomp_dat <- cbind(var_total,var_decomp,var_race ,var_em,var_hosp,var_cor, var_resid)
  
  avg_var_decomp <- apply(true_var_decomp_dat,2,mean)
  
  
  
  # var_covariate <- mean((E_mu_Z_x - mean(E_mu_Z_x))^2)
  
  var_covariate <- var(E_mu_Z_x)
  
  var_all <- avg_var_decomp["var_decomp"] + var_covariate
  
  
  rhs_Z_sum <- mean(rhs_Z_sum) 
  var_indirect <- mean(var_indirect)
  var_direct <- mean(var_direct)
  var_Z_cov <- mean(var_Z_cov)
  
  var_res <- c(var_all,avg_var_decomp,var_covariate, 
               rhs_Z_sum ,var_indirect , var_direct , var_Z_cov )
  
  
  names(var_res) <- c("var_margin", "var_explained_unexplained", ##var_decomp_left = var_explain + var_resid
                      "var_decomp_sum",
                      "var_race","var_em","var_hosp","var_cor","var_resid","var_covariate",
                      "rhs_Z_sum","var_indirect","var_direct","var_Z_cov")
  
  return(var_res)
  
}
