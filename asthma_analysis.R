#Load the required packages for accessing the SQLite database
library(DBI)
library(RSQLite)


#Establish a read-only connection to the local SQLite database
database_connection <- dbConnect(
  SQLite(),
  dbname = "data/asthma_air_quality.db",
  flags = SQLITE_RO
)

#Import the county asthma and air quality data for both years
analysis_table <- dbGetQuery(
  database_connection,
  "SELECT * FROM county_asthma_air_quality"
)

#Close the connection to the local SQLite database
dbDisconnect(database_connection)

#Separate the 2023 data for the main statistical analysis
data_2023 <- subset(analysis_table, air_quality_year == 2023)

#Check the number of rows and columns in the 2023 dataset
dim(data_2023)

#Keep counties with available asthma data and air quality monitoring
sample_2023 <- subset(data_2023,
                      asthma_data_status == "available" &
                      air_quality_coverage == "monitored")

#Check the number of eligible counties in the 2023 sample
nrow(sample_2023)

#Define the variables needed for the statistical analysis
analysis_variable <- c(
  "asthma_age_adjusted_percent",
  "median_aqi",
  "smoking_age_adjusted_percent",
  "obesity_age_adjusted_percent",
  "no_health_insurance_age_adjusted_percent",
  "physical_inactivity_age_adjusted_percent",
  "adult_population",
  "percent_days_unhealthy_for_sensitive_or_worse",
  "has_75_percent_of_days"
)

#Verify that all selected variables exist in the dataset
setdiff(analysis_variable, names(sample_2023))

#Check missing values for each variable in the 2023 sample
colSums(is.na(sample_2023[, analysis_variable]))

#Generate descriptive statistics for the 2023 analysis sample
summary(sample_2023[, analysis_variable])

#Calculate the standard deviation for each analysis variable
sapply(sample_2023[, analysis_variable], sd)

#Fit the simple linear regression for the 2023 main analysis
model_simple_2023 <- lm(
  asthma_age_adjusted_percent ~ median_aqi,
  data = sample_2023
)

#Display the regression results
summary(model_simple_2023)

#Fit the population-weighted multiple linear regression for 2023
model_multiple_2023 <- lm(
  asthma_age_adjusted_percent ~ median_aqi +
    smoking_age_adjusted_percent +
    obesity_age_adjusted_percent +
    no_health_insurance_age_adjusted_percent +
    physical_inactivity_age_adjusted_percent,
  data = sample_2023,
  weights = adult_population
)

#Display the multiple regression results
summary(model_multiple_2023)

#Create a 2023 sample with at least 75% monitoring coverage
sample_2023_75 <- subset(sample_2023,
                         has_75_percent_of_days == 1)


#Check the sample size of the restricted dataset
nrow(sample_2023_75)


#Fit the 2023 simple regression using the restricted sample
model_simple_2023_75 <- lm(
  asthma_age_adjusted_percent ~ median_aqi,
  data = sample_2023_75
)

#Display the regression results
summary(model_simple_2023_75)

#Fit the 2023 weighted multiple regression using the restricted sample
model_multiple_2023_75 <- lm(
  asthma_age_adjusted_percent ~ median_aqi +
    smoking_age_adjusted_percent +
    obesity_age_adjusted_percent +
    no_health_insurance_age_adjusted_percent +
    physical_inactivity_age_adjusted_percent,
  data = sample_2023_75,
  weights = adult_population
)

#Display the multiple regression results
summary(model_multiple_2023_75)
