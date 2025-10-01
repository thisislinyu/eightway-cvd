### read data-----

library(here)
source(here("R", "libs.R"))
# source(here("R","seer_decompose.R"))

source(here("R", "seer", "read_seer_dat.R"))

### create bootstrap datasets
set.seed(1017)
n_boot <- 1000
boot_seer_list <- lapply(c(1:n_boot), function(x) {
  subid <- sample(c(1:nrow(work_dat)), replace = TRUE)
  boot_dat <- work_dat[subid, ]
})

saveRDS(boot_dat_list, file = here("data", "seer data", "boot_seer_list.rds"))
