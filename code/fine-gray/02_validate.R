# Apply the published Fine-Gray model without refitting.
library(haven)
library(cmprsk)
library(Hmisc)

args <- commandArgs(trailingOnly = TRUE)
model_dir <- if (length(args)) args[1] else "model-objects/r"
fit <- readRDS(file.path(model_dir, "fine-gray.rds"))
data <- read_dta("data/validation.dta")
data$stage <- factor(data$stage, levels = 1:3, labels = c("Localised", "Regional", "Distant"))
data$sex <- factor(data$sex, levels = 1:2, labels = c("Male", "Female"))
data$event <- ifelse(data$surv_mm <= 60 & data$status %in% c(1, 2), data$status, 0)

# Reuse the development knots, centring and reference categories.
knots <- c(43, 65, 74, 84)
age_terms <- rcspline.eval(data$age, knots = knots, inclx = TRUE, norm = 2)
age60 <- rcspline.eval(60, knots = knots, inclx = TRUE, norm = 2)
data[c("age1", "age2", "age3")] <- sweep(age_terms, 2, as.numeric(age60), "-")
x <- model.matrix(~ (age1 + age2 + age3) * stage + sex, data = data)[, -1]

# The first column returned by predict is event time, in months.
risks <- predict(fit, cov1 = x)
predicted_cif5 <- risks[max(which(risks[, 1] <= 60)), -1]

observed <- cuminc(pmin(data$surv_mm, 60), data$event)
observed_cif5 <- timepoints(observed, times = 60)$est["1 1", 1]
print(c(mean_predicted_cif5 = mean(predicted_cif5), observed_cif5 = observed_cif5))
