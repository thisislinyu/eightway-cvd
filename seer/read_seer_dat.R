
seer <- read_sas("~/DLSPH/Thesis/from Amy/SEER shared with Lin/cervix11.sas7bdat")

## pre-processing data
seer$AGECAT <- factor(seer$AGECAT,
                      levels = c(1:5),
                      labels = c("<50", "≥50-59", "≥60-69", "≥70-79", "≥80")
)

seer$MAR_STAT1 <- factor(seer$MAR_STAT1,
                         levels = c(1, 2, 9),
                         labels = c("Single/divorced/widowed", "Married", "Unknown")
)

seer$YEARCAT <- factor(seer$YEARCAT,
                       levels = c(0:5),
                       labels = c(
                         "2000-2003", "2004-2006", "2007-2010", "2011-2014",
                         "2015-2017", "2018-2020"
                       )
)
seer$GRADE1 <- factor(seer$GRADE1,
                      levels = c(1, 2, 3, 9),
                      labels = c(
                        "Well differentiated",
                        "Moderately differentiated",
                        "Poorly differentiated",
                        "Unknown"
                      )
)

seer$STAGEC <- factor(seer$STAGEC,
                      levels = c(1, 2, 3, 4),
                      labels = c("IB2", "II", "III", "IVA")
)

seer$URBAN <- factor(seer$URBAN,
                     levels = c(0, 1, 9),
                     labels = c("No", "Yes", "Unknown")
)

# check which continuous age variable should be used 
# age_dat <- seer %>% select(starts_with("Age") | starts_with("AGE"))
# dismatchage_dat <- age_dat[(age_dat$Agerecodewithsingle_ages_and_85!=age_dat$Agerecodewithsingle_ages_and_90),]

# subset of data in the seer paper
seer_dat <- seer %>%
  select(
    BRACHY, 
    SEERregistrywithCAandGAaswholes,
    RaceandoriginrecodeNHWNHBNHAIAN,
    # AGECAT,
    Agerecodewithsingle_ages_and_90n,
    MAR_STAT1,
    income,
    #YEARCAT,
    Year_of_diagnosisn,
    # NEW_HISTO,
    #  GRADE1,
    STAGEC,
    URBAN
  ) %>%
  mutate(
    # YEARCAT = as.factor(YEARCAT),
    # AGECAT = as.factor(AGECAT),
    MAR_STAT1 = as.factor(MAR_STAT1),
    income = as.factor(income),
    #GRADE1 = as.factor(GRADE1),
    STAGEC = as.factor(STAGEC),
    BRACHY = as.factor(BRACHY)
  ) %>%
  rename(
    registry = SEERregistrywithCAandGAaswholes ,
    race = RaceandoriginrecodeNHWNHBNHAIAN,
    agecont = Agerecodewithsingle_ages_and_90n,
    yearcont = Year_of_diagnosisn
  ) %>%
  filter(URBAN != "Unknown") %>%
  filter(race!="Non-Hispanic Unknown Race") %>% 
  filter(MAR_STAT1 != "Unknown") %>%
  filter(registry != "Alaska Natives") %>% 
  mutate(registry = as.character(registry) %>% as.factor(),
         URBAN = as.character(URBAN) %>% as.factor(),
         MAR_STAT1 = as.character(MAR_STAT1) %>% as.factor()
  ) %>% 
  select(BRACHY,registry,race,everything()) 

work_dat <- seer_dat %>% 
  mutate(stage3 = ifelse( (STAGEC=="III" | STAGEC=="IVA"),"3",STAGEC) %>% as.factor() ) %>% 
  mutate(income3 = ifelse( (income=="< $45,000" | income == "$45,000 -"),"1" ,income  ) %>% as.factor()) %>% 
  filter(race!="Non-Hispanic American Indian/Alaska Native") %>% 
  mutate( race = as.character(race) %>% as.factor()) %>% 
  select(-STAGEC, -income) %>% 
  mutate(agecont_scale = as.numeric(scale(as.numeric(agecont))),
         yearcont_scale = as.numeric(scale(as.numeric(yearcont))) )

work_dat$race <- factor(work_dat$race,
                        levels = c("Non-Hispanic Black", 
                                   "Hispanic (All Races)", "Non-Hispanic Asian or Pacific Islander", 
                                   "Non-Hispanic White"),
                        labels = c("Black","Hispanic","Asian_Pacific","White")
                        
)


work_dat$race = relevel(work_dat$race ,ref="White")

work_dat$MAR_STAT1 <- factor(work_dat$MAR_STAT1,
                             levels = c("Married", 
                                        "Single/divorced/widowed"),
                             labels = c("Married","Single_divorced_widowed")
                             
)

work_dat$MAR_STAT1 = relevel(work_dat$MAR_STAT1, ref = "Single_divorced_widowed")
# work_dat$YEARCAT = relevel(work_dat$YEARCAT,ref = "2004-2006")
work_dat$registry = relevel(work_dat$registry,ref = "California") 
work_dat$income3 <- factor(work_dat$income3,
                           levels = c("1","3","4"),
                           labels = c("1","2","3")
)

work_dat$income3 = relevel(work_dat$income3, ref = "3")
work_dat$stage3 = relevel(work_dat$stage3,ref = "3")

work_dat$A = work_dat$registry

work_dat$Z = work_dat$race

work_dat$true_Y_bin = work_dat$BRACHY

work_dat$Z <- factor(work_dat$Z,
                     levels = c("Black",
                                "Hispanic", "Asian_Pacific",
                                "White"),
                     labels = c("1","2","3","4")
                     
)

work_dat$A <- factor(work_dat$A,
                     levels = c("California","Louisiana",
                                 "Connecticut", "Georgia", "Hawaii", "Iowa", "Kentucky",
                                "New Jersey", "New Mexico", "Seattle (Puget Sound)", "Utah"),
                     labels = as.character(c(1: length(levels(work_dat$A))  ))
)
