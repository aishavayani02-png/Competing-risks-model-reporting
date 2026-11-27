* Run from the repository folder. Download data/colon.dta first.
version 19.0
clear all
set more off

use "data/colon.dta", clear
keep if inrange(stage, 1, 3)   // Exclude unknown stage.
rename yydx year
keep id year surv_mm status age sex stage

preserve
    keep if inrange(year, 1975, 1984)
    save "data/development.dta", replace
restore

keep if inrange(year, 1985, 1990)
save "data/validation.dta", replace
