clear all
set more off
capture erase "output/tables/test_empirical_analysis.ok"

do "code/empirical_csa.do"

confirm file "output/tables/empirical_method_comparison.csv"
confirm file "output/tables/mpdta_cohort_summary.csv"
confirm file "output/figures/mpdta_cs_event_study.png"
confirm file "output/tables/mpdta_bacon_decomposition.csv"
confirm file "output/figures/mpdta_bacon_decomposition.png"

import delimited using "output/tables/empirical_method_comparison.csv", clear
assert _N >= 3
assert !missing(estimate)

file open marker using "output/tables/test_empirical_analysis.ok", write text replace
file write marker "Callaway-Sant'Anna empirical analysis passed." _n
file close marker
