cap log close
set more off
log using "../../output/checks/stata_dependency_check.log", replace text
di "Checking Stata dependencies for The China Syndrome replication"
which ivregress
which eststo
which esttab
log close
exit
