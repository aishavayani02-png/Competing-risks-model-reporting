# Run from the repository folder. Download data/colon.dta first.
library(haven)

data <- read_dta("data/colon.dta")
data <- data[data$stage %in% 1:3, ]  # Exclude unknown stage.
data$year <- data$yydx
data <- data[c("id", "year", "surv_mm", "status", "age", "sex", "stage")]

development <- subset(data, year >= 1975 & year <= 1984)
validation <- subset(data, year >= 1985 & year <= 1990)
write_dta(development, "data/development.dta")
write_dta(validation, "data/validation.dta")
