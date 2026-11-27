# Apply the published cause-specific models without refitting.
library(haven)
library(splines)
library(rstpm2)
library(cmprsk)

args <- commandArgs(trailingOnly = TRUE)
model_dir <- if (length(args)) args[1] else "model-objects/r"
cancer <- readRDS(file.path(model_dir, "fpm-cancer.rds"))
other <- readRDS(file.path(model_dir, "fpm-other.rds"))
data <- as.data.frame(read_dta("data/validation.dta"))
data$stage <- factor(data$stage, levels = 1:3, labels = c("Localised", "Regional", "Distant"))
data$sex <- factor(data$sex, levels = 1:2, labels = c("Male", "Female"))
data$regional <- as.numeric(data$stage == "Regional")
data$distant <- as.numeric(data$stage == "Distant")

# Use the same age cut-offs and knots as in development.
age <- pmin(pmax(data$age, 37), 87)
data[c("age1", "age2", "age3")] <- ns(age, knots = c(64, 74),
                                     Boundary.knots = c(37, 87))

# Calculate predictions once for each distinct covariate pattern.
columns <- c("age", "stage", "sex", "regional", "distant", "age1", "age2", "age3")
profiles <- unique(data[columns])
transitions <- rbind(c(NA, 1, 2), c(NA, NA, NA), c(NA, NA, NA))
risks <- markov_msm(list(cancer, other), trans = transitions, newdata = profiles,
                    t = c(0, 5), init = c(1, 0, 0), block.size = 10,
                    spline.interpolation = TRUE)
profiles$predicted_cif5 <- risks$P[2, 2, ]
data <- merge(data, profiles[c("age", "stage", "sex", "predicted_cif5")],
              by = c("age", "stage", "sex"), sort = FALSE)

event <- ifelse(data$surv_mm <= 60 & data$status %in% c(1, 2), data$status, 0)
observed <- cuminc(pmin(data$surv_mm, 60), event)
observed_cif5 <- timepoints(observed, times = 60)$est["1 1", 1]
print(c(mean_predicted_cif5 = mean(data$predicted_cif5), observed_cif5 = observed_cif5))
