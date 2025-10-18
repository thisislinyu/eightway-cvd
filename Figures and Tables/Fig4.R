library(here)
library(dplyr)
library(purrr)
library(stringr)
## function for calculating mc sd
mc_sd_f <- function(data = NULL, ##df of 1000 outer loop
                    effect_type = "fe",
                    num_sample ="500",
                    outcome_type = "binary"){
  
  mc_sd_res <-   data  %>% 
    filter(n_sample==num_sample & outcome_type==outcome_type & effect_type == effect_type) %>% 
    select(c("var_indirect", "var_direct", "var_Z_cov",  "var_hosp","var_em", "var_cor", "var_covariate", "var_resid", 
             "var_indirect_prop", 
             "var_direct_prop", "var_Z_cov_prop", "var_hosp_prop","var_em_prop", "var_cor_prop", "var_covariate_prop", "var_resid_prop")) %>% 
    apply(.,2,as.numeric) %>% 
    data.frame() %>% 
    apply(.,2,sd) %>% data.frame() %>% 
    set_names("mc_sd") %>% t() %>% data.frame()
  
  # mc_sd_res$n_sample = n_sample
  # mc_sd_res$outcome_type = outcome_type
  #  mc_sd_res$effect_type = effect_type
  #  mc_sd_res$uncertain_type = "mc_sd"
  return(mc_sd_res)
  
}

## Read the results-----
  
## 1. Binary, hosp5----
  
### SE estimates
##read the SE estimates (inner loop):

#### nsample = 500----
library(dplyr)
library(stringr)
library(purrr)
## hosp5, nsample = 500
hosp5_res1_fe_se <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res1_fe_sd.rds") %>% do.call(rbind,.) %>%
  data.frame() %>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(starts_with("se_")) %>% 
  apply(.,2,as.numeric) %>% data.frame() %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  na.omit()

## warning because of characters in the last few columns (effect type etc.)
  
  
####nsample = 1000----

hosp5_res2_fe_sd_500 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res2_fe_sd_500.rds")%>% do.call(rbind,.)
hosp5_res2_fe_sd_1000 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res2_fe_sd_1000.rds")%>% do.call(rbind,.)

hosp5_res2_fe_se <- rbind(hosp5_res2_fe_sd_500,
                          hosp5_res2_fe_sd_1000) %>% 
  na.omit() %>% 
  data.frame()%>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  apply(.,2,as.numeric)%>% 
  data.frame()

### nsample = 2500-----

hosp5_res3_fe_sd_200 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res3_fe_sd_200.rds")%>% do.call(rbind,.) %>% data.frame()
hosp5_res3_fe_sd_400 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res3_fe_sd_400.rds")%>% do.call(rbind,.)%>% data.frame()
hosp5_res3_fe_sd_600 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res3_fe_sd_600.rds")%>% do.call(rbind,.)%>% data.frame()
hosp5_res3_fe_sd_800 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res3_fe_sd_800.rds")%>% do.call(rbind,.)%>% data.frame()
hosp5_res3_fe_sd_1000 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res3_fe_sd_1000.rds")%>% do.call(rbind,.)%>% data.frame()

hosp5_res3_fe_sd_null_batch2 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch2.rds")%>% do.call(rbind,.)
hosp5_res3_fe_sd_null_batch3 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch3.rds")%>% do.call(rbind,.)
hosp5_res3_fe_sd_null_batch4 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch4.rds")%>% do.call(rbind,.)
hosp5_res3_fe_sd_null_batch5 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch5.rds")%>% do.call(rbind,.)
hosp5_res3_fe_sd_null_batch6 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch6.rds")%>% do.call(rbind,.)
hosp5_res3_fe_sd_null_batch7 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch7.rds")%>% do.call(rbind,.)
hosp5_res3_fe_sd_null_batch8 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch8.rds")%>% do.call(rbind,.)
hosp5_res3_fe_sd_null_batch9 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch9.rds")%>% do.call(rbind,.)
hosp5_res3_fe_sd_null_batch10 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch10.rds")%>% do.call(rbind,.)
hosp5_res3_fe_sd_null_batch11 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res3_fe_sd_null_batch11.rds")%>% do.call(rbind,.)

