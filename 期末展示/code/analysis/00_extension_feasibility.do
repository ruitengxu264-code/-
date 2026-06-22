version 16.0
clear all
set more off

capture mkdir "output"
capture mkdir "output/checks"
capture log close
log using "output/checks/extension_feasibility.log", replace text

display "=== COMMAND AVAILABILITY ==="
foreach cmd in ivregress lasso xpoivregress xporegress test predict { 
    capture which `cmd'
    if _rc == 0 display "AVAILABLE: `cmd'"
    else display "UNAVAILABLE: `cmd' rc=" _rc
}

display "=== MAIN WORKFILE ==="
use "dta/workfile_china.dta", clear
describe
count
display "OBS_MAIN=" r(N)

local mainvars d_tradeusch_pw d_tradeotch_pw_lag d_sh_empl_mfg d_sh_empl_nmfg ///
    d_sh_unempl d_sh_nilf d_sh_ssadiswkrs lnchg_popworkage ///
    d_trans_totindiv_pc d_trans_ssaret_pc d_trans_ssadis_pc ///
    d_trans_unemp_pc d_avg_hhincsum_pc_pw d_avg_hhincwage_pc_pw ///
    l_shind_manuf_cbp l_sh_popedu_c l_sh_popfborn l_sh_empl_f ///
    l_sh_routine33 l_task_outsource statefip timepwt48 yr

foreach v of local mainvars {
    capture confirm variable `v'
    if _rc == 0 {
        quietly count if missing(`v')
        display "VAR_OK `v' missing=" r(N)
    }
    else display "VAR_MISSING `v'"
}

display "=== PREPERIOD WORKFILE ==="
use "dta/workfile_china_preperiod.dta", clear
describe
count
display "OBS_PREPERIOD=" r(N)

display "=== INDUSTRY TRADE WORKFILE ==="
use "dta/sic87dd_trade_data.dta", clear
describe
count
display "OBS_INDUSTRY=" r(N)

display "=== LONG WORKFILE ==="
use "dta/workfile_china_long.dta", clear
describe
count
display "OBS_LONG=" r(N)

display "=== IMPORT LEVELS ==="
use "dta/import_levels.dta", clear
describe
count
display "OBS_IMPORT_LEVELS=" r(N)

display "=== EXPORT LEVELS ==="
use "dta/export_levels.dta", clear
describe
count
display "OBS_EXPORT_LEVELS=" r(N)

log close
