# 期末展示审查总表

更新日期: 2026-06-20

状态说明:

- `Done`: 已完成并已生成文件。
- `Verified`: 已完成且已通过本地验证。
- `In progress`: 已有初稿, 仍需完善。
- `Needs user decision`: 需要你确认后才能继续。
- `Next`: 下一步建议执行。
- `Planned`: 研究设计和输出要求已固定, 尚未运行。
- `Running`: 代码已开始执行或正在纠错验证。
- `Limited by data`: 公开数据包缺少完成该检验所需的底层数据, 已保留可完成部分并记录边界。

## 1. 总览表

| ID | 模块 | 任务 | 状态 | 产出/位置 | 需要你确认什么 |
|---|---|---|---|---|---|
| T01 | 项目结构 | 建立 `期末展示/` 独立工作流 | Verified | `README.md`, `logs/`, `data/`, `code/`, `notebooks/`, `output/` | 无 |
| T02 | 选题 | 确定最终论文为 The China Syndrome | Done | `paper_selection.md` | 无 |
| T03 | 数据 | 下载作者公开数据镜像 | Verified | `data/raw/china_syndrome/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive.zip` | 无 |
| T04 | 数据 | 解压并生成文件清单 | Verified | `data/raw/china_syndrome/relative_file_inventory.txt` | 无 |
| T05 | 代码 | 复制作者原始 Stata 脚本 | Verified | `code/original_stata/` | 无 |
| T06 | 环境 | 检查 Stata 依赖 | Verified | `output/checks/stata_dependency_check.log` | 无 |
| T07 | 复现 | 运行作者核心复现脚本 | Verified | `output/checks/czone_analysis_ipw_final.log`, `output/tables/tab_*.scsv` | 无 |
| T08 | 复现 | 运行 pre-period 脚本 | Verified | `output/checks/czone_analysis_preperiod.log`, `output/tables/tab_ipw_mfg_byperiod.scsv` | 无 |
| T09 | 扩展 | Shift-share 行业集中度诊断 | Verified | `output/tables/extension_shift_share_industry_concentration.csv` | 是否作为 PPT 重点页保留 |
| T10 | 扩展 | 高低暴露地区基期平衡 | Verified | `output/tables/extension_baseline_balance.csv` | 是否作为 PPT 重点页保留 |
| T11 | 扩展 | 基期特征异质性 2SLS | Verified | `output/tables/extension_heterogeneity.csv` | 是否作为 PPT 重点页保留 |
| T12 | Notebook | 研究前思考 memo | Verified | `notebooks/01_research_memo.ipynb` | 观点是否符合你的表达 |
| T13 | Notebook | 数据包审计 notebook | Verified | `notebooks/02_data_inventory.ipynb` | 无 |
| T14 | Notebook | 复现审计 notebook | Verified | `notebooks/03_replication_audit.ipynb` | 核心复现表选择 |
| T15 | Notebook | 扩展审查 notebook | Verified | `notebooks/04_extensions.ipynb` | 扩展解释是否需要更保守 |
| T16 | PPT | 生成 14 页 PPT 草稿 | Verified | `output/slides/china_syndrome_presentation_draft.pptx` | 是否按此结构继续定稿 |
| T17 | PPT | PPT 大纲 | Done | `output/slides/china_syndrome_slide_outline.md` | 是否调整页数或顺序 |
| T18 | 日志 | 记录操作日志 | In progress | `logs/worklog.md` | 后续每次操作继续追加 |
| T19 | AI 披露 | 记录 AI 使用与验证 | In progress | `ai_disclosure/ai_workflow_appendix.md` | 是否需要更口语化/更正式 |
| T20 | 研究设计 | 将核心质疑确定为“地区既有脆弱性可能混入平均效应” | Verified | `docs/superpowers/specs/2026-06-20-china-syndrome-extension-design.md` | 已确认, 无需再次决定 |
| T21 | 可行性 | 检查 DML-IV 命令、样本和调整渠道变量 | Verified | `code/analysis/00_extension_feasibility.do`, `output/checks/extension_feasibility.log` | 无 |
| T22 | 扩展 | 精确 Rotemberg 权重与行业 leave-one-out | Limited by data | 作者包缺少 `czone × industry` 初始 shares；构造脚本引用的两个底层文件未提供 | 是否另行投入时间重建 CBP 底层数据 |
| T23 | 扩展 | 正式 pre-period 与空间标签 placebo | Verified | `output/tables/extension_pretrend_tests.csv`, `extension_cz_label_placebo.csv` | 无 |
| T24 | 扩展 | DML-IV 高维稳健性 | Verified | `output/tables/extension_dml_iv.csv`, `output/checks/dml_iv.log` | Stata 16 DML 仅能使用 robust VCE, 不能替代州级聚类主推断 |
| T25 | 扩展 | 正式交互项 2SLS 异质性 | Verified | `output/tables/extension_formal_heterogeneity.csv` | 无 |
| T26 | 扩展 | 地方劳动力市场调整渠道 | Verified | `output/tables/extension_adjustment_channels.csv` | 无 |
| T27 | 扩展 | 预先规定规格曲线 | Verified | `output/tables/extension_specification_curve.csv` | 无 |
| T28 | 汇总 | 按“质疑—预测—检验—判断”重写 notebook 与 PPT | In progress | notebook 已更新; `output/slides/` 待更新 | PPT 主线和图表仍需改写 |

