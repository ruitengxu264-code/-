from __future__ import annotations

import csv
import math
from pathlib import Path


PROJECT = Path(__file__).resolve().parents[2]
TABLES = PROJECT / "output" / "tables"
CHECKS = PROJECT / "output" / "checks"


def read_rows(name: str, required: set[str], minimum_rows: int) -> list[dict[str, str]]:
    path = TABLES / name
    assert path.exists(), f"missing output: {path}"
    with path.open(encoding="utf-8-sig", newline="") as stream:
        reader = csv.DictReader(stream)
        assert reader.fieldnames is not None, f"missing header: {path}"
        assert required <= set(reader.fieldnames), (
            f"bad schema in {path.name}: missing {required - set(reader.fieldnames)}"
        )
        rows = list(reader)
    assert len(rows) >= minimum_rows, f"too few rows in {path.name}: {len(rows)}"
    return rows


def finite(row: dict[str, str], key: str) -> float:
    value = float(row[key])
    assert math.isfinite(value), f"non-finite {key}: {row}"
    return value


def validate() -> None:
    feasibility = CHECKS / "extension_feasibility.log"
    assert feasibility.exists(), f"missing output: {feasibility}"
    text = feasibility.read_text(encoding="utf-8", errors="replace")
    for command in ("ivregress", "lasso", "xpoivregress"):
        assert f"AVAILABLE: {command}" in text, f"unavailable command: {command}"

    dml = read_rows(
        "extension_dml_iv.csv",
        {"estimator", "seed", "coef", "se", "ci_low", "ci_high", "n"},
        23,
    )
    for row in dml:
        coefficient = finite(row, "coef")
        standard_error = finite(row, "se")
        low = finite(row, "ci_low")
        high = finite(row, "ci_high")
        assert 0 < standard_error < 5, f"implausible standard error: {row}"
        assert low < coefficient < high, f"invalid confidence interval: {row}"

    pretrend = read_rows(
        "extension_pretrend_tests.csv",
        {"period", "coef", "se", "p_value", "n"},
        3,
    )
    for row in pretrend:
        finite(row, "coef")
        assert finite(row, "se") > 0

    placebo = read_rows(
        "extension_cz_label_placebo.csv",
        {"replication", "result_type", "coef", "se", "randomization_p"},
        501,
    )
    observed = [row for row in placebo if row["result_type"] == "observed"]
    assert len(observed) == 1, "placebo output must contain exactly one observed row"
    randomization_p = float(observed[0]["randomization_p"])
    assert 0 < randomization_p <= 1, "use finite-sample corrected randomization p-value"

    heterogeneity = read_rows(
        "extension_formal_heterogeneity.csv",
        {
            "moderator",
            "main_coef",
            "interaction_coef",
            "interaction_se",
            "interaction_p",
            "n",
        },
        3,
    )
    for row in heterogeneity:
        finite(row, "main_coef")
        assert finite(row, "interaction_se") > 0

    mechanisms = read_rows(
        "extension_adjustment_channels.csv",
        {"channel", "outcome", "coef", "se", "p_value", "n"},
        8,
    )
    for row in mechanisms:
        finite(row, "coef")
        assert finite(row, "se") > 0

    specifications = read_rows(
        "extension_specification_curve.csv",
        {
            "spec_id",
            "period",
            "control_set",
            "weighted",
            "coef",
            "se",
            "first_stage_f",
            "n",
            "return_code",
        },
        12,
    )
    assert any(row["return_code"] != "0" for row in specifications) or all(
        row["return_code"] == "0" for row in specifications
    )
    successful = [row for row in specifications if row["return_code"] == "0"]
    for period in {row["period"] for row in successful}:
        for weighted in {row["weighted"] for row in successful}:
            group = [
                round(float(row["coef"]), 8)
                for row in successful
                if row["period"] == period and row["weighted"] == weighted
            ]
            assert len(set(group)) >= 2, (
                f"control sets did not change estimates for {period}, weighted={weighted}; "
                "check macro expansion"
            )


if __name__ == "__main__":
    validate()
    print("extension output validation: PASS")
