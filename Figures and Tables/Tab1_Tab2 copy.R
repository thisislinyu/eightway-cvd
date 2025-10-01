## refer to 2025_07_10SEER_bootCI.qmd

library(here)
source(here("R", "libs.R"))

## bootstrapped results

fe_boot300 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/fe_boot300.rds")
fe_boot500 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/fe_boot500.rds")
fe_boot700 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/fe_boot700.rds")
fe_boot1000 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/fe_boot1000.rds")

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

re_boot50 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/re_boot50.rds")
re_boot70 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/re_boot70.rds")
re_boot150 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/re_boot150.rds")
re_boot400 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/re_boot400.rds")
re_boot650 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/re_boot650.rds")
re_boot900 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/re_boot900.rds")
re_boot1000 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/re_boot1000.rds")


rf_boot300 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/rf_boot300.rds")
rf_boot500 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/rf_boot500.rds")
rf_boot550 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/rf_boot550.rds")
rf_boot1000 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/rf_boot1000.rds")

xgboost_boot500 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/xgboost_boot500.rds")
xgboost_boot1000 <- readRDS("~/DLSPH/Thesis/disparity/data/seer data/0924/xgboost_boot1000.rds")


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

  levels =

    c(
      "var_indirect_prop",
      "var_direct_prop", "var_Z_cov_prop", "var_hosp_prop", "var_race_prop", "var_em_prop", "var_cor_prop", "var_covariate_prop",
      "var_resid_prop"
    ),
  labels = c(
    # "Total variance",
    # "Variance decomposition",
    "Indirect",
    "Direct",
    "Cov(Indirect, Direct)", "Hospital",
    "Race",
    "Effect modification",
    "Cov(Effect², Treatment Prob.)",
    "Case-mix",
    "Residual"
  )
)

# saveRDS(boot_res_all,file=here("model","boot_res_all.rds"))

## Table 1 & 2 ----


## calculate the quantiles

### for fixed effect model:


fe_boot_qtl_val <- fe_boot_res1000 %>%
  select(c("var_margin","var_indirect", "var_direct", "var_Z_cov", "var_hosp", "var_em", "var_cor", "var_covariate", "var_resid"),
         paste0(c("var_margin","var_indirect", "var_direct", "var_Z_cov", "var_hosp", "var_em", "var_cor", "var_covariate", "var_resid"),"_prop")) %>%
  mutate(across(everything(), as.numeric)) %>%
  apply(., 2, function(x) {
    x * 100
  }) %>%
  data.frame() %>% 
  apply(., 2, quantile, probs = c(0.025, 0.975,0.50), na.rm = TRUE,type = 1) %>%
  data.frame() %>% 
  apply(.,2,round,2) %>% data.frame() %>% 
  mutate(across(where(is.numeric), ~ sprintf("%.2f", .x)))




### for random effect model:


re_boot_qtl_val <- re_boot_res1000 %>%
  select(c("var_margin","var_indirect", "var_direct", "var_Z_cov", "var_hosp", "var_em", "var_cor", "var_covariate", "var_resid"),
         paste0(c("var_margin","var_indirect", "var_direct", "var_Z_cov", "var_hosp", "var_em", "var_cor", "var_covariate", "var_resid"),"_prop")) %>%
  mutate(across(everything(), as.numeric)) %>%
  apply(., 2, function(x) {
    x * 100
  }) %>%
  data.frame() %>% 
  apply(., 2, quantile, probs = c(0.025, 0.975,0.50), na.rm = TRUE,type = 1) %>%
  data.frame()%>%
  apply(.,2,round,2) %>% data.frame() %>% 
  mutate(across(where(is.numeric), ~ sprintf("%.2f", .x)))

### for random forest model:




## actual/ abs value for Random Forest model

rf_boot_qtl_val <- rf_boot_res1000 %>%
  select(c("var_margin","var_indirect", "var_direct", "var_Z_cov", "var_hosp", "var_em", "var_cor", "var_covariate", "var_resid"),
         paste0(c("var_margin","var_indirect", "var_direct", "var_Z_cov", "var_hosp", "var_em", "var_cor", "var_covariate", "var_resid"),"_prop")) %>%
  mutate(across(everything(), as.numeric)) %>%
  apply(., 2, function(x) {
    x * 100
  }) %>%
  data.frame() %>% 
  apply(., 2, quantile, probs = c(0.025, 0.975,0.50), na.rm = TRUE,type = 1) %>%
  data.frame()%>%
  apply(.,2,round,2) %>% data.frame() %>% 
  mutate(across(where(is.numeric), ~ sprintf("%.2f", .x)))

### for xgboost model:


