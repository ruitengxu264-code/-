* EXPORT_TO_STATA_TEST
clear all
set more off
set seed 20260610
capture log close _all
capture mkdir "data"
capture mkdir "output"
capture mkdir "output/figures"
capture mkdir "output/tables"


* EXPORT_TO_STATA_TEST
capture program drop sim_staggered_panel
program define sim_staggered_panel
    version 16.0
    syntax, SCENario(string) [Seed(integer 20260530) N(integer 600) Periods(integer 12)]

    local scenario = upper("`scenario'")
    if !inlist("`scenario'", "A", "B", "C", "D") {
        display as error "scenario() must be A, B, C, or D"
        exit 198
    }
    if `n' < 500 {
        display as error "n() must be at least 500"
        exit 198
    }
    if `periods' < 10 {
        display as error "periods() must be at least 10"
        exit 198
    }

    clear
    set seed `seed'
    set obs `n'

    gen long unit = _n
    gen double x_cont = rnormal(0, 1)
    gen byte x_binary = runiform() < 0.45
    gen double alpha_i = rnormal(0, 0.8)
    gen double u_selection = rnormal(0, 1)
    gen double u_confounder = rnormal(0, 1)

    if "`scenario'" == "A" {
        gen double selection_index = u_selection
    }
    else {
        gen double selection_index = 0.9 * x_cont + 0.8 * x_binary + 0.7 * u_selection
    }

    if "`scenario'" == "C" {
        replace selection_index = selection_index + 0.9 * u_confounder
        xtile score_bin = selection_index, nq(20)
        gen int first_treat = cond(score_bin <= 7, 5, cond(score_bin <= 14, 8, cond(score_bin <= 19, 10, 0)))
    }
    else {
        xtile score_bin = selection_index, nq(4)
        gen int first_treat = cond(score_bin == 1, 5, cond(score_bin == 2, 8, cond(score_bin == 3, 10, 0)))
    }

    expand `periods'
    bysort unit: gen int t = _n
    xtset unit t

    gen byte D = first_treat > 0 & t >= first_treat
    gen int event_time = t - first_treat if first_treat > 0
    gen double time_fe = 0.12 * t + 0.25 * sin(t / 2)

    gen double epsilon = .
    by unit (t): replace epsilon = rnormal(0, 0.7) if _n == 1
    by unit (t): replace epsilon = 0.45 * epsilon[_n - 1] + rnormal(0, 0.7) if _n > 1

    gen double trend_component = 0
    if "`scenario'" == "B" {
        replace trend_component = (0.08 * x_cont + 0.05 * x_binary) * t
    }
    if "`scenario'" == "C" {
        replace trend_component = (0.08 * x_cont + 0.05 * x_binary + 0.18 * u_confounder) * t
    }

    gen double tau_effect = 2
    if "`scenario'" == "D" {
        replace tau_effect = cond(first_treat == 5, 2.4, cond(first_treat == 8, 1.8, cond(first_treat == 10, 1.2, 0)))
        replace tau_effect = tau_effect * exp(-0.20 * event_time) if D
    }

    gen double Y0 = alpha_i + time_fe + 0.6 * x_cont + 0.4 * x_binary + trend_component + epsilon
    gen double Y1 = Y0 + tau_effect
    gen double tau = D * tau_effect
    gen double Y = Y0 + tau

    gen str1 scenario = "`scenario'"
    order scenario unit t first_treat event_time D Y Y0 Y1 tau tau_effect x_cont x_binary alpha_i time_fe trend_component epsilon
    sort unit t
end


