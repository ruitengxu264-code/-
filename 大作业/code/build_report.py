from __future__ import annotations

import html
import re
import shutil
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (
    Image,
    KeepTogether,
    PageBreak,
    Paragraph,
    SimpleDocTemplate,
    Spacer,
    Table,
    TableStyle,
)


ROOT = Path(__file__).resolve().parents[1]
TABLES = ROOT / "output" / "tables"
FIGURES = ROOT / "output" / "figures"
REPORT = ROOT / "report" / "report.md"
PDF = ROOT / "report" / "report.pdf"
OUTPUT_PDF = ROOT / "output" / "pdf" / "final_report.pdf"
REVIEW_MD = ROOT / "review" / "final_assignment_review.md"
REVIEW_PDF = ROOT / "review" / "final_assignment_review.pdf"
START = "<!-- MC_RESULTS_START -->"
END = "<!-- MC_RESULTS_END -->"


def fmt(value: float) -> str:
    return f"{value:.4f}"


def build_mc_section(summary: pd.DataFrame) -> str:
    ordered = summary.sort_values(["scenario", "rmse", "method"])
    lines = [
        "| 场景 | 方法 | 次数 | Bias | RMSE | Median AE | 95% 覆盖率 | Avg SE | MC SD |",
        "| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |",
    ]
    for row in ordered.itertuples(index=False):
        lines.append(
            f"| {row.scenario} | {row.method} | {int(row.reps)} | "
            f"{fmt(row.bias)} | {fmt(row.rmse)} | {fmt(row.median_abs_error)} | "
            f"{fmt(row.coverage)} | {fmt(row.avg_se)} | {fmt(row.mc_sd)} |"
        )

    conclusions = []
    for scenario in "ABCD":
        block = ordered[ordered["scenario"] == scenario]
        best = block.loc[block["rmse"].idxmin()]
        twfe = block[block["method"] == "TWFE"].iloc[0]
        cs = block[block["method"] == "CS_ATTgt"].iloc[0]
        conclusions.append(
            f"场景 {scenario} 中 RMSE 最小的是 {best['method']}（{best['rmse']:.4f}）；"
            f"TWFE 偏误为 {twfe['bias']:.4f}，CS 偏误为 {cs['bias']:.4f}。"
        )

    figures = (
        "\n\n![Monte Carlo RMSE](../output/figures/mc_rmse_by_scenario.png)\n\n"
        "![Monte Carlo coverage](../output/figures/mc_coverage_by_scenario.png)\n"
    )
    return "\n".join(lines) + "\n\n" + "".join(conclusions) + figures


def update_markdown(summary: pd.DataFrame) -> str:
    text = REPORT.read_text(encoding="utf-8")
    replacement = START + "\n" + build_mc_section(summary) + END
    text = re.sub(re.escape(START) + r".*?" + re.escape(END), replacement, text, flags=re.S)
    REPORT.write_text(text, encoding="utf-8")
    return text


def build_mc_figures(summary: pd.DataFrame) -> None:
    FIGURES.mkdir(parents=True, exist_ok=True)
    methods = list(dict.fromkeys(summary["method"]))
    scenarios = list("ABCD")
    x = range(len(methods))

    fig, axes = plt.subplots(2, 2, figsize=(12, 8), sharex=True)
    for ax, scenario in zip(axes.flat, scenarios):
        block = summary[summary["scenario"] == scenario].set_index("method").reindex(methods)
        ax.bar(x, block["rmse"], color="#35618c")
        ax.set_title(f"Scenario {scenario}")
        ax.set_ylabel("RMSE")
        ax.grid(axis="y", alpha=0.25)
        ax.set_xticks(list(x), methods, rotation=35, ha="right", fontsize=8)
    fig.suptitle("Monte Carlo RMSE by scenario and estimator", fontsize=15)
    fig.tight_layout()
    fig.savefig(FIGURES / "mc_rmse_by_scenario.png", dpi=180, bbox_inches="tight")
    plt.close(fig)

    fig, axes = plt.subplots(2, 2, figsize=(12, 8), sharex=True, sharey=True)
    for ax, scenario in zip(axes.flat, scenarios):
        block = summary[summary["scenario"] == scenario].set_index("method").reindex(methods)
        ax.bar(x, block["coverage"], color="#4b8f6a")
        ax.axhline(0.95, color="#9a3f3f", linestyle="--", linewidth=1.3)
        ax.set_title(f"Scenario {scenario}")
        ax.set_ylim(0, 1.02)
        ax.set_ylabel("95% coverage")
        ax.set_xticks(list(x), methods, rotation=35, ha="right", fontsize=8)
        ax.grid(axis="y", alpha=0.25)
    fig.suptitle("Monte Carlo confidence-interval coverage", fontsize=15)
    fig.tight_layout()
    fig.savefig(FIGURES / "mc_coverage_by_scenario.png", dpi=180, bbox_inches="tight")
    plt.close(fig)


