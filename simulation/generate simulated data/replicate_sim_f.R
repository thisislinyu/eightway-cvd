#' generate replicates of the simulated dataset
#'
#' @param param_list list, a list of true parameter values
#' @param n_replicate numeric, number of replicates
#' @param treat_dep_Z logic, whether A is independent of Z
#' @param n_core numeric, number of cores for parallel computing
#'
#' @returns
#' @export
#'
#' @examples
# source("R/disparity_sim_f1.R")
replicate_sim_f <- function(param_list, n_replicate,treat_dep_Z, n_core){
  
  mclapply(1:n_replicate, function(i) {
    disparity_sim_f1(
      n_sample = param_list$n_sample,
      n_hosp = param_list$n_hosp,
      n_race = param_list$n_race,
      # dat_X = dat_X,
      treat_coef_matrix = param_list$treat_coef_matrix,
      treat_dep_Z = treat_dep_Z,
      # probZ = probZ,
      race_coef_matrix = param_list$race_coef_matrix,
      outcome_coef_vec = param_list$outcome_coef_vec,
      outcome_type = "binary",
      a= param_list$a,
      b = param_list$b,
      p = param_list$p,
      seed = 1017 + i
    )
  }, mc.cores = n_core)
  
}