hosp5_res3_tmp <- rbind(hosp5_res3_fe_sd_null_batch2,
             hosp5_res3_fe_sd_null_batch3,
             hosp5_res3_fe_sd_null_batch4,
             hosp5_res3_fe_sd_null_batch5,
             hosp5_res3_fe_sd_null_batch6,
             hosp5_res3_fe_sd_null_batch7,
             hosp5_res3_fe_sd_null_batch8,
             hosp5_res3_fe_sd_null_batch9,
             hosp5_res3_fe_sd_null_batch10,
             hosp5_res3_fe_sd_null_batch11
) %>% data.frame() %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") )%>% 
  apply(.,2,as.numeric) %>% 
  data.frame()


hosp5_res3_fe_se_0820 <- bind_rows(hosp5_res3_fe_sd_200,
                                   hosp5_res3_fe_sd_400,
                                   hosp5_res3_fe_sd_600,
                                   hosp5_res3_fe_sd_800,
                                   hosp5_res3_fe_sd_1000) %>% 
  na.omit() %>% 
  data.frame()%>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  apply(.,2,as.numeric) %>% 
  data.frame()

hosp5_res3_fe_se <- rbind(hosp5_res3_tmp,hosp5_res3_fe_se_0820)


### nsample = 5000----

hosp5_res4_fe_sd_200 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res4_fe_sd_200.rds")%>% do.call(rbind,.)
#hosp5_res4_fe_sd_400 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res4_fe_sd_400.rds")%>% do.call(rbind,.)
hosp5_res4_fe_sd_600 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res4_fe_sd_600.rds")%>% do.call(rbind,.)
hosp5_res4_fe_sd_800 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res4_fe_sd_800.rds")%>% do.call(rbind,.)
hosp5_res4_fe_sd_1000 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820/hosp5_res4_fe_sd_1000.rds")%>% do.call(rbind,.)


hosp5_res4_fe_sd_null_batch1 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res4_fe_sd_null_batch1.rds")

res_list <- lapply(1:19, function(i) {
  readRDS(paste0("~/DLSPH/Thesis/disparity/data/result data/0827/hosp5_res4_fe_sd_null_batch", i, ".rds"))
})

names(res_list) <- paste0("batch", 1:19)

hosp5_res4_tmp <- res_list %>% bind_rows()%>% 
  data.frame()%>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  apply(.,2,as.numeric) %>% 
  data.frame()


hosp5_res4_fe_se_0820 <- rbind(hosp5_res4_fe_sd_200,
                               # hosp5_res4_fe_sd_400,
                               hosp5_res4_fe_sd_600,
                               hosp5_res4_fe_sd_800,
                               hosp5_res4_fe_sd_1000) %>% 
  na.omit() %>% 
  data.frame()%>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  apply(.,2,as.numeric) %>% 
  data.frame()


hosp5_res4_fe_se <- rbind(hosp5_res4_tmp, hosp5_res4_fe_se_0820)



## the averaged se
hosp5_n500_avg_se <- apply(hosp5_res1_fe_se,2,mean) %>% 
  data.frame() %>% 
  set_names("avg_se") %>% 
  t() %>% data.frame()

hosp5_n1000_avg_se <- apply(hosp5_res2_fe_se,2,mean) %>% 
  data.frame() %>% 
  set_names("avg_se") %>% 
  t() %>% data.frame()


hosp5_n2500_avg_se <- apply(hosp5_res3_fe_se,2,mean) %>% 
  data.frame() %>% 
  set_names("avg_se") %>% 
  t() %>% data.frame()


hosp5_n5000_avg_se <- apply(hosp5_res4_fe_se,2,mean) %>% 
  data.frame() %>% 
  set_names("avg_se") %>% 
  t() %>% data.frame()


