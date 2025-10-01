## 2025-03-06 these are the population params
## nhosp=5-----
n_treat_param <- 5
n_race_param <- 3
hosp5_pop_params <- list(
  n_sample = 10000,
  n_hosp = 5,
  n_race = 3,
  ## treatment assignment
  n_treat_param = n_treat_param, ## number of predictors in treatment assignment model
  treat_coef_matrix = matrix(
    c(
      alpha_A_vec = c(0.1, -0.2, 0.1, 0.1), ## length = n_hosp -1
      beta_X1_vec = c(0.1, 0.5, 0.1, 0.5),
      beta_X2_vec = c(0.2, 0.5, 0.2, 0.5),
      beta_Z2_vec = c(1, 0.2, 0.3, -0.4),
      beta_Z3_vec = c(0.1, 0.5, 1.2, 0.7)
    ),
    nrow = n_treat_param,
    byrow = TRUE
  ),
  ## race assignment

  n_race_param = n_race_param,
  race_coef_matrix = matrix(
    c(
      alpha_Z_vec = c(0.2, 0.2), ## length = n_race -1
      beta_Z_X1_vec = c(0.1, 0.2),
      beta_Z_X2_vec = c(0.2, 0.3)
    ),
    nrow = n_race_param,
    byrow = TRUE
  ),
  outcome_coef_vec = c(
    intercept_coef = -1,
    X_coef = c(1.2, 0.7), #
    hospA_coef = c(0.5, -1, 0.7, 0.3), # n_hosp -1
    raceZ_coef = c(1.2, 1.2), # n_race -1
    interact_coef = c(
      -1.4, -0.4, -1.4, -1.5, # A2*Z2, A3*Z2, A4*Z2, A5*Z2
      -0.7, 1, 0.5, -0.7
    ) # A2*Z3, A3*Z3, A4*Z3, A5*Z3
  ),
  a = 0,
  b = 1,
  p = 0.5
)

# nhosp=10-----
n_treat_param <- 5
n_race_param <- 3
hosp10_pop_params <- list(
  n_sample = 10000,
  n_hosp = 10,
  n_race = 3,
  ## treatment assignment
  n_treat_param = n_treat_param, ## number of predictors in treatment assignment model
  treat_coef_matrix = matrix(
    c(
      alpha_A_vec = c(
        0.1, -0.2, 0.1, 0.1,
        0.1, -0.2, 0.1, 0.1, 0.2
      ), ## length = n_hosp -1
      beta_X1_vec = c(
        0.1, 0.5, 0.1, 0.5,
        0.1, 0.5, 0.1, 0.5, 0.3
      ),
      beta_X2_vec = c(
        0.2, 0.5, 0.2, 0.5,
        0.2, 0.5, 0.2, 0.5, 0.3
      ),
      beta_Z2_vec = c(
        1, 0.2, 0.3, -0.4,
        1, 0.2, 0.3, -0.4, 0.6
      ),
      beta_Z3_vec = c(
        0.1, 0.5, 1.2, 0.7,
        0.1, 0.5, 1.2, 0.7, 0.6
      )
    ),
    nrow = n_treat_param,
    byrow = TRUE
  ),
  ## race assignment

  n_race_param = n_race_param,
  race_coef_matrix = matrix(
    c(
      alpha_Z_vec = c(0.2, 0.2), ## length = n_race -1
      beta_Z_X1_vec = c(0.1, 0.2),
      beta_Z_X2_vec = c(0.2, 0.3)
    ),
    nrow = n_race_param,
    byrow = TRUE
  ),
  outcome_coef_vec = c(
    intercept_coef = -0.5,
    X_coef = c(1.4, -1.4),
    hospA_coef = c(1.5, 0.5, 1.6, 0, 1.3, 0, 1.4, 0, 1.2),
    raceZ_coef = c(-0.5, 1),
    interact_coef = c(
      1, 1.2, -0.2, -0.5, 1.2, 1.3, -0.5, -0.2, -0.2, # A2*Z2 to A10*Z2
      -1.4, 1.5, -1.6, -0.3, -1.4, 1.3, -1.5, 1.6, -0.4 # A2*Z3 to A10*Z3
    )
  ),
  a = 0,
  b = 1,
  p = 0.5
)

library(here)
# source(here("R","helper.R"))
pop_params_list <- list(hosp5_pop_params, hosp10_pop_params)
names(pop_params_list) <- c("hosp5", "hosp10")
