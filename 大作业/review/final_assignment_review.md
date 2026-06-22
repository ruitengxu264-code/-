# 最终作业审查文件

审查日期：2026-06-20  
审查对象：`大作业` 目录中的交错处理作业。

## 1. 我做了什么

1. 以课程网页为验收清单，建立了 600 单位、12 时期、三个处理批次与 never-treated 组的四场景 DGP。
2. 在一个 Stata Jupyter Notebook 中集中写入 DGP、单次估计、Monte Carlo 和 CS $ATT(g,t)$ 理论推导。
3. 实现静态 PSM-DID、滚动 PSM-DID、SDID-lite、TWFE、CS-style ATT 和 BJS-style imputation 的模拟比较，并用官方 `sdid` 命令对 DID/SC/SDID 做四场景单次诊断。
4. 正式设计为 A-D 每场景 250 次，总计 1,000 个数据集，输出 Bias、RMSE、Median AE、95% 覆盖率、Avg SE 与 MC SD。
5. 选定 Callaway & Sant'Anna (2021)，从作者官方 `did` 包取得 `mpdta.rda`，转换并校验为 Stata 数据。
6. 使用真实 `csdid`、`eventstudyinteract`、`did_imputation`、`reghdfe` 和 `bacondecomp` 完成实证复现与扩展。
7. 生成 4000-8000 字范围的 Markdown 报告、可渲染 PDF、图表、AI 声明与迭代日志。

## 2. 整个过程与理由

### 阶段 A：先冻结 DGP

先用单次数据检查 cohort 数量、处理路径、潜在结果和真实 ATT，再写估计器。原因是 Monte Carlo 只会重复 DGP 的逻辑；如果真值或处理定义错了，更多次数只会让错误看起来更稳定。

### 阶段 B：估计量先 quick check

先用固定种子和每场景 2 次小运行检查代码链。该阶段发现 BJS missing 输出和错误 `SA_event` 占位。原因是长跑开始前要把“命令能跑”与“方法真正被实现”分开检查。

### 阶段 C：官方数据复现

论文确定后，没有继续使用手写 fallback 冒充现代 DID，而是安装 Stata 官方/常用实现并对 `mpdta` 实际运行。这一阶段曾因缺少 `avar` 使 Sun-Abraham 失败；补齐依赖后对比表完整为四行。

### 阶段 D：正式模拟与机器回填

正式结果不手工复制进报告。`build_report.py` 读取正式 CSV，自动生成 Markdown 表、结论摘要、RMSE/覆盖率图和 PDF。原因是手抄数字很容易在重跑后留下旧版结论。

### 阶段 E：渲染审查

PDF 不只检查“文件存在”，还渲染为 PNG 检查中文字体、表格越界、图形清晰度、页脚和留白。烟雾版发现中英文混排的两端对齐问题并修正。

## 3. 请优先检查的文件

1. `report/report.pdf`：先看最终成品。
2. `notebooks/integrated_assignment_DGP_estimators_MC_theory.ipynb`：检查主逻辑、代码与理论。
3. `output/tables/mc_summary_formal_1000.csv`：核对报告 Monte Carlo 数字。
4. `output/tables/empirical_method_comparison.csv`：核对论文复现数字与 estimand。
5. `output/tables/sdid_method_diagnostic.csv`：核对官方 DID/SC/SDID 点估计诊断。
6. `code/run_all.do`：检查一键复现顺序。
7. `ai-disclosure/ai_usage_log.md`：检查 AI 使用和被修正内容。

## 4. 实证结果快速核对

| 方法 | estimand | 估计值 | SE |
| --- | --- | ---: | ---: |
| TWFE | Single treatment slope | -0.03655 | 0.01327 |
| Callaway-Sant'Anna | Overall ATT | -0.04135 | 0.01143 |
| Sun-Abraham | Impact ATT ($e=0$) | -0.00838 | 0.00512 |
| BJS imputation | Impact ATT ($e=0$) | -0.03107 | 0.01358 |

注意：后两行与 CS overall ATT 的 estimand 不同，不能把数值大小直接解释为方法优劣。

## 5. 已知限制与需要你决定的事

- 课程网页的“至少 1000 次”采用了“四场景总计 1000”的理解，即每场景 250。如老师明确指每场景 1000，需将长跑改为总计 4000。
- 匹配的解析标准误未完整反映第一阶段 propensity-score 估计不确定性，覆盖率可能偏乐观。
- `SDID_lite` 是预趋势加权诊断，不是完整 Arkhangelsky 等人 SDID 的复制。报告已主动限定称呼和结论。
- PDF 尚未加入你的姓名、学号和班级，因为这些信息未提供，没有自行编造。

## 6. 自动验收证据

正式长跑完成后本节将更新为最终测试结果。当前已确认：

- `test_dgp.do`：通过。
- `test_run_all.do`：阶段一 DGP 输出通过。
- `test_mpdta.py`：通过。
- `test_empirical_analysis.do`：通过，方法对比表 4 行。
- `test_integrated_notebook.py`：通过。
- PDF 烟雾版：9 页，已渲染检查并修正首轮版式问题。
