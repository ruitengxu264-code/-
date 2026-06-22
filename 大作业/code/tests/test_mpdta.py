from pathlib import Path

import pandas as pd


ROOT = Path(__file__).resolve().parents[2]
CSV_PATH = ROOT / "data" / "empirical" / "mpdta.csv"
DTA_PATH = ROOT / "data" / "empirical" / "mpdta.dta"


def main() -> None:
    if not CSV_PATH.exists() or not DTA_PATH.exists():
        raise SystemExit("converted mpdta.csv/mpdta.dta files are missing")

    data = pd.read_csv(CSV_PATH)
    required = {"year", "countyreal", "lpop", "lemp", "first_treat", "treat"}
    assert required.issubset(data.columns)
    assert len(data) == 2500
    assert data["countyreal"].nunique() == 500
    assert sorted(data["year"].unique().tolist()) == [2003, 2004, 2005, 2006, 2007]
    assert set(data["first_treat"].unique()).issubset({0, 2004, 2006, 2007})
    assert not data[list(required)].isna().any().any()
    print("mpdta validation passed: 2500 rows, 500 counties, 2003-2007")


if __name__ == "__main__":
    main()
