version 16.0
clear all
set more off

capture mkdir "output"
capture mkdir "output/checks"
capture mkdir "output/tables"
capture log close
log using "output/checks/shift_share_audit.log", replace text

display "PUBLIC_PACKAGE_LIMITATION: no CZ-by-industry baseline employment shares"
display "OUTPUT_TYPE: industry shock concentration, not Rotemberg weights"

use "dta/sic87dd_trade_data.dta", clear
keep if exporter == "chn" | exporter == "CHN" | exporter == "China"
keep if inlist(year, 1991, 2007)
collapse (sum) imports, by(sic87dd year)
reshape wide imports, i(sic87dd) j(year)
foreach year in 1991 2007 {
    replace imports`year' = 0 if missing(imports`year')
}

generate double growth_9107 = imports2007 - imports1991
generate double positive_growth = max(growth_9107, 0)
egen double total_positive_growth = total(positive_growth)
generate double shock_share = positive_growth / total_positive_growth
gsort -shock_share
generate long rank = _n
generate double cumulative_share = sum(shock_share)
generate double share_sq = shock_share^2
egen double hhi = total(share_sq)
generate double effective_industries = 1 / hhi

quietly summarize shock_share if rank == 1, meanonly
local top1 = r(mean)
quietly summarize shock_share if rank <= 5, meanonly
local top5 = r(sum)
quietly summarize shock_share if rank <= 10, meanonly
local top10 = r(sum)
quietly summarize shock_share if rank <= 25, meanonly
local top25 = r(sum)
quietly summarize hhi, meanonly
local hhi_value = r(mean)
quietly summarize effective_industries, meanonly
local effective = r(mean)
quietly count if positive_growth > 0
local positive_n = r(N)

export delimited sic87dd growth_9107 positive_growth shock_share ///
    cumulative_share rank using ///
    "output/tables/extension_industry_shock_concentration_all.csv", replace

clear
set obs 1
generate str32 metric_scope = "positive China import growth"
generate double top1_share = `top1'
generate double top5_share = `top5'
generate double top10_share = `top10'
generate double top25_share = `top25'
generate double hhi = `hhi_value'
generate double effective_industries = `effective'
generate long industries_positive_growth = `positive_n'
generate str24 interpretation = "not Rotemberg weights"
export delimited using ///
    "output/tables/extension_industry_shock_concentration_summary.csv", replace

display "TOP10_SHARE=" `top10'
display "HHI=" `hhi_value'
display "EFFECTIVE_INDUSTRIES=" `effective'
log close
