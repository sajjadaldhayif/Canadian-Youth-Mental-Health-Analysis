# Canadian Youth Mental Health Analysis

A reproducible R/ggplot2 portfolio project comparing youth-reported mental health and well-being indicators in 2024 and 2025 across Canada, by sex, and by province.

## Key findings

- At the national level, fair or poor perceived mental health declined from 14.3% in 2024 to 12.7% in 2025. Statistics Canada's supplied comparison marks this change as significantly lower.
- Excellent or very good mental health increased by 0.7 percentage points, life satisfaction increased by 0.7 points, and high life stress decreased by 1.3 points; Statistics Canada's supplied tests do not classify these changes as statistically significant.
- Sex and provincial estimates vary, but uncertainty matters. The charts retain bootstrap 95% confidence intervals and the analysis does not turn small numerical differences into causal claims.
- "Feels alone, often" has no 2025 estimate in the table, so it is documented but excluded from 2024–2025 comparison charts.

## Preview

![National comparison](figures/01_national_comparison.png)

## Project structure

```text
Canadian-Youth-Mental-Health-Analysis/
├── data/raw/                 # Official Statistics Canada CSV and metadata
├── data/processed/           # Analysis-ready extracts and summaries
├── figures/                  # Reproducible PNG charts
├── R/analysis.R              # Cleaning, validation, analysis, and charts
├── report/analysis_report.Rmd
├── data_dictionary.md
├── run_analysis.R
└── README.md
```

## Run locally

1. Install R 4.2 or newer.
2. Install packages:

```r
install.packages(c("dplyr", "ggplot2", "readr", "tidyr", "stringr", "scales", "rmarkdown", "knitr"))
```

3. From the project root, run:

```r
source("run_analysis.R")
```

This rebuilds the processed datasets, four charts, and the HTML report.

## Data and scope

Source: [Statistics Canada Table 13-10-0948-01, Health indicator statistics for youth aged 12 to 17 years, youth reported](https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=1310094801).

The analysis uses percentage estimates, bootstrap 95% confidence intervals, and Statistics Canada's supplied significance indicator. It covers the ten provinces and Canada excluding territories. See the report for sampling, population, measurement, and interpretation limitations.

## Responsible interpretation

This is descriptive survey analysis. It does not diagnose mental illness, measure service demand, establish causes, or represent all youth in Canada. Missing and suppressed values are never imputed.

## License

Code is released under the MIT License. Statistics Canada data are subject to the [Statistics Canada Open Licence](https://www.statcan.gc.ca/en/reference/licence).
