* Fit one cause-specific FPM for each cause of death.
version 19.0
clear all
discard
set more off
set type double

* Add separately obtained Stata packages here, if using local copies.
capture adopath ++ "stata-packages/stpm3"
capture adopath ++ "stata-packages/standsurv"
capture mkdir "fits"
capture mkdir "fits/stata"

use "data/development.dta", clear
fvset base 1 stage
fvset base 1 sex

* Use the default event-time knots for each cause, with 3 df for each time spline.
stset surv_mm, failure(status == 1) id(id) exit(time 60) scale(12)
stpm3 i.stage i.sex @rcs(age, df(3) winsor(2.5 97.5)) ///
    i.stage#@rcs(age, df(3) winsor(2.5 97.5)) i.stage#i.sex, ///
    df(3) splinetype(rcs) ///
    tvc(i.stage @rcs(age, df(3) winsor(2.5 97.5))) dftvc(3) ///
    scale(lncumhazard) initvaluesloop iter(100)
estimates save "fits/stata/fpm-cancer.ster", replace

stset surv_mm, failure(status == 2) id(id) exit(time 60) scale(12)
stpm3 i.stage i.sex @rcs(age, df(3) winsor(2.5 97.5)) ///
    i.stage#i.sex i.stage#@rcs(age, df(3) winsor(2.5 97.5)), ///
    df(3) splinetype(rcs) ///
    tvc(i.stage @rcs(age, df(3) winsor(2.5 97.5))) dftvc(3) ///
    scale(lncumhazard) initvaluesloop iter(100)
estimates save "fits/stata/fpm-other.ster", replace
