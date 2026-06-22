version 16.0
clear all
set more off

tempname results
tempfile diagnostic
postfile `results' str1 scenario str8 method double estimate true_att bias using `diagnostic', replace

foreach scenario in A B C D {
    use "data/scenario_`scenario'.dta", clear
    quietly summarize tau if D, meanonly
    local truth = r(mean)

    foreach method in did sc sdid {
        if "`method'" == "sdid" {
            quietly sdid Y unit t D, vce(noinference) covariates(x_cont x_binary, projected)
        }
        else {
            quietly sdid Y unit t D, vce(noinference) method(`method')
        }
        local estimate = e(ATT)
        local label = upper("`method'")
        post `results' ("`scenario'") ("`label'") (`estimate') (`truth') (`estimate' - `truth')
    }
}

postclose `results'
use `diagnostic', clear
sort scenario method
format estimate true_att bias %9.5f
export delimited using "output/tables/sdid_method_diagnostic.csv", replace
