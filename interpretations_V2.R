library(tidyverse)
library(readxl)



# load the data extraction file
df <- read_excel("O:/OZG5/PolitievoertuigenTerPlaatse/Documents/scoping review/data/PRT_coding_v9_10_10_2022.xlsx", sheet = "extractions", na = '-') %>% 
  mutate(across(where(is.character), str_trim)) %>%
  mutate(IV_label = tolower(IV_label))

# make a list of all multiple and simple regression analyses
list_multiple = c("OLS regression", "Hierachical Lineair Model", "Kruskal-Wallis", "Ordinal Logit Model", "Difference in difference in differences (DDD)", "Multiple regression", "Multiple Classification Analysis", "ANOVA", "Two Stage Least Squares Regressions of Residuals with constant monthly fixed effect")
list_simple = c("Log Rank test", "Mann-Whitney U-test", "T-test", "% diff based on descriptives", "descriptives", "Simple correlation", "Rank correlation", "Z-test", "Chi-squared test")


# interpret the data extraction file
df <- df %>%
  mutate(Percentage = case_when(
    sampleORpopulation == "population" & !is.na(median_dv) ~ ((median_iv/median_dv)-1),
    sampleORpopulation == "population" & is.na(mean_intervention) ~ ((mean_iv/mean_dv)-1),
    sampleORpopulation == "population" ~ ((mean_intervention/mean_nonintervention)-1))) %>%
  mutate(B_perc = case_when(
    metric == 'B' & DV_transformations == 'ln' ~ value/log(mean_dv),
    metric == 'B' ~ value/mean_dv)) %>%
  mutate(D = case_when(
    sampleORpopulation == 'sample' & !is.na(sd_nonintervention) & !is.na(sd_intervention) ~ (mean_nonintervention - mean_intervention)/sqrt((((n_nonintervention-1)*sd_nonintervention^2) + ((n_intervention-1)*sd_intervention^2))/((n_nonintervention-1)+(n_intervention-1))),
    sampleORpopulation == 'sample' & !is.na(sd_dv) & !is.na(sd_iv) ~ (mean_dv - mean_iv)/sqrt((((N-1)*sd_dv^2) + ((N-1)*sd_iv^2))/((N-1)+(N-1))))) %>%
  mutate(Beta = case_when(
    metric == 'B' ~ as.numeric(value)*(model_sd_iv/model_sd_dv)
  )) %>% 
  mutate(R = case_when(
    metric == 'Z' & !is.na(value) & !is.na(N) ~ effectsize::z_to_r(z = as.numeric(value), n = N)[,1],
    metric == 't' ~ (as.numeric(value)/sqrt((as.numeric(value)^2) + (N-1))) )) %>%                                          # ?t_to_r() 
  mutate(OR = case_when(
    metric == 'B_logit' ~ exp(value)
  )) %>%
  mutate(final_metric = case_when(                                                                    # Final_metric 
    !is.na(B_perc) ~ 'B_perc',
    !is.na(Percentage) ~ 'Percentage',
    !is.na(OR) ~ 'OR',
    metric == 'Beta' ~ 'Beta',
    !is.na(Beta) ~ 'Beta',
    metric == 'R' ~ 'R',
    !is.na(D) ~ 'D',
    !is.na(R) ~ 'R'
    # !is.na(Phi) ~ Phi
  )) %>%
  mutate(final_value = case_when(                                                                     # Final_value
    final_metric == 'Beta' & is.na(Beta) ~ round(value,2),
    final_metric == 'Beta' & !is.na(Beta) ~ round(Beta,2),
    final_metric == 'D' ~ round(D,2),
    final_metric == 'R' & is.na(R) ~ round(value,2),
    final_metric == 'R' & !is.na(R) ~ round(R,2),
    final_metric == 'OR' ~ round(OR,2),
    final_metric == 'B_perc'  ~ round(B_perc,2),
    final_metric == 'Percentage' ~ round(Percentage,2))) %>%
  mutate(final_interpretation = case_when(                                                            # Final_interpretation 
    final_metric == 'Beta' & abs(final_value)<0.1 ~ 'very small',
    final_metric == 'Beta' & between(abs(final_value),0.1,0.3) ~ 'small',
    final_metric == 'Beta' & between(abs(final_value),0.3,0.5) ~ 'medium',
    final_metric == 'Beta' & abs(final_value)>0.5 ~ 'large',
    final_metric == 'R' & abs(final_value) <0.1 ~ 'very small',                                       #Cohen1988
    final_metric == 'R' & between(abs(final_value), 0.1,0.3) ~ 'small',                               #Cohen1988
    final_metric == 'R' & between(abs(final_value), 0.3,0.5) ~ 'medium',                              #Cohen1988
    final_metric == 'R' & abs(final_value)>0.5 ~ 'large',                                             #Cohen1988
    final_metric == 'D' & between(abs(final_value), 0,0.2) ~ 'very small',                            #Cohen1988
    final_metric == 'D' & between(abs(final_value), 0.2,0.5) ~ 'small',                               #Cohen1988
    final_metric == 'D' & between(abs(final_value), 0.5, 0.8) ~ 'medium',                             #Cohen1988
    final_metric == 'D' & abs(final_value)>0.8 ~ 'large',                                             #Cohen1988   
    final_metric == 'OR' & abs(final_value)<1.44 ~ 'very small',                                      #Cohen1988
    final_metric == 'OR' & between(abs(final_value),1.44,2.48) ~ 'small',                             #Cohen1988
    final_metric == 'OR' & between(abs(final_value),2.48,4.27) ~ 'medium',                            #Cohen1988
    final_metric == 'OR' & abs(final_value)>4.27 ~ 'large',                                           #Cohen1988
    final_metric == 'Percentage' & abs(final_value)<0.1 ~ 'very small',
    final_metric == 'Percentage' & between(abs(final_value),0.1,0.3) ~ 'small',
    final_metric == 'Percentage' & between(abs(final_value),0.3,0.5) ~ 'medium',
    final_metric == 'Percentage' & abs(final_value)>0.5 ~ 'large',
    final_metric == 'B_perc' & abs(final_value)<0.1 ~ 'very small',
    final_metric == 'B_perc' & between(abs(final_value),0.1,0.3) ~ 'small',
    final_metric == 'B_perc' & between(abs(final_value),0.3,0.5) ~ 'medium',
    final_metric == 'B_perc' & abs(final_value)>0.5 ~ 'large')) %>%
  mutate(final_direction = case_when(                                                                 # Final_direction
    IV_type == 'nominal' ~ 'none',
    IV_type == 'dichotomous' ~ 'none',
    final_value > 0 ~ '+',
    final_value < 0 ~ '-',
    final_value == 0 ~ 'none',
    value > 0 ~ '+',
    value < 0 ~ '-',
    value == 0 ~ 'none'
  )) %>%
  mutate(final_p = case_when(                                                                         # Final_p
    is.na(significance) ~ '',
    significance > 0.05 ~ '',
    between(significance,0.01,0.05) ~ '*',
    between(significance,0.001,0.01) ~ '**',
    between(significance,0,0.001) ~ '***',
    significance == '*' ~ '*',
    significance == '**' ~ '**',
    significance == '***' ~ '***',
    significance == '#' ~ '',
    significance == '?' ~ '?'
  )) %>%
  mutate(final_sign = case_when(                                                                     # Final_sign
    sampleORpopulation == 'population' ~ 'non applicable',
    is.na(final_p) ~ 'non sign.',
    final_p == '?' ~ 'unknown',
    !is.na(final_p) ~ 'sign.'
  )) %>%
  mutate(correlation_type = case_when(                                                               # Correlation_type
    `correlation_test` %in% list_multiple ~ 'multiple',
    `correlation_test` %in% list_simple ~ 'simple'
  )) %>%
  filter(!is.na(final_value)) #%>%
  # filter(final_metric == 'B_perc')


# output results table
df_sum <- df %>%
  select('IV', 'category', 'subcategory', 'final_interpretation', 'final_direction', 'final_sign', 'MSMS') %>%
  filter(!is.na(final_interpretation)) %>%
  group_by(category, subcategory, final_interpretation, final_direction) %>%
  summarize(count = n(), mean_MSMS = round(mean(MSMS),2))

#output exploratory table
categories <- df %>%
  group_by(category, subcategory) %>%
  summarise(n = n(), unique_vars = length(unique(IV_label)), type = toString(unique(IV_type))) %>%
  group_by(category) %>%
  mutate(N = sum(n)) %>%
  select(category, N, subcategory, n, unique_vars, type)

write.csv(df_sum,"O:/OZG5/PolitievoertuigenTerPlaatse/Documents/scoping review/output/summary_V2.csv", row.names = FALSE)
