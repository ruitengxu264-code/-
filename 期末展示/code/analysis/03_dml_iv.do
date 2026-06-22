version 16.0
clear all
set more off

capture mkdir "output"
capture mkdir "output/checks"
capture mkdir "output/tables"
capture log close
log using "output/checks/dml_iv.log", replace text

use "dta/workfile_china.dta", clear

capture confirm variable t2
if _rc != 0 generate byte t2 = yr == 2000

local base l_shind_manuf_cbp l_sh_popedu_c l_sh_popfborn l_sh_empl_f ///
    l_sh_routine33 l_task_outsource
ds reg*
local regions `r(varlist)'
local full `base' `regions' t2

egen z_mfg = std(l_shind_manuf_cbp)
egen z_col = std(l_sh_popedu_c)
egen z_fbn = std(l_sh_popfborn)
egen z_fem = std(l_sh_empl_f)
egen z_rtn = std(l_sh_routine33)
egen z_out = std(l_task_outsource)

local zvars z_mfg z_col z_fbn z_fem z_rtn z_out
foreach v of local zvars {
    generate q_`v' = `v'^2
}

local j = 0
foreach a of local zvars {
    local ++j
    local k = 0
    foreach b of local zvars {
        local ++k
        if `k' > `j' generate i`j'`k' = `a' * `b'
    }
}
ds q_* i??
local nonlinear `r(varlist)'
local hd `zvars' `nonlinear'

tempname handle
postfile `handle' str24 estimator int seed double coef se ci_low ci_high p_value ///
    first_stage_f n selected_controls using "output/tables/extension_dml_iv.dta", replace

* Author-style weighted 2SLS benchmark.
ivregress 2sls d_sh_empl_mfg (d_tradeusch_pw = d_tradeotch_pw_lag) ///
    `full' [aw=timepwt48], cluster(statefip)
local bval = _b[d_tradeusch_pw]
local seval = _se[d_tradeusch_pw]
local pval = 2 * normal(-abs(`bval' / `seval'))
local nval = e(N)
quietly regress d_tradeusch_pw d_tradeotch_pw_lag `full' [aw=timepwt48], cluster(statefip)
quietly test d_tradeotch_pw_lag
local fsval = r(F)
post `handle' ("2sls_author_weighted") (.) (`bval') (`seval') ///
    (`bval'-1.96*`seval') (`bval'+1.96*`seval') (`pval') (`fsval') (`nval') (.)

* Same unweighted sample used for a fair comparison with xpoivregress, which has no weight syntax.
ivregress 2sls d_sh_empl_mfg (d_tradeusch_pw = d_tradeotch_pw_lag) ///
    `full', cluster(statefip)
local bval = _b[d_tradeusch_pw]
local seval = _se[d_tradeusch_pw]
local pval = 2 * normal(-abs(`bval' / `seval'))
local nval = e(N)
quietly regress d_tradeusch_pw d_tradeotch_pw_lag `full', cluster(statefip)
quietly test d_tradeotch_pw_lag
local fsval = r(F)
post `handle' ("2sls_unweighted") (.) (`bval') (`seval') ///
    (`bval'-1.96*`seval') (`bval'+1.96*`seval') (`pval') (`fsval') (`nval') (.)

* Stata 16 xpoivregress supports robust inference but not vce(cluster).
* Therefore DML-IV is a point-estimate sensitivity analysis, while clustered
* inference remains anchored in the 2SLS benchmarks above.
* DML2 with 5-fold cross-fitting and 20 internally averaged sample splits.
xpoivregress d_sh_empl_mfg (d_tradeusch_pw = d_tradeotch_pw_lag), ///
    controls((t2 `regions') `hd') ///
    xfolds(5) resample(20) technique(dml2) rseed(20260620)
local bval = _b[d_tradeusch_pw]
local seval = _se[d_tradeusch_pw]
local pval = 2 * normal(-abs(`bval' / `seval'))
local nval = e(N)
local selected = e(k_controls_sel)
post `handle' ("dml_iv_resample20") (20260620) (`bval') (`seval') ///
    (`bval'-1.96*`seval') (`bval'+1.96*`seval') (`pval') (.) (`nval') (`selected')

* Separate seeds reveal sample-splitting sensitivity without selecting a preferred run.
forvalues j = 1/20 {
    local seed = 20260620 + `j'
    quietly xpoivregress d_sh_empl_mfg (d_tradeusch_pw = d_tradeotch_pw_lag), ///
        controls((t2 `regions') `hd') ///
        xfolds(5) technique(dml2) rseed(`seed')
    local bval = _b[d_tradeusch_pw]
    local seval = _se[d_tradeusch_pw]
    local pval = 2 * normal(-abs(`bval' / `seval'))
    local nval = e(N)
    local selected = e(k_controls_sel)
    post `handle' ("dml_iv_single_split") (`seed') (`bval') (`seval') ///
        (`bval'-1.96*`seval') (`bval'+1.96*`seval') (`pval') (.) (`nval') (`selected')
}

postclose `handle'
use "output/tables/extension_dml_iv.dta", clear
format coef se ci_low ci_high p_value first_stage_f %10.4f
export delimited using "output/tables/extension_dml_iv.csv", replace

summarize coef if estimator == "dml_iv_single_split", detail
display "DML_SPLIT_MEDIAN=" r(p50)
display "DML_SPLIT_P5=" r(p5)
display "DML_SPLIT_P95=" r(p95)

log close
