# Fit the proportional Fine-Gray model.
library(haven)
library(cmprsk)
library(Hmisc)

data <- read_dta("data/development.dta")
data$stage <- factor(data$stage, levels = 1:3, labels = c("Localised", "Regional", "Distant"))
data$sex <- factor(data$sex, levels = 1:2, labels = c("Male", "Female"))
data$event <- ifelse(data$surv_mm <= 60 & data$status %in% c(1, 2), data$status, 0)

# Age spline terms, centred at 60 years. Use the same basis as in Stata.
knots <- c(43, 65, 74, 84)
age_terms <- rcspline.eval(data$age, knots = knots, inclx = TRUE, norm = 2)
age60 <- rcspline.eval(60, knots = knots, inclx = TRUE, norm = 2)
data[c("age1", "age2", "age3")] <- sweep(age_terms, 2, as.numeric(age60), "-")
x <- model.matrix(~ (age1 + age2 + age3) * stage + sex, data = data)[, -1]

fit <- crr(pmin(data$surv_mm, 60), data$event, cov1 = x,
           failcode = 1, cencode = 0, gtol = 1e-9)
dir.create("fits/r", recursive = TRUE, showWarnings = FALSE)
saveRDS(fit, "fits/r/fine-gray.rds")
