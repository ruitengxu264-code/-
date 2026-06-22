version 16.0
clear all
set more off

capture mkdir "output"
capture mkdir "output/checks"
capture mkdir "output/tables"
capture log close
log using "output/checks/placebo_randomization.log", replace text

* Formal pre-period tests using the future exposure variables supplied by ADH.
use "dta/workfile_china_preperiod.dta", clear

tempname hpre
postfile `hpre' str16 period double coef se p_value joint_p_value n ///
    using "output/tables/extension_pretrend_tests.dta", replace

foreach period in 1970 1980 {
    ivregress 2sls d_sh_empl_mfg ///
        (d_tradeusch_pw_future = d_tradeotch_pw_lag_future) ///
        [aw=timepwt48] if yr == `period', cluster(statefip)
    local bval = _b[d_tradeusch_pw_future]
    local seval = _se[d_tradeusch_pw_future]
    local pval = 2 * normal(-abs(`bval' / `seval'))
    local nval = e(N)
    post `hpre' ("`period's") (`bval') (`seval') (`pval') (.) (`nval')
}

ivregress 2sls d_sh_empl_mfg ///
    (d_tradeusch_pw_future = d_tradeotch_pw_lag_future) t1980 ///
    [aw=timepwt48] if yr >= 1970 & yr < 1990, cluster(statefip)
local bpool = _b[d_tradeusch_pw_future]
local sepool = _se[d_tradeusch_pw_future]
local ppool = 2 * normal(-abs(`bpool' / `sepool'))
local npool = e(N)

generate double exp70 = d_tradeusch_pw_future * (yr == 1970)
generate double exp80 = d_tradeusch_pw_future * (yr == 1980)
generate double iv70 = d_tradeotch_pw_lag_future * (yr == 1970)
generate double iv80 = d_tradeotch_pw_lag_future * (yr == 1980)
ivregress 2sls d_sh_empl_mfg (exp70 exp80 = iv70 iv80) t1980 ///
    [aw=timepwt48] if yr >= 1970 & yr < 1990, cluster(statefip)
test exp70 exp80
local pjoint = r(p)
post `hpre' ("1970-1990") (`bpool') (`sepool') (`ppool') (`pjoint') (`npool')
postclose `hpre'

use "output/tables/extension_pretrend_tests.dta", clear
format coef se p_value joint_p_value %10.4f
export delimited using "output/tables/extension_pretrend_tests.csv", replace

* Public package lacks CZ-by-industry shares, so exact industry-shock randomization
* is not possible. This fallback permutes the observed (exposure, IV) pair across
* commuting zones within period. It is a spatial-label placebo, not a design-based
* randomization test for the original shift-share estimator.
use "dta/workfile_china.dta", clear
capture confirm variable t2
if _rc != 0 generate byte t2 = yr == 2000

local base l_shind_manuf_cbp l_sh_popedu_c l_sh_popfborn l_sh_empl_f ///
    l_sh_routine33 l_task_outsource
ds reg*
local regions `r(varlist)'
local full `base' `regions' t2

sort yr czone
by yr: generate long period_order = _n
tempfile original permutation
save `original', replace

ivregress 2sls d_sh_empl_mfg (d_tradeusch_pw = d_tradeotch_pw_lag) ///
    `full' [aw=timepwt48], cluster(statefip)
local observed = _b[d_tradeusch_pw]
local observed_se = _se[d_tradeusch_pw]

tempname hperm
postfile `hperm' int replication str16 result_type double coef se first_stage_f ///
    using "output/tables/extension_cz_label_placebo.dta", replace
post `hperm' (0) ("observed") (`observed') (`observed_se') (.)

set seed 20260620
forvalues rep = 1/500 {
    use `original', clear
    keep yr d_tradeusch_pw d_tradeotch_pw_lag
    generate double random_order = runiform()
    sort yr random_order
    by yr: generate long period_order = _n
    rename d_tradeusch_pw d_perm
    rename d_tradeotch_pw_lag z_perm
    keep yr period_order d_perm z_perm
    save `permutation', replace

    use `original', clear
    merge 1:1 yr period_order using `permutation', assert(match) nogen
    quietly ivregress 2sls d_sh_empl_mfg (d_perm = z_perm) `full' ///
        [aw=timepwt48], cluster(statefip)
    local bval = _b[d_perm]
    local seval = _se[d_perm]
    quietly regress d_perm z_perm `full' [aw=timepwt48], cluster(statefip)
    quietly test z_perm
    local fsval = r(F)
    post `hperm' (`rep') ("cz_label_placebo") (`bval') (`seval') (`fsval')
}
postclose `hperm'

use "output/tables/extension_cz_label_placebo.dta", clear
generate byte as_extreme = abs(coef) >= abs(`observed') if replication > 0
quietly count if as_extreme == 1 & replication > 0
local extreme_count = r(N)
local randomization_p = (`extreme_count' + 1) / (500 + 1)
generate double randomization_p = `randomization_p' if replication == 0
format coef se first_stage_f randomization_p %10.4f
export delimited using "output/tables/extension_cz_label_placebo.csv", replace
display "CZ_LABEL_RANDOMIZATION_P=" `randomization_p'

log close
