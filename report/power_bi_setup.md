# Power BI report setup

Import `data/processed/mental_health_2024_2025.csv` into Power BI Desktop. Use Text for geography, sex, indicator, and status, Whole Number for year, and Decimal Number for estimate and its interval bounds. Estimates are on a 0–100 scale, so 12.7 represents 12.7%. Keep blanks as blanks.

Use single-select slicers for geography, sex, and indicator. Default to Canada (excluding territories), Both sexes, and Fair/poor mental health. Use Year on the horizontal axis and the estimate as the value. Add `ci_low` and `ci_high` as lower and upper error bounds. Include estimate status and the published year-over-year test in the tooltip or a detail table.

Use a measure based on `SELECTEDVALUE` for each numeric field so the visual displays one published observation per year and selection. Avoid summing percentages. For example, if the imported table is called `Estimates`:

```dax
Published Estimate = SELECTEDVALUE(Estimates[estimate])
```

Check the default view against 14.3% in 2024 and 12.7% in 2025. Check that changing sex or geography shows the corresponding published subgroup and that missing estimates remain blank. Selecting loneliness should show the available 2024 estimate without a 2025 point. Use the 2025 significance field only for the comparison with the previous year within the selected group.
