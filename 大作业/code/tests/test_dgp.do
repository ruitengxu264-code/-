clear all
set more off
capture log close _all
log using "output/tables/test_dgp.log", text replace
capture erase "output/tables/test_dgp.ok"

do "code/dgp.do"

foreach scenario in A B C D {
    quietly sim_staggered_panel, scenario("`scenario'") seed(20260530) n(600) periods(12)

    assert _N == 7200
    isid unit t
    assert inrange(t, 1, 12)
    assert inlist(first_treat, 0, 5, 8, 10)
    assert inlist(x_binary, 0, 1)
    assert D == (first_treat > 0 & t >= first_treat)
    assert event_time == t - first_treat if first_treat > 0
    assert missing(event_time) if first_treat == 0
    assert Y == Y0 + tau

    bysort unit (t): assert D >= D[_n - 1] if _n > 1

    preserve
        keep if t == 1
        count if first_treat == 0
        if "`scenario'" == "C" {
            assert r(N) == 30
        }
        else {
            assert r(N) == 150
        }
        count if first_treat == 5
        assert r(N) > 0
        count if first_treat == 8
        assert r(N) > 0
        count if first_treat == 10
        assert r(N) > 0
    restore

    if "`scenario'" == "A" {
        assert tau_effect == 2
        assert trend_component == 0
    }
    if "`scenario'" == "B" {
        assert tau_effect == 2
        assert trend_component == (0.08 * x_cont + 0.05 * x_binary) * t
    }
    if "`scenario'" == "C" {
        assert tau_effect == 2
        assert trend_component == (0.08 * x_cont + 0.05 * x_binary + ///
            0.18 * u_confounder) * t
    }
    if "`scenario'" == "D" {
        assert trend_component == 0
        assert tau_effect == 2.4 * exp(-0.20 * event_time) if D & first_treat == 5
        assert tau_effect == 1.8 * exp(-0.20 * event_time) if D & first_treat == 8
        assert tau_effect == 1.2 * exp(-0.20 * event_time) if D & first_treat == 10
    }
}

file open marker using "output/tables/test_dgp.ok", write text replace
file write marker "DGP scenarios A-D passed." _n
file close marker

log close
