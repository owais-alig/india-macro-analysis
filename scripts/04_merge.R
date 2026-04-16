library(dplyr)
library(lubridate)
library(readr)

# load all three clean datasets
cpi   <- read_csv("E:/Documents/github_projects/india_macro_analysis/data/cpi_clean.csv")
fx    <- read_csv("E:/Documents/github_projects/india_macro_analysis/data/fx_clean.csv")
repo  <- read_csv("E:/Documents/github_projects/india_macro_analysis/data/repo_clean.csv")

# merge CPI and FX first
macro <- cpi %>%
  left_join(fx, by = "month") %>%
  left_join(repo, by = "month")

# forward fill repo rate to cover months between MPC meetings
library(tidyr)
macro <- macro %>%
  arrange(month) %>%
  fill(repo_rate, .direction = "down")

# check
head(macro)
tail(macro)
nrow(macro)
glimpse(macro)
View(macro)


macro_clean <- macro %>%
  filter(month >= as.Date("2016-10-01")) %>%
  filter(!is.na(inflation))  # removes first 12 months of NAs too

# final check
glimpse(macro_clean)
summary(macro_clean)

# fix missing May 2024 FX value by interpolating
macro_clean <- macro_clean %>%
  arrange(month) %>%
  mutate(usd_inr = ifelse(is.na(usd_inr),
                          (lag(usd_inr) + lead(usd_inr)) / 2,
                          usd_inr))

# verify no NAs left
sum(is.na(macro_clean$usd_inr))

# save
write.csv(
  macro_clean,
  "E:/Documents/github_projects/india_macro_analysis/data/macro_clean.csv",
  row.names = FALSE
)
View(macro_clean)
