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
estimates save "fits/stata/fine-gray.ster", replace

* Export baseline estimates for a 60-year-old man with localised disease.
tempfile curve
set graphics off
stcurve, cif at(age_rcs1=0 age_rcs2=0 age_rcs3=0 stage=1 sex=1) ///
    outfile("`curve'", replace)
set graphics on

tempname baseline
tempfile baseline_data
postfile `baseline' int years double baseline_cif using "`baseline_data'", replace
use "`curve'", clear
foreach t in 1 3 5 {
    quietly summarize ci1 if _t <= `t', meanonly
    post `baseline' (`t') (r(max))
}
postclose `baseline'
use "`baseline_data'", clear
export delimited using "fits/stata/fine-gray-baseline.csv", replace
