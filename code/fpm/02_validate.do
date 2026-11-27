* Apply the published cause-specific models without refitting.
version 19.0
clear all
discard
set more off
set type double

capture adopath ++ "stata-packages/stpm3"
capture adopath ++ "stata-packages/standsurv"
args model_dir
if "`model_dir'" == "" local model_dir "model-objects/stata"

use "data/validation.dta", clear
fvset base 1 stage
fvset base 1 sex
stset surv_mm, failure(status == 1) id(id) exit(time 60) scale(12)

estimates use "`model_dir'/fpm-cancer.ster"
estimates store cancer
estimates use "`model_dir'/fpm-other.ster"
estimates store other

* Both hazards are needed to predict the cancer-death CIF.
generate prediction_time = 5
estimates restore cancer
predict cif5, cif crmodels(cancer other) ///
    crnames(cancer other) timevar(prediction_time) merge

quietly stpci status, at(5) generate(observed_pseudo5) competingvalues(2)
summarize cif5_cancer observed_pseudo5
