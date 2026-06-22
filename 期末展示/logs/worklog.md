# 期末展示工作日志

本日志用于记录期末展示项目中的关键操作、AI 辅助步骤、人工判断和验证过程。所有时间均按本地日期记录。

## 2026-06-17

### 1. 课程网页读取

- 读取课程首页: https://zhiyuanryanchen.github.io/empirical-methods/
- 读取课程大纲: https://zhiyuanryanchen.github.io/empirical-methods/syllabus.html
- 读取课程资源页: https://zhiyuanryanchen.github.io/empirical-methods/resources.html
- 关键记录:
  - 课程围绕简约形式因果推断、因果机器学习、结构估计、LLM 文本分析和 AI 研究自动化展开。
  - 期末项目与展示占 40%。
  - AI 工作流备忘录与审计附录占 10%。
  - 使用 AI 的作业和期末项目需要说明工具、任务、采纳输出、拒绝或修正输出以及最终验证方式。

### 2. 论文筛选

- 根据用户要求, 搜索带公开 replication package 的经济学顶刊论文。
- 初步候选包括:
  - Hornbeck (2012, AER), The Enduring Impact of the American Dust Bowl
  - Autor, Dorn and Hanson (2013, AER), The China Syndrome
  - Juhasz (2018, AER), Temporary Protection and Technology Adoption
  - Dell (2010, Econometrica), The Persistent Effects of Peru's Mining Mita
  - Donaldson (2018, AER), Railroads of the Raj
  - Fajgelbaum et al. (2020, QJE), The Return to Protectionism
  - Valencia Caicedo (2019, QJE), The Mission
  - Nunn (2008, QJE), The Long-Term Effects of Africa's Slave Trades
- 生成论文选择备忘录: `paper_selection.md`。
- 用户要求将期末展示材料集中放入独立文件夹, 因此已将文件放入 `期末展示/`。

### 3. 工作流搭建计划

- 用户选择暂不绑定具体论文, 先保留筛选。
- 采用独立项目结构:
  - `README.md`
  - `paper_selection.md`
  - `logs/worklog.md`
  - `notebooks/00_project_review.ipynb`
  - `ai_disclosure/ai_workflow_appendix.md`
  - `data/README.md`
  - `output/README.md`

### 4. 环境检查

- 检查到全局 Python: 3.14.3。
- 检查到项目虚拟环境 Python: 3.11.15。
- 项目 `.venv` 当前没有 pip, 因此第一阶段 notebook 只使用 Python 标准库和可选 pandas fallback 逻辑。
- 暂不下载 replication package, 暂不调用 Stata/R。

### 5. 验证计划

- 检查目录结构是否完整。
- 用 Python 标准库解析 `.ipynb` JSON。
- 运行 notebook 中的轻量检查逻辑。
- 检查关键文件存在。
- 检查 `paper_selection.md` 能按 UTF-8 读取。

### 6. 工作流实施结果

- 已创建 `README.md`。
- 已创建 `logs/worklog.md`。
- 已创建 `notebooks/00_project_review.ipynb`。
- 已创建 `ai_disclosure/ai_workflow_appendix.md`。
- 已创建 `data/README.md`。
- 已创建 `output/README.md`。
- 已更新 `paper_selection.md`, 加入当前项目状态说明。

### 7. 验证结果

- 目录结构检查通过。
- `paper_selection.md` 按 UTF-8 读取正常。
- `00_project_review.ipynb` 可被 Python 标准库解析为合法 notebook JSON。
- notebook 中的轻量代码单元执行通过。
- 关键文件检查通过。
- 候选论文数据链接字段检查通过。

## 后续待记录

- 最终论文选择。
- replication package 下载来源、下载日期和文件校验。
- 原文核心表格或图形的复现过程。
- 课程方法扩展的实现过程。
- AI 输出的采纳、拒绝、修正和人工验证记录。

## 2026-06-18

### 8. 最终论文选择

