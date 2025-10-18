## refer to 2025_07_10SEER_bootCI.qmd

library(here)
source(here("R", "libs.R"))


fe_seer_decomp_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0710/fe_seer_decomp_res.rds") %>% unlist()
re_seer_decomp_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0710/re_seer_decomp_res.rds") %>% unlist()
rf_seer_decomp_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0710/rf_seer_decomp_res.rds") %>% unlist()
xgboost_seer_decomp_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0710/xgboost_seer_decomp_res.rds") %>% unlist()

seer_model_decomp_res <- rbind(fe_seer_decomp_res,re_seer_decomp_res,
                               
                               rf_seer_decomp_res,
                               xgboost_seer_decomp_res
) %>% data.frame() %>% 
  select(ends_with("prop")) %>% 
  select(-var_margin_prop,-var_explained_unexplained_prop,-var_decomp_sum_prop) %>% 
  apply(., 2, as.numeric) %>% as.data.frame() 

## 2025-08-20 update: add the absolute values
## Note: I multiplied by 100!!
seer_model_decomp_res_abs_val <- rbind(fe_seer_decomp_res,re_seer_decomp_res,
                                       
                                       rf_seer_decomp_res,
                                       xgboost_seer_decomp_res
) %>% data.frame() %>% 
  select(c("var_indirect", "var_direct","var_Z_cov","var_hosp","var_em","var_cor", "var_covariate", "var_resid")) %>% apply(.,2,as.numeric) %>% data.frame() %>% apply(.,2,function(x){x*100}) %>% data.frame() 

seer_model_decomp_res_abs_val1 <- seer_model_decomp_res_abs_val %>% mutate(across(where(is.numeric), ~ sprintf("%.3f", .x)))

## end of updates 


seer_model_decomp_res <- apply(seer_model_decomp_res,2,function(x){x*100}) %>% data.frame()

seer_model_decomp_res1 <- seer_model_decomp_res %>% 
  mutate(across(where(is.numeric), ~ sprintf("%.3f", .x)))


### bootstrapped results
fe_boot300 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/fe_boot300.rds")
fe_boot500 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/fe_boot500.rds")
fe_boot700 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/fe_boot700.rds")
fe_boot1000 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/fe_boot1000.rds")

fe_boot300 <- lapply(c(1:length(fe_boot300)), function(i) {
  fe_boot300[i][[1]]
})

fe_boot500 <- lapply(c(1:length(fe_boot300)), function(i) {
  fe_boot500[i][[1]]
})

fe_boot700 <- lapply(c(1:length(fe_boot300)), function(i) {
  fe_boot700[i][[1]]
})

fe_boot1000 <- lapply(c(1:length(fe_boot300)), function(i) {
  fe_boot1000[i][[1]]
})

re_boot50 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/re_boot50.rds")
re_boot70 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/re_boot70.rds")
re_boot150 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/re_boot150.rds")
re_boot400 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/re_boot400.rds")
re_boot650 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/re_boot650.rds")
re_boot900 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/re_boot900.rds")
re_boot1000 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/re_boot1000.rds")


rf_boot300 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/rf_boot300.rds")
rf_boot500 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/rf_boot500.rds")
rf_boot550 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/rf_boot550.rds")
rf_boot1000 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/rf_boot1000.rds")

xgboost_boot500 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/xgboost_boot500.rds")
xgboost_boot1000 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/xgboost_boot1000.rds")


## 2025-07-17 udpate: boot_CI_fe_f does not include the rank results
fe_boot_res1000 <- do.call(rbind, lapply(c(fe_boot300, fe_boot500, fe_boot700, fe_boot1000), unlist)) %>%
  data.frame() %>%
  mutate(
    dim_matrix = 999,
    rank = 999
  )

re_boot_res1000 <- do.call(rbind, lapply(c(re_boot50, re_boot70, re_boot150, re_boot400, re_boot650, re_boot900, re_boot1000), unlist)) %>%
  data.frame() %>%
  rename(
    dim_matrix = V33,
    rank = V34
  )

rf_boot_res1000 <- do.call(rbind, lapply(c(rf_boot300, rf_boot500, rf_boot550, rf_boot1000), unlist)) %>%
  data.frame() %>%
  rename(
    dim_matrix = V33,
    rank = V34
  )

xgboost_boot_res1000 <- do.call(rbind, lapply(c(xgboost_boot500, xgboost_boot1000), unlist)) %>%
  data.frame() %>%
  rename(
    dim_matrix = V33,
    rank = V34
  )


fe_boot_long <- fe_boot_res1000 %>%
  select(ends_with("prop")) %>%
  select(-var_margin_prop, -var_explained_unexplained_prop, -var_decomp_sum_prop) %>%
  pivot_longer(
    cols = everything(),
    names_to = "variance_type",
    values_to = "variance_val"
  ) %>%
  mutate(
    variance_val = as.numeric(variance_val),
    effect_type = "fe"
  )

