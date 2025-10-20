library(here)
# source(here("R","helper.R"))
source(here("R", "libs.R"))
source(here("R", "generate_pop_data.R"))


## 0. Variance Decomposition under True----

source(here("R", "pop_var_decomp_f1.R"))

## pop_var_decomp_f1.R  returns the true values
true_decomp_res <- rbind(
  true_pop_hosp5_decomp_binary,
  true_pop_hosp5_decomp_cont,
  true_pop_hosp10_decomp_binary,
  true_pop_hosp10_decomp_cont,
  alter_true_pop_hosp5_decomp_binary,
  alter_true_pop_hosp5_decomp_cont,
  alter_true_pop_hosp10_decomp_binary,
  alter_true_pop_hosp10_decomp_cont
) %>% data.frame()

true_decomp_res$set <- c(
  "hosp5_binary",
  "hosp5_cont",
  "hosp10_binary",
  "hosp10_cont",
  "alter_hosp5_binary",
  "alter_hosp5_cont",
  "alter_hosp10_binary",
  "alter_hosp10_cont"
)

true_decomp_res %>% datatable()



## 2. Continuous outcome

## Manuscript: Appendix J: Figure 5------
### 2.1 hosp5 



hosp5_all_fe_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp5_all_fe_cont.rds") %>% bind_rows()
hosp5_all_re_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp5_all_re_cont.rds") %>% bind_rows()
hosp5_all_rf_mtry3_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp5_all_rf_mtry3_cont.rds") %>%
  bind_rows() %>%
  select(-mtry, -splitrule, -min.node.size)
hosp5_all_rf_mtry4_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp5_all_rf_mtry4_cont.rds") %>%
  bind_rows() %>%
  select(-mtry, -splitrule, -min.node.size)
hosp5_all_rf_mtry5_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp5_all_rf_mtry5_cont.rds") %>%
  bind_rows() %>%
  select(-mtry, -splitrule, -min.node.size)


hosp5_all_rf_mtry3_cont$effect_type <- "rf_mtry3"
hosp5_all_rf_mtry4_cont$effect_type <- "rf_mtry4"
hosp5_all_rf_mtry5_cont$effect_type <- "rf_mtry5"

hosp5_all_xgboost_pop5_eta02 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp5_all_xgboost_pop5_eta02.rds") %>%
  bind_rows()

hosp5_all_xgboost_pop5_default_tune <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp5_all_xgboost_pop5_default_tune.rds") %>% bind_rows()

hosp5_all_xgboost_pop5_eta07 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp5_all_xgboost_pop5_eta07.rds") %>%
  bind_rows()


hosp5_all_xgboost_pop5_eta02$effect_type <- "xgboost_eta0.2"
hosp5_all_xgboost_pop5_default_tune$effect_type <- "xgboost_eta0.4"
hosp5_all_xgboost_pop5_eta07$effect_type <- "xgboost_eta0.7"

hosp5_all_res_cont <- rbind(
  hosp5_all_fe_cont, hosp5_all_re_cont,
  hosp5_all_rf_mtry4_cont,
  hosp5_all_rf_mtry3_cont,
  hosp5_all_rf_mtry5_cont,
  hosp5_all_xgboost_pop5_eta02,
  hosp5_all_xgboost_pop5_default_tune,
  hosp5_all_xgboost_pop5_eta07
)


long_sim_res <- hosp5_all_res_cont %>%
  tidyr::pivot_longer(
    cols = starts_with("var") & ends_with("prop"),
    names_to = "variance_type",
    values_to = "variance_val"
  ) %>%
  mutate(
    n_sample = as.factor(n_sample),
    variance_val = as.numeric(variance_val) * 100
  ) %>%
  filter(!(variance_type %in% c("var_explained_unexplained_prop", "var_decomp_sum_prop")))


true_var_decomp_res_cont <- true_pop_hosp5_decomp_cont %>%
  data.frame() %>%
  t() %>%
  data.frame()
true_var_decomp_res <- 100 * ((true_var_decomp_res_cont) / (true_var_decomp_res_cont$var_margin))


true_cont <- c(true_var_decomp_res_cont, (true_var_decomp_res_cont) / (true_var_decomp_res_cont$var_margin)) %>%
  data.frame() %>%
  select(starts_with("var"))

