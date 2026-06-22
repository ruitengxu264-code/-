from pathlib import Path

import pandas as pd


ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "output" / "tables" / "mc_raw_formal_1000.csv"
SUMMARY = ROOT / "output" / "tables" / "mc_summary_formal_1000.csv"


def main() -> None:
    assert RAW.exists(), f"missing {RAW}"
    assert SUMMARY.exists(), f"missing {SUMMARY}"

    raw = pd.read_csv(RAW)
    summary = pd.read_csv(SUMMARY)

    assert set(raw["scenario"]) == set("ABCD")
    assert raw.groupby("scenario")["rep"].nunique().eq(250).all()
    assert raw[["estimate", "true_att"]].notna().all().all()

    required = {
        "scenario",
        "method",
        "reps",
        "bias",
        "rmse",
        "median_abs_error",
        "coverage",
        "avg_se",
        "mc_sd",
    }
    assert required.issubset(summary.columns)
    assert summary["reps"].eq(250).all()
    assert summary["coverage"].between(0, 1).all()


if __name__ == "__main__":
    main()
