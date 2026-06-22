version 16.0
set more off
set seed 20260530

capture mkdir "data"
capture mkdir "output"
capture mkdir "output/figures"
capture mkdir "output/tables"

display as text "Phase 1 uses built-in Stata commands only."
display as text "Phase 2 package checks will cover:"
display as text "  reghdfe, bacondecomp, eventstudyinteract, csdid, did_imputation, sdid"