xgboost_boot_qtl_val <- xgboost_boot_res1000 %>%
  select(c("var_margin","var_indirect", "var_direct", "var_Z_cov", "var_hosp", "var_em", "var_cor", "var_covariate", "var_resid"),
         paste0(c("var_margin","var_indirect", "var_direct", "var_Z_cov", "var_hosp", "var_em", "var_cor", "var_covariate", "var_resid"),"_prop")) %>%
  mutate(across(everything(), as.numeric)) %>%
  apply(., 2, function(x) {
    x * 100
  }) %>%
  data.frame() %>% 
  apply(., 2, quantile, probs = c(0.025, 0.975,0.50), na.rm = TRUE,type = 1) %>%
  data.frame()%>%
  apply(.,2,round,2) %>% data.frame() %>% 
  mutate(across(where(is.numeric), ~ sprintf("%.2f", .x)))


## summarize the results

fe_quantiles <- fe_boot_qtl_val %>% 
  select(ends_with("_prop")) %>% select(-"var_margin_prop")

re_quantiles <- re_boot_qtl_val %>% 
  select(ends_with("_prop"))%>% select(-"var_margin_prop")

rf_quantiles <- rf_boot_qtl_val %>% 
  select(ends_with("_prop"))%>% select(-"var_margin_prop")

xgboost_quantiles <- xgboost_boot_qtl_val %>% 
  select(ends_with("_prop"))%>% select(-"var_margin_prop")



## Summarize results
## table1----
## percentage
point_estimate_50 <- 
  rbind(paste0(fe_quantiles[3,],"\\%"),
        paste0(re_quantiles[3,],"\\%"),
        paste0(rf_quantiles[3,],"\\%"),
        paste0(xgboost_quantiles[3,],"\\%")
  ) %>% t() %>% data.frame()

colnames(point_estimate_50) <- c("FE", "RE", "RF", "XGBoost")

quantile_975 <-  rbind( paste0("[", fe_quantiles[1, ], "\\%",", ", fe_quantiles[2, ],"\\%", "]"),
                        paste0( "[", re_quantiles[1, ], "\\%",", ", re_quantiles[2, ],"\\%", "]"),
                        paste0( "[", rf_quantiles[1, ], "\\%",", ", rf_quantiles[2, ], "\\%","]"),
                        paste0("[", xgboost_quantiles[1, ], "\\%",", ", xgboost_quantiles[2, ], "\\%","]")
) %>% t() %>% data.frame()

colnames(quantile_975) <- c("FE", "RE", "RF", "XGBoost")
rownames(quantile_975) <- NULL

table1 <- rbind(
     point_estimate_50[1,],
      quantile_975[1,],
      
      point_estimate_50[2,],
      quantile_975[2,],
      
      point_estimate_50[3,],
      quantile_975[3,],
     
     point_estimate_50[4,],
     quantile_975[4,],
     
     point_estimate_50[5,],
     quantile_975[5,],
     
     point_estimate_50[6,],
     quantile_975[6,],
     
     point_estimate_50[7,],
     quantile_975[7,],
     
     point_estimate_50[8,],
     quantile_975[8,]
  
)

table1$rowname <- 
c(
  
  "Group indirect effect", 
  " ",
  "Group direct effect", 
  " ",
  "Group covariance",
  " ",
  "Main hospital effect",
  " ",
  "Effect modification",
  " ",
  "Differential selection",
  " ",
  "Case-mix",
  " ",
  "Residual",
  " "
)

table1 <- table1 %>% select(rowname,everything())

colnames(table1) <- c(" ",c("FE", "RE", "RF", "XGBoost"))

latex_table1 <- table1%>%
  kable("latex", booktabs = TRUE, escape = FALSE,
        caption = "Variance decomposition (as percentages of total variance) across outcome models. Each cell shows the point estimate of the percentage of variance attributable to each component and the 95\\% confidence interval.",
        row.names = FALSE,
        align = c("l", rep("c", ncol(table1)-1))) %>%
  kable_styling(latex_options = c("hold_position"))  %>%
  row_spec(0, bold = TRUE)  ## bold the titile


save_kable(latex_table1, "/Users/yulin/Dropbox/manuscript_1/Tables/latex_table1.tex")
## table2 -----
## actual values


fe_quantiles_val1 <- fe_boot_qtl_val %>% 
  select(!ends_with("_prop"))

re_quantiles_val1 <- re_boot_qtl_val %>% 
  select(!ends_with("_prop"))

rf_quantiles_val1 <- rf_boot_qtl_val %>% 
  select(!ends_with("_prop"))

xgboost_quantiles_val1 <- xgboost_boot_qtl_val %>% 
  select(!ends_with("_prop"))

absval_point_estimate_50 <- 
  rbind(fe_quantiles_val1[3,],
        re_quantiles_val1[3,],
        rf_quantiles_val1[3,],
        xgboost_quantiles_val1[3,]
  ) %>% t() %>% data.frame()

