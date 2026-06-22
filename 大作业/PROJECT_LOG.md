# 大作业进度与迭代日志

最后更新：2026-06-20  
用途：记录整个作业的状态、关键决策、实际运行证据和已知限制。

## 当前状态

| 模块 | 状态 | 主要产物 |
| --- | --- | --- |
| DGP A-D | 已完成并通过 Stata 测试 | `code/dgp.do` |
| 单次估计 | 已完成 | 主 notebook 第 2 节 |
| Monte Carlo | 正式 1,000 数据集运行中 | `code/run_formal_monte_carlo.do` |
| CS 理论推导 | 已完成 | 主 notebook 第 4 节、`report/report.md` |
| Callaway-Sant'Anna 复现 | 已完成并通过测试 | `code/empirical_csa.do` |
| 报告/PDF | 已生成草稿，等待正式 MC 数字回填 | `report/report.md`, `report/report.pdf` |
| 审查与 AI 声明 | 已更新 | `review/final_assignment_review.md`, `ai-disclosure/ai_usage_log.md` |

## 迭代记录

### 2026-05-30：项目骨架与 DGP

- 从作业网页提取样本规模、场景、方法、模拟次数、评价指标、理论和复现要求。
- 建立 `N=600`、`T=12`、三个处理 cohort 和 never-treated 组的面板 DGP。
- 创建 A-D 四场景：无条件平行趋势、条件平行趋势、未观测时变混淆/弱重叠、动态 cohort 异质性。
- 增加 `test_dgp.do` 和 `test_run_all.do`，检查每份数据 7,200 行、cohort 构成和输出文件。

**原因：** 先把真值、处理路径和识别失效方式写清楚，才能解释后面估计量的差异；直接启动大规模模拟会放大设计错误。

### 2026-06-10：一体化 notebook 与 quick check

- 将 DGP、静态 PSM-DID、滚动 PSM-DID、SDID-lite、TWFE、CS-style ATT 和 BJS-style imputation 集中到 `integrated_assignment_DGP_estimators_MC_theory.ipynb`。
- 完成 CS $ATT(g,t)$ 的第一版识别证明。
- 用每场景 2 次的 quick check 检查估计器与汇总链路。
- 修正 BJS fallback 在小样本单元格中的 missing 输出问题。

**原因：** notebook 是提交时的主阅读入口，而 `.do` 文件是批处理和测试入口；两者分工可同时保留可读性和可复现性。

### 2026-06-20：选定论文与官方数据

- 选定 Callaway & Sant'Anna (2021) *Difference-in-Differences with Multiple Time Periods*。
- 从作者 `did` 包官方 GitHub 下载 `mpdta.rda`，转换为 CSV/DTA，并生成校验元数据。
- `test_mpdta.py` 检查 2,500 行、500 个县、2003-2007 年和 cohort 取值。

**原因：** 用作者官方数据可避免“论文合适但数据无法运行”的风险，也使数据来源、样本定义和命令文档可直接核查。

### 2026-06-20：Stata 官方估计器

- 安装/检查 `ftools`, `reghdfe`, `drdid`, `csdid`, `avar`, `eventstudyinteract`, `did_imputation`, `sdid`, `psmatch2`, `bacondecomp`, `synth`。
- 实证脚本运行 TWFE、Bacon 分解、CS DRIPW overall/event/group aggregation、Sun-Abraham 和 BJS。
- 首轮测试发现 `eventstudyinteract` 缺少 `avar`；补齐后重跑，对比表从 3 行增加到 4 行。
- CS overall ATT = -0.04135，SE = 0.01143；TWFE = -0.03655，SE = 0.01327。

**原因：** 不用 fallback 伪装官方命令。论文复现必须由真正的现代 DID 实现产生，并在表中显式区分 overall ATT 与 impact ATT。

### 2026-06-20：正式 Monte Carlo 修订

- 将统计口径从平均绝对误差修改为作业要求的中位绝对误差。
- 删除一个错误重用 CS 数字的 `SA_event` 占位行；真实 SA 结果只由 `eventstudyinteract` 产生。
- 创建 `test_formal_mc_outputs.py`，要求 A-D 各有 250 个唯一 rep，统计列完整、覆盖率介于 0 和 1。
- 用每场景 1 次运行烟雾测试后，启动每场景 250 次、总计 1,000 数据集的正式长跑。
- 长跑进行约 20 分钟时做逻辑审查，发现 `CS_ATTgt` 仅使用 clean controls 而未用 $X$ 调整 conditional trend。为避免场景 B 的错误结论，主动中止该次长跑，改为在 controls 上估计 outcome-regression 反事实后重启。修正后单次场景 B 偏误从约 -0.41 降为 -0.035，而场景 C 仍保留大偏误。

**原因：** 作业要求“至少模拟 1,000 次”。四场景各 250 次保证总量和场景平衡；覆盖率的 Monte Carlo 标准误约为 0.014，报告中据此限制对小差异的解读。

### 2026-06-20：报告与 PDF

- 撰写 4000-8000 字范围的 Markdown 报告，包含 DGP、估计量、理论证明、模拟、复现、局限、结论、参考文献和 AI 声明。
- `build_report.py` 从正式 CSV 生成结果表、RMSE/覆盖率图，回填 Markdown 并生成 PDF。
- PDF 烟雾版 9 页、725 KB；渲染检查发现中英文混排的两端对齐空格过大，改为左对齐，同时将常见 LaTeX 符号转为可显示字符。

## 最终验收待办

- [ ] 正式 Monte Carlo 进程完成，通过 `test_formal_mc_outputs.py`。
- [ ] 用正式结果重建 PDF，重新渲染检查全部页面。
- [ ] 运行全部 Python/Stata 测试并将证据填入审查文件。
- [ ] 删除 debug log、quick output、临时 PDF PNG 和旧阶段文件。
