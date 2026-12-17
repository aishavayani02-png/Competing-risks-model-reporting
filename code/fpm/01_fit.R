# Fit one cause-specific FPM for each cause of death.
library(haven)
library(splines)
library(rstpm2)

data <- as.data.frame(read_dta("data/development.dta"))
data$time <- pmin(data$surv_mm, 60) / 12  # The models use years.
data$cancer_death <- data$status == 1 & data$surv_mm <= 60
data$other_death <- data$status == 2 & data$surv_mm <= 60
data$stage <- factor(data$stage, levels = 1:3, labels = c("Localised", "Regional", "Distant"))
data$sex <- factor(data$sex, levels = 1:2, labels = c("Male", "Female"))
data$regional <- as.numeric(data$stage == "Regional")
data$distant <- as.numeric(data$stage == "Distant")

# Limit age to the development cut-offs and construct its spline terms.
age <- pmin(pmax(data$age, 37), 87)
data[c("age1", "age2", "age3")] <- ns(age, knots = c(64, 74),
                                     Boundary.knots = c(37, 87))

# Use the Stata event-time knots. Both causes have boundaries at 0.5 and 59.5 months.
cancer <- stpm2(Surv(time, cancer_death) ~ stage * (age1 + age2 + age3 + sex),
  data = data, link.type = "PH",
  smooth.formula = ~
    nsx(log(time), knots = log(c(4.5, 13.5) / 12), Boundary.knots = log(c(0.5, 59.5) / 12)) +
    (regional + distant + age1 + age2 + age3):
    nsx(log(time), knots = log(c(4.5, 13.5) / 12), Boundary.knots = log(c(0.5, 59.5) / 12)))

other <- stpm2(Surv(time, other_death) ~ stage * (age1 + age2 + age3 + sex),
  data = data, link.type = "PH",
  smooth.formula = ~
    nsx(log(time), knots = log(c(15.5, 38.5) / 12), Boundary.knots = log(c(0.5, 59.5) / 12)) +
    (regional + distant + age1 + age2 + age3):
    nsx(log(time), knots = log(c(15.5, 38.5) / 12), Boundary.knots = log(c(0.5, 59.5) / 12)))

# These local fits retain development data.
dir.create("fits/r", recursive = TRUE, showWarnings = FALSE)
saveRDS(cancer, "fits/r/fpm-cancer.rds")
saveRDS(other, "fits/r/fpm-other.rds")
