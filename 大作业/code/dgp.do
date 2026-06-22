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
        gen double selection_index = 0.9 * x_cont + 0.8 * x_binary + ///
            0.7 * u_selection
    }

    if "`scenario'" == "C" {
        replace selection_index = selection_index + 0.9 * u_confounder
        xtile score_bin = selection_index, nq(20)
        gen int first_treat = cond(score_bin <= 7, 5, ///
            cond(score_bin <= 14, 8, cond(score_bin <= 19, 10, 0)))
    }
    else {
        xtile score_bin = selection_index, nq(4)
        gen int first_treat = cond(score_bin == 1, 5, ///
            cond(score_bin == 2, 8, cond(score_bin == 3, 10, 0)))
    }

    expand `periods'
    bysort unit: gen int t = _n
    xtset unit t

    gen byte D = first_treat > 0 & t >= first_treat
    gen int event_time = t - first_treat if first_treat > 0
    gen double time_fe = 0.12 * t + 0.25 * sin(t / 2)

    gen double epsilon = .
    by unit (t): replace epsilon = rnormal(0, 0.7) if _n == 1
    by unit (t): replace epsilon = 0.45 * epsilon[_n - 1] + ///
        rnormal(0, 0.7) if _n > 1

    gen double trend_component = 0
    if "`scenario'" == "B" {
        replace trend_component = (0.08 * x_cont + 0.05 * x_binary) * t
    }
    if "`scenario'" == "C" {
        replace trend_component = (0.08 * x_cont + 0.05 * x_binary + ///
            0.18 * u_confounder) * t
    }

    gen double tau_effect = 2
    if "`scenario'" == "D" {
        replace tau_effect = cond(first_treat == 5, 2.4, ///
            cond(first_treat == 8, 1.8, cond(first_treat == 10, 1.2, 0)))
        replace tau_effect = tau_effect * exp(-0.20 * event_time) if D
    }

    gen double Y0 = alpha_i + time_fe + 0.6 * x_cont + ///
        0.4 * x_binary + trend_component + epsilon
    gen double Y1 = Y0 + tau_effect
    gen double tau = D * tau_effect
    gen double Y = Y0 + tau

    gen str1 scenario = "`scenario'"
    label variable first_treat "First treatment period; 0 means never treated"
    label variable event_time "Relative time to first treatment"
    label variable tau_effect "Treatment effect if treated in this period"
    label variable tau "Realized treatment effect"
    label variable Y0 "Untreated potential outcome"
    label variable Y1 "Treated potential outcome"
    label variable Y "Observed outcome"

    order scenario unit t first_treat event_time D Y Y0 Y1 tau tau_effect ///
        x_cont x_binary alpha_i time_fe trend_component epsilon
    sort unit t
end