ref_dat <- data.frame(
  variance_type = c(
    "Total variance",
    "Variance_Explain_Unexplain",
    "Variance decomposition",
    "Main hospital effect",
    "Group membership",
    "Effect modification",
    "Case-mix",
    "Differential selection",
    "Residual",
    "Group indirect effect",
    "Group direct effect",
    "Group covariance"
  ) %>% as.factor(),
  true_var_val = c(
    true_var_decomp_res$var_margin,
    true_var_decomp_res$var_explained_unexplained,
    true_var_decomp_res$var_decomp_sum,
    true_var_decomp_res$var_hosp,
    true_var_decomp_res$var_race,
    true_var_decomp_res$var_em,
    true_var_decomp_res$var_covariate,
    true_var_decomp_res$var_cor,
    true_var_decomp_res$var_resid,
    true_var_decomp_res$var_indirect,
    true_var_decomp_res$var_direct,
    true_var_decomp_res$var_Z_cov
  )
) %>%
  filter(!(variance_type %in% c("Total variance", "Variance_Explain_Unexplain", "Variance decomposition", "Group membership")))

long_sim_res$n_sample <- factor(long_sim_res$n_sample,
                                levels = c("500", "1000", "2500", "5000"),
                                labels = c("500", "1000", "2500", "5000")
)


long_sim_res$variance_type <- factor(
  long_sim_res$variance_type,
  levels = c(
    "var_indirect_prop", "var_direct_prop", "var_Z_cov_prop",
    "var_margin_prop", "var_hosp_prop", "var_race_prop",
    "var_em_prop", "var_cor_prop", "var_covariate_prop",
    "var_resid_prop"
  ),
  labels = c(
    "Group indirect effect",
    "Group direct effect",
    "Group covariance",
    "Total variance",
    "Main hospital effect",
    "Group membership",
    "Effect modification",
    "Differential selection",
    "Case-mix",
    "Residual"
  )
)


long_sim_res <- long_sim_res %>%
  mutate(
    model_type = case_when(
      effect_type == "fe" ~ "Fixed-effects",
      effect_type == "re" ~ "Random-effects",
      grepl("^rf", effect_type) ~ "Random Forests",
      grepl("^xgboost", effect_type) ~ "XGBoost"
    )
  )

long_sim_res$model_type <- factor(long_sim_res$model_type,
                                  levels = c("Fixed-effects", "Random-effects", "Random Forests", "XGBoost"),
                                  labels = c("Fixed-effects", "Random-effects", "Random Forests", "XGBoost")
)


effect_colors <- c(
  "fe"        = "#404040",
  "re"        = "#808080" ,
  "rf_mtry3"  = "#c8c8c8",
  "rf_mtry4"  = "#c8c8c8",
  "rf_mtry5"  = "#c8c8c8",
  "xgboost_eta0.2"= "white",
  "xgboost_eta0.4"= "white",
  "xgboost_eta0.7"=  "white"
)

var_decomp_res_cont_hosp5 <- ggplot(long_sim_res %>% filter(!variance_type %in% c("Total variance", "Group membership")),
                                      aes(x = factor(n_sample), y = variance_val,fill = effect_type,
                                          group = interaction(n_sample, effect_type))) +
  
  geom_boxplot(
    outlier.size = 0.2,
    color = "black",   
    width = 0.7,
    position = position_dodge(width = 0.8)
  ) +
  scale_fill_manual(values = effect_colors,,
                    name = "Outcome Model",
                    breaks  = c(
                      "fe","re" , "rf_mtry3", "xgboost_eta0.2", "rf_mtry4",
                      "xgboost_eta0.4" , "rf_mtry5","xgboost_eta0.7"
                    ),
                    labels = c(
                      "fe" = "Fixed-effects",
                      "re" = "Random-effects",
                      "rf_mtry3" = "RF (mtry = 3)",
                      "xgboost_eta0.2" = "XGBoost (eta = 0.2)",
                      "rf_mtry4" = "RF (mtry = 4)",
                      "xgboost_eta0.4" = "XGBoost (eta = 0.4)",
                      "rf_mtry5" = "RF (mtry = 5)",
                      "xgboost_eta0.7" = "XGBoost (eta = 0.7)"
                    )) +
  stat_summary(
    fun = median,
    geom = "point",
    aes(shape = effect_type),
    color = "black",
    fill = "white", 
    size = 2,
    position = position_dodge(width = 0.8)
  ) +
  scale_shape_manual(
    values = c(
      "fe"        = NA,
      "re"        = NA ,
      "rf_mtry3"  = 21,
      "rf_mtry4"  = 22,
      "rf_mtry5"  = 24,
      "xgboost_eta0.2"= 16,
      "xgboost_eta0.4"= 15,
      "xgboost_eta0.7"=  17
    ),
    name = "Outcome Model",
    breaks  = c(
      "fe","re" , "rf_mtry3", "xgboost_eta0.2", "rf_mtry4",
      "xgboost_eta0.4" , "rf_mtry5","xgboost_eta0.7"
    ),
    labels = c(
      "fe" = "Fixed-effects",
      "re" = "Random-effects",
      "rf_mtry3" = "RF (mtry = 3)",
      "xgboost_eta0.2" = "XGBoost (eta = 0.2)",
      "rf_mtry4" = "RF (mtry = 4)",
      "xgboost_eta0.4" = "XGBoost (eta = 0.4)",
      "rf_mtry5" = "RF (mtry = 5)",
      "xgboost_eta0.7" = "XGBoost (eta = 0.7)"
    )
  )+
  
  ggh4x::facet_wrap2(~variance_type, scales = "free", ncol = 2) +
  theme_bw() +
  ylab("Percentage of total variance explained by each component") +
  xlab("Number of Samples") +
  geom_hline(data = ref_dat, aes(yintercept = true_var_val), linetype = "dashed", color = "#757575") +
  theme(
    legend.position = "bottom",
    axis.text = element_text(size = 14),
    axis.title = element_text(size = 14),
    strip.text = element_text(size = 16),
    legend.text = element_text(size = 14),
    legend.title = element_text(size = 14)
  )