* EXPORT_TO_STATA_TEST
capture program drop _psm_static_did
program define _psm_static_did, rclass
    preserve
        keep if inlist(t, 4, 12)
        gen byte ever = first_treat > 0
        keep unit t Y x_cont x_binary ever
        reshape wide Y, i(unit) j(t)
        gen double dy = Y12 - Y4
        capture quietly logit ever x_cont x_binary
        if _rc {
            return scalar b = .
            return scalar se = .
            restore
            exit
        }
        predict double pscore, pr
        capture xtile pbin = pscore, nq(5)
        if _rc gen byte pbin = 1
        collapse (mean) dy (sd) sd_dy=dy (count) n=dy, by(ever pbin)
        reshape wide dy sd_dy n, i(pbin) j(ever)
        keep if n0 > 0 & n1 > 0
        replace sd_dy0 = 0 if missing(sd_dy0)
        replace sd_dy1 = 0 if missing(sd_dy1)
        gen double diff = dy1 - dy0
        egen double total_treated = total(n1)
        gen double w = n1 / total_treated
        gen double wdiff = w * diff
        quietly summarize wdiff, meanonly
        return scalar b = r(sum)
        gen double cellvar = w^2 * ((sd_dy1^2 / n1) + (sd_dy0^2 / n0))
        quietly summarize cellvar, meanonly
        return scalar se = sqrt(r(sum))
    restore
end

