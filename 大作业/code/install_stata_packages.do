clear all
set more off

foreach pkg in ftools reghdfe drdid csdid avar eventstudyinteract did_imputation sdid psmatch2 bacondecomp synth {
    capture which `pkg'
    if _rc {
        display as text "Installing `pkg' from SSC..."
        capture noisily ssc install `pkg', replace
    }
    capture which `pkg'
    if _rc display as error "`pkg': unavailable"
    else display as result "`pkg': available"
}
