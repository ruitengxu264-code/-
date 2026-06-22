from __future__ import annotations

import contextlib
import io
import json
import os
import sys
from pathlib import Path


def execute(path: Path) -> None:
    notebook = json.loads(path.read_text(encoding="utf-8"))
    original_cwd = Path.cwd()
    os.chdir(path.parent)
    namespace = {"__name__": "__main__"}
    execution_count = 0
    try:
        for index, cell in enumerate(notebook["cells"]):
            if cell.get("cell_type") != "code":
                continue
            execution_count += 1
            source = "".join(cell.get("source", []))
            buffer = io.StringIO()
            with contextlib.redirect_stdout(buffer):
                exec(compile(source, f"<cell {index}>", "exec"), namespace)
            output = buffer.getvalue()
            cell["execution_count"] = execution_count
            cell["outputs"] = []
            if output:
                cell["outputs"].append(
                    {
                        "name": "stdout",
                        "output_type": "stream",
                        "text": output.splitlines(keepends=True),
                    }
                )
    finally:
        os.chdir(original_cwd)
    path.write_text(json.dumps(notebook, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"executed {execution_count} code cells; saved outputs to {path}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: execute_notebook_stdlib.py NOTEBOOK.ipynb")
    execute(Path(sys.argv[1]).resolve())
