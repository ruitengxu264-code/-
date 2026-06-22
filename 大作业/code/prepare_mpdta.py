from __future__ import annotations

import json
import urllib.request
from pathlib import Path

import pandas as pd
import pyreadr


ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "data" / "empirical"
RDA_PATH = DATA_DIR / "mpdta.rda"
CSV_PATH = DATA_DIR / "mpdta.csv"
DTA_PATH = DATA_DIR / "mpdta.dta"
META_PATH = DATA_DIR / "mpdta_metadata.json"
SOURCE_URL = "https://raw.githubusercontent.com/bcallaway11/did/master/data/mpdta.rda"


def main() -> None:
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    if not RDA_PATH.exists():
        urllib.request.urlretrieve(SOURCE_URL, RDA_PATH)

    objects = pyreadr.read_r(RDA_PATH)
    if not objects:
        raise RuntimeError("mpdta.rda did not contain a readable data frame")

    data = next(iter(objects.values())).copy()
    data.columns = [str(column) for column in data.columns]
    for column in ["year", "countyreal", "first.treat", "treat"]:
        data[column] = pd.to_numeric(data[column], errors="raise").astype("int64")
    data = data.rename(columns={"first.treat": "first_treat"})
    data = data[["year", "countyreal", "lpop", "lemp", "first_treat", "treat"]]
    data = data.sort_values(["countyreal", "year"]).reset_index(drop=True)

    assert len(data) == 2500
    assert data["countyreal"].nunique() == 500
    assert sorted(data["year"].unique().tolist()) == [2003, 2004, 2005, 2006, 2007]
    assert not data.isna().any().any()

    data.to_csv(CSV_PATH, index=False)
    data.to_stata(DTA_PATH, write_index=False, version=118)

    metadata = {
        "source_url": SOURCE_URL,
        "paper": "Callaway and Sant'Anna (2021), Difference-in-Differences with Multiple Time Periods",
        "rows": len(data),
        "counties": int(data["countyreal"].nunique()),
        "years": sorted(data["year"].unique().tolist()),
        "first_treat_values": sorted(data["first_treat"].unique().tolist()),
        "columns": data.columns.tolist(),
    }
    META_PATH.write_text(json.dumps(metadata, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(metadata, ensure_ascii=False))


if __name__ == "__main__":
    main()