capture program drop _rolling_psm_did
program define _rolling_psm_did, rclass
    preserve
        tempfile base cells
        save `base', replace
        tempname h
        postfile `h' double att se ntr using `cells', replace
        foreach g in 5 8 10 {
            use `base', clear
            local pre = `g' - 1
            keep if first_treat == `g' | first_treat == 0 | first_treat > `g'
            keep if inlist(t, `pre', `g')
            gen byte treated = first_treat == `g'
            gen byte period = cond(t == `pre', 0, 1)
            keep unit period Y x_cont x_binary treated
            reshape wide Y, i(unit) j(period)
            gen double dy = Y1 - Y0
            capture quietly logit treated x_cont x_binary
            if !_rc {
                predict double pscore, pr
                capture xtile pbin = pscore, nq(5)
                if _rc gen byte pbin = 1
                collapse (mean) dy (sd) sd_dy=dy (count) n=dy, by(treated pbin)
                reshape wide dy sd_dy n, i(pbin) j(treated)
                keep if n0 > 0 & n1 > 0
                replace sd_dy0 = 0 if missing(sd_dy0)
                replace sd_dy1 = 0 if missing(sd_dy1)
                gen double diff = dy1 - dy0
                egen double total_treated = total(n1)
                gen double w = n1 / total_treated
                gen double wdiff = w * diff
                quietly summarize wdiff, meanonly
                local att = r(sum)
                gen double cellvar = w^2 * ((sd_dy1^2 / n1) + (sd_dy0^2 / n0))
                quietly summarize cellvar, meanonly
                local se = sqrt(r(sum))
                quietly summarize n1, meanonly
                local ntr = r(sum)
                post `h' (`att') (`se') (`ntr')
            }
        }
        postclose `h'
        use `cells', clear
        egen double total = total(ntr)
        gen double w = ntr / total
        gen double watt = w * att
        quietly summarize watt, meanonly
        return scalar b = r(sum)
        gen double v = w^2 * se^2
        quietly summarize v, meanonly
        return scalar se = sqrt(r(sum))
    restore
end

capture program drop _cs_att
program define _cs_att, rclass
    preserve
        tempfile base cells
        save `base', replace
        tempname h
        postfile `h' double att se ntr event_time using `cells', replace
        foreach g in 5 8 10 {
            local pre = `g' - 1
            forvalues tt = `g'/12 {
                use `base', clear
                keep if first_treat == `g' | first_treat == 0 | first_treat > `tt'
                keep if inlist(t, `pre', `tt')
                gen byte treated = first_treat == `g'
                gen byte period = cond(t == `pre', 0, 1)
                keep unit period Y x_cont x_binary treated
                reshape wide Y, i(unit) j(period)
                gen double dy = Y1 - Y0
                quietly count if treated == 1
                local nt = r(N)
                quietly count if treated == 0
                local nc = r(N)
                if `nt' > 0 & `nc' > 0 {
                    quietly regress dy x_cont x_binary if treated == 0
                    predict double untreated_change, xb
                    gen double att_score = dy - untreated_change if treated == 1
                    quietly summarize att_score if treated == 1
                    local att = r(mean)
                    local vt = r(Var)
                    gen double control_resid = dy - untreated_change if treated == 0
                    quietly summarize control_resid if treated == 0
                    local vc = r(Var)
                    local se = sqrt((`vt' / `nt') + (`vc' / `nc'))
                    local htime = `tt' - `g'
                    post `h' (`att') (`se') (`nt') (`htime')
                }
            }
        }
        postclose `h'
        use `cells', clear
        egen double total = total(ntr)
        gen double w = ntr / total
        gen double watt = w * att
        quietly summarize watt, meanonly
        return scalar b = r(sum)
        gen double v = w^2 * se^2
        quietly summarize v, meanonly
        return scalar se = sqrt(r(sum))
    restore
end

capture program drop _bjs_impute
program define _bjs_impute, rclass
    preserve
        tempfile base cells
        save `base', replace
        tempname h
        postfile `h' double gap se ntr using `cells', replace
        foreach g in 5 8 10 {
            local pre = `g' - 1
            forvalues tt = `g'/12 {
                use `base', clear
                keep if first_treat == `g' | first_treat == 0 | first_treat > `tt'
                keep if inlist(t, `pre', `tt')
                gen byte treated = first_treat == `g'
                gen byte period = cond(t == `pre', 0, 1)
                keep unit period Y treated
                reshape wide Y, i(unit) j(period)
                gen double dy = Y1 - Y0
                quietly count if treated == 1
                local nt = r(N)
                quietly count if treated == 0
                local nc = r(N)
                if `nt' > 0 & `nc' > 0 {
                    quietly summarize dy if treated == 0
                    local control_change = r(mean)
                    local vc = r(Var)
                    gen double impute_gap = dy - `control_change' if treated == 1
                    quietly summarize impute_gap
                    local att = r(mean)
                    local vt = r(Var)
                    local se = sqrt((`vt' / `nt') + (`vc' / `nc'))
                    post `h' (`att') (`se') (`nt')
                }
            }
        }
        postclose `h'
        use `cells', clear
        egen double total = total(ntr)
        gen double w = ntr / total
        gen double wgap = w * gap
        quietly summarize wgap, meanonly
        return scalar b = r(sum)
        gen double v = w^2 * se^2
        quietly summarize v, meanonly
        return scalar se = sqrt(r(sum))
    restore
end
capture program drop _pretrend_sdid_lite
program define _pretrend_sdid_lite, rclass
    preserve
        tempfile base cells
        save `base', replace
        tempname h
        postfile `h' double att se ntr using `cells', replace
        foreach g in 5 8 10 {
            use `base', clear
            local p2 = `g' - 2
            local p1 = `g' - 1
            keep if first_treat == `g' | first_treat == 0 | first_treat > `g'
            keep if inlist(t, `p2', `p1', `g')
            gen byte treated = first_treat == `g'
            keep unit t Y x_cont x_binary treated
            reshape wide Y, i(unit) j(t)
            capture confirm variable Y`p2'
            if !_rc {
                gen double pre_mean = (Y`p2' + Y`p1') / 2
                gen double pre_slope = Y`p1' - Y`p2'
                gen double dy = Y`g' - Y`p1'
                capture quietly regress dy treated pre_mean pre_slope x_cont x_binary, vce(robust)
                if !_rc {
                    local att = _b[treated]
                    local se = _se[treated]
                    quietly count if treated == 1
                    local ntr = r(N)
                    post `h' (`att') (`se') (`ntr')
                }
            }
        }
        postclose `h'
        use `cells', clear
        egen double total = total(ntr)
        gen double w = ntr / total
        gen double watt = w * att
        quietly summarize watt, meanonly
        return scalar b = r(sum)
        gen double v = w^2 * se^2
        quietly summarize v, meanonly
        return scalar se = sqrt(r(sum))
    restore
end

capture program drop estimate_all_methods
program define estimate_all_methods
    version 16.0
    syntax, SCENario(string) Seed(integer) [N(integer 600) Periods(integer 12)]

    quietly sim_staggered_panel, scenario("`scenario'") seed(`seed') n(`n') periods(`periods')
    quietly summarize tau if D == 1, meanonly
    local true_att = r(mean)

    tempfile results
    tempname h
    postfile `h' str24 method double estimate se true_att bias cover using `results', replace

    capture quietly reghdfe Y D, absorb(unit t) vce(cluster unit)
    if _rc {
        capture quietly areg Y D i.t, absorb(unit) cluster(unit)
    }
    local b = _b[D]
    local se = _se[D]
    local cover = (`b' - 1.96 * `se' <= `true_att' & `true_att' <= `b' + 1.96 * `se')
    post `h' ("TWFE") (`b') (`se') (`true_att') (`b' - `true_att') (`cover')

    quietly _psm_static_did
    local b = r(b)
    local se = r(se)
    local cover = (`b' - 1.96 * `se' <= `true_att' & `true_att' <= `b' + 1.96 * `se')
    post `h' ("Static_PSM_DID") (`b') (`se') (`true_att') (`b' - `true_att') (`cover')

    quietly _rolling_psm_did
    local b = r(b)
    local se = r(se)
    local cover = (`b' - 1.96 * `se' <= `true_att' & `true_att' <= `b' + 1.96 * `se')
    post `h' ("Rolling_PSM_DID") (`b') (`se') (`true_att') (`b' - `true_att') (`cover')

    quietly _pretrend_sdid_lite
    local b = r(b)
    local se = r(se)
    local cover = (`b' - 1.96 * `se' <= `true_att' & `true_att' <= `b' + 1.96 * `se')
    post `h' ("SDID_lite") (`b') (`se') (`true_att') (`b' - `true_att') (`cover')

    quietly _cs_att
    local b = r(b)
    local se = r(se)
    local cover = (`b' - 1.96 * `se' <= `true_att' & `true_att' <= `b' + 1.96 * `se')
    post `h' ("CS_ATTgt") (`b') (`se') (`true_att') (`b' - `true_att') (`cover')

    quietly _bjs_impute
    local b = r(b)
    local se = r(se)
    local cover = (`b' - 1.96 * `se' <= `true_att' & `true_att' <= `b' + 1.96 * `se')
    post `h' ("BJS_impute") (`b') (`se') (`true_att') (`b' - `true_att') (`cover')

    postclose `h'
    use `results', clear
end


* EXPORT_TO_STATA_TEST
capture program drop run_mc
program define run_mc
    version 16.0
    syntax, REPS(integer) [N(integer 600) Periods(integer 12)]

    tempfile allres
    tempname h
    postfile `h' str1 scenario int rep str24 method double estimate se true_att bias cover using `allres', replace

    foreach s in A B C D {
        forvalues r = 1/`reps' {
            local seed = 20260610 + 10000 * `r' + strpos("ABCD", "`s'")
            quietly estimate_all_methods, scenario("`s'") seed(`seed') n(`n') periods(`periods')
            forvalues i = 1/`=_N' {
                local method "`=method[`i']'"
                local estimate = estimate[`i']
                local se = se[`i']
                local true_att = true_att[`i']
                local bias = bias[`i']
                local cover = cover[`i']
                post `h' ("`s'") (`r') ("`method'") (`estimate') (`se') (`true_att') (`estimate' - `true_att') (`cover')
            }
        }
    }
    postclose `h'

    use `allres', clear
    save "output/tables/mc_raw_formal_1000.dta", replace
    export delimited using "output/tables/mc_raw_formal_1000.csv", replace

    gen double sqerr = (estimate - true_att)^2
    gen double abserr = abs(estimate - true_att)
    collapse (mean) bias sqerr cover se (median) median_abs_error=abserr (sd) estimate (count) reps=estimate, by(scenario method)
    rename sqerr mse
    rename cover coverage
    rename se avg_se
    rename estimate mc_sd
    gen double rmse = sqrt(mse)
    order scenario method reps bias rmse median_abs_error coverage avg_se mc_sd
    format bias rmse median_abs_error coverage avg_se mc_sd %9.4f
    save "output/tables/mc_summary_formal_1000.dta", replace
    export delimited using "output/tables/mc_summary_formal_1000.csv", replace
end



args requested_reps
if "`requested_reps'" == "" local requested_reps = 250

log using "output/tables/formal_mc.log", text replace
run_mc, reps(`requested_reps') n(600) periods(12)
log close
