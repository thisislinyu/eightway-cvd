
#' 1.1 generate simulated datasets
#'
#' @param n_sample numeric, number of samples
#' @param n_hosp  numeric, number of categories of the treatment/hospitals
#' @param n_race  numeric, number of categories of the socio-demographic factor
#' @param treat_coef_matrix matrix, true coefficients for the treatment assignment model
#' @param treat_dep_Z logic, whether A is dependent on Z
#' @param probZ 
#' @param race_coef_matrix matrix, true coefficients for the socio-demographic factor treatment assignment model 
#' @param outcome_coef_vec vector, true coefficients of the outcome model
#' @param outcome_type character, the outcome type "binary" or "cont"
#' @param a the location parameter of X1
#' @param b the scale parameter of X1
#' @param p the parameter of. X2
#' @param seed random seed
#'
#' @returns dataframe, simulated data
#' @export
#'
#' @examples
#' 

disparity_sim_f1 <-function(
    ##1. samples
  n_sample, ## sample size
  n_hosp, ## number of hospitals
  n_race, ## number of socio-demographic categories
  ## The cofounding data
  # dat_X,
  ## the treatment data
  ### hosp assignment model coefs
  treat_coef_matrix,
  treat_dep_Z = FALSE,
  ## the race data
  probZ = NULL,
  # Z_dep_X = FALSE,
  race_coef_matrix = NULL,
  ### outcome model
  outcome_coef_vec,
  outcome_type ="binary",
  a = 0,
  b = 1,
  p = 0.5,
  seed=1017
){
  set.seed(seed)
  n_sample <- n_sample
  n_hosp <- n_hosp
  n_race <- n_race
  a <- a
  b <- b 
  p <- p
  
  X1 <- rnorm(n_sample,mean = a,sd = b)
  X2 <- rbinom(n_sample, size = 1, prob = p)
  
  dat_X <- data.frame(X1 = X1,
                      X2 = X2 %>% as.factor())
  
  
  race_design_matrix <- model.matrix(~., data = dat_X)
  
  race_design_matrix <- race_design_matrix[,-1] %>%  ## remove the intercept
    data.frame() %>%
    mutate(intercept =1) %>%  ## add back the intercept
    select(intercept,everything()) %>%
    as.matrix()
  
  
  if(!is.null(race_coef_matrix)){
    
    ## check if we have the correct dimension
    row_check <- dim(race_coef_matrix)[1] == ncol(race_design_matrix)
    
    ## cols
    col_check <- dim(race_coef_matrix)[2] ==n_race - 1
    
    if(row_check!=TRUE | col_check!=TRUE){
      print("please check the dim of coef matrix of race. assign. model")
    }
    
    logit_val_Z <- race_design_matrix %*% race_coef_matrix ## columns are the logit values
    
    ## expit to get the probabilities exp(z)/(1+ sum over(exp2))CHL5210 Lecture 7 slide 30
    exp_val_Z <- apply(logit_val_Z,2,exp)
    denominator_Z <-  1+ apply(exp_val_Z,1,sum)
    probZ_val <- (exp_val_Z/ denominator_Z) %>% data.frame()
    
    ## add the reference categroy probability
    probZ_val$probZ_val_refgroup <- 1/denominator_Z
    
    probZ_val <- probZ_val %>% select(ends_with("refgroup"),everything())
    
    probZ_val <- probZ_val %>%
      rlang::set_names( paste0("probZ",c(1:n_race)))
    
    ## the actual race assignment based on model
    Z <- apply(probZ_val, 1, rmultinom,n=1,size=1) %>%
      apply(.,2,which.max)
  }else{
    ## the actual race assignment based on true probZ
    Z <- rmultinom(n_sample,size=1,prob = probZ) %>%
      apply(.,2,which.max)
    probZ_val <- replicate(n = n_sample, probZ,simplify = TRUE) %>% t() %>% data.frame() %>%
      rlang::set_names( paste0("probZ",c(1:n_race)))
  }
  
  dat_X_Z <-  data.frame(dat_X,
                         Z = Z %>% as.factor())
  
  if(treat_dep_Z){
    treat_design_matrix <- model.matrix(~., data = dat_X_Z)
  }else{
    treat_design_matrix <- model.matrix(~., data = dat_X)
  }
  
  treat_design_matrix <- treat_design_matrix[,-1] %>%  ## remove the intercept
    data.frame() %>%
    mutate(intercept =1) %>%  ## add back the intercept
    select(intercept,everything()) %>%
    as.matrix()
  
  ## check if we have the correct dimension
  row_check <- dim(treat_coef_matrix)[1] == ncol(treat_design_matrix)
  
  ## cols
  col_check <- dim(treat_coef_matrix)[2] ==n_hosp - 1
  
  if(row_check!=TRUE | col_check!=TRUE){
    print("please check the dim of coef matrix of hosp. assign. model")
  }
  
  logit_val <- treat_design_matrix %*% treat_coef_matrix ## columns are the logit values
  
  ## expit to get the probabilities exp(z)/(1+ sum over(exp2))CHL5210 Lecture 7 slide 30
  exp_val <- apply(logit_val,2,exp)
  denominator <-  1+ apply(exp_val,1,sum)
  probA_val <- (exp_val/ denominator) %>% data.frame()
  
  ## add the reference categroy probability
  probA_val$probA_val_refgroup <- 1/denominator
  
  probA_val <- probA_val %>% 
    select(ends_with("refgroup"),everything())
  probA_val <- probA_val %>%
    rlang::set_names( paste0("probA",c(1:n_hosp)))
  
  ## the actual hosp assignment
  A <- apply(probA_val, 1, rmultinom,n=1,size=1) %>%
    apply(.,2,which.max)
  
  dat_A_Z <-
    data.frame(
      A = A %>% as.factor(),
      Z = Z %>% as.factor()
    )
  
  fake_dat <- cbind(dat_X,dat_A_Z) %>%
    mutate(y_fake = rnorm(nrow(dat_X)))
  
  fake_m <- lm(y_fake~X1+X2+A*Z,data = fake_dat)
  
  outcome_design_matrix <- model.matrix(fake_m)
  
  print(dim(outcome_design_matrix))
  print(length(outcome_coef_vec))
  ## the outcome under true
  true_Y_linear <- outcome_design_matrix %*% outcome_coef_vec ## location param for linear model
  
  
  random_error <- rnorm(  length(true_Y_linear), mean=0,sd=1) 
  
  true_Y_cont <- true_Y_linear + random_error## for linear model, sampling Y (2025-01-30 comment, can I use true_Y_linear for modeling or do I use true_Y_cont??)
  
  true_Y_cont1 <- apply(true_Y_linear, 1, function(x) rnorm(n =1, mean = x,sd=1))
  
  true_Y_prob <- exp(true_Y_linear)/(1+exp(true_Y_linear)) ## location param for logistic model
  true_Y_bin <- apply(true_Y_prob, 1, function(x) rbinom(n =1, size =1, prob = x)) ## for logistic model, sampling Y
  
  ### 2025_01_30 should I add random error for this??
  ### 2025-02-02 answer: I do not think so, because you used rbinom to sample the binary Y  check the previous line of code
  # true_Y_cont_prob <- exp(true_Y_cont)/(1+exp(true_Y_cont)) ## location param for logistic model
  # true_Y_cont_bin <- apply(true_Y_cont_prob, 1, function(x) rbinom(n =1, size =1, prob = x)) ## for logistic model, sampling Y
  # 
  # probZ_val <- sapply(dat_A_Z$Z, function(x) probZ[x])
  
  probA_x <- data.frame(dat_X,probA_val) %>%
    unique()
  
  ## long version
  # probAa_x <- probA_x %>%
  #   tidyr::pivot_longer(cols = !c(X1,X2),
  #                       names_to = "A",
  #                       names_prefix = "probA",
  #                       values_to = "probAa_val")
  
  pop_dat <- data.frame(
    dat_X,
    dat_A_Z,
    true_Y_linear = true_Y_linear, ## mean param for norm dist
    true_Y_cont = true_Y_cont, ## sampling from true_Y_linear
    true_Y_cont1 = true_Y_cont1,
    true_Y_prob = true_Y_prob, ## mean param for binomial dist
    true_Y_bin = true_Y_bin %>% as.factor(),  ## sampling from true_Y_prob
    probA_val, ## true hosp assignment value
    probZ_val, ## true race distribution
    n_sample = n_sample,
    n_hosp = n_hosp,
    n_race = n_race,
    treat_dep_Z = treat_dep_Z
  )
  # %>%
  #   left_join(probAa_x,by = c("X1","X2","A"))
  
  return(pop_dat)
  
}


## log
## 2025-02-13 update, change the treatment assignment model reference level to the first hospital (the default for multinomial logistic regression model)
## function for generating one simulated dataset