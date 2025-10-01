library(here)
library(kableExtra)
library(tableone)
source(here("R","libs.R"))
source(here("R","seer","read_seer_dat.R"))


eda_dat <- work_dat %>% 
  select("registry", "agecont", "MAR_STAT1", "yearcont","income3", "stage3", "URBAN" ,"race")

eda_dat$stage3 <- factor(eda_dat$stage3,levels = c("1","2","3"),labels = c(paste0("Stage ",c(1:3))) )
eda_dat$income3 <-factor(eda_dat$income3, levels = c(1:3), labels = c(" below 60,000", " 60000 - 74999","above 75000"))

eda_dat$year_group <- cut(
  work_dat$yearcont,
  breaks = seq(2000, 2021, by = 3),  
  right = TRUE,
  labels = c(
    "(2000, 2003]", "(2003, 2006]", "(2006, 2009]", "(2009, 2012]", 
   " (2012, 2015]", "(2015, 2018]" ,"(2018, 2020]"
  )
 
)




tab1 <- CreateTableOne(
  vars =  c("registry", "agecont", "MAR_STAT1", "year_group","income3", "stage3", "URBAN" ),
  data = eda_dat,
  strata = "race",
  test = FALSE, # mute P-value calculation;
  smd = TRUE,
  addOverall = FALSE
)



tableA1_df <- print(tab1, quote = FALSE, noSpaces = TRUE, printToggle = FALSE)


rownames(tableA1_df) <- c("n", "Registry (\\%)", "   California", "   Connecticut", "   Georgia", 
                          "   Hawaii", "   Iowa", "   Kentucky", "   Louisiana", "   New Jersey", 
                          "   New Mexico", "   Seattle (Puget Sound)", "   Utah", "Age at Diagnosis (mean (SD))", 
                          "Married (\\%)", "Year at Diagnosis","   (2000, 2003]", 
                          "   (2003, 2006]", "   (2006, 2009]", "   (2009, 2012]", "    (2012, 2015]", 
                          "   (2015, 2018]", "   (2018, 2020]", "Income (\\%)", 
                          "    Below 60,000", "    60000 - 74999", "   Above 75000", "Cancer Stage (\\%)", 
                          "   Stage 1", "   Stage 2", "   Stage 3", "Urban Residence (\\%)")

knitr::kable(tableA1_df,
             format = "html",
             # col.names = c(
             #   " ",
             #   "Overall",
             #   "No brachytherapy",
             #   "brachytherapy"
             # )
)



tableA1_latex <- kable(
  tableA1_df,
  format = "latex",
  booktabs = TRUE,
  escape = FALSE,
  col.names = c(
    "Race/ethnicity",
    "\\shortstack{Non-Hispanic \\\\ White}",
    "\\shortstack{Non-Hispanic \\\\ Black}",
    "\\shortstack{Hispanic \\\\ (All Races)}",
    "\\shortstack{Non-Hispanic \\\\ Asian or Pacific Islander}"
  ),
  align = c("l", rep("c", ncol(table1)-1)),
  caption = "Distribution of demographic and clinical characteristics by race/ethnicity among 8,072 cervical cancer patients in the SEER database."
)%>%
  kable_styling(latex_options = c("hold_position"))  %>%
  row_spec(0, bold = TRUE)


tableA1_latex <- gsub("\\\\addlinespace", "", tableA1_latex) ## booktabs add addlinespace automatically, remove
save_kable(tableA1_latex, "/Users/yulin/Dropbox/manuscript_1/Tables/latex_tableA1.tex")


writeLines(tableA1_latex, "tableA1.tex")
  