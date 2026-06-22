clear all
set more off
capture erase "output/tables/test_run_all.ok"

do "code/run_all.do" dgp_only

foreach scenario in A B C D {
    confirm file "data/scenario_`scenario'.dta"
    quietly use "data/scenario_`scenario'.dta", clear
    assert _N == 7200
    assert scenario == "`scenario'"
}

confirm file "output/tables/scenario_summary.csv"
quietly import delimited using "output/tables/scenario_summary.csv", clear
assert _N == 4
assert inlist(scenario, "A", "B", "C", "D")

file open marker using "output/tables/test_run_all.ok", write text replace
file write marker "Phase-one runner passed." _n
file close marker
