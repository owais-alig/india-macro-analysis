# India Macro Analysis

Analysis of monetary policy transmission in India using monthly data from
RBI's DBIE portal covering October 2016 to December 2025.

## Question

How long does it take for RBI's repo rate decisions to show up in CPI inflation?

## Data

All data downloaded from RBI DBIE (data.rbi.org.in) and cleaned in R.

| Variable | Source | Frequency |
|---|---|---|
| CPI Inflation (Combined) | RBI DBIE | Monthly |
| USD/INR Exchange Rate | RBI DBIE | Monthly |
| Policy Repo Rate | RBI DBIE | As announced by MPC |

## Structure

```
india_macro_analysis/
├── data/
│   ├── cpi_raw.xlsx
│   ├── cpi_clean.csv
│   ├── exchange_raw.xlsx
│   ├── fx_clean.csv
│   ├── repo_raw.xlsx
│   ├── repo_clean.csv
│   └── macro_clean.csv
├── scripts/
│   ├── 01_clean_cpi.R
│   ├── 02_clean_exchange_rate.R
│   ├── 03_clean_repo.R
│   ├── 04_merge.R
│   ├── 05_visualise.R
│   ├── 06_analysis.R
│   └── 07_timeseries.R
├── plots/
│   ├── 01_macro_overview.png
│   ├── 02_pairwise.png
│   ├── 03_transmission_lag.png
│   ├── 04_regression.png
│   ├── 05_irf.png
│   └── 06_fevd.png
└── README.md
```

## Analysis

### 1. Descriptive

Plotted CPI inflation, repo rate and USD/INR exchange rate from October 2016
to December 2025. Key events visible in data: COVID rate cuts (repo slashed
to 4% by mid-2020), 2022 inflation spike driven by Russia-Ukraine commodity
shock, aggressive hiking cycle of 250 bps in under 12 months, and the
2025 easing cycle as inflation fell below RBI target.

### 2. Lagged Correlation

Ran lagged correlations between repo rate and inflation across 18 lag lengths.
Strongest negative correlation at lag 7, suggesting repo rate changes take
approximately 7 months to maximally impact CPI inflation.

### 3. OLS Regression

Simple regression of inflation on repo rate at lag 7:

- Coefficient: -0.924 (p < 0.001)
- A 1 percentage point increase in repo rate is associated with a
  0.92 percentage point decline in inflation 7 months later
- R-squared: 0.28

### 4. Stationarity Testing

ADF tests on all three variables:

| Variable | p-value | Result |
|---|---|---|
| Inflation | 0.878 | Non-stationary |
| USD/INR | 0.011 | Stationary |
| Repo Rate | 0.576 | Non-stationary |

Inflation and repo rate were differenced before VAR estimation.
After differencing both series passed the ADF test (p < 0.01).

### 5. VAR -- Vector Autoregression

VAR(3) estimated on differenced inflation, differenced USD/INR and repo rate
in levels. Lag order selected by AIC and HQ criteria (both suggested lag 3).

Key findings from VAR equations:
- Inflation equation: own lags significant, repo rate coefficient negative
  but not significant at monthly frequency -- consistent with slow transmission
- Exchange rate equation: no variable significant, R-squared of 6% --
  exchange rate largely unpredictable from domestic macro variables alone
- Repo rate equation: highly persistent (R-squared 97.9%) -- RBI holds
  rates steady for extended periods between MPC meetings

### 6. IRF -- Impulse Response Function

Traced response of inflation to a one standard deviation shock in repo rate
over 18 months. Response is negative from month 1, peaks around month 2-3,
then gradually returns to zero by month 10-12. Confidence bands are wide
and cross zero throughout, reflecting limited statistical precision with
110 monthly observations.

### 7. FEVD -- Forecast Error Variance Decomposition

Inflation variance is almost entirely explained by its own past shocks across
all 18 horizons. Repo rate and exchange rate contribute negligible shares.
Same pattern holds for exchange rate and repo rate equations -- each variable
is largely self-driven at monthly frequency.

## Key Finding

Monetary policy transmission in India is slow and operates primarily through
longer horizons. Simple lagged analysis identifies a 7-month transmission
lag with a coefficient of -0.924. The VAR and IRF confirm the negative
direction of the relationship but show that month-on-month dynamics are
dominated by own-variable persistence rather than cross-variable effects.
This is consistent with the broader literature on sluggish monetary policy
transmission in emerging markets.

## Tools

R -- readxl, dplyr, lubridate, tidyr, ggplot2, GGally, patchwork, tseries, vars

## Author

Owais Ahmad
Academic Associate, Decision Sciences -- IIM Bangalore
github.com/owais-alig