## 2. 需要你确认的任务

| Decision ID | 优先级 | 需要确认的问题 | 推荐选项 | 影响 |
|---|---|---|---|---|
| D01 | 高 | PPT 核心复现表展示哪张? | `tab_ipw_empl.scsv` 中制造业就业和劳动力市场结果 | 决定第 7-8 页具体数字和讲法 |
| D02 | 高 | 三个扩展是否都放进最终 PPT? | 都保留, 但每个只讲一页 | 15-20 分钟可承载; 逻辑完整 |
| D03 | 高 | 是否需要讲稿/演讲备注? | 需要, 每页 60-90 秒讲稿 | 方便上台汇报, 降低临场组织压力 |
| D04 | 中 | PPT 风格是否继续保持学术简洁? | 先保持简洁, 定稿前再美化 | 避免视觉超过内容, 便于老师审查 |
| D05 | 中 | 是否加入 DML/因果森林作为可选页? | 不加入主 PPT, 只在结尾提未来方向 | 降低实现和解释风险 |
| D06 | 中 | 是否需要中文讲稿还是中英混合? | 中文讲稿, 关键术语保留英文 | 更适合课堂汇报 |
| D07 | 低 | 是否需要导出 PDF 版 PPT? | 最终定稿后再导出 | 现在 PPT 仍是草稿 |
| D08 | 已确认 | 是否以“地区既有脆弱性”作为核心质疑? | 已确认采用 | 决定全部扩展的逻辑顺序 |
| D09 | 已确认 | 是否按识别诊断、placebo、DML-IV、正式异质性和调整渠道继续? | 已确认采用 | 新结果将替代原先三个简单扩展作为 PPT 主线 |

## 3. 下一步执行清单

| Next ID | 任务 | 前置条件 | 建议输出 |
|---|---|---|---|
| N01 | 精核 `tab_ipw_empl.scsv` 与原文核心表 | 你确认 D01 | `output/checks/core_table_crosswalk.md` |
| N02 | 为 14 页 PPT 写逐页讲稿 | 你确认 D03 | `output/slides/speaker_notes.md` 或写入 PPT notes |
| N03 | 改进 PPT 第 7-8 页核心结果展示 | 完成 N01 | 更新后的 `china_syndrome_presentation_draft.pptx` |
| N04 | 把三个扩展写成更清晰的一句话结论 | 你确认 D02 | 更新 `04_extensions.ipynb` 和 PPT |
| N05 | 最终检查 AI 披露 | PPT 定稿后 | 更新 `ai_workflow_appendix.md` |

## 4. 当前风险和处理方式

| 风险 | 当前判断 | 处理方式 |
|---|---|---|
| openICPSR 命令行下载受阻 | 已发生 | 已改用作者公开镜像, 并记录原因 |
| Stata 中文路径问题 | 已发生 | 已使用 ASCII 临时目录运行, 输出复制回项目 |
| PPT 核心数字还未逐项对齐原文 | 仍需处理 | 下一步做 `core_table_crosswalk.md` |
| 扩展结果可能被过度解释 | 可控 | PPT 中明确写成“诊断/补充”, 不写成推翻原文 |
| DML/因果森林实现成本高 | 可控 | 不作为主交付, 只作为未来方向 |
| 精确行业权重所需底层 shares 缺失 | 已确认 | 不伪造 Rotemberg 权重；保留行业 shock 集中度，并把精确 leave-one-out 标为数据受限 |
| Stata 16 `xpoivregress` 不支持 cluster VCE | 已确认 | DML-IV仅作点估计敏感性；主推断继续使用州级聚类2SLS |