### point estimates/mc sd
## read the point estimates (outer loop)


hosp5_all_fe <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp5_all_fe.rds") %>% 
  bind_rows() 

## the mc SD

hosp5_n500_mc_sd <-mc_sd_f(data = hosp5_all_fe,
                           effect_type = "fe",
                           num_sample ="500",
                           outcome_type = "binary"
)%>% 
  set_names(colnames(hosp5_n500_avg_se))

hosp5_n1000_mc_sd <-mc_sd_f(data = hosp5_all_fe,
                            effect_type = "fe",
                            num_sample ="1000",
                            outcome_type = "binary"
) %>% 
  set_names(colnames(hosp5_n1000_avg_se)) 

hosp5_n2500_mc_sd <-mc_sd_f(data = hosp5_all_fe,
                            effect_type = "fe",
                            num_sample ="2500",
                            outcome_type = "binary"
)%>% 
  set_names(colnames(hosp5_n2500_avg_se))

hosp5_n5000_mc_sd <-mc_sd_f(data = hosp5_all_fe,
                            effect_type = "fe",
                            num_sample ="5000",
                            outcome_type = "binary"
)%>% 
  set_names(colnames(hosp5_n5000_avg_se))

hosp5_n500_uncertainty_res <- bind_rows(hosp5_n500_avg_se,hosp5_n500_mc_sd)

hosp5_n500_uncertainty_res$n_sample = "500"
hosp5_n500_uncertainty_res$outcome_type = "binary"
hosp5_n500_uncertainty_res$effect_type = "fe"
hosp5_n500_uncertainty_res$uncertain_type = rownames(hosp5_n500_uncertainty_res)



hosp5_n1000_uncertainty_res <- bind_rows(hosp5_n1000_avg_se,hosp5_n1000_mc_sd)

hosp5_n1000_uncertainty_res$n_sample = "1000"
hosp5_n1000_uncertainty_res$outcome_type = "binary"
hosp5_n1000_uncertainty_res$effect_type = "fe"
hosp5_n1000_uncertainty_res$uncertain_type = rownames(hosp5_n1000_uncertainty_res)


hosp5_n2500_uncertainty_res <- bind_rows(hosp5_n2500_avg_se,hosp5_n2500_mc_sd)

hosp5_n2500_uncertainty_res$n_sample = "2500"
hosp5_n2500_uncertainty_res$outcome_type = "binary"
hosp5_n2500_uncertainty_res$effect_type = "fe"
hosp5_n2500_uncertainty_res$uncertain_type = rownames(hosp5_n2500_uncertainty_res)

hosp5_n5000_uncertainty_res <- bind_rows(hosp5_n5000_avg_se,hosp5_n5000_mc_sd)

hosp5_n5000_uncertainty_res$n_sample = "5000"
hosp5_n5000_uncertainty_res$outcome_type = "binary"
hosp5_n5000_uncertainty_res$effect_type = "fe"
hosp5_n5000_uncertainty_res$uncertain_type = rownames(hosp5_n5000_uncertainty_res)

hosp5_uncertain_res <- rbind(hosp5_n500_uncertainty_res,           hosp5_n1000_uncertainty_res,
                             hosp5_n2500_uncertainty_res,
                             hosp5_n5000_uncertainty_res) %>% 
  select("n_sample", "outcome_type", "effect_type", 
         "uncertain_type",everything())




library(DT)
hosp5_uncertain_res %>% datatable()



## 2. Binary, hosp10-----


hosp10_all_fe <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0612/hosp10_all_fe.rds") %>% 
  bind_rows()



### nsample = 500----

hosp10_res1_fe_sd_500 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820arch1/hosp10_res1_fe_sd_500.rds")%>% do.call(rbind,.)
hosp10_res1_fe_sd_1000 <- readRDS("~/DLSPH/Thesis/disparity/data/result data/0820arch1/hosp10_res1_fe_sd_1000.rds")%>% do.call(rbind,.)