- 用户确定选择 4.2:
  - Autor, Dorn and Hanson (2013, AER), "The China Syndrome: Local Labor Market Effects of Import Competition in the United States"。
- 汇报时长按 15-20 分钟设计。
- 展示主线调整为:
  - 原文研究问题
  - 自己的直觉和怀疑
  - 原文识别策略
  - 核心结果复现
  - 研究缺陷
  - 多个扩展检查
  - PPT 汇报

### 9. 数据下载与审计

- openICPSR 官方页面: https://www.openicpsr.org/openicpsr/project/112670/version/V1/view
- 命令行访问 openICPSR 时遇到 Cloudflare/JavaScript challenge, 无法直接通过 `Invoke-WebRequest` 下载。
- 使用作者公开镜像下载:
  - https://www.ddorn.net/data/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive.zip
- 原始 zip 保存到:
  - `data/raw/china_syndrome/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive.zip`
- 解压后确认包含:
  - `.do`: 16 个
  - `.dta`: 8 个
  - `.log`: 4 个
  - `.scsv`: 17 个
  - `.xls`: 4 个
  - `.gph`: 3 个
  - `.pdf`: 2 个
- 已生成相对路径清单:
  - `data/raw/china_syndrome/relative_file_inventory.txt`

### 10. Stata 复现

- 本机 Stata: Stata 16 SE。
- 依赖检查通过:
  - `ivregress`
  - `eststo`
  - `esttab`
- 为避免中文路径影响 Stata 批处理, 在 ASCII 临时目录 `C:\Users\26566\Desktop\kejian\stata_tmp\china_work` 中运行作者脚本。
- 已运行:
  - `czone_analysis_preperiod_final.do`
  - `czone_analysis_ipw_final.do`
- Stata 日志已复制到:
  - `output/checks/`
- 复现表格 `.scsv` 已复制到:
  - `output/tables/`

### 11. 自有扩展

- 已创建并运行:
  - `code/analysis/china_syndrome_extensions.do`
- 扩展 1: 行业层面中国进口增长集中度。
  - 输出: `output/tables/extension_shift_share_industry_concentration.csv`
- 扩展 2: 高低暴露地区 1990 年基期平衡。
  - 输出: `output/tables/extension_baseline_balance.csv`
- 扩展 3: 按基期制造业占比和教育结构分组的异质性 2SLS。
  - 输出: `output/tables/extension_heterogeneity.csv`

### 12. Notebook 与 PPT 工作流

- 已生成:
  - `notebooks/01_research_memo.ipynb`
  - `notebooks/02_data_inventory.ipynb`
  - `notebooks/03_replication_audit.ipynb`
  - `notebooks/04_extensions.ipynb`
- PPT 目标:
  - 14 页
  - 15-20 分钟
  - 保存到 `output/slides/`
- 已生成 PPT 草稿:
  - `output/slides/china_syndrome_presentation_draft.pptx`
- 已生成 PPT 大纲:
  - `output/slides/china_syndrome_slide_outline.md`
- PPT 生成方式:
  - 使用 `@oai/artifact-tool` 创建可编辑 PowerPoint。
  - 渲染了 14 页 PNG 预览到临时 QA 目录。
  - 抽查了封面、扩展 1 和扩展 3 页面。

### 13. 当前 caveat

- PPT 是内容完整草稿, 不是最终美化版。
- 核心 Stata 输出已生成, 但 PPT 中选用的最终核心列仍建议在定稿前逐项对照论文表格。
- DML/因果森林暂不作为主交付; 当前保留为可选进一步探索。

### 14. 研究计划与审查总表

- 用户要求新增可追踪的研究计划和审查总表。
- 已创建:
  - `research_plan.md`
  - `review_master_table.md`
  - `review_master_table.csv`
- `review_master_table.md` 已将任务分为:
  - 已完成任务
  - 已验证任务
  - 进行中任务
  - 需要用户确认的任务
  - 下一步建议执行任务
