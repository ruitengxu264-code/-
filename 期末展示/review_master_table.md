# 期末展示审查总表

更新日期: 2026-06-22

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
| T09 | 扩展 | Shift-share 行业集中度诊断 | Verified | `output/tables/extension_shift_share_industry_concentration.csv` | 已作为 PPT 第 12 页保留 |
| T10 | 扩展 | 高低暴露地区基期平衡 | Verified | `output/tables/extension_baseline_balance.csv` | 已由正式 pretrend 检验取代，不进主 PPT |
| T11 | 扩展 | 基期特征异质性 2SLS | Verified | `output/tables/extension_heterogeneity.csv` | 简单分组结论已撤回，不进主 PPT |
| T12 | Notebook | 研究前思考 memo | Verified | `notebooks/01_research_memo.ipynb` | 可继续审阅措辞，但不阻塞交付 |
| T13 | Notebook | 数据包审计 notebook | Verified | `notebooks/02_data_inventory.ipynb` | 无 |
| T14 | Notebook | 复现审计 notebook | Verified | `notebooks/03_replication_audit.ipynb` | 无 |
| T15 | Notebook | 扩展审查 notebook | Verified | `notebooks/04_extensions.ipynb` | 无 |
| T16 | PPT | 旧版 14 页草稿（已被最终版替代） | Verified | `output/slides/china_syndrome_presentation_draft.pptx` | 无 |
| T17 | PPT | 最终 16 页大纲 | Verified | `output/slides/china_syndrome_slide_outline.md` | 是否接受 16 页结构，见 D12 |
| T18 | 日志 | 记录操作日志 | In progress | `logs/worklog.md` | 后续每次操作继续追加 |
| T19 | AI 披露 | 记录 AI 使用、纠错与验证 | Verified | `ai_disclosure/ai_workflow_appendix.md` | 无 |
| T20 | 研究设计 | 将核心质疑确定为“地区既有脆弱性可能混入平均效应” | Verified | `docs/superpowers/specs/2026-06-20-china-syndrome-extension-design.md` | 已确认, 无需再次决定 |
| T21 | 可行性 | 检查 DML-IV 命令、样本和调整渠道变量 | Verified | `code/analysis/00_extension_feasibility.do`, `output/checks/extension_feasibility.log` | 无 |
| T22 | 扩展 | 精确 Rotemberg 权重与行业 leave-one-out | Limited by data | 作者包缺少 `czone × industry` 初始 shares；构造脚本引用的两个底层文件未提供 | 是否另行投入时间重建 CBP 底层数据 |
| T23 | 扩展 | 正式 pre-period 与空间标签 placebo | Verified | `output/tables/extension_pretrend_tests.csv`, `extension_cz_label_placebo.csv` | 无 |
| T24 | 扩展 | DML-IV 高维稳健性 | Verified | `output/tables/extension_dml_iv.csv`, `output/checks/dml_iv.log` | Stata 16 DML 仅能使用 robust VCE, 不能替代州级聚类主推断 |
| T25 | 扩展 | 正式交互项 2SLS 异质性 | Verified | `output/tables/extension_formal_heterogeneity.csv` | 无 |
| T26 | 扩展 | 地方劳动力市场调整渠道 | Verified | `output/tables/extension_adjustment_channels.csv` | 无 |
| T27 | 扩展 | 预先规定规格曲线 | Verified | `output/tables/extension_specification_curve.csv` | 无 |
| T28 | 汇总 | 按“质疑—预测—检验—判断”重写 notebook 与 PPT | Verified | `notebooks/05_results_explanation.ipynb`, `output/slides/china_syndrome_presentation_final.pptx` | 无 |
| T29 | PPT | 使用用户提交的 `模板.pptx` 生成 16 页最终汇报 | Verified | `output/slides/china_syndrome_presentation_final.pptx` | 仅需填写汇报人姓名 |
| T30 | PPT QA | 模板映射、版式、占位符、图表与逐页渲染审查 | Verified | `code/presentation/build_user_template_deck.mjs`; 临时 QA 工作区 | 无 |

## 2. 需要你确认的任务

| Decision ID | 优先级 | 需要确认的问题 | 推荐选项 | 影响 |
|---|---|---|---|---|
| D10 | 高 | 封面和结束页的汇报人姓名是什么? | 提供中文姓名 | 当前保留为下划线占位 |
| D11 | 高 | 是否需要 16 页逐页中文讲稿? | 需要，每页 45-75 秒 | 直接决定上台汇报的可操作性 |
| D12 | 中 | 是否接受当前 16 页结构? | 接受；15-20 分钟约每页 50-65 秒 | 若压缩为 14 页，可合并第 4-5 页和第 8-9 页 |
| D13 | 中 | 是否需要同时导出 PDF 版? | 填好姓名后再导出 | 避免最终姓名修改造成重复导出 |
| D14 | 低 | 是否投入额外时间重建 CBP 底层数据以做 Rotemberg 权重? | 本次展示不做 | 成本高，且当前三组检验已能形成完整研究主线 |
| D08 | 已确认 | 是否以“地区既有脆弱性”作为核心质疑? | 已确认采用 | 已写入 notebook 与 PPT |
| D09 | 已确认 | 是否按识别诊断、placebo、DML-IV、正式异质性和调整渠道继续? | 已确认采用 | 已完成并验证 |

## 3. 下一步执行清单

| Next ID | 任务 | 前置条件 | 建议输出 |
|---|---|---|---|
| N01 | 填写汇报人姓名 | 你确认 D10 | 更新最终 PPT 封面和结束页 |
| N02 | 为 16 页 PPT 写逐页讲稿 | 你确认 D11 | `output/slides/speaker_notes.md` 或写入 PPT notes |
| N03 | 如需压缩，将 16 页改为 14 页 | 你确认 D12 | 合并原文数据/流程页和复现/审计页 |
| N04 | 导出最终 PDF | 完成 N01 | `output/slides/china_syndrome_presentation_final.pdf` |

## 4. 当前风险和处理方式

| 风险 | 当前判断 | 处理方式 |
|---|---|---|
| openICPSR 命令行下载受阻 | 已发生 | 已改用作者公开镜像, 并记录原因 |
| Stata 中文路径问题 | 已发生 | 已使用 ASCII 临时目录运行, 输出复制回项目 |
| PPT 核心数字与本地复现输出不一致 | 已排除 | 关键数字来自已验证 CSV 和执行后的 notebook |
| 扩展结果可能被过度解释 | 可控 | PPT 中明确写成“诊断/补充”, 不写成推翻原文 |
| DML-IV 被误解为替代主推断 | 可控 | PPT 明确写成非加权点估计敏感性，不替代州级聚类 2SLS |
| 用户模板复杂图形在 artifact-tool 导出中丢失 | 已处理 | 弃用不稳定的源页 14-17，只使用逐页渲染验证通过的模板版式 |
| 精确行业权重所需底层 shares 缺失 | 已确认 | 不伪造 Rotemberg 权重；保留行业 shock 集中度，并把精确 leave-one-out 标为数据受限 |
| Stata 16 `xpoivregress` 不支持 cluster VCE | 已确认 | DML-IV仅作点估计敏感性；主推断继续使用州级聚类2SLS |
