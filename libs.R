library(DT) ## datatable()
library(tibble) ## tibble()
library(dplyr)
library(stringr)
library(parallel)
library(data.table) #rbindlist()
library(here)
library(nnet)
library(tictoc)
library(lme4)
library(blme)
library(randomForest)
library(mlr3)
library(mlr3learners)
library(mlr3tuning)
library(ranger)
library(caret)
library(forcats)
library(tidymodels)
library(pROC)
library(xgboost) ## xgb.DMatrix
library(brms)## posterior_predict
library(VGAM)
library(tableone)
library(haven)
library(utils) ## generate pairwise combn


# > R.version
# _                           
# platform       x86_64-apple-darwin20       
# arch           x86_64                      
# os             darwin20                    
# system         x86_64, darwin20            
# status                                     
# major          4                           
# minor          3.1                         
# year           2023                        
# month          06                          
# day            16                          
# svn rev        84548                       
# language       R                           
# version.string R version 4.3.1 (2023-06-16)
# nickname       Beagle Scouts               
# > pkgs <- c(
#   +     "DT",
#   +     "tibble",
#   +     "dplyr",
#   +     "stringr",
#   +     "parallel",
#   +     "data.table",
#   +     "here",
#   +     "nnet",
#   +     "tictoc",
#   +     "lme4",
#   +     "blme",
#   +     "randomForest",
#   +     "mlr3",
#   +     "mlr3learners",
#   +     "mlr3tuning",
#   +     "ranger",
#   +     "caret",
#   +     "forcats",
#   +     "tidymodels",
#   +     "pROC",
#   +     "xgboost",
#   +     "brms",
#   +     "VGAM",
#   +     "tableone",
#   +     "haven",
#   +     "utils"
#   + )
# > 
#   > sapply(pkgs, packageVersion)
# $DT
# [1]  0 33
# 
# $tibble
# [1] 3 2 1
# 
# $dplyr
# [1] 1 1 4
# 
# $stringr
# [1] 1 5 1
# 
# $parallel
# [1] 4 3 1
# 
# $data.table
# [1]  1 16  4
# 
# $here
# [1] 1 0 1
# 
# $nnet
# [1]  7  3 19
# 
# $tictoc
# [1] 1 2 1
# 
# $lme4
# [1]  1  1 35  5
# 
# $blme
# [1] 1 0 6
# 
# $randomForest
# [1] 4 7 1 2
# 
# $mlr3
# [1]  0 22  1
# 
# $mlr3learners
# [1] 0 9 0
# 
# $mlr3tuning
# [1] 1 2 1
# 
# $ranger
# [1]  0 16  0
# 
# $caret
# [1]  6  0 94
# 
# $forcats
# [1] 1 0 0
# 
# $tidymodels
# [1] 1 1 1
# 
# $pROC
# [1]  1 18  5
# 
# $xgboost
# [1] 1 7 8 1
# 
# $brms
# [1]  2 22  0
# 
# $VGAM
# [1]  1  1 13
# 
# $tableone
# [1]  0 13  2
# 
# $haven
# [1] 2 5 4
# 
# $utils
# [1] 4 3 1
