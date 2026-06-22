# 交错处理、匹配策略与 Monte Carlo 验证

本目录是 2026 春季学期《经济与商务实证研究方法》作业 1 的独立可复现项目。主题是交错处理下的匹配、现代 DID、Monte Carlo 验证与 Callaway & Sant'Anna (2021) 公开数据复现。

- 作业要求：<https://zhiyuanryanchen.github.io/empirical-methods/2026Spring/Assignments/assignment01_staggered_matching_mc.html>
- 主 notebook：`notebooks/integrated_assignment_DGP_estimators_MC_theory.ipynb`
- 报告源文件：`report/report.md`
- 最终 PDF：`report/report.pdf`
- 人工审查：`review/final_assignment_review.md`
- 项目进度：`PROJECT_LOG.md`
- AI 记录：`ai-disclosure/ai_usage_log.md`

## 一键复现

在 Stata 16 中将工作目录切换到本目录，运行：

```stata
do "code/run_all.do"
```

`run_all.do` 会检查/安装 Stata 依赖，生成四个 DGP 场景，运行 1,000 个数据集的正式 Monte Carlo，复现 `mpdta` 实证结果，并调用 Python 生成表格、图形和 PDF。完整运行时间受 Stata 性能影响，本机约一小时。

只运行实证复现：

```stata
do "code/empirical_csa.do"
```

只运行正式模拟：

```stata
do "code/run_formal_monte_carlo.do"
```

## 核心输出

```text
output/tables/mc_raw_formal_1000.csv
output/tables/mc_summary_formal_1000.csv
output/tables/empirical_method_comparison.csv
output/tables/mpdta_cs_event_study.csv
output/tables/sdid_method_diagnostic.csv
output/figures/mc_rmse_by_scenario.png
output/figures/mc_coverage_by_scenario.png
output/figures/mpdta_cs_event_study.png
report/report.pdf
```

`data/empirical/mpdta.rda` 是作者 `did` 包的官方数据对象；`prepare_mpdta.py` 将它转换为 CSV 和 Stata 格式，并保留来源与校验元数据。

## 验证

```powershell
python code/tests/test_mpdta.py
python code/tests/test_integrated_notebook.py
python code/tests/test_formal_mc_outputs.py
python code/tests/test_report_outputs.py
```

Stata 测试位于 `code/tests/`。这些检查覆盖 DGP 规模与 cohort 构成、命令可用性、实证输出、正式模拟次数、指标列与 PDF 页数。