hosp10_res1_fe_se <- rbind(hosp10_res1_fe_sd_500,
                           hosp10_res1_fe_sd_1000) %>% 
  na.omit() %>% 
  data.frame()%>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  apply(.,2,as.numeric)%>% 
  data.frame()


hosp10_n500_avg_se <- apply(hosp10_res1_fe_se,2,mean) %>% 
  data.frame() %>% 
  set_names("avg_se") %>% 
  t() %>% data.frame()



hosp10_n500_mc_sd <-mc_sd_f(data = hosp10_all_fe,
                            effect_type = "fe",
                            num_sample ="500",
                            outcome_type = "binary"
) %>% 
  set_names(colnames(hosp10_n500_avg_se))




hosp10_n500_uncertainty_res <- bind_rows(hosp10_n500_avg_se,hosp10_n500_mc_sd)

hosp10_n500_uncertainty_res$n_sample = "500"
hosp10_n500_uncertainty_res$outcome_type = "binary"
hosp10_n500_uncertainty_res$effect_type = "fe"
hosp10_n500_uncertainty_res$uncertain_type = rownames(hosp10_n500_uncertainty_res)




###nsample = 1000------

library(tidyverse)
hosp10_res2_fe_se <- list.files(
  path = "~/DLSPH/Thesis/disparity/data/result data/0903/",
  pattern = "^hosp10_res2_fe_sd_batch[0-9]+\\.rds$",
  full.names = TRUE
) %>%
  map(readRDS)  %>%
  flatten()%>% bind_rows() %>% 
  na.omit() %>% 
  data.frame()%>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  apply(.,2,as.numeric)%>% 
  data.frame()

hosp10_n1000_avg_se <- apply(hosp10_res2_fe_se,2,mean) %>% 
  data.frame() %>% 
  set_names("avg_se") %>% 
  t() %>% data.frame()




hosp10_n1000_mc_sd <-mc_sd_f(data = hosp10_all_fe,
                             effect_type = "fe",
                             num_sample ="1000",
                             outcome_type = "binary"
) %>% 
  set_names(colnames(hosp10_n1000_avg_se))


hosp10_n1000_uncertainty_res <- bind_rows(hosp10_n1000_avg_se,hosp10_n1000_mc_sd)

hosp10_n1000_uncertainty_res$n_sample = "1000"
hosp10_n1000_uncertainty_res$outcome_type = "binary"
hosp10_n1000_uncertainty_res$effect_type = "fe"
hosp10_n1000_uncertainty_res$uncertain_type = rownames(hosp10_n1000_uncertainty_res)



### nsample = 2500------

library(tidyverse)
hosp10_res3_fe_se <- list.files(
  path = "~/DLSPH/Thesis/disparity/data/result data/0903/",
  pattern = "^hosp10_res3_fe_sd_batch[0-9]+\\.rds$",
  full.names = TRUE
) %>%
  map(readRDS)  %>%
  flatten()%>% bind_rows() %>% 
  na.omit() %>% 
  data.frame()%>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  apply(.,2,as.numeric)%>% 
  data.frame()

hosp10_res3_fe_null_se <- list.files(
  path = "~/DLSPH/Thesis/disparity/data/result data/0903/",
  pattern = "^hosp10_res3_fe_sd_null_batch[0-9]+\\.rds$",
  full.names = TRUE
) %>%
  map(readRDS)  %>%
  flatten()%>% bind_rows() %>% 
  na.omit() %>% 
  data.frame()%>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  apply(.,2,as.numeric)%>% 
  data.frame()


hosp10_res3_fe_se <- rbind(hosp10_res3_fe_se,hosp10_res3_fe_null_se)


hosp10_n2500_avg_se <- apply(hosp10_res3_fe_se,2,mean) %>% 
  data.frame() %>% 
  set_names("avg_se") %>% 
  t() %>% data.frame()

hosp10_n2500_mc_sd <-mc_sd_f(data = hosp10_all_fe,
                             effect_type = "fe",
                             num_sample ="2500",
                             outcome_type = "binary"
) %>% 
  set_names(colnames(hosp10_n2500_avg_se))




