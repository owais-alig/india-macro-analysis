library(readxl)
library(dplyr)
library(lubridate)

repo_raw <- read_excel(
  "E:/Documents/github_projects/india_macro_analysis/data/repo_raw.xlsx",
  sheet = "Report 1",
  skip = 5
)

head(repo_raw)
colnames(repo_raw)
View(repo_raw)


repo_clean <- repo_raw %>%
  select(date = `...1`, repo_rate = `...2`) %>%
  mutate(
    date = as.Date(as.numeric(date), origin = "1899-12-30"),
    repo_rate = as.numeric(repo_rate),
    # convert to first of month to match CPI and FX
    month = floor_date(date, "month")
  ) %>%
  # keep only one row per month (latest decision in that month)
  arrange(date) %>%
  group_by(month) %>%
  slice_tail(n = 1) %>%
  ungroup() %>%
  select(month, repo_rate) %>%
  filter(!is.na(repo_rate))

head(repo_clean)
tail(repo_clean)
nrow(repo_clean)
View(repo_clean)

write.csv(
  repo_clean,
  "E:/Documents/github_projects/india_macro_analysis/data/repo_clean.csv",
  row.names = FALSE
)
