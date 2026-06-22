from pathlib import Path
import re

from pypdf import PdfReader


ROOT = Path(__file__).resolve().parents[2]


def main() -> None:
    md = ROOT / "report" / "report.md"
    pdf = ROOT / "report" / "report.pdf"
    review = ROOT / "review" / "final_assignment_review.md"
    review_pdf = ROOT / "review" / "final_assignment_review.pdf"

    text = md.read_text(encoding="utf-8")
    assert "正式结果由" not in text
    assert "<!-- MC_RESULTS_START -->" in text
    assert "Callaway-Sant'Anna" in text
    cjk_characters = len(re.findall(r"[\u4e00-\u9fff]", text))
    assert 4_000 <= cjk_characters <= 8_000, cjk_characters
    assert pdf.exists() and pdf.stat().st_size > 100_000
    assert len(PdfReader(str(pdf)).pages) >= 8
    assert review.exists()
    assert review_pdf.exists() and review_pdf.stat().st_size > 50_000


if __name__ == "__main__":
    main()