hosp10_n2500_uncertainty_res <- bind_rows(hosp10_n2500_avg_se,hosp10_n2500_mc_sd)

hosp10_n2500_uncertainty_res$n_sample = "2500"
hosp10_n2500_uncertainty_res$outcome_type = "binary"
hosp10_n2500_uncertainty_res$effect_type = "fe"
hosp10_n2500_uncertainty_res$uncertain_type = rownames(hosp10_n2500_uncertainty_res)



###nsample = 5000------

hosp10_res4_fe_se <- list.files(
  path = "~/DLSPH/Thesis/disparity/data/result data/0903/",
  pattern = "^hosp10_res4_fe_sd_batch[0-9]+\\.rds$",
  full.names = TRUE
) %>%
  map(readRDS)  %>%
  flatten()%>% do.call(rbind,.) %>% 
  na.omit() %>% 
  data.frame()%>% 
  filter(!str_detect(var_margin,"Error") ) %>% 
  select(c("se_var_indirect", "se_var_direct", 
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop", 
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop", 
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>% 
  apply(.,2,as.numeric)%>% 
  data.frame()

hosp10_res4_fe_null_se <- list.files(
  path = "~/DLSPH/Thesis/disparity/data/result data/0903/",
  pattern = "^hosp10_res4_fe_sd_null_batch[0-9]+\\.rds$",
  full.names = TRUE
) %>%
  map(readRDS)  %>%
  flatten()%>% do.call(rbind,.) %>%
  na.omit() %>%
  data.frame()%>%
  filter(!str_detect(var_margin,"Error") ) %>%
  select(c("se_var_indirect", "se_var_direct",
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop",
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop",
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>%
  apply(.,2,as.numeric)%>%
  data.frame()


hosp10_res4_fe_null1_se <- list.files(
  path = "~/DLSPH/Thesis/disparity/data/result data/0903/",
  pattern = "^hosp10_res4_fe_sd_null1_batch[0-9]+\\.rds$",
  full.names = TRUE
) %>%
  map(readRDS)  %>%
  flatten()%>% do.call(rbind,.) %>%
  na.omit() %>%
  data.frame()%>%
  filter(!str_detect(var_margin,"Error") ) %>%
  select(c("se_var_indirect", "se_var_direct",
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop",
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop",
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>%
  apply(.,2,as.numeric)%>%
  data.frame()

hosp10_res4_fe_null2_se <- list.files(
  path = "~/DLSPH/Thesis/disparity/data/result data/0903/",
  pattern = "^hosp10_res4_fe_sd_null2_batch[0-9]+\\.rds$",
  full.names = TRUE
) %>%
  map(readRDS)  %>%
  flatten()%>% do.call(rbind,.) %>%
  na.omit() %>%
  data.frame()%>%
  filter(!str_detect(var_margin,"Error") ) %>%
  select(c("se_var_indirect", "se_var_direct",
           "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate", "se_var_resid", "se_var_indirect_prop", "se_var_direct_prop",
           "se_var_Z_cov_prop","se_var_hosp_prop",
           "se_var_em_prop",
           "se_var_cor_prop","se_var_covariate_prop",  "se_var_resid_prop") ) %>%
  apply(.,2,as.numeric)%>%
  data.frame()


hosp10_res4_fe_se <- rbind(hosp10_res4_fe_se,
                           hosp10_res4_fe_null_se,
                           hosp10_res4_fe_null1_se,
                           hosp10_res4_fe_null2_se
)




hosp10_n5000_avg_se <- apply(hosp10_res4_fe_se,2,mean) %>% 
  data.frame() %>% 
  set_names("avg_se") %>% 
  t() %>% data.frame()




hosp10_n5000_mc_sd <-mc_sd_f(data = hosp10_all_fe,
                             effect_type = "fe",
                             num_sample ="5000",
                             outcome_type = "binary"
) %>% 
  set_names(colnames(hosp10_n5000_avg_se))




hosp10_n5000_uncertainty_res <- bind_rows(hosp10_n5000_avg_se,hosp10_n5000_mc_sd)

hosp10_n5000_uncertainty_res$n_sample = "5000"
hosp10_n5000_uncertainty_res$outcome_type = "binary"
hosp10_n5000_uncertainty_res$effect_type = "fe"
hosp10_n5000_uncertainty_res$uncertain_type = rownames(hosp10_n5000_uncertainty_res)


### summary


hosp10_uncertain_res <- rbind(hosp10_n500_uncertainty_res,           hosp10_n1000_uncertainty_res,
                              hosp10_n2500_uncertainty_res,
                              hosp10_n5000_uncertainty_res
) %>% 
  select("n_sample", "outcome_type", "effect_type", 
         "uncertain_type",everything())


hosp10_uncertain_res %>% datatable()


## Manuscript: Figure 4------

### hosp5 binary

hosp5_bin_long <- hosp5_uncertain_res %>%
  pivot_longer(
    cols = starts_with("se_var_"),
    names_to = "component",
    values_to = "value"
  ) %>%
  mutate(
    type = case_when(
      grepl("avg_se", uncertain_type) ~ "avg_se",
      grepl("mc_sd", uncertain_type) ~ "mc_sd"
    ),
    n_sample = as.factor(n_sample)
  )


components_main <- c("se_var_indirect", "se_var_direct", "se_var_Z_cov",
                     "se_var_hosp", "se_var_em", "se_var_cor",
                     "se_var_covariate", "se_var_resid")
hosp5_bin_long <- hosp5_bin_long %>% filter(component %in% components_main)




hosp5_bin_long$n_sample  <- factor(hosp5_bin_long$n_sample, levels = c(500,1000,2500,5000))
hosp5_bin_long$component  <- factor(x = hosp5_bin_long$component, levels = c( 
  "se_var_indirect", "se_var_direct", "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate",
  "se_var_resid"),labels = c("Group indirect effect", 
                             "Group direct effect", "Group covariance", "Main hospital effect", "Effect modification", 
                             "Differential selection", "Case-mix", "Residual"))
hosp5_bin_long$type = factor(hosp5_bin_long$type,levels = c("avg_se","mc_sd"),labels = c("Averaged standard error (Averaged SE)","Monte Carlo standard deviation (Monte Carlo SD)"))


hosp5_bin_long$n_hosp <- "5"

### hosp10 binary


hosp10_bin_long <- hosp10_uncertain_res %>%
  pivot_longer(
    cols = starts_with("se_var_"),
    names_to = "component",
    values_to = "value"
  ) %>%
  mutate(
    type = case_when(
      grepl("avg_se", uncertain_type) ~ "avg_se",
      grepl("mc_sd", uncertain_type) ~ "mc_sd"
    ),
    n_sample = as.factor(n_sample)
  )


components_main <- c("se_var_indirect", "se_var_direct", "se_var_Z_cov",
                     "se_var_hosp", "se_var_em", "se_var_cor",
                     "se_var_covariate", "se_var_resid")
hosp10_bin_long <- hosp10_bin_long %>% filter(component %in% components_main)




hosp10_bin_long$n_sample  <- factor(hosp10_bin_long$n_sample, levels = c(500,1000,2500,5000))
hosp10_bin_long$component  <- factor(x = hosp10_bin_long$component, levels = c( 
  "se_var_indirect", "se_var_direct", "se_var_Z_cov","se_var_hosp", "se_var_em", "se_var_cor","se_var_covariate",
  "se_var_resid"),labels = c("Group indirect effect", 
                             "Group direct effect", "Group covariance", "Main hospital effect", "Effect modification", 
                             "Differential selection", "Case-mix", "Residual"))
hosp10_bin_long$type = factor(hosp10_bin_long$type,levels = c("avg_se","mc_sd"),labels = c("Averaged standard error (Averaged SE)","Monte Carlo standard deviation (Monte Carlo SD)"))

hosp10_bin_long$n_hosp <- "10"


### combined results


bin_long <- rbind(hosp5_bin_long,hosp10_bin_long)

bin_long$n_hosp <- factor(bin_long$n_hosp,levels = c(5,10),labels = c("J = 5","J = 10"))



# ] mc_sd / avg_se
df_ratio_bin <- bin_long %>%
  select(-type)%>%
  group_by(n_sample, component) %>%
  pivot_wider(names_from = uncertain_type, values_from = value) %>%
  mutate(ratio = avg_se/mc_sd,
         diff = avg_se- mc_sd )

##### Figure 4----

library(ggplot2)
library(ggh4x)




df_ratio_bin$Component = df_ratio_bin$component

bin_diff_plot <- ggplot(df_ratio_bin, aes(
  x = n_sample, y = diff,
  group = Component,
  shape = Component, fill = Component, linetype = Component
)) +
  ggh4x::facet_wrap2(~n_hosp, scales = "free", ncol = 2) +
  geom_line(size = 0.6, color = "black") +
  geom_point(size = 2.5, stroke = 0.6, color = "black") +
  scale_shape_manual(values = c(21, 22, 23, 24, 25, 0, 5, 7)) +  
  # scale_linetype_manual(values = c(
  #   "solid", "dashed", "dotted", "dotdash",
  #   "longdash", "twodash", "solid", "dashed"
  # )) +
  scale_fill_grey(start = 0.9, end = 0.3) +
  theme_bw(base_size = 11) +
  theme(
    axis.text = element_text(size = 14),  
    axis.title = element_text(size = 14), 
    strip.text = element_text(size = 16),  
    legend.text = element_text(size = 14), 
    legend.title = element_text(size = 14),
    legend.position = "bottom",
    # legend.title = element_blank(),
    panel.grid.minor = element_blank(),
    strip.background = element_rect(fill = "grey90", color = NA)
  ) +
  xlab("Sample size")+
  ylab("Difference between Monte Carlo SD and Averaged SE")


ggsave(
  bin_diff_plot,
  filename = here("figure","result figure","1017","bin_diff_plot.pdf"),
  width = 16,
  height = 8
)

# ## colored
# bin_diff_plot <- ggplot(df_ratio_bin, aes(x = n_sample, y = diff, group = component,
#                                           shape = component)) +
#   ggh4x::facet_wrap2(~n_hosp, scales = "free", ncol = 2)+
#   geom_line(size = 0.5) +
#   geom_point(size = 2, fill = "white") +
#   geom_hline(yintercept = 0, linetype = "dashed", color = "black") +
#   scale_linetype_manual(values = c(
#     "solid", "dashed", "dotted", "dotdash", 
#     "longdash", "twodash", "solid", "dashed"
#   ))
#   labs(
#     # title = "Ratio of Monte Carlo SD / Average SE by Component",
#     x = "Sample size",
#     y = "mc_sd / avg_se",
#     color = "Component"
#   ) +
#   ylab("Difference between Monte Carlo SD and Averaged SE")+
#   # ylim(c(-0.1,0.1))+
#   theme_bw()+
#   scale_color_manual(
#     values = c(
#       "Group indirect effect"   = "#1f77b4",
#       "Group direct effect"     = "#ff7f0e",
#       "Group covariance"        = "#2ca02c",
#       "Main hospital effect"    = "#d62728",
#       "Effect modification"     = "#9467bd",
#       "Differential selection"  = "#8c564b",
#       "Case-mix"                = "#e377c2",
#       "Residual"                = "#7f7f7f"
#     )
#   )+
#   theme(#legend.position = "bottom",
#     
#     axis.text = element_text(size = 14),  
#     axis.title = element_text(size = 14), 
#     strip.text = element_text(size = 16),  
#     legend.text = element_text(size = 14), 
#     legend.title = element_text(size = 14))
# ggsave(bin_diff_plot,file = here("figure","result figure","0827","bin_diff_plot.png"),width= 16, height = 10, dpi = 300)
# 
# bin_diff_plot