## Manuscript:Appendix J: Figure 6-----
### 2.2 hosp 10


hosp10_all_fe_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_fe_cont.rds") %>% bind_rows()

hosp10_all_re_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_re_cont.rds") %>% bind_rows()

hosp10_all_rf_mtry3_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_rf_mtry3_cont.rds") %>%
  bind_rows() %>%
  select(-mtry, -splitrule, -min.node.size)

hosp10_all_rf_mtry4_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_rf_mtry4_cont.rds") %>%
  bind_rows() %>%
  select(-mtry, -splitrule, -min.node.size)

hosp10_all_rf_mtry5_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_rf_mtry5_cont.rds") %>%
  bind_rows() %>%
  select(-mtry, -splitrule, -min.node.size)

hosp10_all_rf_mtry6_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_rf_mtry6_cont.rds") %>%
  bind_rows() %>%
  select(-mtry, -splitrule, -min.node.size)

hosp10_all_rf_mtry3_cont$effect_type <- "rf_mtry3"
hosp10_all_rf_mtry4_cont$effect_type <- "rf_mtry4"
hosp10_all_rf_mtry5_cont$effect_type <- "rf_mtry5"
hosp10_all_rf_mtry6_cont$effect_type <- "rf_mtry6"

hosp10_all_xgboost_pop10_default_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_xgboost_pop10_default_cont.rds") %>% bind_rows()

hosp10_all_xgboost_pop10_eta02_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_xgboost_pop10_eta02_cont.rds") %>% bind_rows()

hosp10_all_xgboost_pop10_eta05_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_xgboost_pop10_eta05_cont.rds") %>% bind_rows()
hosp10_all_xgboost_pop10_eta06_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_xgboost_pop10_eta06_cont.rds") %>% bind_rows()
hosp10_all_xgboost_pop10_eta07_cont <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_xgboost_pop10_eta07_cont.rds") %>% bind_rows()

hosp10_all_xgboost_pop10_default_cont$effect_type <- "xgboost0.4"

hosp10_all_xgboost_pop10_eta02_cont$effect_type <- "xgboost0.2"

hosp10_all_xgboost_pop10_eta07_cont$effect_type <- "xgboost0.7"

hosp10_all_xgboost_pop10_eta05_cont$effect_type <- "xgboost0.5"
hosp10_all_xgboost_pop10_eta06_cont$effect_type <- "xgboost0.6"



hosp10_all_res_cont <- rbind(
  hosp10_all_fe_cont, hosp10_all_re_cont,
  hosp10_all_rf_mtry4_cont,
  # hosp10_all_rf_mtry3_cont,
  hosp10_all_rf_mtry5_cont,
  hosp10_all_rf_mtry6_cont,
 # hosp10_all_xgboost_pop10_default_cont,
 # hosp10_all_xgboost_pop10_eta02_cont,
  hosp10_all_xgboost_pop10_eta07_cont,
  hosp10_all_xgboost_pop10_eta05_cont,
  hosp10_all_xgboost_pop10_eta06_cont
)


