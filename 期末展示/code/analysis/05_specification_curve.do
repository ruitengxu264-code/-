version 16.0
clear all
set more off

capture mkdir "output"
capture mkdir "output/checks"
capture mkdir "output/tables"
capture log close
log using "output/checks/specification_curve.log", replace text

use "dta/workfile_china.dta", clear
capture confirm variable t2
if _rc != 0 generate byte t2 = yr == 2000

ds reg*
local regions `r(varlist)'
local controls_none t2
local controls_basic l_shind_manuf_cbp `regions' t2
local controls_full l_shind_manuf_cbp l_sh_popedu_c l_sh_popfborn ///
    l_sh_empl_f l_sh_routine33 l_task_outsource `regions' t2

tempname hspec
postfile `hspec' int spec_id str12 period str12 control_set byte weighted ///
    double coef se ci_low ci_high first_stage_f n int return_code ///
    using "output/tables/extension_specification_curve.dta", replace

local spec = 0
foreach period in pooled 1990s 2000s {
    local condition ""
    if "`period'" == "1990s" local condition "if yr == 1990"
    if "`period'" == "2000s" local condition "if yr == 2000"

    foreach cset in none basic full {
        local controls ""
        if "`cset'" == "none" local controls "`controls_none'"
        if "`cset'" == "basic" local controls "`controls_basic'"
        if "`cset'" == "full" local controls "`controls_full'"
        foreach weighted in 0 1 {
            local ++spec
            local weight ""
            if `weighted' == 1 local weight "[aw=timepwt48]"

            capture noisily ivregress 2sls d_sh_empl_mfg ///
                (d_tradeusch_pw = d_tradeotch_pw_lag) `controls' ///
                `weight' `condition', cluster(statefip)
            local rc = _rc
            if `rc' == 0 {
                local bval = _b[d_tradeusch_pw]
                local seval = _se[d_tradeusch_pw]
                local nval = e(N)
                quietly regress d_tradeusch_pw d_tradeotch_pw_lag `controls' ///
                    `weight' `condition', cluster(statefip)
                quietly test d_tradeotch_pw_lag
                local fsval = r(F)
                post `hspec' (`spec') ("`period'") ("`cset'") (`weighted') ///
                    (`bval') (`seval') (`bval'-1.96*`seval') ///
                    (`bval'+1.96*`seval') (`fsval') (`nval') (0)
            }
            else {
                post `hspec' (`spec') ("`period'") ("`cset'") (`weighted') ///
                    (.) (.) (.) (.) (.) (.) (`rc')
            }
        }
    }
}
postclose `hspec'

use "output/tables/extension_specification_curve.dta", clear
format coef se ci_low ci_high first_stage_f %10.4f
export delimited using "output/tables/extension_specification_curve.csv", replace
count
display "SPECIFICATION_ROWS=" r(N)
count if return_code != 0
display "FAILED_SPECIFICATIONS=" r(N)

log close
