library(ggplot2)
library(dplyr)
library(readr)
library(patchwork)

macro <- read_csv("E:/Documents/github_projects/india_macro_analysis/data/macro_clean.csv")
macro$month <- as.Date(macro$month)


# Plot 1 — Inflation over time
p1 <- ggplot(macro, aes(x = month, y = inflation)) +
  geom_line(color = "#E63946", linewidth = 0.8) +
  geom_hline(yintercept = 4, linetype = "dashed", color = "grey40") +
  annotate("text", x = min(macro$month), y = 4.3, 
           label = "RBI target (4%)", hjust = 0, size = 3, color = "grey40") +
  labs(title = "CPI Inflation", x = NULL, y = "Inflation (%)") +
  theme_minimal()

# Plot 2 — Repo rate over time
p2 <- ggplot(macro, aes(x = month, y = repo_rate)) +
  geom_step(color = "#457B9D", linewidth = 0.8) +
  labs(title = "RBI Repo Rate", x = NULL, y = "Repo Rate (%)") +
  theme_minimal()

# Plot 3 — USD/INR over time
p3 <- ggplot(macro, aes(x = month, y = usd_inr)) +
  geom_line(color = "#2D6A4F", linewidth = 0.8) +
  labs(title = "USD/INR Exchange Rate", x = NULL, y = "INR per USD") +
  theme_minimal()

# combine all three
p1 / p2 / p3
class(macro$month)
head(macro$month)
ggsave(
  "E:/Documents/github_projects/india_macro_analysis/plots/01_macro_overview.png",
  width = 12, height = 8, dpi = 150
)
