# The China Syndrome 期末展示研究计划

更新日期: 2026-06-20

最终论文: Autor, Dorn and Hanson (2013, AER), "The China Syndrome: Local Labor Market Effects of Import Competition in the United States"

## 1. 项目目标

本项目不是单纯复现论文, 而是完成一套可展示的研究链条:

> 原文研究问题 -> 我的初始思考 -> 原文识别策略 -> 核心结果复现 -> 研究缺陷 -> 自有扩展检查 -> PPT 汇报

最终交付:

- 一套可审查的 replication workflow
- 一份记录 AI 使用和人工验证的日志
- 若干核心复现表和扩展表
- 一个 15-20 分钟上台汇报 PPT

## 2. 研究主线

### 2.1 原文问题

原文研究中国进口竞争是否对美国地方劳动力市场造成负面影响。核心关注:

- 制造业就业是否下降
- 失业和退出劳动力市场是否上升
- 工资是否下降
- 转移支付是否增加

### 2.2 我的初始思考

我的展示不直接把原文结论当作既定事实, 而是先提出一个核心质疑:

> 地区进口暴露由初始产业结构决定, 而初始产业结构也可能决定地区原有衰退趋势和冲击后的调整能力。因此, 原文平均 2SLS 效应可能同时反映外生贸易冲击与地区既有脆弱性。

由此产生四个可验证判断:

1. Shift-share 的行业来源可能高度集中。
2. Future exposure 可能预测 1970-1990 年的既有衰退。
3. 高维基期差异可能使传统 2SLS 控制不足。
4. 制造业依赖、教育和任务结构可能产生正式可检验的异质性。

### 2.3 展示观点

当前数据支持的展示观点:

> 原文负向就业效应在18个预设规格中方向稳定, DML-IV也没有改变同口径2SLS。但估计幅度对人口权重和控制设定敏感, 处理前结果并非完全为零, 简单地区特征也没有通过正式异质性检验。更清楚的机制是: 冲击没有通过人口迁移快速消失, 而是转化为当地失业、退出劳动力市场、收入下降和转移支付增加。

## 3. 已完成工作

### 3.1 选题与工作流

- 已建立 `期末展示/` 独立项目目录。
- 已生成论文筛选文件 `paper_selection.md`。
- 已确定最终论文为 4.2 The China Syndrome。
- 已建立日志、数据、代码、notebook、输出和 AI 披露目录。

### 3.2 数据与代码审计

- 已下载作者公开数据镜像:
  - `data/raw/china_syndrome/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive.zip`
- 已保留原始 zip 和原始解压目录。
- 已创建可运行工作副本:
  - `data/working/china_syndrome/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive/`
- 已生成文件清单:
  - `data/raw/china_syndrome/relative_file_inventory.txt`
- 已复制作者原始 Stata 脚本到:
  - `code/original_stata/`

### 3.3 原文复现

已用 Stata 16 SE 跑通:

- `czone_analysis_ipw_final.do`
- `czone_analysis_preperiod_final.do`

核心输出:

- `output/tables/tab_ipw_empl.scsv`
- `output/tables/tab_ipw_mfg_byperiod.scsv`
- `output/checks/czone_analysis_ipw_final.log`
- `output/checks/czone_analysis_preperiod.log`

### 3.4 质疑驱动的自有扩展

已完成以下扩展:

| 扩展 | 输出文件 | 目的 |
|---|---|---|
| 行业 shock 集中度 | `output/tables/extension_industry_shock_concentration_summary.csv` | 描述进口增长来源, 同时明确不能冒充 Rotemberg 权重 |
| 正式 pre-period | `output/tables/extension_pretrend_tests.csv` | 检验 future exposure 与处理前就业变化 |
| 500次空间标签 placebo | `output/tables/extension_cz_label_placebo.csv` | 检查当地暴露与结果的空间对应是否可由随机配对产生 |
| DML-IV | `output/tables/extension_dml_iv.csv` | 检验高维非线性基期控制是否改变同口径2SLS |
| 正式交互项2SLS | `output/tables/extension_formal_heterogeneity.csv` | 正式检验制造业、教育和任务结构异质性 |
| 调整渠道 | `output/tables/extension_adjustment_channels.csv` | 研究就业损失如何转化为失业、退出、迁移和财政缓冲 |
| 规格曲线 | `output/tables/extension_specification_curve.csv` | 审计时期、控制和人口权重对结果的影响 |

### 3.5 Notebook 与 PPT

已生成:

- `notebooks/01_research_memo.ipynb`
- `notebooks/02_data_inventory.ipynb`
- `notebooks/03_replication_audit.ipynb`
- `notebooks/04_extensions.ipynb`
- `notebooks/05_results_explanation.ipynb`
- `output/slides/china_syndrome_presentation_draft.pptx`
- `output/slides/china_syndrome_presentation_final.pptx`
- `output/slides/china_syndrome_slide_outline.md`

## 4. 后续工作计划

### 阶段 A: 精核原文核心结果（已完成）

目标: 把 PPT 中要展示的核心复现结果与原文表格逐项对齐。

任务:

- 确定 PPT 中最终展示哪一张核心表。
- 建议优先使用 `tab_ipw_empl.scsv` 中制造业就业相关列。
- 将系数、标准误、样本量与原文对应表格核对。
- 在 `output/checks/` 中新增核对说明。

成功标准:

- PPT 中出现的核心数字都能追溯到 Stata 输出和原文表格。
- 不展示未经核对的核心系数。

### 阶段 B: 完善扩展解释（已完成）

目标: 把扩展从“方法清单”转成“质疑是否得到支持”。

任务:

- 已按“质疑—预测—方法—结果—判断”重写 `05_results_explanation.ipynb`。
- 已撤回未经正式检验支持的简单分组异质性结论。
- 已记录精确行业权重、DML聚类推断和placebo解释边界。

成功标准:

- 每个扩展都有一句明确结论。
- 每个扩展都说明它能检查什么、不能证明什么。

### 阶段 C: PPT 定稿（已完成内容与版式）

目标: 形成 15-20 分钟可上台讲的版本。

任务:

- 精简每页文字。
- 把核心结果页改成更清晰的表格或图。
- 讲稿提示留作用户确认后的下一项交付。
- 检查每页只回答一个问题。
- 最后一页保留 AI 工作流披露。

成功标准:

- PPT 16 页，使用用户提交的 `模板.pptx`。
- 讲述顺序清楚。
- 复现、批判、扩展三部分比例合理。

### 阶段 D: 最终审查（已完成）

目标: 确保所有结论可追溯。

任务:

- 检查所有 PPT 数字来源。
- 检查 notebook 可运行。
- 检查日志是否记录关键操作。
- 检查 AI 披露是否包含采纳、修正和验证。

成功标准:

- 任何结果页都能追溯到 notebook、Stata log 或输出表。
- 没有“凭空写入”的结论。

## 5. 当前需要你确认的事项

详见 `review_master_table.md` 中状态为 `Needs user decision` 的条目。当前最重要的是:

1. 封面和结束页要填写的汇报人姓名。
2. 是否需要 16 页逐页中文讲稿；推荐生成。
3. 是否接受当前 16 页结构；若必须压缩到 14 页，可合并数据/流程页与复现/审计页。
4. 是否需要填好姓名后同时导出 PDF。
5. 是否投入额外时间重建 `CZ × industry` shares；默认不做。
