import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
NOTEBOOK = ROOT / "notebooks" / "integrated_assignment_DGP_estimators_MC_theory.ipynb"


def main() -> None:
    if not NOTEBOOK.exists():
        raise SystemExit(f"missing notebook: {NOTEBOOK}")

    notebook = json.loads(NOTEBOOK.read_text(encoding="utf-8"))
    assert notebook["metadata"]["kernelspec"]["name"] == "stata"

    text = "\n".join("".join(cell.get("source", [])) for cell in notebook["cells"])
    required = [
        "sim_staggered_panel",
        "estimate_all_methods",
        "run_mc",
        "run_mc, reps(250)",
        "median_abs_error",
        "Callaway & Sant'Anna (2021)",
        "do \"code/empirical_csa.do\"",
        "do \"code/sdid_diagnostic.do\"",
        "ATT(g,t)",
    ]
    missing = [item for item in required if item not in text]
    if missing:
        raise SystemExit(f"notebook missing required content: {missing}")

    code = []
    for cell in notebook["cells"]:
        if cell.get("cell_type") == "code":
            source = "".join(cell.get("source", []))
            if "* EXPORT_TO_STATA_TEST" in source:
                code.append(source)

    if not code:
        raise SystemExit("no exportable Stata verification cells found")

    out = ROOT / "output" / "tables" / "integrated_notebook_export.do"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n\n".join(code), encoding="utf-8")
    print(f"exported {len(code)} Stata cells to {out}")


if __name__ == "__main__":
    main()
