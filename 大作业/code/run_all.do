version 16.0
clear all
set more off
args run_mode
capture log close _all
capture mkdir "data"
capture mkdir "output"
capture mkdir "output/figures"
capture mkdir "output/tables"
log using "output/tables/run_all.log", text replace

do "code/setup.do"
do "code/dgp.do"

tempname summary
postfile `summary' str1 scenario long observations long never_treated ///
    long cohort_5 long cohort_8 long cohort_10 double true_att ///
    using "output/tables/scenario_summary.dta", replace

foreach scenario in A B C D {
    quietly sim_staggered_panel, scenario("`scenario'") seed(20260530) ///
        n(600) periods(12)
    quietly save "data/scenario_`scenario'.dta", replace

    local observations = _N
    quietly summarize tau if D, meanonly
    local true_att = r(mean)

    preserve
        keep if t == 1

        quietly count if first_treat == 0
        local never_treated = r(N)

        quietly count if first_treat == 5
        local cohort_5 = r(N)

        quietly count if first_treat == 8
        local cohort_8 = r(N)

        quietly count if first_treat == 10
        local cohort_10 = r(N)
    restore

    post `summary' ("`scenario'") (`observations') (`never_treated') ///
        (`cohort_5') (`cohort_8') (`cohort_10') (`true_att')
}

postclose `summary'

use "output/tables/scenario_summary.dta", clear
sort scenario
export delimited using "output/tables/scenario_summary.csv", replace
list, noobs abbreviate(20)

log close

if "`run_mode'" == "dgp_only" exit

* Install/check estimator dependencies, then run the formal analysis.
do "code/install_stata_packages.do"
do "code/run_formal_monte_carlo.do"
do "code/sdid_diagnostic.do"
do "code/empirical_csa.do"

* Build figures, update the Markdown results table, and render the PDF.
local bundled_python "C:\Users\26566\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
capture confirm file "`bundled_python'"
if !_rc {
    shell "`bundled_python'" "code/build_report.py"
}
else {
    shell python "code/build_report.py"
}
