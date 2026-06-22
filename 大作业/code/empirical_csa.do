version 16.0
clear all
set more off
set linesize 120

capture mkdir "output"
capture mkdir "output/tables"
capture mkdir "output/figures"

capture log close _all
log using "output/tables/empirical_csa.log", text replace

use "data/empirical/mpdta.dta", clear
isid countyreal year

gen byte treated = first_treat > 0
gen byte D = treated & year >= first_treat
label var D "Post-treatment indicator"

* Cohort sizes are counted once per county.
preserve
    keep countyreal first_treat
    duplicates drop
    contract first_treat, freq(counties)
    gen str18 cohort = cond(first_treat == 0, "Never treated", string(first_treat, "%9.0f"))
    order cohort first_treat counties
    export delimited using "output/tables/mpdta_cohort_summary.csv", replace
restore

tempname comparison
tempfile comparison_data
postfile `comparison' str32 method str24 estimand double estimate se ci_low ci_high using `comparison_data', replace

* Conventional TWFE benchmark.
reghdfe lemp D lpop, absorb(countyreal year) vce(cluster countyreal)
scalar twfe_b = _b[D]
scalar twfe_se = _se[D]
post `comparison' ("TWFE") ("Single treatment slope") (twfe_b) (twfe_se) ///
    (twfe_b - invnormal(.975) * twfe_se) (twfe_b + invnormal(.975) * twfe_se)

* Goodman-Bacon decomposition is a diagnostic for the TWFE comparison weights.
xtset countyreal year
preserve
    capture noisily bacondecomp lemp D, ddetail stub(bacon_)
    if !_rc {
        graph export "output/figures/mpdta_bacon_decomposition.png", replace width(1800)
        keep if !missing(bacon_T)
        keep bacon_T bacon_C bacon_B bacon_cgroup
        rename bacon_T treated_timing
        rename bacon_C control_timing
        rename bacon_B did_estimate
        rename bacon_cgroup comparison_type
        export delimited using "output/tables/mpdta_bacon_decomposition.csv", replace
    }
restore

* Callaway-Sant'Anna doubly robust group-time ATT with not-yet-treated controls.
csdid lemp lpop, ivar(countyreal) time(year) gvar(first_treat) notyet method(dripw)
estat simple
matrix CS_simple = r(table)
scalar cs_b = CS_simple[1,1]
scalar cs_se = CS_simple[2,1]
post `comparison' ("Callaway-Sant'Anna") ("Overall ATT") (cs_b) (cs_se) ///
    (CS_simple[5,1]) (CS_simple[6,1])

* Export event-time estimates and a reproducible event-study figure.
estat event, window(-3 3)
matrix CS_event = r(table)
local event_names : colnames CS_event
local event_k = colsof(CS_event)
preserve
    clear
    set obs `event_k'
    gen str24 event = ""
    gen double estimate = .
    gen double se = .
    gen double ci_low = .
    gen double ci_high = .
    local j = 0
    foreach nm of local event_names {
        local ++j
        replace event = "`nm'" in `j'
        replace estimate = CS_event[1,`j'] in `j'
        replace se = CS_event[2,`j'] in `j'
        replace ci_low = CS_event[5,`j'] in `j'
        replace ci_high = CS_event[6,`j'] in `j'
    }
    gen double event_time = .
    replace event_time = -real(substr(event, 3, .)) if substr(event, 1, 2) == "Tm"
    replace event_time =  real(substr(event, 3, .)) if substr(event, 1, 2) == "Tp"
    export delimited using "output/tables/mpdta_cs_event_study.csv", replace

    keep if !missing(event_time)
    sort event_time
    twoway ///
        (rcap ci_low ci_high event_time, lcolor(navy)) ///
        (scatter estimate event_time, mcolor(navy) msymbol(O)), ///
        yline(0, lcolor(gs8) lpattern(dash)) ///
        xline(-1, lcolor(maroon) lpattern(shortdash)) ///
        xtitle("Event time") ytitle("ATT(g,t) aggregation") ///
        title("Callaway-Sant'Anna event study: mpdta") ///
        legend(off) graphregion(color(white))
    graph export "output/figures/mpdta_cs_event_study.png", replace width(1800)
restore

* Cohort-specific aggregation documents treatment-effect heterogeneity.
estat group
matrix CS_group = r(table)
local group_names : colnames CS_group
local group_k = colsof(CS_group)
preserve
    clear
    set obs `group_k'
    gen str24 cohort = ""
    gen double estimate = .
    gen double se = .
    gen double ci_low = .
    gen double ci_high = .
    local j = 0
    foreach nm of local group_names {
        local ++j
        replace cohort = "`nm'" in `j'
        replace estimate = CS_group[1,`j'] in `j'
        replace se = CS_group[2,`j'] in `j'
        replace ci_low = CS_group[5,`j'] in `j'
        replace ci_high = CS_group[6,`j'] in `j'
    }
    export delimited using "output/tables/mpdta_cs_cohort_att.csv", replace
restore

* Sun-Abraham interaction-weighted event study. Event time -1 is normalized.
gen double cohort_sa = first_treat
replace cohort_sa = . if first_treat == 0
gen byte never_treated = first_treat == 0
gen double event_time_sa = year - first_treat if first_treat > 0
forvalues h = 0/3 {
    gen byte L`h'event = event_time_sa == `h'
}
forvalues h = 2/4 {
    gen byte F`h'event = event_time_sa == -`h'
}

capture noisily eventstudyinteract lemp L0event L1event L2event L3event ///
    F2event F3event F4event lpop, vce(cluster countyreal) ///
    absorb(countyreal year) cohort(cohort_sa) control_cohort(never_treated)
if !_rc {
    matrix SA_b = e(b_iw)
    matrix SA_V = e(V_iw)
    local sa_col = colnumb(SA_b, "L0event")
    if `sa_col' < . {
        scalar sa_b = SA_b[1,`sa_col']
        scalar sa_se = sqrt(SA_V[`sa_col',`sa_col'])
        post `comparison' ("Sun-Abraham") ("Impact ATT (e=0)") (sa_b) (sa_se) ///
            (sa_b - invnormal(.975) * sa_se) (sa_b + invnormal(.975) * sa_se)
    }
}

* Borusyak-Jaravel-Spiess imputation estimator; never-treated cohorts are missing.
gen double cohort_bjs = first_treat
replace cohort_bjs = . if first_treat == 0
capture noisily did_imputation lemp countyreal year cohort_bjs, allhorizons pretrend(2) controls(lpop)
if !_rc {
    matrix BJS_b = e(b)
    matrix BJS_V = e(V)
    local bjs_col = colnumb(BJS_b, "tau0")
    if `bjs_col' >= . local bjs_col = 1
    scalar bjs_b = BJS_b[1,`bjs_col']
    scalar bjs_se = sqrt(BJS_V[`bjs_col',`bjs_col'])
    post `comparison' ("BJS imputation") ("Impact ATT (e=0)") (bjs_b) (bjs_se) ///
        (bjs_b - invnormal(.975) * bjs_se) (bjs_b + invnormal(.975) * bjs_se)
}

postclose `comparison'
use `comparison_data', clear
format estimate se ci_low ci_high %9.5f
export delimited using "output/tables/empirical_method_comparison.csv", replace

log close
