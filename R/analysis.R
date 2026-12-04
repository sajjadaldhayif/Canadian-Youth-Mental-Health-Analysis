# Canadian Youth Mental Health Analysis
# Source: Statistics Canada Table 13-10-0948-01

# In restricted Windows sessions, R_LIBS_USER can point to a temporary sandbox.
# Also check the normal per-user package library used by RStudio.
minor_version <- strsplit(R.version$minor, "\\.")[[1]][1]
windows_user_library <- file.path(
  Sys.getenv("USERPROFILE"), "AppData", "Local", "R", "win-library",
  paste0(R.version$major, ".", minor_version)
)
if (dir.exists(windows_user_library)) .libPaths(c(windows_user_library, .libPaths()))

required <- c("dplyr", "ggplot2", "readr", "tidyr", "stringr", "scales")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required packages: ", paste(missing, collapse = ", "))

library(dplyr)
library(ggplot2)
library(readr)
library(tidyr)
library(stringr)
library(scales)

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
dir.create("figures", recursive = TRUE, showWarnings = FALSE)

raw <- read_csv("data/raw/13100948.csv", show_col_types = FALSE, na = c("", "..")) |>
  rename(
    year = REF_DATE, geography = GEO, sex = Sex, indicator = Indicators,
    characteristic = Characteristics, value = VALUE, status = STATUS,
    vector = VECTOR, coordinate = COORDINATE
  )

focus_indicators <- c(
  "Perceived mental health, excellent or very good",
  "Perceived mental health, fair or poor",
  "Youths' perceived life satisfaction, satisfied or very satisfied",
  "Youths' perceived life stress, quite a bit stressful or extremely stressful",
  "Feels alone, often"
)

labels <- c(
  "Perceived mental health, excellent or very good" = "Excellent/very good mental health",
  "Perceived mental health, fair or poor" = "Fair/poor mental health",
  "Youths' perceived life satisfaction, satisfied or very satisfied" = "Satisfied/very satisfied with life",
  "Youths' perceived life stress, quite a bit stressful or extremely stressful" = "High life stress",
  "Feels alone, often" = "Often feels alone"
)

focus <- raw |>
  filter(year %in% 2024:2025, indicator %in% focus_indicators) |>
  mutate(indicator_short = recode(indicator, !!!labels))

est <- focus |>
  filter(characteristic %in% c(
    "Percentage", "Low 95% confidence interval, percentage",
    "High 95% confidence interval, percentage"
  )) |>
  select(year, geography, sex, indicator, indicator_short, characteristic, value, status, vector) |>
  pivot_wider(names_from = characteristic, values_from = c(value, status, vector)) |>
  rename(
    estimate = value_Percentage,
    ci_low = `value_Low 95% confidence interval, percentage`,
    ci_high = `value_High 95% confidence interval, percentage`,
    status = status_Percentage,
    vector = vector_Percentage
  ) |>
  select(year, geography, sex, indicator, indicator_short, estimate, ci_low, ci_high, status, vector)

sig <- focus |>
  filter(characteristic == "Statistically different from previous reference period") |>
  transmute(year, geography, sex, indicator, significance_code = value,
            significance_status = status)

clean <- est |>
  left_join(sig, by = c("year", "geography", "sex", "indicator")) |>
  mutate(
    significance = case_when(
      significance_code == 1 ~ "Significantly higher",
      significance_code == -1 ~ "Significantly lower",
      significance_code == 0 ~ "Not statistically significant",
      TRUE ~ NA_character_
    ),
    available = !is.na(estimate)
  ) |>
  arrange(year, geography, sex, indicator)

stopifnot(nrow(raw) == 16434L)
stopifnot(setequal(sort(unique(raw$year)), c(2019, 2023, 2024, 2025)))
stopifnot(n_distinct(raw$geography) == 11L)
published <- clean[clean$available, ]
stopifnot(!anyNA(published[c("estimate", "ci_low", "ci_high")]))
stopifnot(all(published$ci_low >= 0 & published$ci_low <= published$estimate))
stopifnot(all(published$ci_high <= 100 & published$ci_high >= published$estimate))
stopifnot(all(!clean$available[clean$status %in% c("x", "F")]))
stopifnot(!anyDuplicated(clean[c("year", "geography", "sex", "indicator")]))

write_csv(clean, "data/processed/mental_health_2024_2025.csv", na = "")

national <- clean |>
  filter(geography == "Canada (excluding territories)", sex == "Both sexes",
         indicator_short != "Often feels alone")

national_change <- national |>
  select(year, indicator_short, estimate, significance) |>
  pivot_wider(names_from = year, values_from = c(estimate, significance), names_sep = "_") |>
  mutate(change_pp = estimate_2025 - estimate_2024) |>
  arrange(desc(abs(change_pp)))