long_sim_res <- hosp10_all_res_cont %>%
  tidyr::pivot_longer(
    cols = starts_with("var") & ends_with("prop"),
    names_to = "variance_type",
    values_to = "variance_val"
  ) %>%
  mutate(
    n_sample = as.factor(n_sample),
    variance_val = as.numeric(variance_val) * 100
  ) %>%
  filter(!(variance_type %in% c("var_explained_unexplained_prop", "var_decomp_sum_prop")))


true_var_decomp_res <- true_pop_hosp10_decomp_cont %>%
  data.frame() %>%
  t() %>%
  data.frame()
true_var_decomp_res <- 100 * ((true_var_decomp_res) / (true_var_decomp_res$var_margin))

ref_dat <- data.frame(
  variance_type = c(
    "Total variance",
    "Variance_Explain_Unexplain",
    "Variance decomposition",
    "Main hospital effect",
    "Group membership",
    "Effect modification",
    "Case-mix",
    "Differential selection",
    "Residual",
    "Group indirect effect",
    "Group direct effect",
    "Group covariance"
  ) %>% as.factor(),
  true_var_val = c(
    true_var_decomp_res$var_margin,
    true_var_decomp_res$var_explained_unexplained,
    true_var_decomp_res$var_decomp_sum,
    true_var_decomp_res$var_hosp,
    true_var_decomp_res$var_race,
    true_var_decomp_res$var_em,
    true_var_decomp_res$var_covariate,
    true_var_decomp_res$var_cor,
    true_var_decomp_res$var_resid,
    true_var_decomp_res$var_indirect,
    true_var_decomp_res$var_direct,
    true_var_decomp_res$var_Z_cov
  )
) %>%
  filter(!(variance_type %in% c("Total variance", "Variance_Explain_Unexplain", "Variance decomposition", "Group membership")))

long_sim_res$n_sample <- factor(long_sim_res$n_sample,
                                levels = c("500", "1000", "2500", "5000"),
                                labels = c("500", "1000", "2500", "5000")
)


long_sim_res$variance_type <- factor(
  long_sim_res$variance_type,
  levels = c(
    "var_indirect_prop", "var_direct_prop", "var_Z_cov_prop",
    "var_margin_prop", "var_hosp_prop", "var_race_prop",
    "var_em_prop", "var_cor_prop", "var_covariate_prop",
    "var_resid_prop"
  ),
  labels = c(
    "Group indirect effect",
    "Group direct effect",
    "Group covariance",
    "Total variance",
    "Main hospital effect",
    "Group membership",
    "Effect modification",
    "Differential selection",
    "Case-mix",
    "Residual"
  )
)


long_sim_res$effect_type <- factor(long_sim_res$effect_type,
                                   levels = c(
                                     "fe", "re", "rf_mtry4", "rf_mtry5", "rf_mtry6", "xgboost0.7",
                                     # "xgboost0.4",
                                     # "xgboost0.2",
                                    # "xgboost0.4",
                                    # "xgboost0.2",
                                     "xgboost0.5",
                                     "xgboost0.6"
                                   ),
                                   labels = c(
                                     "fe", "re", "rf_mtry4", "rf_mtry5", "rf_mtry6", "xgboost0.7",
                                     # "xgboost0.4",
                                     # "xgboost0.2",
                                    # "xgboost0.4",
                                    # "xgboost0.2",
                                     "xgboost0.5",
                                     "xgboost0.6"
                                   )
)


long_sim_res$effect_type <- factor(long_sim_res$effect_type,
                                   levels = c(
                                     "fe", "re", "rf_mtry4", "rf_mtry5", "rf_mtry6",
                                     "xgboost0.7", # "xgboost0.4",
                                     # "xgboost0.2",
                                    # "xgboost0.4",
                                    # "xgboost0.2",
                                     "xgboost0.5",
                                     "xgboost0.6"
                                   ),
                                   labels = c(
                                     "fe", "re", "rf_mtry4", "rf_mtry5", "rf_mtry6", "xgboost0.7", # "xgboost0.4",
                                     # "xgboost0.2",
                                    # "xgboost0.4",
                                    # "xgboost0.2",
                                     "xgboost0.5",
                                     "xgboost0.6"
                                   )
)




long_sim_res <- long_sim_res %>%
  mutate(
    model_type = case_when(
      effect_type == "fe" ~ "Fixed-effects",
      effect_type == "re" ~ "Random-effects",
      grepl("^rf", effect_type) ~ "Random Forests",
      grepl("^xgboost", effect_type) ~ "XGBoost"
    )
  )

