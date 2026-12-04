# Canadian Youth Mental Health Analysis

A reproducible R and ggplot2 analysis of self-reported mental health among youth aged 12–17. It compares 2024 and 2025 estimates for Canada excluding the territories, with breakdowns by province and sex.

**Fair or poor self-rated mental health fell from 14.3% to 12.7%.** Statistics Canada identified the 1.6 percentage-point decline as statistically significant.

![Four national mental health indicators with 95% confidence intervals for 2024 and 2025](figures/01_national_comparison.png)

[Analysis report source](report/analysis_report.Rmd) · [Data dictionary](data_dictionary.md) · [Validation checks](#data-validation)

## Key findings

- Excellent or very good mental health increased by 0.7 percentage points, life satisfaction increased by 0.7 points, and high life stress decreased by 1.3 points; Statistics Canada's supplied tests do not classify these changes as statistically significant.
- Sex and provincial estimates vary, but uncertainty matters. The charts retain bootstrap 95% confidence intervals and the analysis does not turn small numerical differences into causal claims.
- "Feels alone, often" has no 2025 estimate in the table, so it is documented but excluded from 2024–2025 comparison charts.

## Data validation

- Check that the source snapshot contains the expected years, geographies, and row count.
- Require one record per year, geography, sex, and indicator. Join estimate and interval rows using those keys.
- Require published estimates to have both confidence limits, with the estimate between them and all three values on the 0–100 scale.
- Preserve the source status flags and leave suppressed estimates blank. The 2025 loneliness indicator is absent from the source, so it has no year-over-year comparison.
- Use the published national estimate directly. Provincial percentages have different population bases and cannot be averaged to reproduce it.

## Power BI setup

The [analysis-ready CSV](data/processed/mental_health_2024_2025.csv) has one row per year, geography, sex, and indicator. See the [report setup](report/power_bi_setup.md) for the import, slicers, and checks.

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
