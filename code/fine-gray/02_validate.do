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
local baseline_cif12m = e(baseline_cif12m)
if missing(`baseline_cif12m') {
    display as error "Use the saved fit that contains the 12-month baseline CIF."
    exit 498
}
predict double xb, xb
generate double predicted_cif1 = 1 - (1 - `baseline_cif12m')^exp(xb)

* The mean Aalen-Johansen pseudo-value estimates the observed CIF.
quietly stpci status, at(1) generate(observed_pseudo1) competingvalues(2)
summarize predicted_cif1 observed_pseudo1
