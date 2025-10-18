
#' 
#'
#' @param pop_dat population dataset
#' @param treat_coef_matrix matrix, true coefficients for the treatment assignment model
#' @param outcome_coef_vec vector, true coefficients of the outcome model
#' @param outcome_type character, the outcome type "binary" or "cont"
#' @param alter logic, default= FALSE, whether perform alternative decompostion to get the direct and indirect effects
#'
#' @returns
#' @export
#'
#' @examples
#' 
## 2025-06-26 I added a new parameter when alter(native) = FALSE, it will return the first decomp results
## when alter = TRUE, it will return the second decomposition (see overleaf olli notes 20250528)

pop_var_decomp_f1 <- function(pop_dat, ## dataframe, population data
                              treat_coef_matrix,
                              outcome_coef_vec,
                              outcome_type = "binary",
                              alter =FALSE
                              
                              ## params in the outcome model, the pop dat is not sufficient for calculating true variance decomposition. we also need to provide the params in the outcome model, why we need this for true variance decomposition calculation - - we need to calculate the expected value of outcome under different combinations of A and Z,(A Z are random variables, so do not fix A and Z)
){
  
  
  pop_dat$id <- c(1:nrow(pop_dat))
  
  n_sample <- pop_dat %>% nrow()
  n_race <- pop_dat[1,"n_race"]
  n_hosp <- pop_dat[1,"n_hosp"]
  
  ## unique Z and A combinations
  Z_A_combinations <- tidyr::crossing(Z = as.factor(pop_dat$Z),
                                      A = as.factor(pop_dat$A))
  
  
  ## since Z and A are random variables, we should assign all possible values of Z and A to every patient
  long_random_pop_dat <- rbindlist(replicate(nrow(Z_A_combinations),
                                             pop_dat, simplify = FALSE)) ## library(data.table)
  
  ## here, we generated Z= z, and A = a different combinations
  random_Z_A_dat <- rbindlist(replicate(nrow(pop_dat), 
                                        Z_A_combinations,
                                        simplify = FALSE))%>%
    rename(Zz = Z,
           Aa = A) %>% 
    arrange(Zz,Aa)
  
  ## the pop_dat that contains the potential outcome
  long_random_pop_dat <- cbind(long_random_pop_dat,random_Z_A_dat)
  
  
  ## use lm to get the design matrix
  fake_m <- lm(true_Y_cont~X1+X2+Aa*Zz,data = long_random_pop_dat)
  
  fake_trt_m <- lm(true_Y_cont ~ X1+X2+Zz,data = long_random_pop_dat)
  
  outcome_design_matrix <- model.matrix(fake_m)
  
  treat_design_matrix <- model.matrix(fake_trt_m)
  
  treat_design_matrix <- treat_design_matrix[,-1] %>%  ## remove the intercept
    data.frame() %>%
    mutate(intercept =1) %>%  ## add back the intercept
    select(intercept,everything()) %>%
    as.matrix()
  
  logit_val <- treat_design_matrix %*% treat_coef_matrix ## columns are the logit values
  
  ## expit to get the probabilities exp(z)/(1+ sum over(exp2))CHL5210 Lecture 7 slide 30
  exp_val <- apply(logit_val,2,exp)
  denominator <-  1+ apply(exp_val,1,sum)
  
  ## the treatmenet probabilities under potential outcome framework
  probA_val_Zz <- (exp_val/ denominator) %>% data.frame()
  
  ## add the reference categroy probability
  probA_val_Zz$probA_val_Zz_refgroup <- 1/denominator
  
  probA_val_Zz <- probA_val_Zz %>% 
    select(ends_with("refgroup"),everything())
  
  probA_val_Zz <- probA_val_Zz %>%
    rlang::set_names( paste0("probA",c(1:n_hosp),"_Zz"))
  
  
  
  random_Y_linear <- as.vector(outcome_design_matrix %*% outcome_coef_vec)
  ## binary probability
  random_Y_prob <-as.vector( exp(random_Y_linear)/(1+exp(random_Y_linear)) )
  
  
  long_random_pop_dat <- long_random_pop_dat %>%
    mutate(random_Y_linear = random_Y_linear,
           random_Y_prob = random_Y_prob
    )
  
  long_random_pop_dat <- cbind(long_random_pop_dat,probA_val_Zz)
  
  if(outcome_type=="binary"){
    wide_random_pop_dat <- long_random_pop_dat %>%
      tidyr::pivot_wider(id_cols = c(id),
                         names_from =  c(Zz,Aa),
                         values_from = random_Y_prob,
                         names_glue = "EY_Z{Zz}_A{Aa}")
  }else if(outcome_type == "cont"){
    wide_random_pop_dat <- long_random_pop_dat %>%
      tidyr::pivot_wider(id_cols = c(id),
                         names_from =  c(Zz,Aa),
                         values_from = random_Y_linear,
                         names_glue = "EY_Z{Zz}_A{Aa}")
  }
  
  
  
  ProbA_Zz_list <- lapply(c(1:n_hosp), function(i){
    long_random_pop_dat %>%
      select(id,Zz,starts_with(paste0("probA",i))& ends_with("_Zz")) %>% 
      unique() %>% 
      tidyr::pivot_wider(id_cols = c(id),
                         names_from =  c(Zz),
                         values_from =  paste0("probA",i,"_Zz"),#starts_with(paste0("probA",i))& ends_with("_Zz"),
                         names_glue = paste0("probA",i,"_Z{Zz}")) %>% 
      select(-id)
    
  })
  
  Zz_ProbA_list <- lapply(c(1:n_race), function(i){
    Zz_ProbA <-  long_random_pop_dat %>% 
      select(id,Zz,starts_with(paste0("probA"))& ends_with("_Zz")) %>%
      unique() %>% 
      filter(Zz==as.character(i)) %>% 
      select(-id,-Zz) %>% 
      data.frame()
    colnames(Zz_ProbA) = paste0(colnames(Zz_ProbA),i)
    Zz_ProbA
  })
  
  
  
  
  
  wide_random_pop_dat %>% head() %>% datatable()
  
  
  
  EY_Zz_Aa_list <- lapply(c(1:n_race), function(i){
    wide_random_pop_dat %>%
      select(starts_with(paste0("EY_Z",i)))
  })
  
  
  dat_X <- pop_dat %>% select(starts_with("X"))
  dat_A_Z <- pop_dat %>% select("A","Z")
  
  # probA_val <- pop_dat[,c("probA1","probA2","probA3")] %>% as.matrix()
  
  probA_val <- pop_dat %>% select(starts_with("probA")) %>% as.matrix()
  
  # probZ_val <- pop_dat$probZ_val
  
  probZ_val <- pop_dat %>% select(starts_with("probZ")) %>% as.matrix()
  
  # mu_Z_x <- lapply(EY_Zz_Aa_list,function(x){
  #   rowSums(x*probA_val)
  # }) %>% bind_cols() ## new name message
  
  ## so I used do.call 
  # mu_Z_x <- do.call(cbind, lapply(EY_Zz_Aa_list, function(x) {
  #   rowSums(x * probA_val)
  # }))
  
  
  
  probZ_matrix <- probZ_val
  
  probZ_matrix %>% head() %>% datatable()
  
  ## the marginal prob of A
  ProbA_x <- do.call(cbind, lapply(ProbA_Zz_list, function(x) {
    rowSums(x * probZ_matrix)
  }))
  
  ## 2025-02-02 udpate 
  
  ## 1. race effect-----
  mu_Z_x <- do.call(cbind, lapply(c(1:length(EY_Zz_Aa_list)), function(i) {
    rowSums(EY_Zz_Aa_list[[i]] * Zz_ProbA_list[[i]])
  }))
  
  
  E_mu_Z_x <- rowSums(mu_Z_x*probZ_matrix)
  
  var_race <- rowSums(((mu_Z_x - E_mu_Z_x)^2)*probZ_matrix)
  
  if(alter){
    ## 1.1 direct effect-----
    E_mustar_Z_x_matrix <- NULL
    mustar_Z_x2 <- NULL
    
    for(first_z in c(1:n_race)){
      
      index_EY_Zz_Aa_list_rep <- rep(EY_Zz_Aa_list[first_z],n_race-1) ## index outcome model
      
      ref_Zz_ProbA_list <- Zz_ProbA_list[-first_z]
      
      index_Zz_ProbA_list <- Zz_ProbA_list[[first_z]]
      index_EY_Zz_Aa_list <- EY_Zz_Aa_list[[first_z]]
      index_mu_Z_x <- rowSums(index_EY_Zz_Aa_list*index_Zz_ProbA_list)
      
      index_probZ_matrix <- probZ_matrix[,first_z]
      
      # tmp <- lapply(c(1:length(Zz_ProbA_list)), function(i){
      #   rowSums(EY_Zz_Aa_list[[i]]*Zz_ProbA_list[[i]])
      #   
      # })
      
      ## index mu*prob
      index_mu_times_probZ <- index_mu_Z_x*index_probZ_matrix
      
      ref_probZ_matrix <- probZ_matrix[,-first_z]
      
      ## mu(a,b)
      set1 <- c(first_z)
      set2 <- c(1:n_race)[-first_z]
      
      mustar_Z_x <- do.call(cbind, lapply(c(1:length(index_EY_Zz_Aa_list_rep)), function(i) {
        rowSums(index_EY_Zz_Aa_list_rep[[i]] * ref_Zz_ProbA_list[[i]])
      }))
      mustar_Z_x1 <- cbind(mustar_Z_x,index_mu_Z_x)
      colnames(mustar_Z_x1) <- paste0("mu_",first_z,"_",c(set2,first_z))
      
      mustar_Z_x2 <- cbind(mustar_Z_x2,mustar_Z_x1)
      
    }
    
    
    mustar_Z_x2 <- as.data.frame(mustar_Z_x2)
    mustar_Z_x3 <-   lapply(c(1:n_race), function(i){
      mustar_Z_x2 %>% select(ends_with(as.character(i)))
    })
    
    E_mustar_Z_x_list <-  lapply(c(1:length(mustar_Z_x3)), function(i){
      rowSums(mustar_Z_x3[[i]]*probZ_matrix)
    }) 
    
    mu_Z_x <- lapply(c(1:length(EY_Zz_Aa_list)), function(i){
      rowSums(EY_Zz_Aa_list[[i]]*Zz_ProbA_list[[i]])
    })
    
    mu_diff_first <-  lapply(c(1:length(mu_Z_x)), function(i){
      
      mu_Z_x[[i]] - E_mustar_Z_x_list[[i]]
    })%>% bind_cols()
    
    
    
    mu_diff_first_square <-  lapply(c(1:length(mu_Z_x)), function(i){
      
      (mu_Z_x[[i]] - E_mustar_Z_x_list[[i]])^2
    }) %>% bind_cols()
    
    
    
    
    var_direct <- rowSums(mu_diff_first_square*probZ_matrix)
    
    
    #var_direct <- rowSums(mu_diff_first^2*probZ_matrix)
    
    
    E_mustarstar_Z_x_matrix <- rowSums(bind_cols(mu_Z_x)*probZ_matrix) %>% data.frame()
    
    E_mustar_Z_x_matrix <- E_mustar_Z_x_list %>% bind_cols() %>% as.matrix()
    
    # mu_diff_second <- E_mustar_Z_x_matrix - E_mustarstar_Z_x_matrix
    
    mu_diff_second <-  apply(E_mustar_Z_x_matrix,2,function(x){
      x - E_mustarstar_Z_x_matrix
    }) %>% bind_cols()
    
    ## 1.2 indirect effect----
    var_indirect <- rowSums(mu_diff_second^2*probZ_matrix)
    
    
    var_Z_cov <- rowSums(2*mu_diff_first*mu_diff_second*probZ_matrix)
    
    
   
  }else{
  ## 1.1 indirect effect-----
  E_mustar_Z_x_matrix <- NULL
  for(first_z in c(1:n_race)){
    
    index_EY_Zz_Aa_list_rep <- rep(EY_Zz_Aa_list[first_z],n_race-1) ## index outcome model
    
    ref_Zz_ProbA_list <- Zz_ProbA_list[-first_z]
    
    index_Zz_ProbA_list <- Zz_ProbA_list[[first_z]]
    index_EY_Zz_Aa_list <- EY_Zz_Aa_list[[first_z]]
    
    index_mu_Z_x <- rowSums(index_EY_Zz_Aa_list*index_Zz_ProbA_list)
    
    index_probZ_matrix <- probZ_matrix[,first_z]
    
    ## index mu*prob
    index_mu_times_probZ <- index_mu_Z_x*index_probZ_matrix
    
    ref_probZ_matrix <- probZ_matrix[,-first_z]
    
    mustar_Z_x <- do.call(cbind, lapply(c(1:length(index_EY_Zz_Aa_list_rep)), function(i) {
      rowSums(index_EY_Zz_Aa_list_rep[[i]] * ref_Zz_ProbA_list[[i]])
    }))
    
    ## ref mu*prob
    E_mustar_Z_x <- rowSums(mustar_Z_x*ref_probZ_matrix)
    
    E_mustar_Z_x <- E_mustar_Z_x + index_mu_times_probZ
    
    E_mustar_Z_x_matrix <- cbind(E_mustar_Z_x_matrix,E_mustar_Z_x)
  }
  
  
  mu_diff_first <- mu_Z_x - E_mustar_Z_x_matrix
  
  var_indirect <- rowSums(mu_diff_first^2*probZ_matrix)
  
  
  E_mustarstar_Z_x_matrix <- rowSums(mu_Z_x*probZ_matrix)
  
  mu_diff_second <- E_mustar_Z_x_matrix - E_mustarstar_Z_x_matrix
  
  ## 1.2 direct effect----
  var_direct <- rowSums(mu_diff_second^2*probZ_matrix)
  
  
  var_Z_cov <- rowSums(2*mu_diff_first*mu_diff_second*probZ_matrix)
  }
  
  
  rhs_Z_sum <- var_indirect + var_direct + var_Z_cov
  
  var_race_summary <- data.frame(rhs_Z_sum,var_indirect, var_direct , var_Z_cov)
  
  
  
  
  
  
  ## 2. the effect modification-----
  
  n_hosp <- pop_dat[1,"n_hosp"]
  
  EY_Aa_Zz_dat <- lapply(c(1:n_hosp), function(i){
    wide_random_pop_dat %>%
      select(ends_with(paste0("A",i)))
  })
  
  ## outer list length of n_hosp;
  ## within each list, inner list length of n_race
  summary(EY_Aa_Zz_dat)
  
  
  length(EY_Aa_Zz_dat)==n_hosp
  
  ## (EY(a)|Z,x) - mu(Z,x)
  ## (E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x))
  em_inner_first <- lapply(EY_Aa_Zz_dat, function(x){
    x-mu_Z_x
  })
  summary(em_inner_first)
  
  # \sum_z (E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x) )P(Z = z \mid \boldsymbol x)
  em_inner_second <- do.call(cbind, lapply(em_inner_first, function(x){
    rowSums(x*probZ_matrix)
  })) %>% data.frame
  
  ## [(E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x))  - \sum_z (E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x) )P(Z = z \mid \boldsymbol x)]
  em_inner <- lapply(1:n_hosp, function(i){
    em_inner_second_i <- replicate(n= n_race, em_inner_second[,i],simplify = TRUE)
    em_inner_first[[i]] - em_inner_second_i
  })
  
  ## V_{Z\mid \boldsymbol x} \left[E(Y(a) \mid Z, \boldsymbol x)  - \mu(Z, \boldsymbol x) \right]
  em_condit_var <- do.call(cbind,lapply(em_inner, function(x)
    rowSums(x^2*probZ_matrix)
  ) )
  
  em_condit_var %>% head() %>% datatable()
  
  
  
  ## so I used do.call 
  
  var_em <- rowSums(em_condit_var*ProbA_x)
  
  ## 3. the hospital effect ------
  
  ## already calculated the inner term in effect modification variance
  hosp_inner <- (em_inner_second)^2
  
  
  var_hosp <- rowSums(hosp_inner*ProbA_x)
  
  ## 4. the selection----
  
  ## sum over Z P(A|Z,x) = ProbA_x
  
  
  cor_inner_product <- lapply(c(1:length(em_inner_first)),function(i){
    em_inner_first[[i]]^2*ProbA_Zz_list[[i]]
  })
  
  expect_cor_inner_product <- lapply(cor_inner_product,function(i){
    rowSums(i*probZ_matrix)
  })
  
  expect_cor_inner_product <- do.call(cbind, lapply(cor_inner_product, function(x) {
    rowSums(x * probZ_matrix)
  }))
  
  cor_first_term <- rowSums(expect_cor_inner_product)## not sure
  
  ## covariance second term
  
  cor_E_part1 <- do.call(cbind, lapply(em_inner_first, function(x) {
    rowSums(x^2*probZ_matrix) 
  }))
  
  
  cor_E_part2 <- ProbA_x
  cor_second_inner <- cor_E_part1 *cor_E_part2
  
  cor_second_term <- rowSums(cor_second_inner)## not sure
  
  var_cor <- cor_first_term - cor_second_term
  
  
  ## 5. residual----
  if(outcome_type=="binary"){
    resid_inner <- do.call(cbind, lapply(EY_Aa_Zz_dat, function(x){
      rowSums(x*(1-x)*Zz_ProbA_list)
    })) 
    
    resid_inner <- do.call(cbind, lapply(c(1:length(EY_Zz_Aa_list)), function(i){
      rowSums(EY_Zz_Aa_list[[i]]*(1-EY_Zz_Aa_list[[i]])*Zz_ProbA_list[[i]])
    })) 
    
    var_resid <- rowSums(resid_inner*probZ_matrix)
    
  }else if(outcome_type=="cont"){
    
    resid_val <-   pop_dat$true_Y_cont - pop_dat$true_Y_linear
    var_resid <- resid_val %>% var()
    
    ## or calculate munually: 
    # var_resid <- sum((resid_val - mean(resid_val))^2)*(1/(nrow(pop_dat)-1))
    
    ## regardless of the covariates, the residual variance is the same for everyone list of 3, each element is a dataframe with n_hosp columns
    
    ## other way to calculate the residual variance
    #   resid_dat <- matrix(var_resid,ncol=n_hosp,nrow = n_sample) %>% data.frame()
    #   
    #  resid_list <-  replicate(n_race, resid_dat, simplify = FALSE)
    # resid_inner <- do.call(cbind, lapply(c(1:length(EY_Zz_Aa_list)), function(i){
    #     rowSums(resid_list[[i]]*Zz_ProbA_list[[i]])
    #   })) 
    #   
    #   var_resid <- rowSums(resid_inner*probZ_matrix)
    
    
  }
  
  
  ### tot here refer to the explained variance (V_{(A,Z)\mid \boldsymbol x}[E(Y(A)\mid A, Z,\boldsymbol x)])
  #### \sum_z[E(Y(A)\mid A, Z,\boldsymbol x)]P(Z = z \mid \boldsymbol x)
  
  tot_inner_second <- 
    do.call(cbind, lapply(c(1:length(EY_Zz_Aa_list)),function(i){
      rowSums( EY_Zz_Aa_list[[i]]*Zz_ProbA_list[[i]])
    }) )
  
  
  
  ## take average over A
  #### \sum_a \sum_z[E(Y(A)\mid A, Z,\boldsymbol x)]P(Z = z \mid \boldsymbol x)P(A=a\mid \boldsymbol{x})
  
  tot_inner_second_avg <- rowSums(tot_inner_second*probZ_matrix)
  
  
  ### \sum_z \left\{E(Y(A)\mid A, Z,\boldsymbol x) - \sum_a \sum_z[E(Y(A)\mid A, Z,\boldsymbol x)]P(Z = z \mid \boldsymbol x)P(A=a\mid \boldsymbol{x})\right\}^2 P(Z = z \mid \boldsymbol x)
  
  tot_outer_z <- 
    do.call(cbind, lapply(c(1:length(EY_Zz_Aa_list)),function(i){
      rowSums(
        (EY_Zz_Aa_list[[i]]- tot_inner_second_avg)^2*Zz_ProbA_list[[i]]
      )
    }) )
  
  var_explained <- rowSums(tot_outer_z *probZ_matrix)
  
  var_total <- var_explained + var_resid
  
  
  var_decomp <- var_race + var_em + var_hosp + var_resid +var_cor
  
  
  true_var_decomp_dat <- cbind(var_total,var_decomp,var_race ,var_em,var_hosp,var_cor,var_resid)
  
  
  true_var_decomp_dat %>% head() %>% datatable()
  
  
  
  true_var_decomp_res <-  apply(true_var_decomp_dat,2,mean)
  
  true_var_decomp_res
  
  true_var_decomp_res/true_var_decomp_res[[1]]
  
  avg_var_decomp <- apply(true_var_decomp_dat,2,mean)
  
  # var_covariate <- mean((E_mu_Z_x - mean(E_mu_Z_x))^2)
  
  var_covariate <- var(E_mu_Z_x)# sum((E_mu_Z_x - mean(E_mu_Z_x))^2)/(1/(nrow(pop_dat)-1))
  
  ## calculate lhs
  if(outcome_type == "binary"){
    out_numeric <- as.numeric(pop_dat$true_Y_bin)
    var_margin_lhs <- mean((out_numeric- mean(out_numeric))^2)
  }else{
    out_numeric <- as.numeric(pop_dat$true_Y_cont)
    var_margin_lhs <- mean((out_numeric- mean(out_numeric))^2)
  }
  
  
  
  var_margin <- avg_var_decomp["var_decomp"] + var_covariate
  
  var_res <- c(var_margin_lhs,var_margin,avg_var_decomp,var_covariate )
  
 
  
  
  names(var_res) <- c("var_margin_lhs","var_margin", "var_explained_unexplained", ##var_decomp_left = var_explain + var_resid
                      "var_decomp_sum",
                      "var_race","var_em","var_hosp","var_cor","var_resid","var_covariate")
  
  var_race_mediation <- apply(var_race_summary,2,mean)

  
  res <- c(var_res,var_race_mediation)
  res
}


