library(readxl)
library(dplyr)
library(lubridate)

# Load raw file
fx_raw <- read_excel(
  "E:/Documents/github_projects/india_macro_analysis/data/exchange_raw.xlsx",
  sheet = "Average Forex  Rates - Indian R",
  skip = 7
)

# Check
head(fx_raw)
colnames(fx_raw)
View(fx_raw)


fx_clean <- fx_raw %>%
  rename(month = Month, usd_inr = USD) %>%
  select(month, usd_inr) %>%
  mutate(
    month = as.Date(month),
    month = floor_date(month, "month")  # converts to first of month
  ) %>%
  filter(month >= as.Date("2013-01-01")) %>%
  arrange(month)

head(fx_clean)
tail(fx_clean)
nrow(fx_clean)

write.csv(
  fx_clean,
  "E:/Documents/github_projects/india_macro_analysis/data/fx_clean.csv",
  row.names = FALSE
)
View(fx_clean)