write_csv(national_change, "data/processed/national_change_summary.csv", na = "")

theme_portfolio <- theme_minimal(base_size = 12) +
  theme(
    plot.title.position = "plot", plot.caption.position = "plot",
    panel.grid.minor = element_blank(), legend.position = "top",
    axis.title.y = element_blank(), strip.text = element_text(face = "bold")
  )

p1 <- ggplot(national, aes(x = estimate, y = reorder(indicator_short, estimate), color = factor(year))) +
  geom_errorbar(aes(xmin = ci_low, xmax = ci_high), orientation = "y", width = 0, linewidth = 0.7,
                 position = position_dodge(width = 0.45)) +
  geom_point(size = 3, position = position_dodge(width = 0.45)) +
  scale_color_manual(values = c("2024" = "#5B8FF9", "2025" = "#E45756"), name = NULL) +
  scale_x_continuous(labels = label_number(suffix = "%")) +
  labs(title = "Canadian youth mental health indicators, 2024-2025",
       subtitle = "Youth aged 12-17; Canada excluding territories; both sexes; 95% confidence intervals",
       x = "Estimated percentage", caption = "Source: Statistics Canada, Table 13-10-0948-01.") +
  theme_portfolio
ggsave("figures/01_national_comparison.png", p1, width = 10, height = 6, dpi = 220)

sex_2025 <- clean |>
  filter(year == 2025, geography == "Canada (excluding territories)", sex != "Both sexes",
         indicator_short != "Often feels alone", available)
p2 <- ggplot(sex_2025, aes(x = estimate, y = indicator_short, color = sex)) +
  geom_errorbar(aes(xmin = ci_low, xmax = ci_high), orientation = "y", width = 0, linewidth = 0.8,
                 position = position_dodge(width = 0.5)) +
  geom_point(size = 3, position = position_dodge(width = 0.5)) +
  scale_color_manual(values = c("Females" = "#B279A2", "Males" = "#4C78A8")) +
  scale_x_continuous(labels = label_number(suffix = "%")) +
  labs(title = "Mental health indicators differ by sex in 2025",
       subtitle = "Canada excluding territories; 95% confidence intervals",
       x = "Estimated percentage", color = NULL,
       caption = "Sex is reported as male/female in this table; estimates do not represent gender identity.") +
  theme_portfolio
ggsave("figures/02_sex_comparison_2025.png", p2, width = 10, height = 6, dpi = 220)

prov <- clean |>
  filter(year == 2025, sex == "Both sexes", geography != "Canada (excluding territories)",
         indicator_short == "Fair/poor mental health", available)
p3 <- ggplot(prov, aes(x = estimate, y = reorder(geography, estimate))) +
  geom_errorbar(aes(xmin = ci_low, xmax = ci_high), orientation = "y", width = 0, color = "#7A7A7A") +
  geom_point(size = 3, color = "#E45756") +
  scale_x_continuous(labels = label_number(suffix = "%")) +
  labs(title = "Fair or poor perceived mental health by province, 2025",
       subtitle = "Youth aged 12-17; both sexes; 95% confidence intervals",
       x = "Estimated percentage", caption = "Use caution with smaller provinces: intervals are wider and some estimates may be unavailable.") +
  theme_portfolio
ggsave("figures/03_provincial_fair_poor_2025.png", p3, width = 9, height = 6.5, dpi = 220)

changes <- clean |>
  filter(sex == "Both sexes", geography != "Canada (excluding territories)",
         indicator_short != "Often feels alone") |>
  select(year, geography, indicator_short, estimate, significance) |>
  pivot_wider(names_from = year, values_from = c(estimate, significance), names_sep = "_") |>
  mutate(change_pp = estimate_2025 - estimate_2024,
         sig_2025 = replace_na(significance_2025, "Unavailable"))
write_csv(changes, "data/processed/provincial_changes.csv", na = "")

p4 <- ggplot(changes, aes(x = indicator_short, y = geography, fill = change_pp)) +
  geom_tile(color = "white", linewidth = 0.5) +
  geom_text(aes(label = ifelse(is.na(change_pp), "NA", sprintf("%+.1f", change_pp))), size = 3.2) +
  scale_fill_gradient2(low = "#4C78A8", mid = "white", high = "#E45756", midpoint = 0,
                       na.value = "#E5E5E5", name = "Change\n(pp)") +
  labs(title = "Provincial change in selected indicators, 2024-2025",
       subtitle = "Both sexes; percentage-point change (descriptive)", x = NULL,
       caption = "Statistical significance is available in the accompanying processed data; a numeric change alone is not proof of a real population change.") +
  theme_portfolio +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))
ggsave("figures/04_provincial_change_heatmap.png", p4, width = 11, height = 7, dpi = 220)

cat("Analysis complete. Processed rows:", nrow(clean), "\n")
