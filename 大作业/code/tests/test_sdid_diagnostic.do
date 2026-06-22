version 16.0
clear all
set more off

do "code/sdid_diagnostic.do"
confirm file "output/tables/sdid_method_diagnostic.csv"
import delimited using "output/tables/sdid_method_diagnostic.csv", clear
assert _N == 12
assert inlist(method, "DID", "SC", "SDID")
assert !missing(estimate, true_att, bias)

file open marker using "output/tables/test_sdid_diagnostic.ok", write text replace
file write marker "Official SDID/SC/DID diagnostic passed." _n
file close marker
