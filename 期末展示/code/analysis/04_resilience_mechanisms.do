version 16.0
clear all
set more off

capture mkdir "output"
capture mkdir "output/checks"
capture mkdir "output/tables"
capture log close
log using "output/checks/resilience_mechanisms.log", replace text

use "dta/workfile_china.dta", clear
capture confirm variable t2
if _rc != 0 generate byte t2 = yr == 2000

local base l_shind_manuf_cbp l_sh_popedu_c l_sh_popfborn l_sh_empl_f ///
    l_sh_routine33 l_task_outsource
ds reg*
local regions `r(varlist)'
local full `base' `regions' t2

tempname hhet
postfile `hhet' str24 moderator double main_coef main_se interaction_coef ///
    interaction_se interaction_p first_stage_f_main first_stage_f_interaction ///
    n using "output/tables/extension_formal_heterogeneity.dta", replace

local moderators l_shind_manuf_cbp l_sh_popedu_c l_task_outsource
local labels manufacturing_share college_share task_outsource
local j = 0
foreach m of local moderators {
    local ++j
    local label : word `j' of `labels'
    capture drop z_mod d_mod z_iv_mod
    egen z_mod = std(`m')
    generate double d_mod = d_tradeusch_pw * z_mod
    generate double z_iv_mod = d_tradeotch_pw_lag * z_mod

    ivregress 2sls d_sh_empl_mfg `full' ///
        (d_tradeusch_pw d_mod = d_tradeotch_pw_lag z_iv_mod) ///
        [aw=timepwt48], cluster(statefip)
    local bmain = _b[d_tradeusch_pw]
    local semain = _se[d_tradeusch_pw]
    local bint = _b[d_mod]
    local seint = _se[d_mod]
    local pint = 2 * normal(-abs(`bint' / `seint'))
    local nval = e(N)

    quietly regress d_tradeusch_pw d_tradeotch_pw_lag z_iv_mod `full' ///
        [aw=timepwt48], cluster(statefip)
    quietly test d_tradeotch_pw_lag z_iv_mod
    local fsmain = r(F)

    quietly regress d_mod d_tradeotch_pw_lag z_iv_mod `full' ///
        [aw=timepwt48], cluster(statefip)
    quietly test d_tradeotch_pw_lag z_iv_mod
    local fsint = r(F)

    post `hhet' ("`label'") (`bmain') (`semain') (`bint') (`seint') ///
        (`pint') (`fsmain') (`fsint') (`nval')
}
postclose `hhet'

preserve
use "output/tables/extension_formal_heterogeneity.dta", clear
format main_coef main_se interaction_coef interaction_se interaction_p ///
    first_stage_f_main first_stage_f_interaction %10.4f
export delimited using "output/tables/extension_formal_heterogeneity.csv", replace
restore

tempname hchan
postfile `hchan' str32 channel str32 outcome double coef se ci_low ci_high ///
    p_value first_stage_f n using "output/tables/extension_adjustment_channels.dta", replace

local outcomes d_sh_empl_mfg d_sh_empl_nmfg d_sh_unempl d_sh_nilf ///
    lnchg_popworkage d_sh_ssadiswkrs d_trans_unemp_pc d_trans_ssadis_pc ///
    d_trans_totindiv_pc d_avg_hhincwage_pc_pw
local channels manufacturing_employment nonmanufacturing_employment unemployment ///
    labor_force_exit population_adjustment disability_rolls unemployment_insurance ///
    disability_payments total_transfers wage_income

local j = 0
foreach y of local outcomes {
    local ++j
    local channel : word `j' of `channels'
    ivregress 2sls `y' (d_tradeusch_pw = d_tradeotch_pw_lag) `full' ///
        [aw=timepwt48], cluster(statefip)
    local bval = _b[d_tradeusch_pw]
    local seval = _se[d_tradeusch_pw]
    local pval = 2 * normal(-abs(`bval' / `seval'))
    local nval = e(N)

    quietly regress d_tradeusch_pw d_tradeotch_pw_lag `full' ///
        [aw=timepwt48], cluster(statefip)
    quietly test d_tradeotch_pw_lag
    local fsval = r(F)

    post `hchan' ("`channel'") ("`y'") (`bval') (`seval') ///
        (`bval'-1.96*`seval') (`bval'+1.96*`seval') (`pval') (`fsval') (`nval')
}
postclose `hchan'

use "output/tables/extension_adjustment_channels.dta", clear
format coef se ci_low ci_high p_value first_stage_f %10.4f
export delimited using "output/tables/extension_adjustment_channels.csv", replace

log close