- 当前最重要的用户确认项:
  - PPT 核心复现表展示哪张。
  - 三个扩展是否都保留在最终 PPT。
  - 是否需要逐页讲稿。
  - PPT 是否保持当前学术简洁风格。

### 15. 复现与拓展结果说明 notebook

- 用户要求新增一个 notebook, 用于说明复现结果和拓展结果。
- 已创建:
  - `notebooks/05_results_explanation.ipynb`
- 该 notebook 读取:
  - `output/tables/tab_ipw_empl.scsv`
  - `output/tables/tab_ipw_mfg_byperiod.scsv`
  - `output/tables/extension_shift_share_industry_concentration.csv`
  - `output/tables/extension_baseline_balance.csv`
  - `output/tables/extension_heterogeneity.csv`
- 内容包括:
  - 原文核心复现结果解释
  - pre-period 结果解释
  - shift-share 行业集中度解释
  - 基期平衡解释
  - 异质性分析解释
  - 可直接放入 PPT 的结论
  - 仍需人工确认事项

### 16. 将结果输出嵌入说明 notebook

- 用户要求把复现与拓展结果直接放入 `notebooks/05_results_explanation.ipynb`。
- 已顺序执行全部 7 个代码单元，并把标准输出保存回 notebook：
  - 核心就业与劳动力市场复现表
  - pre-period 结果表
  - 行业冲击集中度前 10 项
  - 高低暴露组基期平衡结果
  - 制造业占比与教育结构异质性结果
- notebook 现在打开即可看到代码、解释和已保存结果，不需要先运行单元格。

### 17. 将扩展改为“质疑驱动”研究设计

- 用户指出原扩展过于简单, 且正确顺序应为“提出自己的质疑, 再选择方法验证”。
- 已确定核心质疑:
  - 地区进口暴露由初始产业结构决定。
  - 初始产业结构也可能决定原有趋势和调整能力。
  - 因此平均2SLS可能同时反映外生贸易冲击与地区既有脆弱性。
- 已创建:
  - `docs/superpowers/specs/2026-06-20-china-syndrome-extension-design.md`
  - `docs/superpowers/plans/2026-06-20-china-syndrome-extension-plan.md`

### 18. 扩展可行性审计

- 新增并运行 `code/analysis/00_extension_feasibility.do`。
- 已确认 Stata 16 提供 `ivregress`, `lasso`, `xpoivregress`, `xporegress`。
- 主样本1444条, pre-period样本2888条, 核心处理、IV、就业、人口和转移支付变量无缺失。
- 公开数据包缺少 `CZ × industry` 初始就业shares。
- 作者 `cbp1990_to_cz.do` 引用的 `CBP_1990adj.dta` 和 `cw_cty_czone.dta` 未随包提供; 作者站点直接URL返回404。
- 处理决定: 不伪造Rotemberg权重或行业leave-one-out, 只报告industry-shock集中度并明确证据边界。

### 19. DML-IV 实施与纠错

- 新增 `code/analysis/03_dml_iv.do`。
- 首次运行 `xpoivregress, vce(cluster statefip)` 返回 `r(198)`。
- 查阅本机Stata16 help后确认该版本不支持cluster VCE; 当前网络版手册对应更新版本。
- 调整为:
  - 作者加权、州级聚类2SLS作为主基准。
  - 非加权2SLS与非加权robust DML-IV作同口径比较。
  - 5折cross-fitting、20次内部resample、20个独立种子。
- 首次CSV因scalar名称被内部命令覆盖, 标准误错误为47。
- 新增输出验证器捕获异常, 改用local macros后完整重跑。
- 验证结果:
  - 作者加权2SLS: -0.596, SE 0.099。
  - 非加权2SLS: -0.303, SE 0.100。
  - DML-IV: -0.304, robust SE 0.136。
  - 20个单独切分中位数: -0.293。

### 20. Placebo、正式异质性和调整渠道

