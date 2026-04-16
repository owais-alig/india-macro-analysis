library(readr)
library(tseries)
library(dplyr)

macro <- read_csv("E:/Documents/github_projects/india_macro_analysis/data/macro_clean.csv")
macro$month <- as.Date(macro$month)

# ADF test on each variable
# null hypothesis: series is non-stationary (has a unit root)
# if p < 0.05 we reject null and conclude stationary

adf.test(macro$inflation)
adf.test(macro$usd_inr)
adf.test(macro$repo_rate)

# differencing -- take month on month change instead of level
macro <- macro %>%
  arrange(month) %>%
  mutate(
    d_inflation = inflation - lag(inflation),
    d_repo      = repo_rate - lag(repo_rate),
    d_usd_inr   = usd_inr - lag(usd_inr)
  ) %>%
  filter(!is.na(d_inflation))

# retest stationarity on differenced series
adf.test(macro$d_inflation)
adf.test(macro$d_repo)
adf.test(macro$d_usd_inr)


library(dplyr)
library(vars)

var_data <- macro %>%
  dplyr::select(d_inflation, d_usd_inr, repo_rate) %>%
  filter(!is.na(d_inflation))

lag_select <- VARselect(var_data, lag.max = 12, type = "const")
lag_select$selection


var_model <- VAR(var_data, p = 3, type = "const")
summary(var_model)


irf_result <- irf(
  var_model,
  impulse   = "repo_rate",
  response  = "d_inflation",
  n.ahead   = 18,
  boot      = TRUE,
  ci        = 0.95
)

plot(irf_result)

fevd_result <- fevd(var_model, n.ahead = 18)
plot(fevd_result)


# save IRF
png("E:/Documents/github_projects/india_macro_analysis/plots/05_irf.png",
    width = 1000, height = 700)
plot(irf_result)
dev.off()

# save FEVD
png("E:/Documents/github_projects/india_macro_analysis/plots/06_fevd.png",
    width = 1200, height = 900)
plot(fevd_result)
dev.off()