def register_fonts() -> tuple[str, str]:
    regular = Path(r"C:\Windows\Fonts\msyh.ttc")
    bold = Path(r"C:\Windows\Fonts\msyhbd.ttc")
    if not regular.exists():
        regular = Path(r"C:\Windows\Fonts\simsun.ttc")
    if not bold.exists():
        bold = regular
    pdfmetrics.registerFont(TTFont("CJK", str(regular)))
    pdfmetrics.registerFont(TTFont("CJK-Bold", str(bold)))
    return "CJK", "CJK-Bold"


def inline_markup(text: str) -> str:
    latex_symbols = {
        r"\infty": "∞",
        r"\alpha": "α",
        r"\lambda": "λ",
        r"\Delta": "Δ",
        r"\tau": "τ",
        r"\varepsilon": "ε",
        r"\mid": " | ",
        r"\in": " ∈ ",
        r"\ge": "≥",
        r"\sim": " ~ ",
        r"\exp": "exp",
        r"\sqrt": "sqrt",
        r"\qquad": "    ",
        r"\text": "",
    }
    for source, target in latex_symbols.items():
        text = text.replace(source, target)
    text = text.replace(r"\{", "{").replace(r"\}", "}")
    text = re.sub(r"<(https?://[^>]+)>", r"\1", text)
    text = html.escape(text.strip())
    text = re.sub(r"`([^`]+)`", r'<font name="Courier">\1</font>', text)
    text = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", text)
    text = re.sub(r"\*([^*]+)\*", r"<i>\1</i>", text)
    text = re.sub(r"\[([^]]+)\]\(([^)]+)\)", r'<link href="\2" color="#275a8a">\1</link>', text)
    text = text.replace("$", "")
    return text


def markdown_table(rows: list[str], body_style: ParagraphStyle) -> Table:
    parsed = []
    for row in rows:
        cells = [cell.strip() for cell in row.strip().strip("|").split("|")]
        if all(re.fullmatch(r":?-+:?", cell.replace(" ", "")) for cell in cells):
            continue
        parsed.append([Paragraph(inline_markup(cell), body_style) for cell in cells])
    cols = len(parsed[0])
    available = A4[0] - 32 * mm
    widths = [available * (0.19 if idx == 1 else 0.81 / (cols - 1)) for idx in range(cols)] if cols > 1 else [available]
    table = Table(parsed, colWidths=widths, repeatRows=1, hAlign="CENTER")
    table.setStyle(
        TableStyle(
            [
                ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#274b6d")),
                ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
                ("FONTNAME", (0, 0), (-1, 0), "CJK-Bold"),
                ("FONTNAME", (0, 1), (-1, -1), "CJK"),
                ("FONTSIZE", (0, 0), (-1, -1), 7.2),
                ("LEADING", (0, 0), (-1, -1), 10),
                ("GRID", (0, 0), (-1, -1), 0.35, colors.HexColor("#9aa7b2")),
                ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#f3f6f8")]),
                ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
                ("LEFTPADDING", (0, 0), (-1, -1), 3),
                ("RIGHTPADDING", (0, 0), (-1, -1), 3),
            ]
        )
    )
    return table


def make_styles() -> dict[str, ParagraphStyle]:
    base = getSampleStyleSheet()
    return {
        "title": ParagraphStyle(
            "TitleCN", parent=base["Title"], fontName="CJK-Bold", fontSize=22,
            leading=30, alignment=TA_CENTER, textColor=colors.HexColor("#17324d"), spaceAfter=14,
        ),
        "h1": ParagraphStyle(
            "H1CN", parent=base["Heading1"], fontName="CJK-Bold", fontSize=15,
            leading=22, textColor=colors.HexColor("#17324d"), spaceBefore=13, spaceAfter=7,
        ),
        "h2": ParagraphStyle(
            "H2CN", parent=base["Heading2"], fontName="CJK-Bold", fontSize=12,
            leading=18, textColor=colors.HexColor("#315d80"), spaceBefore=10, spaceAfter=5,
        ),
        "body": ParagraphStyle(
            "BodyCN", parent=base["BodyText"], fontName="CJK", fontSize=9.3,
            leading=15.2, alignment=TA_LEFT, firstLineIndent=18.6, spaceAfter=5,
        ),
        "list": ParagraphStyle(
            "ListCN", parent=base["BodyText"], fontName="CJK", fontSize=9.1,
            leading=14.5, leftIndent=14, firstLineIndent=-10, spaceAfter=3,
        ),
        "caption": ParagraphStyle(
            "CaptionCN", parent=base["BodyText"], fontName="CJK", fontSize=8,
            leading=11, alignment=TA_CENTER, textColor=colors.HexColor("#4d5963"), spaceAfter=6,
        ),
    }


