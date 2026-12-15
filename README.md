# Asthma and Air Quality: Data Pipeline

This project links county adult asthma estimates (CDC PLACES) with county air quality summaries (EPA AirData) for the United States. The pipeline downloads the public files, loads them into a SQLite database, cleans them, links them by county FIPS code, and checks the result. The figures notebook (`Visuals/visuals.ipynb`) and the R analysis both read from the finished database.

## Quick start

```
git clone https://github.com/mateen-o/County-Asthma-AQI-Pipeline.git
cd County-Asthma-AQI-Pipeline
conda env create -f environment.yml
conda activate asthma-air-quality
python run_pipeline.py
```

The rest of this file explains each step.

## 1. Set up (once)

Open a terminal (on Windows, the Miniforge or Anaconda Prompt), go to the folder where you want the project, and clone the repository:

```
git clone https://github.com/mateen-o/County-Asthma-AQI-Pipeline.git
cd County-Asthma-AQI-Pipeline
```

Then create and activate the conda environment. It has everything the pipeline and the figures notebook need, and it installs the same package versions on Windows and Mac. Creating it takes a few minutes the first time.

```
conda env create -f environment.yml
conda activate asthma-air-quality
```

## 2. Build the database

```
python run_pipeline.py
```

This downloads five raw files into `data/raw/`, builds `data/asthma_air_quality.db`, and runs 16 validation checks. It stops at the first problem. The raw files and the database are not stored in git; anyone can rebuild them with this one command.

A successful run ends with:

```
16 of 16 checks passed

Pipeline finished: database rebuilt and all validation checks passed
```

**Optional:** `python scripts/profile_raw_tables.py` prints the 17 checks on the raw tables that the cleaning rules were based on. It is not part of the pipeline and changes nothing.

## 3. Make the figures

Build the database first. Then open `Visuals/visuals.ipynb` in VS Code or Jupyter, choose the `asthma-air-quality` kernel, and run all cells. The notebook saves six figures as PNG files in `Visuals/`: state and county maps of median AQI and asthma, and state and county scatterplots.

The county maps use the Census cartographic boundary file `cb_2023_us_county_20m` (1:20,000,000). It is stored in `data/county_boundaries/`, so nothing extra needs downloading.

Saving PNG files uses Kaleido, which needs Google Chrome. If `write_image` says Chrome is missing, run `plotly_get_chrome` once in the activated environment.

## 4. Run the statistical analysis in R

The statistical analysis was developed using R version 4.6.1. Before running the analysis, build the database and set the R working directory to the root of the repository.

### Method 1: Restore the R environment using renv

If `renv` is not already installed, install it using the following command:

```r
install.packages("renv")
```

Initialize the R project environment using the following command, which sets up an isolated environment for managing project-specific packages:

```r
renv::init()
```

Select option 1 to restore the package versions and dependencies recorded in `renv.lock`.

After R restarts, run the following command to load the project-specific environment so that R uses the packages installed in that environment rather than the regular R library:

```r
renv::load(project = getwd())
```

Run the following command to execute the statistical analysis script and display the commands and results in the R console:

```r
source("asthma_analysis.R", echo = TRUE)
```

### Method 2: Install the required packages directly

Alternatively, or if package restoration or loading fails, start a regular R session outside the isolated renv environment and set the working directory to the repository root.

If you need to install a missing package, use the following command format, replacing `package_name` with the name of the required package:

```r
install.packages("package_name")
```

The statistical analysis requires `DBI` and `RSQLite`, which allow R to connect to and retrieve data from the SQLite database. If both packages need to be installed, use the following command:

```r
install.packages(c("DBI", "RSQLite"))
```

If RStudio prompts you to install additional required packages, follow the installation prompts. 

Run the following command to execute the statistical analysis script and display the commands and results in the R console:

```r
source("asthma_analysis.R", echo = TRUE)
```

The `renv.lock` file records the package versions and dependencies used in the original analysis to support reproducibility. Method 2 may install different package versions. 

## Repository layout

| Path | What it is |
|---|---|
| `run_pipeline.py` | Runs the four pipeline scripts in order and stops at the first failure |
| `scripts/download_raw_data.py` | Downloads the five raw files from CDC and EPA |
| `scripts/load_raw_data.py` | Loads the raw files into the database, every value stored as text |
| `scripts/build_clean_tables.py` | Runs the cleaning SQL and builds the analysis table |
| `scripts/validating_database.py` | Runs the 16 validation checks |
| `scripts/profile_raw_tables.py` | Optional: 17 checks on the raw tables (not part of the pipeline) |
| `scripts/database_connection.py` | Shared helper that opens the database |
| `sql/` | Raw table definitions, cleaning rules, and the analysis table |
| `Visuals/visuals.ipynb` | Maps, scatterplots, and top and bottom five tables |
| `asthma_analysis.R` | Statistical analysis in R |
| `renv.lock` | R package versions and dependencies |
| `data/county_boundaries/` | Census county boundary shapefile for the county maps |
| `environment.yml` | The conda environment |
| `AI_USAGE.md` | How each team member used AI |