long_sim_res$model_type <- factor(long_sim_res$model_type,
                                  levels = c("Fixed-effects", "Random-effects", "Random Forests", "XGBoost"),
                                  labels = c("Fixed-effects", "Random-effects", "Random Forests", "XGBoost")
)




  
  effect_colors <- c(
    "fe"        = "#404040",
    "re"        = "#808080" ,
    "rf_mtry4"  = "#c8c8c8",
    "rf_mtry5"  = "#c8c8c8",
    "rf_mtry6"  = "#c8c8c8",
    "xgboost0.7"= "white",
    "xgboost0.5"= "white",
    "xgboost0.6"=  "white"
  )

  var_decomp_res_cont_hosp10 <-  ggplot(long_sim_res %>% filter(!variance_type %in% c("Total variance", "Group membership")),
                                       aes(x = factor(n_sample), y = variance_val,fill = effect_type,
                                           group = interaction(n_sample, effect_type))) +
  
  geom_boxplot(
    outlier.size = 0.2,
    color = "black",   
    width = 0.7,
    position = position_dodge(width = 0.8)
  ) +
  scale_fill_manual(values = effect_colors,,
                    name = "Outcome Model",
                    breaks  = c(
                      "fe","re" , "rf_mtry4", "xgboost0.7", "rf_mtry5",
                      "xgboost0.5" , "rf_mtry6","xgboost0.6"
                    ),
                    labels = c(
                      "fe" = "Fixed-effects",
                      "re" = "Random-effects",
                      "rf_mtry4" = "RF (mtry = 4)",
                      "xgboost0.7" = "XGBoost (eta = 0.7)",
                      "rf_mtry5" = "RF (mtry = 5)",
                      "xgboost0.5" = "XGBoost (eta = 0.5)",
                      "rf_mtry6" = "RF (mtry = 6)",
                      "xgboost0.6" = "XGBoost (eta = 0.6)"
                    )) +
  stat_summary(
    fun = median,
    geom = "point",
    aes(shape = effect_type),
    color = "black",
    fill = "white", 
    size = 2,
    position = position_dodge(width = 0.8)
  ) +
  scale_shape_manual(
    values = c(
      "fe"        = NA,
      "re"        = NA ,
      "rf_mtry4"  = 21,
      "rf_mtry5"  = 22,
      "rf_mtry6"  = 24,
      "xgboost0.7"= 16,
      "xgboost0.5"= 15,
      "xgboost0.6"=  17
    ),
    name = "Outcome Model",
    breaks  = c(
      "fe","re" , "rf_mtry4", "xgboost0.7", "rf_mtry5",
      "xgboost0.5" , "rf_mtry6","xgboost0.6"
    ),
    labels = c(
      "fe" = "Fixed-effects",
      "re" = "Random-effects",
      "rf_mtry4" = "RF (mtry = 4)",
      "xgboost0.7" = "XGBoost (eta = 0.7)",
      "rf_mtry5" = "RF (mtry = 5)",
      "xgboost0.5" = "XGBoost (eta = 0.5)",
      "rf_mtry6" = "RF (mtry = 6)",
      "xgboost0.6" = "XGBoost (eta = 0.6)"
    )
  )+
  
  ggh4x::facet_wrap2(~variance_type, scales = "free", ncol = 2) +
  theme_bw() +
  ylab("Percentage of total variance explained by each component") +
  xlab("Number of Samples") +
  geom_hline(data = ref_dat, aes(yintercept = true_var_val), linetype = "dashed", color = "#757575") +
  theme(
    legend.position = "bottom",
    axis.text = element_text(size = 14),
    axis.title = element_text(size = 14),
    strip.text = element_text(size = 16),
    legend.text = element_text(size = 14),
    legend.title = element_text(size = 14)
  )

  ggsave(var_decomp_res_cont_hosp5, file = here("figure", "result figure", "1017", "var_decomp_res_cont_hosp5.pdf"), width = 16, height = 13, dpi = 300)
  
  ggsave(var_decomp_res_cont_hosp10, file = here("figure", "result figure", "1017", "var_decomp_res_cont_hosp10.pdf"), width = 16, height = 13, dpi = 300)
  
  
  ggsave(var_decomp_res_cont_hosp5,  device = ragg::agg_tiff, file = here("figure", "result figure", "1017", "var_decomp_res_cont_hosp5.tiff"), width = 16, height = 13, dpi = 300)
  
  ggsave(var_decomp_res_cont_hosp10, device = ragg::agg_tiff, file = here("figure", "result figure", "1017", "var_decomp_res_cont_hosp10.tiff"), width = 16, height = 13, dpi = 300)
  

