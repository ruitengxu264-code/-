clear all
set more off
use "data/empirical/mpdta.dta", clear
csdid lemp lpop, ivar(countyreal) time(year) gvar(first_treat) notyet method(dripw)
estat simple
return list
ereturn list
matrix list r(table)
