library(ggplot2)
library(dplyr)
library(readr)
library(GGally)

macro <- read_csv("E:/Documents/github_projects/india_macro_analysis/data/macro_clean.csv")
macro$month <- as.Date(macro$month)

# pairwise correlation plot
ggpairs(
  macro %>% select(inflation, repo_rate, usd_inr),
  columnLabels = c("Inflation (%)", "Repo Rate (%)", "USD/INR"),
  upper = list(continuous = wrap("cor", size = 5)),
  lower = list(continuous = wrap("smooth", alpha = 0.4, color = "#457B9D")),
  diag  = list(continuous = wrap("densityDiag", fill = "#E63946", alpha = 0.5))
) +
  labs(title = "Pairwise Relationships - India's Macro Variables") +
  theme_minimal()
ggsave(
  "E:/Documents/github_projects/india_macro_analysis/plots/02_pairwise.png",
  width = 10, height = 8, dpi = 150
)

# calculate correlation between repo rate and inflation at different lags
# lag n means: does repo rate today predict inflation n months later?

lags <- 1:18

lag_cors <- sapply(lags, function(n) {
  cor(macro$repo_rate, lead(macro$inflation, n), use = "complete.obs")
})

lag_df <- data.frame(lag = lags, correlation = lag_cors)

# plot
ggplot(lag_df, aes(x = lag, y = correlation)) +
  geom_col(fill = "#457B9D", width = 0.7) +
  geom_hline(yintercept = 0, color = "black") +
  scale_x_continuous(breaks = 1:18) +
  labs(
    title = "Repo Rate vs Inflation at Different Lags",
    subtitle = "Lag n = correlation between repo rate today and inflation n months later",
    x = "Lag (months)",
    y = "Correlation"
  ) +
  theme_minimal()
ggsave(
  "E:/Documents/github_projects/india_macro_analysis/plots/03_transmission_lag.png",
  width = 10, height = 6, dpi = 150
)



# create lagged repo rate variable at lag 7 (peak transmission)
macro_lag <- macro %>%
  arrange(month) %>%
  mutate(repo_lag7 = lag(repo_rate, 7)) %>%
  filter(!is.na(repo_lag7), !is.na(inflation))

# simple regression: inflation = a + b * repo_rate_7_months_ago
model <- lm(inflation ~ repo_lag7, data = macro_lag)
summary(model)


ggplot(macro_lag, aes(x = repo_lag7, y = inflation)) +
  geom_point(alpha = 0.5, color = "#457B9D") +
  geom_smooth(method = "lm", color = "#E63946", se = TRUE) +
  labs(
    title = "Repo Rate vs Inflation (7 Month Lag)",
    subtitle = "Each point is one month. Repo rate is 7 months prior to inflation reading.",
    x = "Repo Rate 7 Months Prior (%)",
    y = "CPI Inflation (%)"
  ) +
  theme_minimal()
ggsave(
  "E:/Documents/github_projects/india_macro_analysis/plots/04_regression.png",
  width = 9, height = 6, dpi = 150
)
