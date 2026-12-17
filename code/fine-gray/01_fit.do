* Fit the proportional Fine-Gray model and save its baseline CIF.
version 19.0
clear all
set more off
set type double

capture mkdir "fits"
capture mkdir "fits/stata"
use "data/development.dta", clear
stset surv_mm, failure(status == 1) id(id) exit(time 60) scale(12)

* Age is in years. Centre the spline terms at age 60.
mkspline age_rcs = age, cubic knots(43 65 74 84)
replace age_rcs1 = age_rcs1 - 60
replace age_rcs2 = age_rcs2 - (60 - 43)^3 / (84 - 43)^2

* The reference categories are localised stage (1) and male sex (1).
stcrreg c.age_rcs1 c.age_rcs2 c.age_rcs3 ib1.stage ib1.sex ///
    c.age_rcs1#ib1.stage c.age_rcs2#ib1.stage c.age_rcs3#ib1.stage, ///
    compete(status == 2)
* Store the baseline CIF for a 60-year-old man with localised disease.
quietly predict double baseline_cif, basecif
program define store_baseline_cif, eclass
    foreach t in 1 3 5 {
        quietly summarize baseline_cif if e(sample) & _t <= `t', meanonly
        ereturn scalar baseline_cif`t' = r(max)
    }
end
store_baseline_cif
estimates save "fits/stata/fine-gray.ster", replace