absval_quantile_975 <-  rbind( paste0("[", fe_quantiles_val1[1, ], ", ", fe_quantiles_val1[2, ], "]"),
                        paste0( "[", re_quantiles_val1[1, ], ", ", re_quantiles_val1[2, ], "]"),
                        paste0( "[", rf_quantiles_val1[1, ], ", ", rf_quantiles_val1[2, ], "]"),
                        paste0("[", xgboost_quantiles_val1[1, ], ", ", xgboost_quantiles_val1[2, ], "]")
) %>% t() %>% data.frame()
                        


## 
colnames(absval_point_estimate_50) <- c("FE", "RE", "RF", "XGBoost")
colnames(absval_quantile_975) <- c("FE", "RE", "RF", "XGBoost")

rownames(absval_quantile_975) <- NULL

table2 <- rbind(
  absval_point_estimate_50[1,],
  absval_quantile_975[1,],
  
  absval_point_estimate_50[2,],
  absval_quantile_975[2,],
  
  absval_point_estimate_50[3,],
  absval_quantile_975[3,],
  
  absval_point_estimate_50[4,],
  absval_quantile_975[4,],
  
  absval_point_estimate_50[5,],
  absval_quantile_975[5,],
  
  absval_point_estimate_50[6,],
  absval_quantile_975[6,],
  
  absval_point_estimate_50[7,],
  absval_quantile_975[7,],
  
  absval_point_estimate_50[8,],
  absval_quantile_975[8,],
  
  absval_point_estimate_50[9,],
  absval_quantile_975[9,]
  
)

table2$rowname <- 
  c(
    "Total variance",
    " ",
    "Group indirect effect", 
    " ",
    "Group direct effect", 
    " ",
    "Group covariance",
    " ",
    "Main hospital effect",
    " ",
    "Effect modification",
    " ",
    "Differential selection",
    " ",
    "Case-mix",
    " ",
    "Residual",
    " "
  )



table2 <- table2 %>% select(rowname,everything())

colnames(table2) <- c(" ",c("FE", "RE", "RF", "XGBoost"))

latex_table2 <- table2%>%
  kable("latex", booktabs = TRUE, escape = FALSE,
        caption = "Variance decomposition (original-scale values) across outcome models. Each cell shows the point estimate and corresponding 95\\% confidence interval of the variance component in its original units, multiplied by 100 for ease of presentation.",
        row.names = FALSE,
        align = c("l", rep("c", ncol(table1)-1))) %>%
  kable_styling(latex_options = c("hold_position"))  %>%
  row_spec(0, bold = TRUE) %>% ## bold the titile
  kableExtra::add_label("tab:seer_var_decomp2") 

latex_table2 <- gsub("\\\\addlinespace", "", latex_table2) ## booktabs add addlinespace automatically, remove
save_kable(latex_table2, "/Users/yulin/Dropbox/manuscript_1/Tables/latex_table2.tex")


## end of table 2


### point estimate 

## point estimates results
# fe_seer_decomp_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0710/fe_seer_decomp_res.rds") %>% unlist()
# re_seer_decomp_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0710/re_seer_decomp_res.rds") %>% unlist()
# rf_seer_decomp_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0710/rf_seer_decomp_res.rds") %>% unlist()
# xgboost_seer_decomp_res <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0710/xgboost_seer_decomp_res.rds") %>% unlist()
# 
# seer_model_decomp_res <- rbind(fe_seer_decomp_res,re_seer_decomp_res,
#                                
#                                rf_seer_decomp_res,
#                                xgboost_seer_decomp_res
# ) %>% data.frame() %>% 
#   select(ends_with("prop")) %>% 
#   select(-var_margin_prop,-var_explained_unexplained_prop,-var_decomp_sum_prop) %>% 
#   apply(., 2, as.numeric) %>% as.data.frame() 
# 
# ## 2025-08-20 update: add the absolute values
# ## Note: I multiplied by 100!!
# seer_model_decomp_res_abs_val <- rbind(fe_seer_decomp_res,re_seer_decomp_res,
#                                        
#                                        rf_seer_decomp_res,
#                                        xgboost_seer_decomp_res
# ) %>% data.frame() %>% 
#   select(c("var_margin","var_indirect", "var_direct","var_Z_cov","var_hosp","var_em","var_cor", "var_covariate", "var_resid")) %>% apply(.,2,as.numeric) %>% data.frame() %>% apply(.,2,function(x){x*100}) %>% data.frame() 
# 
# seer_model_decomp_res_abs_val1 <- seer_model_decomp_res_abs_val %>% mutate(across(where(is.numeric), ~ sprintf("%.2f", .x)))
# 
# ## end of updates 
# 
# 
# seer_model_decomp_res <- apply(seer_model_decomp_res,2,function(x){x*100}) %>% data.frame()
# 
# seer_model_decomp_res1 <- seer_model_decomp_res %>% 
#   apply(.,2,round,2) %>% data.frame() %>% 
#   mutate(across(where(is.numeric), ~ sprintf("%.2f", .x)))
# 
