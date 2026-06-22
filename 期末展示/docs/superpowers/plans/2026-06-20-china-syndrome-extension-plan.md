# The China Syndrome Extension Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 以“地区既有脆弱性可能混入平均 2SLS 效应”为核心质疑，完成可复现的识别审计、placebo、DML-IV、异质性和调整渠道拓展研究。

**Architecture:** Stata 负责复用作者变量、样本、权重和 IV 设定，Python/Jupyter 负责轻量审查、汇总和展示。每个拓展拥有独立 do-file、log 和机器可读 CSV；最终由统一 notebook 读取结果，并由审查总表记录证据状态。

**Tech Stack:** Stata 16 SE、Python 3 标准库、Jupyter notebook JSON、PowerShell 验证脚本。

---

### Task 1: 环境与数据可行性闸门

**Files:**
- Create: `code/analysis/00_extension_feasibility.do`
- Create: `output/checks/extension_feasibility.log`
- Modify: `review_master_table.md`

- [ ] **Step 1: 写环境检查**

检查 `ivregress`、`lasso`、`xpoivregress`、`predict` 和 `test` 是否可用，并对 `workfile_china.dta`、`workfile_china_preperiod.dta`、`sic87dd_trade_data.dta` 输出变量清单、观测数和关键变量缺失率。

- [ ] **Step 2: 运行 Stata 检查**

Run: `D:\Stata16SE Win64\Stata\StataSE-64.exe /e do code/analysis/00_extension_feasibility.do`

Expected: log 中没有 `r(601)`、`r(111)` 或 `command ... is unrecognized`；明确记录 DML 命令是否可用。

- [ ] **Step 3: 固定实现分支**

如果 `xpoivregress` 可用，使用 Stata 原生命令；否则将 DML-IV 写成显式 cross-fitting：每折分别用 lasso 预测 outcome、treatment 和 instrument nuisance components，再在留出折估计正交矩条件。不得降级为忽略内生性的普通 DML。

### Task 2: Shift-share 识别来源审计

**Files:**
- Create: `code/analysis/01_shift_share_audit.do`
- Create: `output/checks/shift_share_audit.log`
- Create: `output/tables/extension_shift_share_weights.csv`
- Create: `output/tables/extension_leave_one_industry_out.csv`

- [ ] **Step 1: 构造行业识别贡献**

从行业贸易数据和地区初始就业 shares 构造行业 shock、地区暴露贡献及归一化识别权重；保存行业代码、权重、绝对权重、累计绝对权重和权重符号。

- [ ] **Step 2: 验证权重恒等式**

检查归一化权重之和接近 1，报告负权重比例、最大绝对权重和有效行业数 `1/sum(weight^2)`；若无法从公开数据精确重建 Rotemberg 权重，输出中明确标记为 exposure-contribution weights，不能冒充 Rotemberg 权重。

- [ ] **Step 3: 运行 leave-one-industry-out**

对绝对贡献最大的前 10 个行业逐一剔除，重新构造暴露与工具变量，使用作者样本、权重和州级聚类估计制造业就业结果。

- [ ] **Step 4: 保存诊断结果**

CSV 至少包含 `excluded_industry`、`coef`、`se`、`first_stage_f`、`n`、`delta_from_baseline`。

### Task 3: Pre-period 与随机化 placebo

**Files:**
- Create: `code/analysis/02_placebo_randomization.do`
- Create: `output/checks/placebo_randomization.log`
- Create: `output/tables/extension_pretrend_tests.csv`
- Create: `output/tables/extension_randomization_placebo.csv`

- [ ] **Step 1: 正式化处理前检验**

使用作者 pre-period 数据估计 future exposure 对 1970s、1980s 和合并 1970-1990 结果的影响，保存系数、聚类标准误、p 值和样本量。

- [ ] **Step 2: 联合检验**

将可共同估计的处理前系数放入同一规格并执行 `test`，保存联合检验 p 值。

- [ ] **Step 3: 随机化行业冲击**

固定地区 shares，设置固定随机种子，至少执行 500 次行业 shock 重排；每次重建地区暴露并估计同一基准规格。

- [ ] **Step 4: 计算随机化 p 值**

输出原系数、placebo 均值、标准差、双侧随机化 p 值和全部 500 个 placebo 系数。随机化不可打乱地区结果变量。

### Task 4: DML-IV 高维稳健性

**Files:**
- Create: `code/analysis/03_dml_iv.do`
- Create: `output/checks/dml_iv.log`
- Create: `output/tables/extension_dml_iv.csv`

- [ ] **Step 1: 固定变量集**

处理变量、工具变量和结果变量沿用作者设定；高维 controls 仅使用冲击前测量的产业、人口、教育、性别、移民、任务结构和地区固定效应，不使用后处理变量。

- [ ] **Step 2: 估计三组可比结果**