## What's in the database

| Table | What it holds |
|---|---|
| `raw_places_county`, `raw_epa_annual_aqi_by_county`, `raw_epa_daily_aqi_by_county` | The downloaded files, every value stored as text exactly as published |
| `counties` | One row per county (3,144), with total and adult population |
| `places_county_measures` | All 40 PLACES measures for every county, as numbers |
| `epa_county_fips_lookup` | EPA county names matched to FIPS codes |
| `epa_annual_aqi_by_county` | EPA yearly AQI summaries by FIPS code, 2022 and 2023 |
| **`county_asthma_air_quality`** | **The table to use**: one row per county per air quality year, with asthma, other county measures, air quality, and status columns |

## Reading the database

Python (figures notebook):

```python
import sqlite3
import pandas
database_connection = sqlite3.connect("data/asthma_air_quality.db")
analysis_table = pandas.read_sql("SELECT * FROM county_asthma_air_quality WHERE air_quality_year = 2023", database_connection)
```

R (statistical analysis):

```r
library(DBI)
database_connection <- dbConnect(RSQLite::SQLite(), "data/asthma_air_quality.db")
analysis_table <- dbGetQuery(database_connection, "SELECT * FROM county_asthma_air_quality WHERE air_quality_year = 2023")
dbDisconnect(database_connection)
```

## Key columns in `county_asthma_air_quality`

| Column | Meaning |
|---|---|
| `county_fips`, `air_quality_year` | Together, one unique row. All analyses use 2023; the 2022 rows are built and validated but not used |
| `asthma_age_adjusted_percent` | Adults with current asthma (age-adjusted %), 2023 survey year |
| `smoking_`, `obesity_`, `no_health_insurance_`, `physical_inactivity_age_adjusted_percent` | Other county measures for the regression, all age-adjusted |
| `adult_population` | Weight for the population-weighted regression |
| `median_aqi` | Main air quality measure for the year |
| `percent_days_unhealthy_for_sensitive_or_worse` | Share of monitored days at "unhealthy for sensitive groups" or worse |
| `has_75_percent_of_days` | 1 if the county has AQI on at least 274 of 365 days |
| `asthma_data_status` | Why asthma might be empty: `available`, `not published for this state`, or `suppressed by CDC (population under 50)` |
| `air_quality_coverage` | Why air quality might be empty: `monitored`, `not monitored`, or `not comparable (Connecticut boundary change)` |

## Data sources

- **CDC PLACES: Local Data for Better Health, County Data, 2025 release** (data.cdc.gov dataset `swc5-untb`). Asthma and the other measures used here come from the 2023 BRFSS survey. Downloaded November 17, 2026.
- **EPA AirData pre-generated files**: `annual_aqi_by_county` and `daily_aqi_by_county` for 2022 and 2023 (files dated June 25, 2026 on EPA's file list). Downloaded November 17, 2026.
- **Census cartographic boundary file, counties, 2023** (`cb_2023_us_county_20m`, 1:20,000,000). Used only to draw the county maps; stored in `data/county_boundaries/`.

## Cleaning decisions

- **Counties are matched by 5-digit FIPS code, never by name.** EPA's yearly file only has county names, so we take each name's FIPS code from EPA's daily file. Every yearly row matched, and no name matched more than one code.
- **The national row in PLACES is dropped**, since it isn't a county.
- **Kentucky and Pennsylvania have no asthma estimates.** CDC did not publish 2023-based measures for these states (187 counties). They stay in the table with asthma empty.
- **One Texas county's estimates are suppressed by CDC** because its population is under 50.
- **Puerto Rico, the Virgin Islands and Mexico are dropped from the EPA data** (22 rows across both years), because PLACES doesn't cover them.
- **Connecticut is marked "not comparable."** PLACES uses Connecticut's 9 new planning regions, and EPA uses the 8 old counties. The two don't line up, so Connecticut has asthma values but no air quality values.
- **Counties with short monitoring years are kept and flagged.** `has_75_percent_of_days` marks counties with at least 274 days of AQI, following EPA's usual 75% completeness rule. Summer-only ozone monitors can make a county look worse than a full year would.
- **Every county is kept**, whether or not it has a monitor. In 2023, 975 counties are monitored and about 2,160 are not. The main sample (asthma available and monitored) is 912 counties, 750 of which meet the 75% rule.
- **Poverty is not in the PLACES county file.** `no_health_insurance_age_adjusted_percent` is included as a stand-in for income level.

## Why SQLite instead of PostgreSQL

We planned on PostgreSQL but switched to SQLite because the database is small, only one person writes to it, and a single database file lets any teammate rebuild everything by running the pipeline, without installing a database server or Docker.

## AI use

How each team member used AI is recorded in `AI_USAGE.md`.
