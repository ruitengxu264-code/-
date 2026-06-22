clear all
set more off
capture log close _all
capture mkdir "output"
capture mkdir "output/tables"
log using "output/tables/check_stata_commands.log", text replace

foreach cmd in reghdfe bacondecomp eventstudyinteract avar csdid drdid did_imputation sdid synth psmatch2 {
    capture which `cmd'
    if _rc {
        display as result "`cmd': missing"
    }
    else {
        display as result "`cmd': available"
    }
}

log close
