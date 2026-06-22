version 16.0
clear all
set more off
capture log close _all
log using "output/tables/debug_sdid_returns.log", text replace
use "data/scenario_B.dta", clear
sdid Y unit t D, vce(noinference) covariates(x_cont x_binary, projected)
ereturn list
matrix list e(b)
log close
