# Load in packages
library(tidyverse)
library(sf)
library(here)
library(knitr)

set.seed(222)
theme_set(theme_bw(base_size = 12))

# Mapping Inequality colors for the four HOLC grades
holc_colors <- c(A = "#76a865", B = "#7cb5bd", C = "#e0c000", D = "#d9838d")

# Load in data
ejscreen <- st_read(here("data", "ejscreen",
                         "EJSCREEN_2023_BG_StatePct_with_AS_CNMI_GU_VI.gdb"),
                    quiet = TRUE) |>
  filter(CNTY_NAME == "Los Angeles County")

holc <- st_read(here("data", "mapping-inequality",
                     "mapping-inequality-los-angeles.json"), quiet = TRUE) |>
  filter(!is.na(grade)) |>
  st_transform(st_crs(ejscreen))

crashes <- read_csv(here("data", "SWITRS_LA", "Crashes.csv")) |>
  filter(PEDESTRIAN_ACCIDENT == "Y" | BICYCLE_ACCIDENT == "Y",
         between(ACCIDENT_YEAR, 2020, 2025),
         !is.na(POINT_X), !is.na(POINT_Y),
         POINT_X != 0, POINT_Y != 0) |>
  st_as_sf(coords = c("POINT_X", "POINT_Y"), crs = 4326) |>
  st_transform(st_crs(ejscreen))

## Creating CSV Summary Table
# 1. One HOLC grade per block group
bg_grade <- ejscreen |>
  select(ID) |>
  st_point_on_surface() |>
  st_join(holc |> select(grade)) |>
  st_drop_geometry() |>
  filter(!is.na(grade))

# 2. Count crashes inside each block group
ejscreen$n_crashes <- lengths(st_intersects(ejscreen, crashes))

# 3. Join and calculate rates
bg <- ejscreen |>
  st_drop_geometry() |>
  inner_join(bg_grade, by = "ID") |>
  filter(ACSTOTPOP > 0) |>
  mutate(
    grade = factor(grade, levels = c("A", "B", "C", "D")),
    pop = ACSTOTPOP,
    crash_rate_1k = n_crashes / pop * 1000,
    lowinc_pct = LOWINCPCT * 100, # to calculate percentage
    log_ptraf = log(PTRAF + 1) #apply log to PTRAF because it was not normally distributed (run hist(bg$PTRAF) to view distribution); added 1 because frequency was so right skewed
  ) |>
  drop_na(lowinc_pct, log_ptraf) |>
  distinct(ID, .keep_all = TRUE) |>
  select(ID, grade, n_crashes, pop, crash_rate_1k, lowinc_pct, PTRAF, log_ptraf)

# Bernoulli response: 1 = crash rate above the mean of all graded block groups
mean_rate <- mean(bg$crash_rate_1k)

bg <- bg |>
  mutate(high_crash = ifelse(crash_rate_1k > mean_rate, 1, 0))

# Save the cleaned table (never edit raw data)
dir.create(here("output"), showWarnings = FALSE)
write_csv(bg, here("output", "bg_crashes.csv"))

# Create new data frame for crashes per month
crashes_per_month <- crashes |> 
  filter(PEDESTRIAN_ACCIDENT == "Y" | BICYCLE_ACCIDENT == "Y") |> 
  select(COLLISION_DATE, NUMBER_INJURED) |>
  mutate(year_month = format(COLLISION_DATE, "%Y-%m")) |>
  group_by(year_month) |>
  summarize(count_accident = sum(NUMBER_INJURED)) |>
  select(-c(geometry))

#I call a block group 'high-crash' if its
# rate of pedestrian and bicycle crashes per resident (2020–2025
# is above the average for all graded block groups:
# about 4.09 crashes per 1,000 residents.
