* Apply the published model to the later cohort. Do not refit it.
version 19.0
clear all
set more off
set type double

args model_dir
if "`model_dir'" == "" local model_dir "model-objects/stata"

use "data/validation.dta", clear
stset surv_mm, failure(status == 1) id(id) exit(time 60) scale(12)

* Use the development knots and the same age-60 centring.
mkspline age_rcs = age, cubic knots(43 65 74 84)
replace age_rcs1 = age_rcs1 - 60
replace age_rcs2 = age_rcs2 - (60 - 43)^3 / (84 - 43)^2

estimates use "`model_dir'/fine-gray.ster"
local baseline_cif5 = e(baseline_cif5)
if missing(`baseline_cif5') {
    display as error "The saved fit does not contain the five-year baseline CIF. Use the updated model object."
    exit 498
}
predict double xb, xb
generate double predicted_cif5 = 1 - (1 - `baseline_cif5')^exp(xb)

* The mean Aalen-Johansen pseudo-value estimates the observed CIF.
quietly stpci status, at(5) generate(observed_pseudo5) competingvalues(2)
summarize predicted_cif5 observed_pseudo5
