# Data dictionary

The processed file `data/processed/mental_health_2024_2025.csv` has one row per year, geography, sex, and selected indicator.

| Field | Meaning |
|---|---|
| `year` | Reference year (2024 or 2025). |
| `geography` | Canada excluding territories, or one of the ten provinces. |
| `sex` | Both sexes, males, or females, as published. |
| `indicator` | Full Statistics Canada indicator label. |
| `indicator_short` | Short display label used in charts. |
| `estimate` | Percentage estimate. Missing means unavailable or suppressed. |
| `ci_low`, `ci_high` | Bootstrap 95% confidence interval bounds for the percentage. |
| `status` | Statistics Canada quality/suppression flag for the estimate. |
| `vector` | Statistics Canada series identifier. |
| `significance_code` | 2025 comparison with previous period: 1 higher, -1 lower, 0 not statistically significant. |
| `significance_status` | Suppression flag attached to the significance variable. |
| `significance` | Human-readable version of `significance_code`. |
| `available` | Whether the percentage estimate is present. |

Raw fields and notes remain available in `data/raw/13100948.csv` and `data/raw/13100948_MetaData.csv`.
