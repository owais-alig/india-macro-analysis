library(readxl)
library(dplyr)
library(janitor)
library(lubridate)
# Load the raw file
cpi_raw <- read_excel(
  "E:/Documents/github_projects/india_macro_analysis/data/cpi_raw.xlsx",
  sheet = "CPI - 2012=100 (All India)",
  skip = 6  # skip the title, base year note, and merged headers
)
View(cpi_raw)
# Check what we got
head(cpi_raw)
colnames(cpi_raw)

cpi_clean <- cpi_raw %>%
  # rename columns to something sensible first
  rename(
    month        = `...1`,
    category     = `...2`,
    status       = `...3`,
    rural_index  = `Index...4`,
    rural_inf    = `Inflation (%)...5`,
    urban_index  = `Index...6`,
    urban_inf    = `Inflation (%)...7`,
    cpi_combined = `Index...8`,
    inflation    = `Inflation (%)...9`
  ) %>%
  # keep only General Index rows
  filter(category == "A) General Index") %>%
  # keep only the columns we need
  select(month, cpi_combined, inflation) %>%
  # drop any rows where month is NA
  filter(!is.na(month))

# check
head(cpi_clean)
nrow(cpi_clean)
View(cpi_clean)


cpi_clean <- cpi_clean %>%
  # convert month to proper date (first day of each month)
  mutate(
    month     = paste0("01-", month),
    month     = dmy(month),
    inflation = as.numeric(inflation),
    cpi_combined = as.numeric(cpi_combined)
  ) %>%
  # sort oldest to newest
  arrange(month)

write.csv(
  cpi_clean,
  "E:/Documents/github_projects/india_macro_analysis/data/cpi_clean.csv",
  row.names = FALSE
)

# check
head(cpi_clean)
tail(cpi_clean)
str(cpi_clean)
View(cpi_clean)