def markdown_to_story(text: str, styles: dict[str, ParagraphStyle]) -> list:
    story: list = []
    lines = text.splitlines()
    index = 0
    paragraph: list[str] = []

    def flush() -> None:
        if paragraph:
            joined = " ".join(part.strip() for part in paragraph)
            story.append(Paragraph(inline_markup(joined), styles["body"]))
            paragraph.clear()

    while index < len(lines):
        line = lines[index]
        stripped = line.strip()
        if not stripped or stripped.startswith("<!--"):
            flush()
            index += 1
            continue
        if stripped.startswith("| "):
            flush()
            rows = []
            while index < len(lines) and lines[index].strip().startswith("|"):
                rows.append(lines[index])
                index += 1
            story.extend([Spacer(1, 3 * mm), markdown_table(rows, styles["body"]), Spacer(1, 4 * mm)])
            continue
        image_match = re.fullmatch(r"!\[([^]]*)\]\(([^)]+)\)", stripped)
        if image_match:
            flush()
            image_path = (REPORT.parent / image_match.group(2)).resolve()
            if image_path.exists():
                img = Image(str(image_path))
                max_width, max_height = A4[0] - 38 * mm, 105 * mm
                scale = min(max_width / img.imageWidth, max_height / img.imageHeight)
                img.drawWidth = img.imageWidth * scale
                img.drawHeight = img.imageHeight * scale
                story.append(KeepTogether([img, Paragraph(image_match.group(1), styles["caption"])]))
            index += 1
            continue
        if stripped.startswith("# "):
            flush()
            story.append(Spacer(1, 18 * mm))
            story.append(Paragraph(inline_markup(stripped[2:]), styles["title"]))
            story.append(Paragraph("课程作业 1 | 2026 年春季学期", styles["caption"]))
            story.append(Spacer(1, 10 * mm))
        elif stripped.startswith("## "):
            flush()
            story.append(Paragraph(inline_markup(stripped[3:]), styles["h1"]))
        elif stripped.startswith("### "):
            flush()
            story.append(Paragraph(inline_markup(stripped[4:]), styles["h2"]))
        elif re.match(r"^\d+\. ", stripped):
            flush()
            story.append(Paragraph(inline_markup(stripped), styles["list"]))
        elif stripped.startswith("$$") and stripped.endswith("$$"):
            flush()
            story.append(Paragraph(inline_markup(stripped.strip("$")), styles["caption"]))
        else:
            paragraph.append(stripped)
        index += 1
    flush()
    return story


def page_number(canvas, doc) -> None:
    canvas.saveState()
    canvas.setFont("CJK", 8)
    canvas.setFillColor(colors.HexColor("#63717d"))
    canvas.drawString(18 * mm, 12 * mm, "交错处理、匹配策略与 Monte Carlo 验证")
    canvas.drawRightString(A4[0] - 18 * mm, 12 * mm, f"第 {doc.page} 页")
    canvas.restoreState()


def build_pdf(markdown: str) -> None:
    register_fonts()
    styles = make_styles()
    PDF.parent.mkdir(parents=True, exist_ok=True)
    doc = SimpleDocTemplate(
        str(PDF), pagesize=A4, rightMargin=16 * mm, leftMargin=16 * mm,
        topMargin=16 * mm, bottomMargin=19 * mm, title="交错处理、匹配策略与 Monte Carlo 验证",
        author="Course assignment",
    )
    doc.build(markdown_to_story(markdown, styles), onFirstPage=page_number, onLaterPages=page_number)
    OUTPUT_PDF.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(PDF, OUTPUT_PDF)


def build_review_pdf() -> None:
    review_text = REVIEW_MD.read_text(encoding="utf-8")
    styles = make_styles()
    doc = SimpleDocTemplate(
        str(REVIEW_PDF), pagesize=A4, rightMargin=16 * mm, leftMargin=16 * mm,
        topMargin=16 * mm, bottomMargin=19 * mm, title="最终作业审查文件",
        author="Course assignment review",
    )
    doc.build(markdown_to_story(review_text, styles), onFirstPage=page_number, onLaterPages=page_number)


def main() -> None:
    summary_path = TABLES / "mc_summary_formal_1000.csv"
    if not summary_path.exists():
        raise FileNotFoundError(f"Run code/run_formal_monte_carlo.do first: {summary_path}")
    summary = pd.read_csv(summary_path)
    required = {"scenario", "method", "reps", "bias", "rmse", "median_abs_error", "coverage", "avg_se", "mc_sd"}
    missing = required - set(summary.columns)
    if missing:
        raise ValueError(f"Monte Carlo summary missing columns: {sorted(missing)}")
    markdown = update_markdown(summary)
    build_mc_figures(summary)
    build_pdf(markdown)
    build_review_pdf()
    print(f"Wrote {REPORT}")
    print(f"Wrote {PDF}")
    print(f"Wrote {REVIEW_PDF}")


if __name__ == "__main__":
    main()
