* Apply the published cause-specific models without refitting.
version 19.0
clear all
set more off

use "data/validation.dta", clear
fvset base 1 stage
fvset base 1 sex
stset surv_mm, failure(status == 1) id(id) exit(time 60) scale(12)

estimates use "`model_dir'/fpm-cancer.ster"
estimates store cancer
estimates use "`model_dir'/fpm-other.ster"
estimates store other

* Both hazards are needed to predict the cancer-death CIF.
generate prediction_time = 1
estimates restore cancer
predict cif1, cif crmodels(cancer other) ///
    crnames(cancer other) timevar(prediction_time) merge

quietly stpci status, at(1) generate(observed_pseudo1) competingvalues(2)
summarize cif1_cancer observed_pseudo1