- 新增并运行:
  - `02_placebo_randomization.do`
  - `04_resilience_mechanisms.do`
  - `05_specification_curve.do`
- Pre-period:
  - 1970s future exposure: +0.431, SE 0.149。
  - 1980s: -0.130, SE 0.126。
  - 联合检验 p=0.010。
- 500次CZ空间标签placebo:
  - 原始有限样本p值曾被写为0。
  - 修正为 `(extreme+1)/(R+1)=1/501≈0.002`。
- 正式交互项2SLS:
  - 制造业占比、大学教育、任务可外包性交互项均不显著。
  - 原先简单分组回归的异质性结论被撤回。
- 调整渠道:
  - 制造业与非制造业就业合计下降约0.774个百分点。
  - 失业与退出劳动力市场合计上升约0.774个百分点。
  - 工作年龄人口变化不显著。
  - 转移支付增加、工资收入下降。

### 21. 规格曲线纠错与验证

- 第一版规格曲线18个模型均成功, 但三组控制的结果完全相同。
- 根因: Stata嵌套local macro未正确展开。
- 在验证器中增加“同一时期和权重下控制组结果不能全部重复”的检查, 确认失败后改为显式控制组分支。
- 修正后18/18规格成功:
  - 所有系数为负。
  - 范围约[-0.888, -0.087]。
  - 中位数约-0.444。

### 22. 重写结果说明 notebook

- 新增可复现生成器和执行器:
  - `code/analysis/build_results_notebook.py`
  - `code/analysis/execute_notebook_stdlib.py`
- 已重建 `notebooks/05_results_explanation.ipynb`:
  - 28个单元。
  - 9个代码单元全部执行并保存输出。
  - 内容按“质疑—预测—检验—判断”组织。
- 第一次执行发现生成器换行转义错误, 已修正并从头重建。
- 已更新研究计划、审查总表、AI披露和 `output/checks/extension_completion_audit.md`。

### 23. 使用用户模板生成最终 PPT（2026-06-22）

- 用户在项目根目录提交 `模板.pptx`，要求最终汇报使用该模板。
- 使用 `@oai/artifact-tool` 导入并检查模板：18 页、16:9、人大红/白视觉体系、Microsoft YaHei 字体层级。
- 使用 LibreOffice 稳定转换脚本将模板渲染为 PDF，再用 Poppler 渲染 18 页 PNG，逐页检查全部源版式。
- 新增可复现构建脚本：
  - `code/presentation/build_user_template_deck.mjs`
- 最终选择 16 页叙事结构：
  - 核心质疑与三条可证伪预测
  - 数据和 shift-share IV
  - 核心复现与方法审计
  - 行业集中度、前趋势/placebo、调整渠道
  - 自我修正、政策含义与 AI 审计
- 第一轮构建发现两项问题：
  - 幻灯片按源页顺序排列，未按叙事映射排列；将 `setIndex()` 改为 `moveTo()` 后修正。
  - 两个复制的原生图表共享同一 chart reference，第二次改数会覆盖第一次；最终只使用一次原生图表页，核心复现改用四象限版式。
- 第二轮逐页渲染发现源页 14-16 的复杂圆环/箭头在 artifact-tool 导出后丢失；不仿制缺失图形，改用已验证能完整导出的源页 4、6、7。
- 高分辨率检查发现两处文字重叠：
  - `非制造业就业` 改为 `非制造业`。
  - `新的经济含义` 改为 `政策含义`。
- 最终输出：
  - `output/slides/china_syndrome_presentation_final.pptx`
  - 16 页，约 6.59 MB。
- 最终验证：
  - `validate_template_plan.mjs`: pass，0 issues。
  - `check_template_fidelity.mjs`: pass，0 issues。
  - artifact-tool layout JSON: 16/16 生成，无 overlap/overflow/clip warning。
  - PowerPoint XML: 无空的继承占位符。
  - LibreOffice PDF 转换成功；16 页 PNG 全部人工检查，无剩余文字重叠或裁切。