##alternative decomposition--------

# 
# alter_true_pop_hosp5_decomp_binary <-  pop_var_decomp_f1(pop_dat = pop_list[["hosp5"]], ## dataframe, population data
#                                                    outcome_coef_vec = pop_params_list[["hosp5"]]$outcome_coef_vec,
#                                                    treat_coef_matrix = pop_params_list[["hosp5"]]$treat_coef_matrix,
#                                                    outcome_type = "binary",
#                                                    alter = TRUE
# )
# 
# 
# alter_true_pop_hosp5_decomp_cont <-  pop_var_decomp_f1(pop_dat = pop_list[["hosp5"]], ## dataframe, population data
#                                                  outcome_coef_vec = pop_params_list[["hosp5"]]$outcome_coef_vec,
#                                                  treat_coef_matrix = pop_params_list[["hosp5"]]$treat_coef_matrix,
#                                                  outcome_type = "cont",
#                                                  alter = TRUE
# )
# 
# 
# 
# 
# 
# 
# 
# alter_true_pop_hosp10_decomp_binary <-  pop_var_decomp_f1(pop_dat = pop_list[["hosp10"]], ## dataframe, population data
#                                                     outcome_coef_vec = pop_params_list[["hosp10"]]$outcome_coef_vec,
#                                                     treat_coef_matrix = pop_params_list[["hosp10"]]$treat_coef_matrix,
#                                                     outcome_type = "binary",
#                                                     alter = TRUE
# )
# 
# alter_true_pop_hosp10_decomp_cont <-  pop_var_decomp_f1(pop_dat = pop_list[["hosp10"]], ## dataframe, population data
#                                                   outcome_coef_vec = pop_params_list[["hosp10"]]$outcome_coef_vec,
#                                                   treat_coef_matrix = pop_params_list[["hosp10"]]$treat_coef_matrix,
#                                                   outcome_type = "cont",
#                                                   alter = TRUE
# )
# 
# 
# 
# 
# 
# 
# 