依次估计作者基准 2SLS、完整线性控制 2SLS、LASSO cross-fit DML-IV。所有结果保存系数、标准误、95% CI、N、第一阶段诊断和控制变量数量。

- [ ] **Step 3: 重复样本划分**

使用至少 20 个预先固定种子重复 cross-fitting，报告中位数、5%-95%范围及单次基准划分结果，不挑选最接近原文的种子。

- [ ] **Step 4: 方法有效性检查**

若 Stata 16 无法可靠实现 IV 正交矩条件，保留已验证的 2SLS 高维控制结果并把 DML-IV 标为未完成，不能以普通 `xporegress` 替代。

### Task 5: 正式异质性与调整渠道

**Files:**
- Create: `code/analysis/04_resilience_mechanisms.do`
- Create: `output/checks/resilience_mechanisms.log`
- Create: `output/tables/extension_formal_heterogeneity.csv`
- Create: `output/tables/extension_adjustment_channels.csv`

- [ ] **Step 1: 预先指定韧性维度**

使用初始制造业占比、大学教育占比和任务可外包性三个冲击前变量；分别标准化，不根据结果选择切点。

- [ ] **Step 2: 估计交互项 2SLS**

同时对 exposure 和 `exposure × baseline characteristic` 使用对应 IV 及 `IV × baseline characteristic` 工具化，报告主效应、交互项、交互 p 值、联合检验和第一阶段。

- [ ] **Step 3: 估计调整渠道**

对制造业就业、非制造业就业、失业、退出劳动力市场、工作年龄人口变化、SSDI 和转移支付使用一致的 2SLS 规格。

- [ ] **Step 4: 限制解释**

结果表把渠道分为再就业、无就业调整、迁移和财政缓冲；只描述冲击响应组合，不报告未经识别的中介比例。

### Task 6: 预先规定规格曲线

**Files:**
- Create: `code/analysis/05_specification_curve.do`
- Create: `output/checks/specification_curve.log`
- Create: `output/tables/extension_specification_curve.csv`

- [ ] **Step 1: 固定规格网格**

网格只包含：三个预先规定控制组、加权/不加权、1990s/2000s/合并样本、基准及前五高贡献行业剔除。运行前把网格写入 do-file 注释和审查表。

- [ ] **Step 2: 运行完整网格**

每个规格保存唯一 ID、样本期、控制组、权重、行业剔除、系数、标准误、CI、N 和第一阶段 F。

- [ ] **Step 3: 审计完整性**

验证实际输出行数等于笛卡尔积中可估计规格数；失败规格也保留一行并记录返回码，不静默删除。

### Task 7: Notebook、审查材料与 PPT

**Files:**
- Modify: `notebooks/05_results_explanation.ipynb`
- Modify: `review_master_table.md`
- Modify: `review_master_table.csv`
- Modify: `research_plan.md`
- Modify: `logs/worklog.md`
- Modify: `ai_disclosure/ai_workflow_appendix.md`
- Modify: `output/slides/china_syndrome_slide_outline.md`
- Modify: `output/slides/china_syndrome_presentation_draft.pptx`

- [ ] **Step 1: 重写结果 notebook 主线**

Notebook 按“质疑—预测—方法—结果—是否支持质疑”组织；读取所有新 CSV 并保存可见输出。任何未完成模块必须显式显示状态和原因。

- [ ] **Step 2: 更新审查总表**

为每个扩展记录 `Planned`、`Running`、`Verified` 或 `Blocked`，附代码、log、CSV 和 notebook 单元证据；删除已经被新设计取代的用户决策项。

- [ ] **Step 3: 更新 PPT 主线**

正文保留原文复现、识别审计、placebo/DML-IV、调整渠道和结论；规格曲线、完整 leave-one-out 和额外异质性进入附录。

- [ ] **Step 4: 记录 AI 审计**

记录采纳的研究设计、被拒绝的普通 causal forest 方案、每个 AI 生成脚本的人工验证方式和实际错误修正。

### Task 8: 端到端验证

**Files:**
- Create: `output/checks/extension_completion_audit.md`

- [ ] **Step 1: 检查 Stata logs**

对全部新 log 搜索 `r(`、`unrecognized command`、`not found` 和 `no observations`；逐项解释任何命中。

- [ ] **Step 2: 检查 CSV schema 与数值**

使用 Python 标准库验证必需列、行数、有限数值、置信区间方向和随机化次数；发现缺失立即回到对应任务。

- [ ] **Step 3: 执行 notebook**

顺序执行全部代码单元并保存输出，确认 JSON 有效、代码单元无 error output、关键结果均可从 CSV 追溯。

- [ ] **Step 4: 视觉验证 PPT**

渲染全部幻灯片，检查文字溢出、图表标签、结果方向和引用；结果页逐张与 CSV 对照。

- [ ] **Step 5: 写完成审计**

按 H1-H4 列出证据状态、支持/不支持/不确定结论及剩余风险。只有审计证明所有必做模块完成后，才能把项目标记为完成。

