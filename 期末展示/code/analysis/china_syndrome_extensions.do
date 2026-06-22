cap log close
set more off
clear

global WORK "C:/Users/26566/Desktop/kejian/stata_tmp/china_work"
global OUT "C:/Users/26566/Desktop/kejian/stata_tmp/china_extensions"

cap mkdir "$OUT"
log using "$OUT/china_syndrome_extensions.log", replace text

di "Extension 1: industry-level import growth concentration"
use "$WORK/dta/sic87dd_trade_data.dta", clear
tab importer
tab exporter

preserve
keep if exporter=="chn" | exporter=="CHN" | exporter=="China"
if _N==0 {
    restore
    preserve
    keep if importer=="usa" | importer=="USA" | importer=="US"
}
keep if inlist(year,1991,2000,2007)
collapse (sum) imports, by(sic87dd year)
reshape wide imports, i(sic87dd) j(year)
foreach y in 1991 2000 2007 {
    cap replace imports`y'=0 if missing(imports`y')
}
gen growth_9107=imports2007-imports1991
gen growth_9100=imports2000-imports1991
gen growth_0007=imports2007-imports2000
gsort -growth_9107
egen total_growth_9107=total(growth_9107)
gen share_9107=growth_9107/total_growth_9107
gen cumshare_9107=sum(share_9107)
gen rank_9107=_n
export delimited sic87dd growth_9107 share_9107 cumshare_9107 rank_9107 using "$OUT/extension_shift_share_industry_concentration.csv" if rank_9107<=25, replace
restore

di "Extension 2: baseline balance by import exposure"
use "$WORK/dta/workfile_china.dta", clear
keep if yr==1990
xtile exposure_group=d_tradeusch_pw [aw=timepwt48], nq(2)
label define exposure_group 1 "Low exposure" 2 "High exposure"
label values exposure_group exposure_group
postfile balance str32 variable double low high diff using "$OUT/baseline_balance.dta", replace
foreach v in l_shind_manuf_cbp l_sh_popedu_c l_sh_popfborn l_sh_empl l_sh_unempl l_sh_nilf l_avg_lnwkwage_mfg l_avg_hhincsum_pc_pw {
    quietly summ `v' [aw=timepwt48] if exposure_group==1
    local low=r(mean)
    quietly summ `v' [aw=timepwt48] if exposure_group==2
    local high=r(mean)
    local diff=`high'-`low'
    post balance ("`v'") (`low') (`high') (`diff')
}
postclose balance
use "$OUT/baseline_balance.dta", clear
export delimited using "$OUT/extension_baseline_balance.csv", replace

di "Extension 3: heterogeneity by baseline manufacturing share and education"
use "$WORK/dta/workfile_china.dta", clear
preserve
keep if yr==1990
summ l_shind_manuf_cbp [aw=timepwt48], detail
local med_mfg=r(p50)
summ l_sh_popedu_c [aw=timepwt48], detail
local med_college=r(p50)
restore

gen high_mfg_base=(l_shind_manuf_cbp>=`med_mfg')
gen high_college_base=(l_sh_popedu_c>=`med_college')

postfile hetero str32 split str16 group double coef se n using "$OUT/heterogeneity_results.dta", replace
foreach split in high_mfg_base high_college_base {
    foreach g in 0 1 {
        quietly ivregress 2sls d_sh_empl_mfg (d_tradeusch_pw=d_tradeotch_pw_lag) t2 [aw=timepwt48] if `split'==`g', cluster(statefip)
        matrix b=e(b)
        matrix V=e(V)
        local coef=b[1,"d_tradeusch_pw"]
        local se=sqrt(V[1,1])
        local n=e(N)
        post hetero ("`split'") ("`g'") (`coef') (`se') (`n')
    }
}
postclose hetero
use "$OUT/heterogeneity_results.dta", clear
export delimited using "$OUT/extension_heterogeneity.csv", replace

log close
exit