re_boot_long <- re_boot_res1000 %>%
  select(ends_with("prop")) %>%
  select(-var_margin_prop, -var_explained_unexplained_prop, -var_decomp_sum_prop) %>%
  pivot_longer(
    cols = everything(),
    names_to = "variance_type",
    values_to = "variance_val"
  ) %>%
  mutate(
    variance_val = as.numeric(variance_val),
    effect_type = "re"
  )

rf_boot_long <- rf_boot_res1000 %>%
  select(ends_with("prop")) %>%
  select(-var_margin_prop, -var_explained_unexplained_prop, -var_decomp_sum_prop) %>%
  pivot_longer(
    cols = everything(),
    names_to = "variance_type",
    values_to = "variance_val"
  ) %>%
  mutate(
    variance_val = as.numeric(variance_val),
    effect_type = "rf"
  )

xgboost_boot_long <- xgboost_boot_res1000 %>%
  select(ends_with("prop")) %>%
  select(-var_margin_prop, -var_explained_unexplained_prop, -var_decomp_sum_prop) %>%
  pivot_longer(
    cols = everything(),
    names_to = "variance_type",
    values_to = "variance_val"
  ) %>%
  mutate(
    variance_val = as.numeric(variance_val),
    effect_type = "xgboost"
  )


boot_res_all <- rbind(fe_boot_long, re_boot_long, rf_boot_long, xgboost_boot_long) %>%
  filter(variance_type != "rhs_Z_sum_prop")

boot_res_all$variance_type <- factor(boot_res_all$variance_type,
  # levels = c(
  #   "var_total", "var_decomp", "var_hosp", "var_race", "var_em",
  #   "var_resid"
  # ),
  levels =
  #   c(
  #   # "var_margin_prop",
  #   "var_hosp_prop", "var_race_prop", "var_em_prop","var_covariate_prop","var_cor_prop" ,
  #   "var_resid_prop"
  # ),
    c(
      "var_indirect_prop",
      "var_direct_prop", "var_Z_cov_prop", "var_hosp_prop", "var_race_prop", "var_em_prop", "var_cor_prop", "var_covariate_prop",
      "var_resid_prop"
    ),
  labels = c(
    # "Total variance",
    # "Variance decomposition",
    "Group indirect effect",
    "Group direct effect",
    "Group covariance", "Main hospital effect",
    "Race",
    "Effect modification",
    "Differential selection",
    "Case-mix",
    "Residual"
  )
)

# saveRDS(boot_res_all,file=here("model","boot_res_all.rds"))

boot_res_all$effect_type <- factor(boot_res_all$effect_type,
  levels = c("fe", "re", "rf", "xgboost"),
  labels = c("Fixed-effect", "Random-effect", "Random Forest", "XGBoost")
)

model_colors <- c(
  "Fixed-effect" = "#F28D8D",
  "Random-effect" = "#A6C8E1",
  "Random Forest" = "#A2D38D",
  "XGBoost" = "#D5A4D9"
)

## Appendix L: sampling distribution of variance components------
seer_sample_dist <- ggplot(boot_res_all %>% filter(variance_type != "Race"), aes(x = variance_val, fill = effect_type,linetype = effect_type)) +
  geom_density(alpha = 0.5) +
  ggh4x::facet_wrap2(~variance_type, scales = "free", ncol = 2) +
  scale_linetype_manual(
    values = c(
      "Fixed-effect" = "solid",
      "Random-effect" = "dashed",
      "Random Forest" = "dotdash",
      "XGBoost" = "dotted"
    ),name = "Outcome Model"
    )+
 # scale_fill_manual(values = model_colors, name = "Outcome Model") +
  ylab("") +
  xlab("") +
  theme_bw() +
  theme(legend.position = "bottom") +
  theme(
    legend.position = "bottom",
    axis.text = element_text(size = 14),
    axis.title = element_text(size = 14),
    strip.text = element_text(size = 16),
    legend.text = element_text(size = 14),
    legend.title = element_text(size = 14)
  )


seer_sample_dist

ggsave(seer_sample_dist, file = here("figure", "result figure", "1017", "seer_sample_dist.pdf"), width = 16, height = 10, dpi = 300)

ggsave(seer_sample_dist, file = here("figure", "result figure", "0806", "seer_sample_dist.png"), width = 16, height = 10, dpi = 300)
ggsave(seer_sample_dist, file = "/Users/yulin/Dropbox/manuscript_1/Figures/FigA3_seer_sample_dist.png", width = 16, height = 10, dpi = 300)

# ggsave(seer_sample_dist,file = here("figure","seer_sample_dist.png"),dpi=300)

